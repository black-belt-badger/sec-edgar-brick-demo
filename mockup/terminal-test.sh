#!/usr/bin/env bash
# Drive a private pseudo-terminal and inspect decoded cells, not escape sequences.
set -euo pipefail
cd "$(dirname "$0")/.."
helper=mockup/node_modules/@black-belt-badger/tui-mockup-kit/test/tmux.sh
if [[ ! -f $helper ]]; then echo 'Run bash mockup/setup.sh first.' >&2; exit 1; fi
source "$helper"
terminal_test_init

check_suspend() {
  start_terminal find 80 16 --job-control "$@"
  terminal_wait_for 'Esc quit'
  send_keys Down / 8 -
  terminal_wait_for '8-│' '0000000099-25-000017'
  for trigger in key signal; do
    terminal_suspend "$trigger"
    if [[ $trigger == key ]]; then resize_preview 40 10; else resize_preview 80 16; fi
    terminal_foreground
    terminal_wait_for '8-│' '0000000099-25-000017' 'Esc cancel'
    terminal_check_takeover
  done
  paste_text '!k'
  terminal_wait_for '8-k│'
  send_keys Enter
  terminal_wait_for '0000000099-25-000016' 'Esc quit'
  send_keys q
  terminal_wait_for_exit 0
  echo 'PASS Find draft and selected filing survive both stops and the search still submits'
}

if [[ ${1:-} == --suspend-runner ]]; then
  shift
  check_suspend "$@"
  exit 0
fi
bash "$(dirname "$helper")/player-startup.sh"
bash "$(dirname "$helper")/player-runtime.sh"
check_suspend ./play "$@"

start_player test 39 10 "$@"
terminal_wait_for 'Resize to 40x10' 'Ctrl+C exits'
terminal_check_takeover
resize_preview 132 15
terminal_wait_for 'OFFLINE SAMPLE' '> 10-K/A' '0000000099-25-000018' '1 of 4' 'amend-2025.htm' 'Same period   10-K'
if [[ " $* " == *' --mono '* || -n ${NO_COLOR:-} ]]; then
  frame=$(capture_frame -e)
  if [[ "$frame" == *$'\033['* ]]; then echo 'Styled cells in monochrome mode' >&2; exit 1; fi
fi
send_keys Down
terminal_wait_for 'Selected   10-K ' 'Annual report   /   Period ended 2025-09-30'
paste_text 'q'
send_keys / q Enter
terminal_wait_for 'No exact match' 'q│' '0000000099-25-000017'
# The existing q counts towards the 20 characters. Controls never submit or quit.
paste_text $'/ A-\003\t\nκ!12345678901234567890'
terminal_wait_for 'q/ A-123456789012345│'
resize_preview 40 10
terminal_wait_for 'Backspace erase'
terminal_wait_for 'q/ A-123456789012345│'
send_keys Escape
terminal_wait_for 'Primary   annual-2025.htm'
send_keys /
terminal_wait_for 'Esc cancel'
paste_text '8-k'
terminal_wait_for '8-k│' '0000000099-25-000017'
terminal_resize_roundtrip 40 10 '10-K' Enter BSpace
terminal_wait_for '8-k│' '0000000099-25-000017' 'Esc cancel'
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
terminal_wait_for_exit 0

start_player cancel 80 16 "$@"
terminal_wait_for 'Esc quit'
send_keys Down / q
terminal_wait_for 'q│' 'Esc cancel'
send_keys Escape
terminal_wait_for 'annual-2025.htm' 'Esc quit'
send_keys Escape
terminal_wait_for_exit 0

start_player field 80 16 "$@"
terminal_wait_for 'Esc quit'
send_keys / q
terminal_wait_for 'q│' 'Esc cancel'
send_keys C-c
terminal_wait_for_exit 130
terminal_check_small_interrupt 40 10 "$@"
echo 'PASS terminal lookup, paste, resize, cancellation, exit and tty restoration'
