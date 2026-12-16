# Tehillah Soccer — Amazon Appstore build

This repository is the Amazon Appstore build of Tehillah Soccer (`com.zdmgold.tehillah`). The main game lives in https://github.com/helpfavourv1/Tehillah. Nothing in the game is written twice: this repository is the main tree plus a small, listed set of differences.

## What differs from main

| Area | Main (Google Play, iOS) | This build (Amazon Appstore / Fire) |
|---|---|---|
| Purchases | `in_app_purchase` (Play Billing, StoreKit) | None. `AppConfig.removeAdsOffered = false`; the Upgrade page says Remove Ads is not yet available in this store and shows no buy or restore control |
| Rating | `in_app_review` store dialog | No dialog on Fire; `RatingService` answers false |
| Store link (update prompt) | Google Play listing | `https://www.amazon.com/gp/mas/dl/android?p=com.zdmgold.tehillah` |
| Plugins | includes `in_app_purchase`, `in_app_review` | both removed from `app/pubspec.yaml` |
| Build | 64-bit APK | 32-bit and 64-bit APK (many Fire tablets run a 32-bit system) |
| iOS, Codemagic | present | not shipped |
| Ads | AdMob, Google's test IDs until release | the same; production IDs go in before submission |

## Where the differences live

* `amazon/overlay/` — files that replace main's (`billing_service.dart`, `rating_service.dart` and their tests).
* `amazon/patch.py` — three asserted edits (store link and Remove Ads switch in `app_config.dart`, plugin removal in `pubspec.yaml`, APK name and ABIs in the build workflow). If main moves one of those lines the sync stops with a message.
* `amazon/exclude.txt` — main files this repo does not take.
* `amazon/protected.txt` — paths the sync never touches (`amazon/`, `sync-from-main.sh`, `app/pubspec.lock`, `AppstoreAuthenticationKey.pem`).
* `amazon/SYNCED_FROM` — the main commit this tree was last synced from.

## Updating from main

```
git pull
./sync-from-main.sh
git status
```

Review, commit on a branch, let the check go green, then merge. `MAIN_REF=<tag>` syncs from a tag or branch instead of `main`.

## Builds

* `check` runs on every push (analysis, tests, repo hygiene). It never builds or signs.
* **Build Android (Amazon Appstore)** and **Emulator probe** are manual only (Actions → Run workflow). The emulator probe can run at Fire sizes (`size` 1280x800 density 189, or 1024x600 density 171) and on a plain Android image without Google services (`image` = `default`).
* Amazon re-signs apps it distributes. The APK is signed with the same release key as main when the four `ANDROID_*` secrets are set.

## Before submitting to Amazon

1. Create the app entry in the Amazon developer console with package `com.zdmgold.tehillah`.
2. Replace Google's test AdMob IDs with production IDs (`app/lib/platform/ad_unit_ids.dart`, AdMob app ID in the manifest) and add `app-ads.txt` on the website.
3. Landscape screenshots at Fire sizes, listing text, and the content rating questionnaire.
4. If Remove Ads is wanted later: add the Amazon Appstore SDK handler, set `removeAdsOffered = true` in `amazon/patch.py`, and replace `amazon/overlay/app/lib/platform/billing_service.dart`.
