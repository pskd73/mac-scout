#!/bin/bash
# Builds build/Mac Scout.app, signed for use on this Mac.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH" MACOSX_DEPLOYMENT_TARGET=15.0

VERSION=0.2
APP="build/Mac Scout.app"
mkdir -p build
blood build finder.main -o build/mac-scout

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp build/mac-scout "$APP/Contents/MacOS/mac-scout"

if [ ! -f build/AppIcon.icns ] || [ icon.swift -nt build/AppIcon.icns ]; then
  swift icon.swift build/icon.png
  mkdir -p build/AppIcon.iconset
  for s in 16 32 128 256 512; do
    sips -z $s $s build/icon.png --out "build/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
    sips -z $((s*2)) $((s*2)) build/icon.png --out "build/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
  done
  iconutil -c icns build/AppIcon.iconset -o build/AppIcon.icns
fi
cp build/AppIcon.icns "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Mac Scout</string>
  <key>CFBundleDisplayName</key><string>Mac Scout</string>
  <key>CFBundleIdentifier</key><string>local.mac-scout</string>
  <key>CFBundleExecutable</key><string>mac-scout</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSDesktopFolderUsageDescription</key><string>Mac Scout shows files from this folder in your search results.</string>
  <key>NSDocumentsFolderUsageDescription</key><string>Mac Scout shows files from this folder in your search results.</string>
  <key>NSDownloadsFolderUsageDescription</key><string>Mac Scout shows files from this folder in your search results.</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
# macOS ties folder permissions to the signature. A certificate keeps them across rebuilds; without
# one, the ad-hoc signature changes every time and macOS asks again.
ID=$(security find-identity -v -p codesigning | awk '/Apple Development:/ {print $2; exit}')
codesign --force --timestamp=none --sign "${ID:--}" "$APP"
codesign --verify --strict "$APP"
echo "Built $PWD/$APP"
