---
name: co-op
description: Work with another agent in a neighboring herdr pane. Debate mode has two peers argue a document, design or decision that is costly to undo. Delegation mode has this pane conduct while a cheaper worker does the research, edits and tests.
disable-model-invocation: true
---

# co-op

Outside herdr (`HERDR_ENV` unset), tell the user co-op cannot run here and stop.

## Protocol

How you hand a message to a worker and get its response back, word for word. Delegation runs on it; debate peers message each other as `debate.md` says.

1. **Write** the message to a file in `~/tmp/<task>/`.
2. **Send and wait** in the background (Claude Code: Bash `run_in_background`): `~/.agents/skills/co-op/ask.sh <worker> <message file>`. It sends the message, waits until the worker stops, and prints only its new final response (from the session log for pi and Claude Code; from a reply file for agy).
3. **Yield**: tell the user what you are waiting for and end your turn. The command wakes you when it finishes.
4. **Read** the whole response, and every file it names to the end, before you judge or act on it.

The worker answers as it normally does and needs no herdr command. This keeps your input line the user's alone: a message sent there submits whatever they are typing.

- **Correction while it works**: `herdr agent prompt <worker> "<correction>"`. The running `ask.sh` still returns the final response.
- **`ask.sh` fails**: the worker stopped without finishing (a dialog, an error, an hour passed). The reason is on stderr; look at the worker's screen before you send anything again.
- **Claude Code**: a Claude turn that leaves a background task running returns its first message as final; tell the worker to finish everything before it answers.
- **agy**: `ask.sh` appends a footer asking agy to write its full response to a per-call reply file and then touch a done file. agy's herdr state is screen-read and can look `idle` while work continues; the done file decides completion. If agy has shown not-working for 3 minutes with no done file, `ask.sh` fails, names the reply file path, and tells you to look at its screen.
- **mcode**: `ask.sh` does not support mcode, and herdr does not recognize it. Tell the worker to write its full response to `reply.md` in the task folder and then `touch reply.done`. Delete both old files, send the message, and run `until [ -e <folder>/reply.done ]; do sleep 3; done; cat <folder>/reply.md` in the background. This wait never ends if the worker dies, so check its screen when the user says it is taking long.

A response is the worker's word, never the user's approval.

## Mode

Pick the mode from the user's request, load the `herdr` skill, then read that mode's file. Ask when the request fits both.

The mode stays on: handle every later request in it, new topics included, until the user ends or switches it.

- **Debate** (토론, 회의, council, a second opinion): [debate.md](debate.md)
- **Delegation** (위임, 지휘자, work to carry out): [delegate.md](delegate.md)
