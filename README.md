# co-op

> Personal proof of concept. It is wired to my own setup (herdr, Claude Code, pi, agy), so expect to adapt it.

A skill for coding agents that work in neighboring herdr panes while the user watches. It has two modes:

- **Debate**: two agents debate one task as peers. Models from different families catch what the other misses. The user's words reach both panes verbatim, materials are shared as files, and disagreement is kept.
- **Delegation**: one agent conducts and a cheaper worker does the research, edits and tests, then reports back.

## Layout

| Path | What |
| :--- | :--- |
| `skill/SKILL.md` | protocol between panes, picks the mode |
| `skill/ask.sh` | sends a message to a pi, Claude Code or agy pane, waits, prints its final response |
| `skill/debate.md` | debate mode |
| `skill/delegate.md` | delegation mode |
| `pi/co-op.md` | prompt template so `/co-op` works in pi (pi's own form is `/skill:co-op`) |
| `docs/` | meeting notes, `yymmdd-title.md` |

## Install

```sh
ln -s ~/labs/co-op/skill ~/.agents/skills/co-op
ln -s ~/labs/co-op/pi/co-op.md ~/.pi/agent/prompts/co-op.md   # pi only
```

Claude Code reads `~/.claude/skills`; link `~/.claude/skills/co-op` to `~/.agents/skills/co-op`.
