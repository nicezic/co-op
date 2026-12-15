---
name: co-op
description: Work with another agent in a neighboring herdr pane. Debate mode has two peers argue a document, design or decision that is costly to undo. Delegation mode has this pane conduct while a cheaper worker does the research, edits and tests.
disable-model-invocation: true
---

# co-op

Outside herdr (`HERDR_ENV` unset), tell the user co-op cannot run here and stop.

Pick the mode from the user's request, load the `herdr` skill, then read that mode's file. Ask when the request fits both.

- **Debate** (토론, 회의, council, a second opinion): [debate.md](debate.md)
- **Delegation** (위임, 맡겨, 지휘자, a task to carry out): [delegate.md](delegate.md)
