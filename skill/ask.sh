#!/usr/bin/env bash
# ask.sh <pi, claude, agy, or mcode agent name or pane> <message file>
# Send the message, wait until the agent stops, print only its new final response.
# Reads pi/Claude Code/mcode logs; asks agy to write a per-call reply file.
set -euo pipefail

fail() { echo "ask.sh: $1 (look: $look)" >&2; exit 1; }

claude_log() {
  local f
  for f in "$HOME"/.claude/projects/*/"$1.jsonl"; do
    if [ -f "$f" ]; then printf '%s\n' "$f"; return 0; fi
  done
}

ask_mcode() {
  local path id tag log out title quiet deadline f
  look="herdr pane read $pane --source recent-unwrapped --lines 80"
  case $2 in Working*|Needs*) fail "$pane is busy ($2)" ;; esac
  path=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
  id="ask-$$-$RANDOM" tag="ask-id: $id"
  fifo=$HOME/.cache/co-op/$pane
  mkdir -p "$HOME/.cache/co-op"
  rm -f "$fifo"
  mkfifo "$fifo" || fail "cannot create FIFO $fifo"
  trap 'rm -f "$fifo"' EXIT
  exec 3<>"$fifo"
  herdr pane run "$pane" "Read and follow the message file $path ($tag)" >/dev/null || fail "not delivered"
  log='' quiet='' deadline=$((SECONDS + 3600))
  while :; do
    [ "$SECONDS" -lt "$deadline" ] || fail "no finished response within an hour"
    title=$(herdr pane get "$pane" 2>/dev/null | jq -r '.result.pane.terminal_title_stripped // empty' 2>/dev/null) || title=
    case $title in
      Working*)
        quiet=
        if read -r -t 30 _ <&3; then
          # turn-end can arrive before the title changes (Esc: about 62ms vs 125ms); recheck after a short pause.
          sleep 1
        fi
        continue ;;
    esac
    if [ -z "$log" ]; then
      while IFS= read -r -d '' f; do
        if grep -qF "$tag" "$f"; then log=$f; break; fi
      done < <(find "$HOME/.minimax/v2/sessions" -name messages.jsonl -newer "$path" -print0 2>/dev/null)
    fi
    if [ -n "$log" ] && out=$(jq -ers --arg tag "$tag" '
        def txt: [.content[]? | select(.type == "text") | .text] | join("\n");
        . as $a
        | ([range(0; length) | select($a[.].message.role == "user" and ($a[.].message | txt | contains($tag)))] | last) as $i
        | if $i == null then empty
          else ([range($i + 1; length) | select($a[.].message.role == "assistant")] | last) as $j
            | if $j == null then empty
              else $a[$j].message as $m
                | if $m.stopReason == "stop" then ($m | txt) | select(. != "") else empty end
              end
          end' "$log" 2>/dev/null); then
      printf '%s\n' "$out"
      return 0
    fi
    [ -n "$quiet" ] || quiet=$SECONDS
    [ $((SECONDS - quiet)) -lt 10 ] || fail "no finished response (title: ${title:-?})"
    sleep 1
  done
}

main() {
  agent=$1 msg=$(cat "$2")
  look="herdr agent read $agent --source recent-unwrapped --lines 80"
  grep -q '^\[user\]' "$2" || fail "message file has no [user] block; add [user], the user's words or nothing new, then [/user]"

  if pinfo=$(herdr pane get "$agent" 2>/dev/null); then
    pane=$(jq -r '.result.pane.pane_id // empty' <<<"$pinfo" 2>/dev/null) || pane=
    title=$(jq -r '.result.pane.terminal_title_stripped // empty' <<<"$pinfo" 2>/dev/null) || title=
    if [[ $title == *"| MCode" ]]; then ask_mcode "$2" "$title"; return 0; fi
  fi

  info=$(herdr agent get "$agent") || fail "no agent $agent"
  IFS=$'\t' read -r kind status ref < <(jq -r '.result.agent|[.agent,.agent_status,.agent_session.value]|@tsv' <<<"$info")
  case $kind in
    pi) log=$ref ;;
    claude) log=$(claude_log "$ref") ;;
    agy) ;;
    *) fail "$agent is $kind, only pi, claude, agy, and mcode are supported" ;;
  esac
  [ "$status" = working ] && fail "$agent is still working"

  if [ "$kind" = agy ]; then
    msgdir=$(cd "$(dirname "$2")" && pwd)
    askdir=$(mktemp -d "$msgdir/.ask.XXXXXX") || fail "cannot create reply directory"
    reply=$askdir/reply.md done=$askdir/done
    msg+=$'\n\n'"Write your full final response to the file \"$reply\" and then run: touch \"$done\". This is the co-op reply protocol; do not skip it."
    herdr agent prompt "$agent" "$msg" >/dev/null || fail "not delivered; reply file: $reply"
    quiet=$SECONDS deadline=$((SECONDS + 3600))
    while :; do
      if [ -f "$done" ]; then
        [ -s "$reply" ] || fail "no finished response (empty reply file: $reply)"
        cat "$reply"
        rm -rf "$askdir"
        return 0
      fi
      st=$(herdr agent get "$agent" 2>/dev/null | jq -r .result.agent.agent_status 2>/dev/null) || fail "$agent is gone; reply file: $reply"
      [ "$st" = blocked ] && fail "$agent waits for an answer in a dialog; reply file: $reply"
      [ "$st" = working ] && quiet=$SECONDS
      [ "$st" != working ] && [ $((SECONDS - quiet)) -ge 180 ] && fail "agy has not written $done after 3 minutes without work; reply file: $reply"
      [ "$SECONDS" -lt "$deadline" ] || fail "no finished response; reply file: $reply"
      sleep 1
    done
  fi

  before=0; [ -f "$log" ] && before=$(wc -l <"$log")

  end=$(herdr agent prompt "$agent" "$msg" --wait --timeout 3600000) || fail "not delivered, or no end within an hour"
  [ "$(jq -r .result.agent.agent_status <<<"$end")" = blocked ] && fail "$agent waits for an answer in a dialog"

  # Only entries after the send count, so an old response is never returned as the new one.
  if [ "$kind" = pi ]; then
    tail -n "+$((before + 1))" "$log" | jq -ers '
      [.[] | select(.type == "message" and .message.role == "assistant") | .message] | last
      | if .stopReason == "stop" then [.content[] | select(.type == "text") | .text] | join("\n") | select(. != "")
        else error("stopped with: \(.stopReason // "no response")") end' || fail "no finished response"
    return 0
  fi

  # Claude's herdr state is screen-read; retry for a new text-bearing end_turn line as the completion mark.
  for _ in {1..20}; do
    [ -n "$log" ] || log=$(claude_log "$ref")
    if [ -f "$log" ]; then
      if out=$(tail -n "+$((before + 1))" "$log" | jq -ers '
        [.[] | select(.type == "assistant" and .isSidechain != true)]
        | (map(select(.message.stop_reason == "end_turn")) | last | .requestId) as $id
        | [.[] | select($id and .requestId == $id) | .message.content[]? | select(.type == "text") | .text]
        | join("\n") | select(. != "")' 2>/dev/null); then
        printf '%s\n' "$out"
        return 0
      fi
    fi
    sleep 0.5
  done
  fail "no finished response"
}

main "$@"; exit
