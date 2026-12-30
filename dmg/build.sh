#!/bin/bash
# Lays out the installer window: dmg/build.sh path/to/Mac\ Scout.app out.dmg
set -euo pipefail
APP=$(cd "$1" && pwd)
mkdir -p "$(dirname "$2")"
OUT="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
cd "$(dirname "$0")/.."

# Outside the project: Blood refuses to build a folder that has symlinks, and a venv does.
VENV="$HOME/Library/Caches/mac-scout/dmg-venv"
if [ ! -x "$VENV/bin/dmgbuild" ]; then
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install -q --disable-pip-version-check dmgbuild==1.6.7
fi
# One file with both sizes, so the background is sharp on every screen.
swift dmg/background.swift build/bg.png 1
swift dmg/background.swift build/bg@2x.png 2
tiffutil -cathidpicheck build/bg.png build/bg@2x.png -out build/background.tiff 2>/dev/null

rm -f "$OUT"
"$VENV/bin/dmgbuild" -s dmg/settings.py -D app="$APP" -D icon="$PWD/build/AppIcon.icns" \
  -D background="$PWD/build/background.tiff" "Mac Scout" "$OUT" >/dev/null
