#!/bin/bash
# Hand keyboards from Karabiner to kanata. Karabiner keeps the mouse (button6 -> enter)
# and provides the VirtualHIDDevice daemon kanata talks to.
# Auto-rolls back if kanata doesn't come up.
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
KJSON="$HOME/.config/karabiner/karabiner.json"
PLIST=/Library/LaunchDaemons/dev.kanata.kanata.plist

/usr/local/bin/kanata --check -c "$DIR/kanata.kbd" || exit 1
sudo -v || exit 1

"$DIR/karabiner-keyboards.sh" ignore
sleep 1

sudo truncate -s 0 /var/log/kanata.log 2>/dev/null || true
sudo launchctl bootstrap system "$PLIST" 2>/dev/null || sudo launchctl kickstart -k system/dev.kanata.kanata

echo "Starting kanata (release all keys)..."
for _ in $(seq 1 10); do
  sleep 1
  if sudo grep -q "Starting kanata proper" /var/log/kanata.log 2>/dev/null; then
    sleep 2
    if sudo launchctl print system/dev.kanata.kanata 2>/dev/null | grep -q "state = running"; then
      echo "kanata is running. Log: /var/log/kanata.log"
      exit 0
    fi
  fi
done

echo "kanata failed to start; rolling back to Karabiner."
sudo tail -20 /var/log/kanata.log
"$DIR/rollback.sh"
exit 1
