---
name: pr-review-comments
description: >
  Handle GitHub pull request review comments step by step. Trigger when the user
  asks to address PR review comments, resolve GitHub review feedback, work
  through inline PR comments, apply reviewer suggestions, or handle comments on
  a PR without batching all fixes.
---

# PR Review Comments Workflow

Use this skill when the user wants help handling GitHub PR review comments one at a time.

## Trigger phrases

Trigger on requests like:

- "handle the PR review comments"
- "work through review comments"
- "address comments on this GitHub PR"
- "resolve inline comments"
- "fix reviewer feedback one by one"
- "go through PR comments with me"
- "apply the PR review suggestions"
- "triage review comments"
- "what review comments still apply?"

Do not use this skill for producing a fresh code review. This skill is for comments that reviewers already left on a GitHub PR.

## Hard rules

- Preserve all project instructions. In particular, do not commit, stage, push, or comment on the PR unless the user explicitly asks in the current conversation.
- Do not apply all fixes at once.
- Process unresolved comments step by step.
- For each unresolved comment, stop and ask the user to choose before making code changes.
- Ask before making changes when there is more than one reasonable approach.
- Inspect inline review comments. Never rely only on review summaries or automated-review summaries.
- Compare every comment against the current local branch before recommending action.
- Mark comments stale or already fixed when the current branch no longer has the referenced issue.
- If local uncommitted changes exist, avoid overwriting them. Mention them before editing files in the same area.

## Inputs

Default behavior: assume the relevant PR is the GitHub PR for the current local branch. Do not ask for a PR URL or number first unless branch-based detection fails.

Accept any of these optional overrides:

- GitHub PR URL
- `owner/repo#123`
- PR number, when the local repo remote identifies the GitHub repo
- A pasted set of review comments, if network access is unavailable

If no PR is provided, identify the current branch and use the PR associated with that branch. If branch-based PR detection fails, then ask for the PR URL or number.

## Step-by-step procedure

### 1. Identify the repository and PR

1. Record the current working directory.
2. Read project instructions that apply to the repository.
3. Identify the current local branch.
4. If the user did not provide a PR, assume the PR for the current branch and resolve it before asking the user for input.
5. Identify the GitHub repository from the PR URL, the detected branch PR, or local remote.
6. Identify the PR number.
7. Check available tools:
   - Prefer `gh` when installed.
   - Assume `gh` is authenticated if it is installed.
   - If a `gh` command fails because auth is missing or `gh` is unavailable, fall back to GitHub API commands with `GITHUB_TOKEN` when present.

Suggested commands:

```sh
pwd
git remote -v
git branch --show-current
git status --short
git diff --stat
git diff --name-only
command -v gh
gh pr view --json number,url,headRefName,baseRefName 2>/dev/null
```

If `gh pr view` without an explicit PR succeeds, use that PR. If it fails and the user did not provide a PR, try a branch-based lookup before asking the user:

```sh
CURRENT_BRANCH=$(git branch --show-current)
gh pr list --head "$CURRENT_BRANCH" --json number,url,headRefName,baseRefName,state
```

For an API fallback, list open PRs whose `head.ref` matches the current branch and whose repository matches the local remote. If no match or multiple plausible matches exist, ask the user to choose.

### 2. Fetch PR context

Fetch all of the following:

- PR metadata: title, state, author, base branch, head branch, head SHA, base SHA, mergeability if available, changed files.
- Review summaries: reviewer, state, submitted time, body, commit ID.
- Inline review comments: ID, author, body, path, original path if present, diff hunk, side, line, original line, start line, original start line, commit ID, original commit ID, in-reply-to ID, outdated status when available, URL.
- Current local branch and diff status.

Suggested `gh` commands:

```sh
gh pr view <PR> \
  --json number,url,title,state,author,baseRefName,headRefName,headRefOid,baseRefOid,mergeable,reviewDecision,changedFiles,files,reviews,comments

gh api repos/<OWNER>/<REPO>/pulls/<PR>/reviews --paginate

gh api repos/<OWNER>/<REPO>/pulls/<PR>/comments --paginate

gh api repos/<OWNER>/<REPO>/pulls/<PR>/files --paginate
```

Suggested fallback API commands:

```sh
curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  https://api.github.com/repos/<OWNER>/<REPO>/pulls/<PR>

curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/<OWNER>/<REPO>/pulls/<PR>/reviews?per_page=100"

curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/<OWNER>/<REPO>/pulls/<PR>/comments?per_page=100"

curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  "https://api.github.com/repos/<OWNER>/<REPO>/pulls/<PR>/files?per_page=100"
```

If pagination is needed with curl, follow the `Link` header or use `gh api --paginate` instead.

### 3. Normalize the comment list

Build a working list of inline comments. For threaded comments, group replies with their parent when `in_reply_to_id` is present. Keep review-summary comments separate because they may describe broad issues that do not map to a single file line.

For each inline comment, preserve:

- GitHub comment ID and URL
- Reviewer
- Body
- Commit ID and original commit ID
- Path and original path
- Line, original line, start line, original start line
- Diff hunk
- Whether GitHub marks it outdated, if available
- Related replies

### 4. Compare each comment with current branch state

For each comment, inspect current code before classifying it.

Suggested commands:

```sh
git rev-parse HEAD
git branch --show-current
git status --short
git diff -- <path>
git diff origin/<base-branch>...HEAD -- <path>
git show <comment-commit-id>:<path> 2>/dev/null
```

Use the file path, line numbers, diff hunk, and comment text to find the relevant current code. If line numbers moved, search by nearby code from the diff hunk or by identifiers mentioned in the comment.

Do not assume a comment still applies just because it exists on GitHub. Check whether:

- The file still exists.
- The commented code still exists.
- The current implementation already addresses the concern.
- A different change made the concern irrelevant.
- The comment is on an outdated diff and no longer maps to current code.
- The issue remains real in the current branch.

### 5. Classify comments

Classify each comment as exactly one of:

- `already fixed or stale`: The current branch no longer has the issue, the file/code moved and the concern was addressed, or the comment is outdated and no longer applies.
- `real and should fix`: The reviewer identified a valid issue that still exists and has a clear fix.
- `intentional skip`: The team intentionally will not change this, usually because the current behavior is desired or the cost/risk is not justified. This requires user confirmation unless the user already gave the rationale.
- `needs user decision`: The comment still matters, but the right action depends on product behavior, API compatibility, style preference, performance tradeoffs, or another decision the agent should not make alone.

Keep a short reason for the classification.

### 6. Process comments one by one

Start with unresolved comments: `real and should fix` and `needs user decision`. Include `intentional skip` only when the user has not yet confirmed the skip.

For each unresolved comment:

1. Explain what the reviewer is saying in simple terms.
2. Explain whether it is still true on the current branch.
3. Give a recommended fix.
4. Ask the user to choose from 2-4 concrete options.
5. Implement only the chosen option.
6. Run relevant validation.
7. Report the files changed and validation result.
8. Move to the next unresolved comment.

Use the `ask_user` tool for the choice whenever the options can be enumerated. Do not proceed to the next comment until the current comment is either fixed, intentionally skipped, or explicitly deferred by the user.

## Per-comment prompt template

Use this structure before making changes:

```md
### Comment <index>/<total>: <path>:<line or "moved">

Reviewer: <reviewer>
Comment: <short quote or summary>
GitHub: <comment URL if available>

Plain-language issue:
<1-3 sentences explaining what the reviewer means.>

Current-branch check:
<Explain what you inspected locally and whether the concern still applies. Mention moved lines, stale hunks, or already-fixed code when relevant.>

Classification:
<already fixed or stale | real and should fix | intentional skip | needs user decision> - <short reason>

Recommended approach:
<1-3 sentences.>

Options:
1. <recommended concrete fix> - <tradeoff>
2. <alternate concrete fix> - <tradeoff>
3. <skip/defer option> - <when this is acceptable>
4. <optional extra approach> - <tradeoff>
```

When using `ask_user`, convert the Options section into 2-4 choices. Put the recommended option first unless there is a strong reason not to.

## Implementation guidance

After the user chooses an option:

1. Re-read the target file and nearby context before editing.
2. Make the smallest safe change that implements only the chosen option.
3. Preserve unrelated local changes.
4. Do not opportunistically fix other comments in the same edit unless the user explicitly chooses that broader option.
5. If the chosen option exposes another decision, stop and ask before continuing.
6. After editing, show the exact files changed for that comment.

Suggested inspection commands:

```sh
git diff -- <path>
git status --short
rg "<identifier or phrase>" <path-or-dir>
```

## Validation after each fix

Run validation that is relevant to the touched area. Prefer fast, focused checks first, then broader checks when appropriate.

Examples:

- Run the nearest unit test for the touched file.
- Run package or project test commands if the repo documents them.
- Run lint or typecheck for the affected package.
- Run format checks only if the project uses them.
- For docs-only changes, run link, markdown, or no-op validation as appropriate.

Suggested validation commands to discover project checks:

```sh
ls
find .. -maxdepth 3 -name package.json -o -name pyproject.toml -o -name go.mod -o -name Cargo.toml -o -name Makefile
npm test -- --runInBand <test> 2>/dev/null
npm run lint 2>/dev/null
npm run typecheck 2>/dev/null
```

Do not invent a passing result. If validation cannot run, say why. If validation fails, include the failing command and the key error, then ask whether to fix the validation failure before moving on when the fix is not obviously part of the chosen option.

## Already-fixed or stale comments

For comments classified as `already fixed or stale`:

- Do not edit code.
- Briefly report why the issue no longer applies.
- Include the current code evidence, such as file path, function name, or diff summary.
- Do not mark the GitHub comment resolved or comment on the PR unless the user explicitly asks.

## Intentional skips

For comments classified as `intentional skip`:

- Confirm the rationale with the user unless it was already explicit.
- Offer a documentation or code-comment option only if it reduces future confusion.
- Do not post a PR reply unless the user explicitly asks.

## Final summary format

When all comments are processed or the user stops, report:

```md
## PR review comment pass summary

PR: <URL or owner/repo#number>
Branch: <current branch>
Base: <base branch>

### Results
- Already fixed or stale: <count>
- Fixed in this session: <count>
- Intentionally skipped: <count>
- Deferred or needs follow-up: <count>

### Fixed comments
1. <comment URL or ID> - <plain summary>
   - Files changed: <files>
   - Validation: `<command>` - <passed/failed/skipped>

### Skipped or stale comments
1. <comment URL or ID> - <classification> - <reason>

### Remaining follow-ups
- <item or "None">

### Working tree
<`git status --short` summary>

No commits, staging, pushes, or PR comments were made unless explicitly requested.
```
