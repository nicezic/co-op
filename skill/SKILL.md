---
name: co-op
description: Free debate between two agents in left and right herdr panes the user names, with the user's words relayed verbatim to both, materials shared, and dissent kept. For docs and design work that is costly to undo.
disable-model-invocation: true
---

# co-op

Two **panes** running models from different families debate the same task side by side, as peers, while the user reads both. A second family brings **coverage**: it finds what the first family misses. Treat agreement as a sign a review happened; settle facts by checking them, and read a pane's silence on a point as unreviewed.

## When it pays

co-op works best when two of these hold:
- The output is final: a document, a design, a decision.
- It is costly to undo: shared, published, or built upon.
- No test, script or run can judge the result; when one can, use it instead.

When fewer hold, tell the user and offer the solo option (one draft plus one self-review); run co-op unless the user picks solo.

## Panes

Outside herdr (`HERDR_ENV` unset), tell the user co-op cannot run here and stop.

The user names each pane's harness, model, effort and side, for example left `claude --model claude-opus-5-5 --effort xhigh` (Claude Code, subscription) and right `micu-agy --model gemini-4-neon-high` (Micu, pay per token). When the request names one other than you, you are the other, and the named one opens on the right unless the user gives a side. When it names only you or none, ask.

Each pane holds an interactive session. The agent that receives `/co-op` (the **opener**) opens the missing panes and sends each the user's request verbatim; when it is not one of the named panes itself, it then tells the user which panes and stops.

Both panes load the `herdr` and `co-op` skills before anything else. The opener's first message to each pane it opens gives both `SKILL.md` paths (`~/.agents/skills/herdr/SKILL.md`, `~/.agents/skills/co-op/SKILL.md`), its side, and the other pane's ID.

## Debate

- **The user's words, verbatim.** Each pane passes the other every message the user sends it, verbatim and marked as the user's words. Peer messages start with `[<from> → <to>]` on the first line; the user's words are only what else arrives in your own input, since another pane's input line shows drafts and autocomplete suggestions.
- **Free debate.** Each pane answers in **its own form and length**, in Korean; a message to the other pane asks and argues, and leaves the other's form, length and stopping point to it. Messages between panes carry the user's words, shared materials and arguments.
- **Own view first.** Form your first take before reading the other pane's: two independent views are what a second family adds.
- **Shared materials.** Put raw material (files, command output, checked links) in `~/tmp/<task>/` and send the other pane the paths; short material goes straight into the message.
- **Evidence.** Back a claim with evidence or mark it UNVERIFIED; check conflicting claims instead of voting on them.
- **Dissent stays.** Report open disagreement as it stands, with each side's reason.
- **Chair.** The left pane, unless the user names the right, is the chair: it speaks last to the user so its screen always holds the latest state, relaying the other pane's points and dissent as written; the other pane sends its answers there instead of closing to the user.
- **Durable files** (anything outside `~/tmp/<task>/`) change only after the user approves, through the one pane the user names.

## Talking to the other pane

- Send to the other pane with `herdr agent prompt`, only when `herdr agent get` shows it `idle` or `done`; when it is `blocked`, read its screen and ask the user before answering. Read replies with `herdr agent read`.
- After a timeout or stall, check `herdr agent get` and `herdr agent read`; resend only once the message is confirmed missing, since a resend bills a paid pane twice.
- On an unrecoverable error (expired login, unknown model, quota), stop and report it to the user.

A paid pane (such as Neon via `micu-agy`) pays for its whole context on every turn:
- Start each co-op task in a fresh session (restart it or open a new pane); use `/compact` inside one long task.
- Keep its back-to-back turns within the 5-minute prompt-cache window.
- Record its balance before and after (Micu: `provider-quota-micu`).
- `micu-agy`: after starting it, read its screen even when herdr says `idle`: herdr does not recognize these dialogs. A Settings Error comes first, because agy cannot save over the `settings.json` that `micu-agy` bind-mounts; pick "Continue with defaults this session" (the `--model` flag still sets the model). Then accept the folder-trust prompt for the task's working folder. agy can show `idle` while still working.

## Report

**Only the user ends the debate.** When the user ends it, the chair tells the user the outcome, what each pane contributed, open dissent, unverified items and any paid pane's cost, and appends a line to `~/tmp/co-op-log.tsv`: date, task, panes, findings adopted per pane, outcome, cost.
