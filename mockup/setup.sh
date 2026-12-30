#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
npm ci --no-fund --no-audit --ignore-scripts
exec bash node_modules/@black-belt-badger/tui-mockup-kit/cli/setup-studio.sh "$PWD"
