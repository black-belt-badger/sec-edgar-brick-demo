#!/usr/bin/env bash
# Run the other demo's terminal acceptance test using this installation alone.
set -euo pipefail
if [[ $# != 1 ]]; then echo 'Usage: bash mockup/check-shared.sh OTHER_CHECKOUT' >&2; exit 2; fi
other=$(cd "$1" && pwd)
cd "$(dirname "$0")/.."
if [[ $other == "$PWD" ]]; then echo 'Choose the other demo.' >&2; exit 2; fi
for file in play mockup/{setup.sh,preview.mjs,terminal.mjs,check-shared.sh,bindings.test.mjs} design/Manifest.hs; do
  cmp "$file" "$other/$file"
done
echo 'PASS identical player, launcher, setup, contract tests and manifest writer'
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/mockup" "$tmp/docs/generated"
cp play "$tmp/"
for path in mockup/{.studio,node_modules,preview.mjs,terminal.mjs}; do
  ln -s "$PWD/$path" "$tmp/$path"
done
cp "$other"/docs/generated/{*.tui.yaml,*.scxml,bindings.json,guide.md} "$tmp/docs/generated/"
cp "$other/mockup/terminal-test.sh" "$tmp/mockup/"
./play --manifest "$tmp/docs/generated/bindings.json" --check
bash "$tmp/mockup/terminal-test.sh" --generated --mono
