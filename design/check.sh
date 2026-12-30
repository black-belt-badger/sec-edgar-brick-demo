#!/usr/bin/env bash
# Run after bash mockup/setup.sh. All mutation tests use a private copy.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
generate() {
  stack exec runghc -- -Wall -Werror -i"$1" "$1/Generate.hs" "$tmp"
}
stack build
generate design
for file in filings.tui.yaml filings.scxml guide.md bindings.json; do
  diff -u "docs/generated/$file" "$tmp/$file"
done
echo 'PASS all four outputs regenerate exactly'

cp design/*.hs "$tmp/"
sed -i "s|Literal '/'|Literal '?'|" "$tmp/Model.hs"
generate "$tmp"
(cd mockup && node --input-type=module - "$tmp" <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { compileDocument } from './.studio/dist/index.js';
import { loadPlayer } from '@black-belt-badger/tui-mockup-kit';
const read = file => readFileSync(process.argv[2] + '/' + file, 'utf8');
const frames = compileDocument(read('filings.tui.yaml')).screens;
const player = await loadPlayer(process.argv[2] + '/bindings.json');
const chart = await player.start();
try {
  for (const [key, state] of [['/', 'amendment'], ['?', 'editing'], ['/', 'editing']]) {
    await player.press(chart, key);
    assert.equal(chart.activeStateIds().at(-1), state);
  }
  assert.equal(chart.snapshot().query, '/');
  for (const screen of frames.filter(s => !['editing','noMatch'].includes(s.name))) {
    const grid = screen.cells.map(row => row.map(c => c.char).join('')).join('\n');
    assert.ok(grid.includes('? find form') && !grid.includes('/ find form'));
  }
  assert.ok(read('guide.md').includes('| `?` | Open Find'));
} finally { chart.dispose(); }
console.log('PASS rebinding Find changes the board, chart, player bindings and manual together');
JS
)

# Deliberately put a Browse command into Find.
sed "s/Bind (Named \"Enter\") Submit/Bind (Named \"Enter\") Quit/" design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Accepted Quit inside Find' >&2; exit 1; fi
grep -q Browse "$tmp/error" && grep -q Find "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS GHC rejected an action from the wrong mode'

# Add an unreviewed column to the domain and supply a fixture value.
sed '/, primary ::/a\  , internalNotes :: String' design/Domain.hs > "$tmp/Domain.hs"
sed -E '/Accession "000/s/\)$/ "internal")/' design/Model.hs > "$tmp/Model.hs"
if generate "$tmp" 2>"$tmp/error"; then echo 'Unreviewed field escaped' >&2; exit 1; fi
grep -q 'Review the field policy.*internalNotes' "$tmp/error" || { cat "$tmp/error" >&2; exit 1; }
echo 'PASS unreviewed field stops generation'
