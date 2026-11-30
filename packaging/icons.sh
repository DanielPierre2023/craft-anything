#!/usr/bin/env bash
# Regenerate every app icon from assets/app-icon/add-craft.svg (the ADD mark labelled CRAFT, used
# from 32 px up) and add-craft-small.svg (the plain mark, for 16-24 px, where a label is
# unreadable). assets/app-icon/README.md says how the label was drawn.
#
# Needs: resvg (brew install resvg / cargo install resvg). On macOS, iconutil also writes the
# .icns. The outputs are committed, so building and packaging never need these tools.
#
#   packaging/icons.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/assets/app-icon"
SVG="$DIR/add-craft.svg"
SMALL="$DIR/add-craft-small.svg"
ID="com.addindividualsolutions.add-craft"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

command -v resvg >/dev/null || { echo "error: resvg not found (brew install resvg)" >&2; exit 1; }

# The SVG is a full-bleed 512 tile, used as-is on Windows and Linux. macOS icons follow Apple's grid:
# the tile is 824/1024 of the canvas with a transparent margin, so widen the viewBox around it.
mac() { sed 's/viewBox="0 0 512 512"/viewBox="-62.136 -62.136 636.272 636.272"/' "$1" >"$2"
  grep -q 'viewBox="-62.136' "$2" || { echo "error: $1 has no 512 viewBox" >&2; exit 1; }; }
MAC="$TMP/mac.svg"; MAC_SMALL="$TMP/mac-small.svg"; mac "$SVG" "$MAC"; mac "$SMALL" "$MAC_SMALL"

render() { resvg -w "$2" -h "$2" "$1" "$3" </dev/null; }
# The labelled source from 32 px up, the plain mark below.
pick() { if [ "$2" -le 24 ]; then echo "$3"; else echo "$1"; fi; }

render "$SVG" 1024 "$DIR/add-craft-1024.png"

# Linux hicolor theme (the 256 one is also the runtime icon on Windows and Linux).
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "$DIR/hicolor/${s}x${s}/apps"
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$DIR/hicolor/${s}x${s}/apps/$ID.png"
done
mkdir -p "$DIR/hicolor/scalable/apps"
cp "$SVG" "$DIR/hicolor/scalable/apps/$ID.svg"

# Windows .ico.
ICO_PNGS=()
for s in 16 20 24 32 40 48 64 128 256; do
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$TMP/ico-$s.png"
  ICO_PNGS+=("$TMP/ico-$s.png")
done
(cd "$ROOT" && cargo run -q -p xtask -- ico "$DIR/add-craft.ico" "${ICO_PNGS[@]}")

# macOS .icns.
if command -v iconutil >/dev/null; then
  SET="$TMP/add-craft.iconset"
  mkdir -p "$SET"
  for s in 16 32 128 256 512; do
    render "$(pick "$MAC" "$s" "$MAC_SMALL")" "$s" "$SET/icon_${s}x${s}.png"
    render "$(pick "$MAC" $((s * 2)) "$MAC_SMALL")" $((s * 2)) "$SET/icon_${s}x${s}@2x.png"
  done
  iconutil -c icns -o "$DIR/add-craft.icns" "$SET"
else
  echo "warning: iconutil not found (macOS only); add-craft.icns not regenerated" >&2
fi
echo "icons written to $DIR"
