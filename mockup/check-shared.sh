#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
if [[ $# != 1 ]]; then echo 'Usage: bash mockup/check-shared.sh OTHER_CHECKOUT' >&2; exit 2; fi
runner="$root/mockup/node_modules/@black-belt-badger/tui-mockup-kit/cli/check-shared.sh"
if [[ ! -f "$runner" ]]; then echo 'Run bash mockup/setup.sh first.' >&2; exit 1; fi
exec bash "$runner" "$root" "$@"
