---
name: subagents
description: Delegate self-contained tasks to Pi subagents when the user asks to use subagents.
---

# Subagents

Use the tools provided by `@tintinweb/pi-subagents`. Each child runs in a separate
Pi session. Give it a self-contained task with relevant paths, constraints,
applicable project instructions, and the expected report.

## Model selection

Use the parent session's model and thinking level. Omit `model` and `thinking`
unless the user explicitly requests overrides. Use agent types that inherit
these settings; inspect a custom agent's definition for pinned overrides before
selecting it. Keep model IDs out of workflows unless the user requests them.

## Choose an agent

- `general-purpose`: implementation and tasks requiring the parent's instructions.
- `Explore`: read-only codebase exploration.
- `Plan`: read-only design and implementation planning.

Explore and Plan use standalone system prompts. Include the applicable project
instructions and constraints in their task prompts.

## Spawn and manage

Call `Agent` with `subagent_type`, a complete `prompt`, and a short `description`.
Use `name` for a memorable handle. Run agents in the background and continue
useful parent work after spawning them.

- `get_subagent_result({ agent_id })`: check status and retrieve the full result.
- `get_subagent_result({ agent_id, wait: true })`: wait when the result is required
  to proceed.
- `steer_subagent({ agent_id, message })`: redirect a running agent.
- `Agent({ subagent_type, prompt, description, resume: agent_id })`: resume an
  existing agent with a follow-up task.
- `/agents`: inspect agents, view conversations, and stop runs interactively.

Background completion notifications contain previews. Retrieve the full result
before relying on a child's findings. Treat output from stopped or aborted runs
as partial work.

Conversation inheritance is optional through `inherit_context`. Supply a
self-contained prompt even when inheriting context.

Coordinate edits so parallel agents own distinct files or work in isolated
worktrees. Relay questions requiring user decisions to the parent session.
