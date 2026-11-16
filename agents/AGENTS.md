Keep comments timeless. Write them only to clarify non-obvious behavior, constraints, or enduring design rationale. Exclude session context, progress notes, temporary plans, and implementation justifications specific to a conversation.

## Writing style

- Never add conversation-specific negatives to responses or documents. State the chosen behavior directly instead of contrasting it with rejected suggestions or carrying corrections from the conversation into the prose.
- Never use em dashes. Use plain dash "-" instead.
- When drafting text for an issue, ticket, PR, document, or other external destination, write for readers who have not seen this conversation. Name the subject and include the context needed to understand the issue, its impact, and the requested action. Every comparison or connective must have a clear referent within the drafted text.
- Return requested copy as ready-to-paste text. Keep explanations of your wording and conversational acknowledgments outside the deliverable, and include them only when requested.
- Use plain, direct language. Lead with the concrete issue and what needs to happen. Include technical detail only where it explains the behavior, impact, or required work. Distinguish confirmed findings from risks and unverified behavior.

## Git operations

- Never run `git push`.
- Never run `git add`, `git commit`, or otherwise stage changes unless the user explicitly asks in the current conversation.
- Never create commits unless the user explicitly asks in the current conversation.
- When the user does ask to stage or commit, stage only explicitly named files unless they approve a broader scope.

## Pull requests

- Never comment on pull requests unless the user explicitly asks in the current conversation.
