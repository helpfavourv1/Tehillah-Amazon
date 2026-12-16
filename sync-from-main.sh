#!/usr/bin/env bash
# Rebuilds this repository's working tree from the main Tehillah repository,
# then re-applies the Amazon Appstore differences kept in amazon/.
#
#   main tree  -  amazon/exclude.txt  +  amazon/overlay/  +  amazon/patch.py
#
# Files listed in amazon/protected.txt are never touched.  Nothing is committed:
# review the result with `git status`, then commit.
#
# Usage:  ./sync-from-main.sh            (uses main)
#         MAIN_REF=<branch-or-tag> ./sync-from-main.sh
set -euo pipefail

MAIN_URL="${MAIN_URL:-https://github.com/helpfavourv1/Tehillah.git}"
MAIN_REF="${MAIN_REF:-main}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Fetching $MAIN_URL ($MAIN_REF)"
git clone --quiet --depth 1 --branch "$MAIN_REF" "$MAIN_URL" "$TMP/main"
SHA="$(git -C "$TMP/main" rev-parse --short HEAD)"

mkdir "$TMP/out"
tar -C "$TMP/main" --exclude-from=amazon/exclude.txt -cf - . | tar -C "$TMP/out" -xf -
cp -a amazon/overlay/. "$TMP/out/"
python3 amazon/patch.py "$TMP/out"

# Keep the protected paths aside, clear the tree, copy the new tree in, restore them.
mkdir "$TMP/keep"
while IFS= read -r p; do
  [ -z "$p" ] && continue
  if [ -e "$p" ]; then
    mkdir -p "$TMP/keep/$(dirname "$p")"
    cp -a "$p" "$TMP/keep/$p"
  fi
done < amazon/protected.txt

find . -mindepth 1 -maxdepth 1 ! -name .git ! -name amazon ! -name sync-from-main.sh -exec rm -rf {} +
cp -a "$TMP/out/." .
cp -a "$TMP/keep/." . 2>/dev/null || true

echo "$SHA" > amazon/SYNCED_FROM
echo "Synced from main at $SHA."
git status --short | sed -n '1,5p'
echo "$(git status --short | wc -l) changed paths. Review with git status, then commit."
