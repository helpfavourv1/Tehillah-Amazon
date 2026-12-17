#!/usr/bin/env python3
"""Applies the Amazon-only edits to a freshly copied tree of the main repo.

Every edit asserts that the text it changes is present, so when main changes
one of these places the sync stops with a clear message instead of shipping a
half-patched tree.  Usage: patch.py <tree>
"""
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])
LISTING = "https://www.amazon.com/gp/mas/dl/android?p=$applicationId"


def edit(rel, fn):
    path = root / rel
    text = path.read_text(encoding="utf-8")
    new = fn(text)
    if new == text:
        sys.exit(f"patch.py: nothing changed in {rel}; main has moved, update amazon/patch.py")
    path.write_text(new, encoding="utf-8")


def app_config(text):
    text, n = re.subn(
        r"static const String storeListingUrl =\s*'[^']*';",
        f"static const String storeListingUrl = '{LISTING}';",
        text,
    )
    assert n == 1, "storeListingUrl not found"
    text, n = re.subn(r"static const bool removeAdsOffered = true;", "static const bool removeAdsOffered = false;", text)
    assert n == 1, "removeAdsOffered not found"
    return text


def pubspec(text):
    for pkg in ("in_app_purchase", "in_app_review"):
        text, n = re.subn(rf"^  {pkg}: \S+\n", "", text, flags=re.M)
        assert n == 1, f"{pkg} not found in pubspec.yaml"
    return text


def build_workflow(text):
    assert "tehillah-${GITHUB_SHA::7}.apk" in text
    text = text.replace("tehillah-${GITHUB_SHA::7}.apk", "tehillah-amazon-${GITHUB_SHA::7}.apk")
    text = text.replace("name: Build Android\n", "name: Build Android (Amazon Appstore)\n", 1)
    old = "--target-platform android-arm64"
    assert old in text
    # Many Fire tablets run a 32-bit system, so the Amazon APK carries both.
    text = text.replace(old, "--target-platform android-arm,android-arm64")
    text = text.replace('NOTE="Release-mode APK for 64-bit phones."', 'NOTE="Release-mode APK for Fire tablets and phones (32-bit and 64-bit)."')

    # Obfuscation symbols are kept apart per build, and an AAB is built too.
    apk_build = (
        "        run: flutter build apk --release --target-platform android-arm,android-arm64 "
        "--obfuscate --split-debug-info=build/symbols\n"
    )
    assert apk_build in text
    text = text.replace(apk_build, apk_build.replace("build/symbols", "build/symbols/apk") + (
        "\n      - name: Build release AAB\n"
        "        working-directory: app\n"
        "        run: flutter build appbundle --release --target-platform android-arm,android-arm64 "
        "--obfuscate --split-debug-info=build/symbols/aab\n"))
    cp = '          cp app/build/app/outputs/flutter-apk/app-release.apk "dist/tehillah-amazon-${GITHUB_SHA::7}.apk"\n'
    assert cp in text
    text = text.replace(cp, cp + '          cp app/build/app/outputs/bundle/release/app-release.aab "dist/tehillah-amazon-${GITHUB_SHA::7}.aab"\n')
    text = text.replace("name: Name the APK", "name: Name the APK and the AAB")
    marker = "      - uses: actions/upload-artifact@v4\n        with:\n          name: tehillah-symbols"
    assert marker in text
    text = text.replace(marker, (
        "      - name: Show the signing certificate\n"
        "        continue-on-error: true\n"
        "        run: |\n"
        "          {\n"
        "            echo '### Signing certificate of the APK'\n"
        "            echo '```'\n"
        "            APKSIGNER=$(ls \"${ANDROID_HOME:-$ANDROID_SDK_ROOT}\"/build-tools/*/apksigner | sort -V | tail -1)\n"
        "            \"$APKSIGNER\" verify --print-certs \"dist/tehillah-amazon-${GITHUB_SHA::7}.apk\" | grep -E 'certificate (DN|SHA-1|SHA-256)' || echo 'could not read the certificate'\n"
        "            echo '```'\n"
        "          } >> \"$GITHUB_STEP_SUMMARY\"\n\n") + marker)
    text = text.replace("gh release create \"$TAG\" dist/*.apk", "gh release create \"$TAG\" dist/*.apk dist/*.aab")
    text = text.replace('echo "https://github.com/${GITHUB_REPOSITORY}/releases/download/${TAG}/tehillah-amazon-${GITHUB_SHA::7}.apk" >> "$GITHUB_STEP_SUMMARY"',
        'echo "https://github.com/${GITHUB_REPOSITORY}/releases/download/${TAG}/tehillah-amazon-${GITHUB_SHA::7}.apk" >> "$GITHUB_STEP_SUMMARY"\n          echo "https://github.com/${GITHUB_REPOSITORY}/releases/download/${TAG}/tehillah-amazon-${GITHUB_SHA::7}.aab" >> "$GITHUB_STEP_SUMMARY"')
    return text


edit("app/lib/core/config/app_config.dart", app_config)
edit("app/pubspec.yaml", pubspec)
edit(".github/workflows/build_and_deploy.yml", build_workflow)
print("patch.py: Amazon edits applied")
