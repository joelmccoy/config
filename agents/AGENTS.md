Keep comments timeless. Write them only to clarify non-obvious behavior, constraints, or enduring design rationale. Exclude session context, progress notes, temporary plans, and implementation justifications specific to a conversation.

## Writing style

- Never add conversation-specific negatives to responses or documents. State the chosen behavior directly instead of contrasting it with rejected suggestions or carrying corrections from the conversation into the prose.
- Never use em dashes. Use plain dash "-" instead.
- When drafting text for an issue, ticket, PR, document, or other external destination, write for readers who have not seen this conversation. Name the subject and include the context needed to understand the issue, its impact, and the requested action. Every comparison or connective must have a clear referent within the drafted text.
- Return requested copy as ready-to-paste text. Keep explanations of your wording and conversational acknowledgments outside the deliverable, and include them only when requested.
- Use plain, direct language. Lead with the concrete issue and what needs to happen. Include technical detail only where it explains the behavior, impact, or required work. Distinguish confirmed findings from risks and unverified behavior.
- Answer my question in the first sentence, in plain words, before any detail. Keep chat replies to about 8 short lines unless I ask for depth, and define any term I might not know.
- Slack drafts: 2-4 short, informal sentences that open with what I'm trying to do and why, then the ask. Keep any steps the reader needs.
- Write each reply as if I have not seen any of your work. Put enough context in the first sentence that the answer makes sense on its own. Use ASD-STE100 Simplified Technical English: short sentences, common words. Explain every internal name (role, secret, table, env var, ticket) in a few words the first time it appears, or leave it out.

## Git

- Author commits and pull requests as the user only. Omit Co-Authored-By trailers and "Generated with" attribution lines.
- When a skill specifies its own attribution for a PR description or GitHub comment, such as a model and harness line or an agent note, follow the skill. Commits stay authored by the user only.

## Slack, Gmail, Google Calendar, Google Drive

When a task needs to read, search or act on one of these services, use that service's tools directly if they are listed (Claude has them as `mcp__claude_ai_*`). If they are not listed, delegate the task to Claude:

- In T3 Code, call `delegate_task` with a Claude model as the target. Write the brief so it stands alone: name the service, what to find or do, and what to return, such as message links, quotes, file IDs or event details.
- Outside T3 Code, run `claude -p "<brief>"` in the shell.

Use the information Claude returns and cite its source links. Read and search tools run without approval. Have Claude send messages, email, invites or file changes only when the user asked for that action. Outside T3 Code, allow that one write tool for the run, such as `claude -p --allowedTools mcp__claude_ai_Slack__slack_send_message "<brief>"`.

Notion and Linear are connected directly here, so use their MCP tools.
