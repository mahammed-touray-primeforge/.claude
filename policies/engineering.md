# Engineering Policies

## General

- Follow existing project patterns — don't introduce new paradigms without discussion.
- Keep PRs focused. One feature or fix per PR.
- Write self-documenting code. Comments only for non-obvious logic.
- Use the languages and frameworks already established in the project. Check `architecture.md` for the tech stack.
- Never hardcode secrets — use environment variables or config files.

## Backend

- Follow the architecture pattern documented in `architecture.md`.
- All endpoints must be authenticated unless explicitly public (e.g., auth, health).
- Validate all user input at the API boundary.
- Use descriptive names for database migrations.
- Follow ORM best practices: avoid N+1 queries, use projections for reads.
- Never throw exceptions for business logic — use the project's established error handling pattern.

## Frontend

- Follow the project's folder structure and naming conventions (see `architecture.md`).
- Shared/reusable components go in the shared directory with the project's naming convention.
- Use the project's established state management approach — don't introduce new state libraries without discussion.
- API calls should use the project's shared HTTP client.
- Types/interfaces go in dedicated type files within each feature folder.
- Follow the project's theming system for consistent styling.

## Security

- Never log sensitive data (tokens, passwords, personal info).
- Sanitize all user inputs before database operations.
- Use parameterized queries — never concatenate user input into queries.
- Rate limit sensitive endpoints (auth, payments, AI, etc.).
- Validate file uploads: check size and type.
- Hash passwords — never store plaintext.
- Tokens must have appropriate expiration times.

## Testing

- Write unit tests for business logic with mocked dependencies.
- Write integration tests for API endpoints.
- Always test error paths, not just happy paths.
- Test frontend components render without crashing.

## Code Review Checklist

- [ ] No hardcoded secrets or credentials
- [ ] Error handling covers failure cases
- [ ] API endpoints validate input
- [ ] Database queries are efficient (no N+1)
- [ ] Frontend handles loading and error states
- [ ] No debug logging left in production code
- [ ] Types are properly defined (no `any` or equivalent)
