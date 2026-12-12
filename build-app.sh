#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/Postest.app"
CONTENTS="$APP/Contents"
if [[ -d "$ROOT/Social Posting Reminder.app" && ! -e "$APP" ]]; then
  mv "$ROOT/Social Posting Reminder.app" "$APP"
fi
mkdir -p "$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
mkdir -p "$RESOURCES"
cp "$ROOT/icon/"*.png "$RESOURCES/"
swiftc -parse-as-library -O -framework SwiftUI -framework AppKit "$ROOT/SocialPostingReminder.swift" -o "$CONTENTS/MacOS/Postest"
rm -f "$CONTENTS/MacOS/SocialPostingReminder"
swift "$ROOT/generate-icon.swift" "$ROOT/app icon.svg" "$RESOURCES/AppIcon.png"
cp "$ROOT/app icon.svg" "$RESOURCES/AppIcon.svg"
ICONSET="$RESOURCES/SocialPostingReminder.iconset"
mkdir -p "$ICONSET"
for SIZE in 16 32 128 256 512; do
  sips -z "$SIZE" "$SIZE" "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_${SIZE}x${SIZE}.png" >/dev/null
  DOUBLE=$((SIZE * 2))
  sips -z "$DOUBLE" "$DOUBLE" "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_${SIZE}x${SIZE}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$RESOURCES/AppIcon.icns"
rm -rf "$ICONSET"
cat > "$CONTENTS/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Postest</string>
<key>CFBundleIdentifier</key><string>com.local.postest</string>
<key>CFBundleName</key><string>Postest</string>
<key>CFBundleDisplayName</key><string>Postest</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>CFBundleDocumentTypes</key>
<array>
  <dict>
    <key>CFBundleTypeName</key><string>Media Files</string>
    <key>CFBundleTypeRole</key><string>Viewer</string>
    <key>LSHandlerRank</key><string>Alternate</string>
    <key>LSItemContentTypes</key>
    <array>
      <string>public.image</string>
      <string>public.movie</string>
      <string>public.folder</string>
    </array>
  </dict>
</array>
</dict></plist>
PLIST
echo "Built: $APP"
