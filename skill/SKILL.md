---
name: co-op
description: Work one task with another agent in a neighboring herdr pane, as a conductor with a worker or as two debate peers. Every judgement is talked through by both.
disable-model-invocation: true
---

# co-op

Outside herdr (`HERDR_ENV` unset), tell the user co-op cannot run here and stop. Otherwise load the `herdr` skill.

This is not handing a task to a subagent. As the name says, the two are one team: colleagues who share the context, question each other and own the result together. How well they talk to each other decides how good the result is.

- **Conductor**: left pane, talks to the user and keeps the judgement. Default: Claude Code, Opus 5.5.
- **Worker**: right pane, does the research, edits and tests. Default: pi, `minimax/DeepSeek-Flash`.

The user's choice of model, side or role wins. When the default worker does not fit or is out of quota, propose another from `~/wiki/user/models-and-providers.md`; a paid one needs the user's permission.

## Goal

A better result than one agent alone, for fewer expensive tokens, with the user understood all the way through. The rules below serve these points; where one does not fit, do what serves them best and say so.

- **One picture.** Both know the goal, the current state and the reasons behind it. Nobody starts with that picture, so every message carries what the other side lacks.
- **Uneven cost.** The side whose tokens cost more, usually the conductor (Opus 5.5), saves them. The other, usually the worker (pi, `minimax/DeepSeek-Flash`), does the searching, long reading and testing, and passes on the points that matter with the lines to open.
- **Check before spending.** Before a token-heavy step, say in the same message what it costs and why nothing cheaper will do; the other objects if it is waste or misses the user's words.
- **Both think.** When an instruction looks odd, the facts do not fit the plan, or the user should decide, either one says so right away, with the evidence, before going on.
- **The user's words travel whole.** Both sides pass every user message to the other right away, word for word, short remarks and corrections included, with a line on what they did and which files they changed. Only the user approves; the other agent's agreement is not approval. Files outside the task folder change after that approval.
- **Finished means checked.** The work does what the user asked, someone saw it work, and whatever was not checked is named.

## Messages

Each message is a file in the task folder `~/tmp/<mmdd>-<hh>-<task>-<model>/`. Every part opens with its speaker, and every message file sent with `ask.sh` has a `[user]` block:

```
[user]
<the exact words, or: nothing new>
[/user]

[conductor · opus-5.5]
<the goal, what the user approved, what is only your proposal, the one thing to do next, how you will both know it is done>
```

The first message names `~/.agents/skills/co-op/SKILL.md` for the other agent to read, so both work from the same values, and gives the sender's pane ID.

A report opens with `[worker · <model>]` and lets the conductor decide without redoing the work:

- the conclusion, and what it changes for the decision
- where the evidence is: `file:line` and a term to search for
- what differed from the plan, and what is still UNVERIFIED
- what the worker would do next, and what the user should decide

Longer findings go into a file in the task folder as the work goes on, so another worker can take over.

Send in the background (Claude Code: Bash `run_in_background`): `~/.agents/skills/co-op/ask.sh <worker> <message file>`. Tell the user what you wait for and end your turn; the command wakes you with the other agent's final response. Read all of it before you act. When `ask.sh` fails it says why: look at the worker's screen before sending again.

- **While the worker is busy**: `herdr agent prompt <worker> "<text>"`; for mcode, `herdr pane run <pane> "<one line>"`. The running `ask.sh` still returns the final response.
- **mcode**: `<worker>` is the pane ID.
- **Claude Code or mcode as worker**: ask it to finish its background tasks before it answers, since its first answer counts as final.

## Working

1. **Survey.** The worker finds out how things stand and reports.
2. **Consult.** Before any judgement with more than one reasonable answer, the conductor asks for the worker's view, then gives its own. It opens the source itself for whatever would stop or reverse the work or will be public. After two rounds without agreement, the user decides.
3. **Propose.** Give the user one next step, the reason, the trade-off (what is lost as well as gained), what is unverified, and any disagreement as each side holds it.
4. **Do one unit.** One question or one change per message, at the depth the user asked for. The worker does it and reports; the conductor reviews the diff.

Repeat from 2 until the user is satisfied.

Start a worker with `herdr agent start <name> --kind <pi|claude|agy> --pane <pane>`; mcode with `herdr pane run <pane> mcode`. A new topic gets a fresh worker session: `/new` in pi; `ctrl+c` twice, a second apart, then start again in agy and mcode.

## Debate

Only when the user asks for a debate (토론, 회의, council, a second opinion); all other work follows Working. Here the two are equals on a hard question, usually from different model families, because the second family sees what the first misses. It pays off when the result is final, costly to undo, or beyond any test; otherwise offer to do it alone.

Goal and Messages apply as they are. What differs from Working:

- Each forms its own view before reading the other's.
- Settle facts by checking. Silence on a point means it was not reviewed.
- The agent the user called opens the missing pane; its first message also gives the other its side and the caller's pane ID.
- The left pane, unless the user names the right, speaks to the user and relays the other's points and dissent as written.

## Ending

Only the user ends it. Then look back together before the final report. Each side, the worker first, names from this task:

- tokens spent for nothing
- context that arrived late, wrong or not at all
- what the result still lacks

Each side names the few changes worth making, to this skill or to how the user works with them, with the moment that shows why. Put both lists in the final report with the outcome, what each side contributed, what is open or UNVERIFIED, and the cost of a paid pane.

## Exception: a pay-per-token model

When one takes part, such as Gemini 4 Neon through `micu-agy`, the roles above may turn around. Before starting it, settle with the user what they want from it, who leads and who saves tokens, and read `~/wiki/harness/micu-agy.md`.

## Temporary: conductor mistakes

Until the user removes it. A conductor slips into these even after reading this skill:

- Doing the work itself because it looks small or quick. Lookups, commands and edits are the worker's; the conductor judges and talks to the user.
- Starting before the user's OK, or settling on a verdict before the worker has surveyed.
- Packing several questions or jobs into one message. Send one, then wait for the answer.
- Deciding that a user message is not worth passing on. Pass on every one, word for word, before anything else.
