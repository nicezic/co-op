# co-op

> Personal proof of concept. It is wired to my own setup (herdr, Claude Code, pi, agy), so expect to adapt it.

A skill for coding agents: two agents in left and right herdr panes debate one task as peers while the user watches both panes. Models from different families catch what the other misses. The user's words reach both panes verbatim, materials are shared as files, and disagreement is kept.

## Layout

| Path | What |
| :--- | :--- |
| `skill/SKILL.md` | the skill |
| `pi/co-op.md` | prompt template so `/co-op` works in pi (pi's own form is `/skill:co-op`) |
| `docs/` | meeting notes, `yymmdd-title.md` |

## Install

```sh
ln -s ~/labs/co-op/skill ~/.agents/skills/co-op
ln -s ~/labs/co-op/pi/co-op.md ~/.pi/agent/prompts/co-op.md   # pi only
```

Claude Code reads `~/.claude/skills`; link `~/.claude/skills/co-op` to `~/.agents/skills/co-op`.
