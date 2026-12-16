#!/usr/bin/env bash
# co-op completion signal for mcode: on the statusline's turn-end event, wake ask.sh through the FIFO ~/.cache/co-op/<pane id>.
# Install: put custom-command in tui.statusLine, this script's absolute path in tui.customStatusLine.command of ~/.minimax/config.yaml, turn build-mode off, then restart mcode.
# Prints nothing: stdout would appear in the statusline.
# 1<> opens the FIFO read-write, so writing does not block when no reader is waiting.
set -u

[ -n "${HERDR_PANE_ID:-}" ] || exit 0
case $HERDR_PANE_ID in *[!A-Za-z0-9_.:-]*|.*) exit 0 ;; esac
jq -e '.event == "turn-end"' >/dev/null 2>&1 || exit 0

fifo="$HOME/.cache/co-op/$HERDR_PANE_ID"
[ -p "$fifo" ] || exit 0
printf '\n' 1<>"$fifo"
