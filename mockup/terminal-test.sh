#!/usr/bin/env bash
# Drive a private pseudo-terminal and inspect decoded cells, not escape sequences.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
preview_tmux() { tmux -S "$tmp/session" -f /dev/null "$@"; }
cleanup_preview() {
  preview_tmux kill-server 2>/dev/null || true
  rm -f "$tmp"/{before,after,session}
  rmdir "$tmp"
}
trap cleanup_preview EXIT

wait_for_text() {
  local frame
  for ((attempt=0;attempt<100;attempt++)); do
    frame=$(preview_tmux capture-pane -pt test)
    if [[ "$frame" == *"$1"* ]]; then return; fi
    sleep .05
  done
  printf 'Missing %s in\n%s\n' "$1" "$frame" >&2
  exit 1
}
send_keys() { preview_tmux send-keys -t test "$@"; }
resize_preview() { preview_tmux resize-window -t test -x "$1" -y "$2"; }

preview_tmux new-session -d -s test -x 132 -y 15 -e "TEST_TMP=$tmp" -e "PLAYER_FLAGS=$*" \
  'stty -g > "$TEST_TMP/before"; ./play $PLAYER_FLAGS; result=$?; stty -g > "$TEST_TMP/after"; echo "status=$result"; sleep 30'
wait_for_text 'Same period   10-K'
if [[ " $* " == *' --mono '* || -n ${NO_COLOR:-} ]]; then
  frame=$(preview_tmux capture-pane -ept test)
  if [[ "$frame" == *$'\033['* ]]; then echo 'Styled cells in monochrome mode' >&2; exit 1; fi
fi
send_keys Down
wait_for_text 'Selected   10-K '
preview_tmux set-buffer 'q'
preview_tmux paste-buffer -p -t test
send_keys / q Enter
wait_for_text 'No exact match'
resize_preview 40 10
wait_for_text 'Backspace erase'
wait_for_text 'q│'
send_keys Escape
wait_for_text 'Primary   annual-2025.htm'
send_keys /
wait_for_text 'Esc cancel'
preview_tmux set-buffer '8-k'
preview_tmux paste-buffer -p -t test
wait_for_text '8-k│'
send_keys Enter
wait_for_text 'Event date'
resize_preview 30 8
wait_for_text 'Resize to 40x10'
resize_preview 80 16
wait_for_text 'Primary    unavailable in this sample'
send_keys End
wait_for_text 'annual-2024.htm'
send_keys Home
wait_for_text 'amend-2025.htm'
send_keys / 1 0 - k / a BSpace BSpace Enter
wait_for_text 'annual-2025.htm'
send_keys q
wait_for_text 'status=0'
cmp "$tmp/before" "$tmp/after"
echo 'PASS terminal lookup, paste, resize, cancellation, exit and tty restoration'
