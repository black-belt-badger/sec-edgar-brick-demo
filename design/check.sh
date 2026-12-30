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

./play --generated --help > "$tmp/help"
grep -Fxq 'Ctrl+C exits at any time.' "$tmp/help"
echo 'PASS generated launcher help explains Ctrl+C'

cp design/*.hs "$tmp/"
sed -i "s|Literal '/'|Literal '?'|" "$tmp/Model.hs"
generate "$tmp"
(cd mockup && node --input-type=module - "$tmp" <<'JS'
import assert from 'node:assert/strict';
import test from 'node:test';
import { assertKeyRebinding } from '@black-belt-badger/tui-mockup-kit/testing';

test('rebinding Find updates the hints and guide and keeps slash literal in the field', async t => {
  const data = await assertKeyRebinding(t, process.argv[2], {
    selectScreen: name => !['editing', 'noMatch'].includes(name),
    screenCount: 6,
    hint: { before: '/ find form', after: '? find form' },
    guide: { before: '| `/` | Open Find', after: '| `?` | Open Find' },
    steps: [['/', 'amendment'], ['?', 'editing'], ['/', 'editing']],
  });
  assert.equal(data.query, '/');
});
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
