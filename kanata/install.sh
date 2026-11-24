#!/bin/bash
# One-time install: kanata binary + LaunchDaemon (not started).
# Needs kanata >= 1.13 for Karabiner VirtualHIDDevice v8 (Homebrew ships 1.12).
set -euo pipefail

VERSION="v1.13.0-prerelease-1"
DIR="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"

curl -fsSL -o "$TMP/k.zip" \
  "https://github.com/jtroo/kanata/releases/download/$VERSION/macos-binaries-arm64.zip"
unzip -q -o "$TMP/k.zip" -d "$TMP"

sudo install -d -o root -g wheel -m 755 /usr/local/bin
sudo install -o root -g wheel -m 755 "$TMP/kanata_macos_cmd_allowed_arm64" /usr/local/bin/kanata
/usr/local/bin/kanata --check -c "$DIR/kanata.kbd"

sudo install -o root -g wheel -m 644 "$DIR/dev.kanata.kanata.plist" /Library/LaunchDaemons/dev.kanata.kanata.plist

echo
echo "Next: add /usr/local/bin/kanata to Input Monitoring AND Accessibility"
echo "(System Settings > Privacy & Security; '+' then Cmd+Shift+G /usr/local/bin/kanata)."
echo "Then run: $DIR/switch.sh"
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
