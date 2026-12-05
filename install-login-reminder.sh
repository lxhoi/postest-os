#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/Postest.app"
OLD_APP="$ROOT/Social Posting Reminder.app"
OLD_PLIST="$HOME/Library/LaunchAgents/com.local.social-posting-reminder.plist"
PLIST="$HOME/Library/LaunchAgents/com.local.postest.plist"
launchctl bootout "gui/$(id -u)" "$OLD_PLIST" >/dev/null 2>&1 || true
launchctl bootout "gui/$(id -u)" "$PLIST" >/dev/null 2>&1 || true
if [[ -f "$OLD_PLIST" ]]; then mv "$OLD_PLIST" "$OLD_PLIST.disabled"; fi
if [[ -d "$OLD_APP" && ! -e "$APP" ]]; then mv "$OLD_APP" "$APP"; fi
if [[ ! -x "$APP/Contents/MacOS/Postest" ]]; then "$ROOT/build-app.sh"; fi
mkdir -p "$(dirname "$PLIST")"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>com.local.postest</string>
<key>ProgramArguments</key><array><string>/usr/bin/open</string><string>-a</string><string>$APP</string></array>
<key>RunAtLoad</key><true/>
</dict></plist>
PLIST
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Login reminder installed: $PLIST"
