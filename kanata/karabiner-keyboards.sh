#!/bin/bash
# Usage: karabiner-keyboards.sh ignore|grab
# Toggle whether Karabiner modifies keyboards (kanata needs them free).
set -euo pipefail
KJSON="$HOME/.config/karabiner/karabiner.json"
case "${1:-}" in
  ignore) val=true ;;
  grab) val=false ;;
  *) echo "usage: $0 ignore|grab" >&2; exit 2 ;;
esac

tmp="$(mktemp)"
jq --argjson v "$val" '
  def kb($ids): {identifiers: $ids, ignore: $v};
  .profiles |= map(if .selected then
    .devices = (
      [ (.devices // [])[] | select(.identifiers.is_keyboard != true) ]
      + [ kb({is_keyboard: true}),
          kb({is_keyboard: true, vendor_id: 1133, product_id: 50499}) + {ignore_vendor_events: true} ]
    ) else . end)
' "$KJSON" > "$tmp"
cat "$tmp" > "$KJSON"
rm "$tmp"
