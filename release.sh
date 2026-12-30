#!/bin/bash
# Builds a notarized releases/Mac-Scout-<version>.dmg. The version is set in package.sh.
# Needs a Developer ID Application certificate and that team's account signed in to Xcode.
set -euo pipefail
cd "$(dirname "$0")"
./package.sh

APP="build/Mac Scout.app"
VERSION=$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")
BUNDLE_ID=$(plutil -extract CFBundleIdentifier raw "$APP/Contents/Info.plist")
DMG="releases/Mac-Scout-$VERSION.dmg"
CERT=$(security find-identity -v -p codesigning | grep -m1 'Developer ID Application:') \
  || { echo "No Developer ID Application certificate found" >&2; exit 1; }
ID=$(awk '{print $2}' <<<"$CERT")
TEAM=$(sed -E 's/.*\(([A-Z0-9]+)\)"$/\1/' <<<"$CERT")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# Xcode notarizes archives, so wrap the app in one.
ARCHIVE="$TMP/MacScout.xcarchive"
mkdir -p "$ARCHIVE/Products/Applications"
ditto "$APP" "$ARCHIVE/Products/Applications/Mac Scout.app"
codesign --force --options runtime --timestamp --sign "$ID" "$ARCHIVE/Products/Applications/Mac Scout.app"
cat > "$ARCHIVE/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>ApplicationProperties</key><dict>
    <key>ApplicationPath</key><string>Applications/Mac Scout.app</string>
    <key>Architectures</key><array><string>arm64</string></array>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>SigningIdentity</key><string>Developer ID Application</string>
    <key>Team</key><string>$TEAM</string>
  </dict>
  <key>ArchiveVersion</key><integer>2</integer>
  <key>CreationDate</key><date>$(date -u +%Y-%m-%dT%H:%M:%SZ)</date>
  <key>Name</key><string>Mac Scout</string>
  <key>SchemeName</key><string>Mac Scout</string>
</dict></plist>
P
cat > "$TMP/export.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>developer-id</string>
  <key>destination</key><string>upload</string>
  <key>signingStyle</key><string>manual</string>
  <key>signingCertificate</key><string>Developer ID Application</string>
  <key>teamID</key><string>$TEAM</string>
</dict></plist>
P
echo "Uploading to Apple..."
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$TMP/export.plist" \
  -exportPath "$TMP/upload" >"$TMP/log" 2>&1 || { cat "$TMP/log" >&2; exit 1; }

echo "Waiting for notarization..."
for try in $(seq 1 30); do
  xcodebuild -exportNotarizedApp -archivePath "$ARCHIVE" -exportPath "$TMP/dmg" >"$TMP/log" 2>&1 && break
  [ "$try" -lt 30 ] || { cat "$TMP/log" >&2; exit 1; }
  sleep 20
done
xcrun stapler validate -q "$TMP/dmg/Mac Scout.app"
spctl -a -t exec "$TMP/dmg/Mac Scout.app"

ln -s /Applications "$TMP/dmg/Applications"
mkdir -p releases
rm -f "$DMG"
hdiutil create -quiet -volname "Mac Scout" -srcfolder "$TMP/dmg" -fs HFS+ -format UDZO -imagekey zlib-level=9 "$DMG"
codesign --force --timestamp --sign "$ID" "$DMG"
echo "Built $DMG"
