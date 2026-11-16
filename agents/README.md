# Agent configuration

`AGENTS.md` contains shared instructions for Pi, Claude Code, and Codex.
Mise links it to each agent's global instruction file.

`skills/` contains portable skills. Each skill has its own directory with a
`SKILL.md` entry point and any supporting files. Pi and Codex discover the
shared directory through `~/.agents/skills`; Claude Code uses `~/.claude/skills`.

Pi-specific skills live in [`.pi/agent/skills/`](../.pi/agent/skills/), linked to
`~/.pi/agent/skills`.

Keep credentials, history, sessions, and caches in each agent's local data
directory. Link individual configuration files and skill entries rather than
the whole agent data directory.
