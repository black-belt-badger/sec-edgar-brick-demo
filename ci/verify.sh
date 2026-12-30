#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp -R docs/generated "$tmp/reviewed"
make build
diff -ru "$tmp/reviewed" docs/generated
exe="$(stack path --local-install-root)/bin/sec-edgar-brick-demo"
(
  cd "$tmp"
  "$exe" >intro
  "$exe" --help >help
  cmp intro help
  grep -Fx 'SEC EDGAR Brick demo' intro
  grep -Fx 'Usage: sec-edgar-brick-demo [--help | --browse]' help
  status=0
  "$exe" --invalid >out 2>err || status=$?
  test "$status" -eq 1
  test ! -s out
  grep -Fx 'Usage: sec-edgar-brick-demo [--help | --browse]' err
)
stack test
stack sdist
