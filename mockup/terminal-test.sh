#!/usr/bin/env bash
# Drive a private pseudo-terminal and inspect decoded cells, not escape sequences.
set -euo pipefail
cd "$(dirname "$0")/.."
helper=mockup/node_modules/@black-belt-badger/tui-mockup-kit/test/tmux.sh
if [[ ! -f $helper ]]; then echo 'Run bash mockup/setup.sh first.' >&2; exit 1; fi
source "$helper"
terminal_test_init

start_player test 132 15 "$@"
terminal_wait_for 'Same period   10-K'
if [[ " $* " == *' --mono '* || -n ${NO_COLOR:-} ]]; then
  frame=$(capture_frame -e)
  if [[ "$frame" == *$'\033['* ]]; then echo 'Styled cells in monochrome mode' >&2; exit 1; fi
fi
send_keys Down
terminal_wait_for 'Selected   10-K ' 'Annual report   /   Period ended 2025-09-30'
paste_text 'q'
send_keys / q Enter
terminal_wait_for 'No exact match'
resize_preview 40 10
terminal_wait_for 'Backspace erase'
terminal_wait_for 'q│'
send_keys Escape
terminal_wait_for 'Primary   annual-2025.htm'
send_keys /
terminal_wait_for 'Esc cancel'
paste_text '8-k'
terminal_wait_for '8-k│'
send_keys Enter
terminal_wait_for 'Event date'
resize_preview 30 8
terminal_wait_for 'Resize to 40x10'
resize_preview 80 16
terminal_wait_for 'Primary    unavailable in this sample' '3 of 4   /   Current report'
send_keys End
terminal_wait_for 'annual-2024.htm'
send_keys Home
terminal_wait_for 'amend-2025.htm' '1 of 4   /   Amendment'
send_keys /
terminal_wait_for 'Try 10-K, 10-K/A or 8-K. The list stays in filing order.'
send_keys 1 0 - k / a BSpace BSpace Enter
terminal_wait_for 'annual-2025.htm'
send_keys q
terminal_wait_for 'status=0'
cmp "$terminal_tty_dir/before" "$terminal_tty_dir/after"
echo 'PASS terminal lookup, paste, resize, cancellation, exit and tty restoration'
