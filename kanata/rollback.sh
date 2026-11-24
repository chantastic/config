#!/bin/bash
# Stop kanata and give keyboards back to Karabiner.
DIR="$(cd "$(dirname "$0")" && pwd)"
sudo launchctl bootout system/dev.kanata.kanata 2>/dev/null
"$DIR/karabiner-keyboards.sh" grab
echo "Back on Karabiner."
