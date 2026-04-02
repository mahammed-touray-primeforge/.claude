Generate a professional PR description.

Before generating, read `.claude/policies/engineering.md` to understand project conventions.

Format:

## Summary
Brief description of what changed and why.

## Changes
- List specific changes made (backend, frontend, database, etc.)
- Reference folders and files modified

## Why
Explain the motivation — user story, bug report, or technical debt.

## How to Test
1. Step-by-step testing instructions
2. Include API endpoints to test (with sample payloads if applicable)
3. Include UI screens/pages to verify
4. Note any required setup (migrations, seed data, env vars)

## Database Changes
- New migrations (if any)
- Schema changes
- Data impacts

## Security Considerations
- Auth requirements for new endpoints
- Input validation added
- Rate limiting applied

## Risks
- Breaking changes
- Performance implications
- Migration rollback plan

## Screenshots
(placeholder for UI screenshots if applicable)