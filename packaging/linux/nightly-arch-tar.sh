#!/usr/bin/env bash
# Stage the ADD Craft Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.add-craft-nightly"
mv "$stage/bin/add-craft" "$stage/bin/.add-craft-nightly/add-craft"
cp "$here/nightly-arch-launch.sh" "$stage/bin/add-craft"
chmod 755 "$stage/bin/add-craft"
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
