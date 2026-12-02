---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet.

Use your question tool for grilling questions whenever the likely answers can be enumerated: `AskUserQuestion` in Claude Code, `request_user_input` in Codex, `ask_user` in Pi. Ask exactly one question per call. Put the recommended answer first when that is appropriate, and include a short rationale in the option description. If you have no question tool, or a question truly cannot be expressed as a few concrete options, ask it in plain text using this format:

```
❓ **Q1** - **<question title>**: <question body>

➡️ <your recommended answer>
```

After each answer, recompute the design tree frontier and ask the next unblocked question. Do not dump a whole round of enumerated questions in plain text when your question tool can handle them.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent to find it; don't ask the user for anything you could look up yourself. Don't block on it: a running exploration is an unsettled prerequisite, so only the questions downstream of it wait for the sub-agent to report; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
