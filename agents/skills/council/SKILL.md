---
name: council
description: Trigger this if the user says 'council'.
---

# Council

Before an audit, address outstanding PR comments, fix known issues, and run
relevant checks. Give council the updated implementation; do not defer known
fixes until reviews return. If the user wants to discard the implementation
and explore new ideas, skip fixes to code being replaced.

Bring in three delegates to help with the user's request, usually for review
or feedback. Use one strong model from each of three different providers, at
high reasoning effort. If the user's instructions name council members, use
those. Otherwise pick the latest flagship model from each provider, for
example Claude Opus, GPT Sol, and Gemini Pro.

In T3 Code, use `orchestrator_capabilities` to resolve the models, then
`delegate_task` to start one delegate per model in parallel. Elsewhere, use
the harness's subagent tools. If you cannot reach three providers, or a named
member is unavailable, report it instead of substituting.

Give each delegate the request and relevant context. For review or feedback,
keep their work read-only. In every brief:

- Save the diff to a file and pass its path, instead of a command to produce it.
- List the checks that already pass and tell delegates not to re-run them.
- Allow at most 5 web searches.

Collect their responses and summarize the useful findings, disagreements, and
recommended next steps.

Do not wait idle. When a result arrives, check its findings against the code
at once and decide what to fix while the other delegates run. Do not edit
files while a delegate still reviews the same checkout. If the user's
instructions mark a delegate as non-blocking, do not wait for it; treat a
late result as feedback and do not record its score.

For a code review, ask each delegate for a score out of 10, and for each
finding an id and a severity: blocker, should, or nit.
Count each review pass as one round, whether full or scoped to fixes.
A fresh review after fixes starts a new round.

If the work ends in a pull request, put the results in the PR description.
Put this section before the model and harness line at the end:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| GPT Sol | 8/10 | 10/10 |
| Gemini Pro | 7/10 | - |
```

If a delegate gives no score, write `no score`. Do not invent one.
If a delegate sits out a round, write `-`.
If the PR is open, edit the description. Do not post a comment for this.
If there is no PR, put the same results in the final reply only.

Before each round, record the reviewed state as `<last-round-sha>`: the
commit SHA, or `git stash create` output if the work is uncommitted.

If you agree with their recommendations, make the changes. Then start the next
round with only the delegates whose blocker or should finding you fixed. Scope
that review to `git diff <last-round-sha>` and the id and text of each fixed
finding. Stop when a round returns only nits or approvals, when you fixed no
blocker or should, or after round 3.

Do not let repeated reviews result in scope creep. It is your job to fight to
keep scope limited:

- Before round 1, restate the user's goal and success metric in one sentence.
  If the request names goals that can conflict, such as fewer runs versus
  faster runs, ask which one wins before building.
- Record `git diff --shortstat <base>` before round 1 and after each round's
  fixes. Fix only findings that break the stated goal. A finding that needs a
  new mechanism, such as a new script, trigger, skip rule or workflow, goes to
  the user as a question and does not keep the review loop going.
- If insertions plus deletions grow more than 50% past the count before round
  1, stop and ask the user before the next round.
