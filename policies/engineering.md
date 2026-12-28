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
- Use the project's established error-handling pattern consistently (e.g. domain exceptions mapped by a global handler such as `@ControllerAdvice`/middleware, or result types). Don't introduce a second pattern, and never swallow errors silently.
- Wrap multi-step writes that must succeed or fail together in a transaction.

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

## Critical Domains (money, auth, OTP, identity/KYC, ledgers)

Apply these whenever a change touches money movement, balances, authentication, one-time codes, identity data or audit trails:

- Represent money as exact decimals or integer minor units (`BigDecimal`, `decimal`, cents) — never floating point. Make rounding mode and currency explicit.
- Money-moving operations must be idempotent (idempotency key or unique business reference) so retries never double-charge.
- Guard balance updates against concurrent modification (row locks, optimistic versioning or atomic conditional updates).
- Ledger entries are append-only; corrections are reversing entries, never updates or deletes.
- Never log OTPs, PINs, passwords, tokens, full card/account numbers or national IDs; mask phone numbers and emails.
- OTPs/PINs: short expiry, limited attempts, constant-time comparison, rate limiting.
- Emit an audit record (who, what, when, before/after) for every state change in these domains.
- Changes here need tests for failure, retry and concurrency paths, not just the happy path.

## Environments & Secrets

- Never run commands, migrations or scripts against production (clusters, databases, cloud accounts). Use local or dev environments.
- Never read, print, copy or commit secrets: `.env*` (except `.env.example`), keys, keystores, credential files, secret manifests.
- New configuration goes in `.env.example` / config templates with placeholder values.

## Testing

- Write unit tests for business logic with mocked dependencies.
- Write integration tests for API endpoints.
- Always test error paths, not just happy paths.
- Test frontend components render without crashing.

## Commits, PRs & Reviews

- Commit messages: `type(scope): description` (feat, fix, refactor, perf, test, docs, chore, build, ci), imperative, ≤ 72 characters, with an optional body explaining why.
- PR titles follow the same format; descriptions cover what changed, why, how to test and risks.
- No AI references: never add `Co-Authored-By` AI trailers, "Generated with …" footers, AI vendor emails or links, or mentions that AI wrote or assisted the work. This applies to commit messages, PR titles and descriptions, review comments, issues and release notes.
- Never push, force-push or open PRs unless asked.

## Code Review Checklist

- [ ] No hardcoded secrets or credentials
- [ ] Error handling covers failure cases
- [ ] API endpoints validate input
- [ ] Database queries are efficient (no N+1)
- [ ] Frontend handles loading and error states
- [ ] No debug logging left in production code
- [ ] Types are properly defined (no `any` or equivalent)
- [ ] Money/auth/OTP changes follow the Critical Domains rules
- [ ] Migrations are reversible or have a documented rollback
- [ ] Commit messages and PR text contain no AI references
