#!/usr/bin/env bash
# The checkouts only supply pinned Git objects and optionally an installed player.
set -euo pipefail
proof=$(cd "$(dirname "$0")" && pwd)
if [[ $# -lt 2 || $# -gt 3 || ( $# -eq 3 && $3 != --player ) ]]; then
  echo 'Usage: bash rehearse.sh SEC_CHECKOUT OLLAMA_CHECKOUT [--player]' >&2
  exit 2
fi
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
tools=$(cd "$1" && pwd)/mockup
original=0
local_lines=0
stage() {
  local repo=$1 rev=$2 name=$3 stem=$4 out="$temp/$3"
  mkdir -p "$out"/{before,after}
  git -C "$repo" archive "$rev" design docs mockup play | tar -xf - -C "$out"
  original=$((original + $(cat "$out"/design/*.hs "$out"/mockup/{preview,terminal}.mjs | wc -l)))
  printf '%s original Haskell / JS lines\n' "$name"
  cat "$out"/design/*.hs | wc -l
  cat "$out"/mockup/{preview,terminal}.mjs | wc -l
  runghc -Wall -Werror -i"$out/design" "$out/design/Generate.hs" "$out/before"
  patch --batch --fuzz=0 -s -d "$temp" -p1 < "$proof/$name.patch"
  local_lines=$((local_lines + $(cat "$out"/design/*.hs "$out/mockup/preview.mjs" | wc -l)))
  printf '%s extracted local Haskell / JS lines\n' "$name"
  cat "$out"/design/*.hs | wc -l
  wc -l < "$out/mockup/preview.mjs"
  runghc -Wall -Werror -i"$proof" -i"$out/design" "$out/design/Generate.hs" "$out/after"
  local file
  for file in "$stem.tui.yaml" "$stem.scxml" guide.md; do
    cmp "$out/docs/generated/$file" "$out/before/$file"
    cmp "$out/docs/generated/$file" "$out/after/$file"
    cp "$out/after/$file" "$out/docs/generated/$file"
    echo "PASS $name $file"
  done
}
stage "$1" 0da12080ac4e5e8e844c7e97add59844b114bbfb sec-edgar filings
stage "$2" b79cfe3b75bf0354bf5d3560d818fb333c39f554 ollama chat
printf 'Shared Haskell / JS lines\n'
wc -l < "$proof/Kit.hs"
cat "$temp/sec-edgar/mockup/terminal.mjs" "$proof/engine.mjs" | wc -l
shared=$(cat "$proof/Kit.hs" "$temp/sec-edgar/mockup/terminal.mjs" "$proof/engine.mjs" | wc -l)
echo "Before $original, after $local_lines local + $shared shared = $((local_lines + shared))"
echo "Local reduction $((original - local_lines)), net reduction $((original - local_lines - shared))"
cmp "$temp/sec-edgar/mockup/setup.sh" "$temp/ollama/mockup/setup.sh"

# Deliberate mistakes in private copies, after all positive outputs are saved.
reject() {
  local name=$1 edit=$2 expected=$3 actual=$4 out="$temp/$1"
  sed "$edit" "$out/design/Model.hs" > "$out/changed"
  mv "$out/changed" "$out/design/Model.hs"
  if runghc -Wall -Werror -i"$proof" -i"$out/design" "$out/design/Generate.hs" "$out/after" 2>"$out/error"; then
    echo "Unexpected acceptance of a wrong-mode binding in $name" >&2
    exit 1
  fi
  grep -q "$expected" "$out/error" && grep -q "$actual" "$out/error" || { cat "$out/error" >&2; exit 1; }
  echo "PASS $name rejected $actual in $expected"
}
reject sec-edgar 's/Bind (Named "Enter") Submit/Bind (Named "Enter") Quit/' Find Browse
reject ollama 's/Bind Esc Back/Bind Esc Reset/' Reviewing Finished

if [[ ${3:-} != --player ]]; then exit 0; fi
if [[ ! -f $tools/.studio/dist/index.js || ! -d $tools/node_modules/@tinyactors/scxmljs ]]; then
  echo 'Run bash mockup/setup.sh once in the SEC checkout before --player.' >&2
  exit 1
fi
test "$(git -C "$tools/.studio" rev-parse HEAD)" = 001147d099c9cede141bc9468d344c679a4ffe71
node -e 'if (require(process.argv[1]).version !== "0.6.0") process.exit(1)' \
  "$tools/node_modules/@tinyactors/scxmljs/package.json"
cp "$temp/sec-edgar/mockup/terminal.mjs" "$temp/ollama/mockup/"
unset EDGAR_GENERATED NO_COLOR
for demo in sec-edgar ollama; do
  (
    cd "$temp/$demo"
    cp "$proof/engine.mjs" mockup/
    ln -s "$tools/.studio" mockup/.studio
    ln -s "$tools/node_modules" mockup/node_modules
    ./play --generated --help >/dev/null
    (cd mockup && npm test)
    bash mockup/terminal-test.sh
    bash mockup/terminal-test.sh --generated
    bash mockup/terminal-test.sh --generated --mono
  )
done
cp "$proof/controls.mjs" "$temp/"
ln -s "$tools/node_modules" "$temp/node_modules"
(cd "$temp" && node controls.mjs)
