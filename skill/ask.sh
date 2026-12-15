#!/usr/bin/env bash
# ask.sh <pi agent name or pane> <message file>
# Send the message, wait until the agent stops, print only its new final response.
# Reads pi's session log: the pane's screen mixes in tool output and cuts long responses.
set -euo pipefail
agent=$1 msg=$(cat "$2")

fail() { echo "ask.sh: $1 (look: herdr agent read $agent --source recent-unwrapped --lines 80)" >&2; exit 1; }

info=$(herdr agent get "$agent") || fail "no agent $agent"
IFS=$'\t' read -r kind status log < <(jq -r '.result.agent|[.agent,.agent_status,.agent_session.value]|@tsv' <<<"$info")
[ "$kind" = pi ] || fail "$agent is $kind, only pi is supported"
[ "$status" = working ] && fail "$agent is still working"
before=0; [ -f "$log" ] && before=$(wc -l <"$log")

end=$(herdr agent prompt "$agent" "$msg" --wait --timeout 3600000) || fail "not delivered, or no end within an hour"
[ "$(jq -r .result.agent.agent_status <<<"$end")" = blocked ] && fail "$agent waits for an answer in a dialog"

# Only entries after the send count, so an old response is never returned as the new one.
tail -n "+$((before + 1))" "$log" | jq -ers '
  [.[] | select(.type == "message" and .message.role == "assistant") | .message] | last
  | if .stopReason == "stop" then [.content[] | select(.type == "text") | .text] | join("\n") | select(. != "")
    else error("stopped with: \(.stopReason // "no response")") end' || fail "no finished response"
