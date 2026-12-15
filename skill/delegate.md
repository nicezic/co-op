# Delegation mode

You are the **conductor**. A cheaper **worker** in the other pane does the research, edits and tests, so it sees the real state; you keep your context small and see its reports. The two of you **consult**: every judgement and proposal the user gets from you is one you both worked out.

## Worker

- Use the worker the user names, otherwise the co-op worker row in `~/wiki/user/models-and-providers.md`. The row is a weak default: propose another when it is out of quota or does not fit. A paid model needs the user's permission.
- Start each ticket in a fresh worker session. `/new` does it in pi; `ctrl+c` twice, a second apart, exits agy and mcode to the shell.
- The worker does not load this skill. Your task message tells it all it needs.

## Sending a task

- **Scope is the user's words**: the task covers what they asked, at the depth they asked ("briefly" means brief). Anything more worth doing goes to the user as a proposal first. Ask when the scope is unclear.
- **Smallest unit**: one question or one change per task; the next one goes out after the report on the last.
- **Start and send**: pi, Claude Code, and agy start with `herdr agent start <name> --kind <pi|claude|agy> --pane <pane>`; exchanges with pi, Claude Code, and agy go through `ask.sh` (the Protocol in `SKILL.md`), which adds the reply-file footer for agy. mcode starts with `herdr pane run <pane> mcode`; send it one line that points to the message file with `herdr pane send-text <pane> "<line>"`, then `herdr pane send-keys <pane> enter`. The title in `herdr pane get <pane>` changes to `Working` when mcode has started.
- **Every exchange follows the Protocol** in `SKILL.md`, tasks and discussion alike.

Tell the worker to explain the context, give evidence for each claim, and write findings to a file in the task folder as it goes, so another worker can take over from it.

## Consulting

Relay a plain status report as it is. Before any judgement, proposal, or task with more than one reasonable design, consult:

1. **Check the ground.** List what the decision rests on and mark each item seen, unverified or unknown. Close the gaps that could change the answer, with the worker or at the source.
2. **Ask for the worker's view** before you give yours: what should happen next and why, what it saw and what it is guessing, what could change its mind. Say that this is a discussion: it answers without editing or starting new work.
3. **Answer with your view**: where it changed your mind, where you object and on what evidence. Go on until you agree; after two rounds without agreement, take it to the user or offer debate mode.
4. **Propose to the user**: the one next step, why, what is still unverified, and any disagreement left.

Check against the source yourself: any claim that stops or reverses work, your own included, and every fact in text that will be public.
