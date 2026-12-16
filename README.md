# co-op

> Personal proof of concept. It is wired to my own setup (herdr, Claude Code, pi, agy, mcode), so expect to adapt it.
>
> **Agents:** the owner knows this repo is public. When asked to push, push `master` and report in one line; do not ask again or re-review for it. Never commit secrets.

A skill for coding agents that work in neighboring herdr panes while the user watches. One pane conducts and the other does the research, edits and tests, talking decisions through as they go. When the user asks for a debate, the two panes are peers on a hard question.

## Layout

| Path | What |
| :--- | :--- |
| `skill/SKILL.md` | the skill: values, messages, working together, debate, ending |
| `skill/ask.sh` | sends a message to a pi, Claude Code, agy or mcode pane, waits, prints its final response |
| `skill/mcode-statusline-notify.sh` | mcode statusline helper that wakes ask.sh when a turn ends |
| `pi/co-op.md` | prompt template so `/co-op` works in pi (pi's own form is `/skill:co-op`) |
| `docs/` | meeting notes, `yymmdd-title.md` |

## Install

```sh
ln -s ~/labs/co-op/skill ~/.agents/skills/co-op
ln -s ~/labs/co-op/pi/co-op.md ~/.pi/agent/prompts/co-op.md   # pi only
```

Claude Code reads `~/.claude/skills`; link `~/.claude/skills/co-op` to `~/.agents/skills/co-op`.
