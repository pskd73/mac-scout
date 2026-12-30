#!/bin/bash
# Builds "build/Mac Scout.dmg", signed with a Developer ID so it can be notarized and shared.
set -euo pipefail
cd "$(dirname "$0")"
./package.sh

ID=$(security find-identity -v -p codesigning | awk '/Developer ID Application:/ {print $2; exit}')
[ -n "$ID" ] || { echo "No Developer ID Application certificate found" >&2; exit 1; }
DMG="build/Mac Scout.dmg"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

ditto "build/Mac Scout.app" "$STAGE/Mac Scout.app"
codesign --force --options runtime --timestamp --sign "$ID" "$STAGE/Mac Scout.app"
codesign --verify --strict "$STAGE/Mac Scout.app"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -quiet -volname "Mac Scout" -srcfolder "$STAGE" -fs HFS+ -format UDZO -imagekey zlib-level=9 "$DMG"
codesign --force --timestamp --sign "$ID" "$DMG"
echo "Built $PWD/$DMG"
