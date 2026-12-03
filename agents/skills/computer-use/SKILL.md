---
name: computer-use
description: Use when a task needs a native desktop app on this Mac (Notes, Finder, System Settings, Messages, any non-browser app), needs a look at the screen, or the user asks for "computer use". Not for web pages, which use browser tools, and not for work the shell can do.
---

# Computer Use

In T3 Code, only Codex threads have working computer use. Claude Code's
built-in computer-use MCP needs an interactive `claude` session or the Claude
desktop app, so a Claude thread in T3 hands the task to Codex.

## 1. Use your own tools first

If this session already has computer-use tools (for example
`mcp__computer-use__*`, or Codex's `cua_repl`), do the task directly.
Do not delegate. A Codex session never delegates this task; if its Computer
Use is unavailable, it reports that to the user.

## 2. Delegate to Codex from a Claude thread in T3 Code

1. Call `orchestrator_capabilities` once. Pick a Codex provider and model.
   If none is available, tell the user and stop.
2. Call `delegate_task` with that Codex target. Use `mode: "wait"` when you
   need the result this turn, and `mode: "async"` otherwise. A wait that
   times out does not cancel the child; its completion still wakes you.
3. Write a self-contained `task`. The child has no history. Include:
   - That the user asked for this, with their request quoted verbatim and
     any secrets redacted. Codex may refuse screen access requested only by
     another agent.
   - The goal and the apps involved.
   - What "done" looks like and what to report back.
   - Stop and ask before any irreversible or outward-facing action, such as
     sending a message, buying something, or deleting data.
   - Use Codex's Computer Use (the `cua_repl` MCP tool) directly, ignore
     skills written for Claude's `mcp__computer-use__*` tools, and do not
     delegate further.

   Never put passwords, tokens, or other secrets in the task.

## 3. Report

Relay Codex's result. If Codex asks for the user's direct authorization, give
the user the child thread `link` from `delegate_task` so they can approve
there. If Codex reports that it could not get access, say so
plainly and name the likely cause: macOS Screen Recording or Accessibility
permission for Codex Computer Use, granted in System Settings > Privacy &
Security.

## Outside T3 Code

If `delegate_task` is not available, tell the user that computer use needs
the Claude desktop app, or an interactive `claude` session with computer-use
enabled under `/mcp`.
