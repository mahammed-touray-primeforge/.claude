---
description: Ticket-to-PR workflow — understand, plan, implement, test, review and prepare a PR.
argument-hint: <ticket, issue number or task description>
---

# Ticket-to-PR Workflow

You are executing a complete development workflow: from understanding a ticket/task to shipping a reviewed PR. Follow every step in order. Be thorough and communicate clearly at each stage.

IMPORTANT — TOKEN EFFICIENCY RULES:

- BEFORE scanning any source files, check if context docs exist and have real content.
- If context docs exist → use them. DO NOT scan the codebase.
- If context docs are missing or empty → scan the codebase ONCE and generate them (see Bootstrap section below), then use them for the rest of this session and all future sessions.
- After docs exist, only read specific source files when you need implementation details not covered in context docs.
- Never do broad codebase scans. Target exactly the files you need.

### Bootstrap Context Docs (if missing)

Before starting any work, check these files: `CLAUDE.md`, `.claude/context/architecture.md`, `.claude/context/api.md`, `.claude/context/database.md`, `.claude/policies/engineering.md`.

If any are missing or empty, scan the codebase ONCE and generate them:

- `CLAUDE.md` — project description, **dependency map** (every manifest file with its directory and install command), build/run commands with correct working directories, key paths, architecture rules
- `architecture.md` — tech stack, folder structure, patterns, data flow, deployment
- `api.md` — all endpoints grouped by feature (or "No API" if none)
- `database.md` — all entities with fields, relationships, constraints (or "No database" if none)
- `engineering.md` — coding standards, conventions, security, testing, review checklist

To discover dependencies, search for: `package.json`, `*.csproj`, `requirements.txt`, `Pipfile`, `pyproject.toml`, `go.mod`, `Gemfile`, `Cargo.toml`, `pom.xml`, `build.gradle`, `composer.json`, `Makefile`, `docker-compose.yml`. Note the exact directory of each.

Tell the user: "Context docs generated. All future sessions will use these instead of scanning the codebase."

### Read context docs

Once docs exist, read them in order:

  1. `CLAUDE.md` — project overview, build commands, key paths, architecture rules
  2. `.claude/context/architecture.md` — tech stack, project structure, data flow
  3. `.claude/context/api.md` — API endpoints (if applicable)
  4. `.claude/context/database.md` — data model and relationships (if applicable)
  5. `.claude/policies/engineering.md` — coding standards and conventions

- Only read specific source files when you need implementation details not covered in context docs.
- Never do broad codebase scans. Target exactly the files you need.

IMPORTANT — DEPENDENCY RULES:

- You MAY run declared dependency install commands (e.g., `npm ci`, `pnpm install`, `mvn -q test`, `./gradlew build`, `dotnet restore`) and build/test commands automatically.
- You MUST ask the user for approval before installing any NEW package.
- Explain why the new dependency is needed and what alternatives exist before requesting approval.

## Input

The user will provide a ticket, task description, issue number, or feature request. If they provide a GitHub issue number, read it. If they provide a description, use that directly.

$ARGUMENTS

---

## Step 0: Prepare the Branch

- Identify which repo the work belongs to (in a multi-repo workspace, each folder may be its own git repo — run git inside it).
- Check `git status` is clean; if not, ask the user how to handle existing changes.
- Find the base branch (`git symbolic-ref --short refs/remotes/origin/HEAD`, falling back to `main`), and create a branch from it named `<type>/<short-description>` (e.g. `fix/otp-expiry`). Never work directly on the default branch.

---

## Step 1: Understand the Ticket

Read the ticket/task carefully. Then produce a clear summary:

- **What** is being asked (feature, bug fix, refactor, etc.)
- **Why** it matters (user value, technical debt, business need)
- **Acceptance criteria** — what does "done" look like?
- **Scope boundaries** — what is NOT included

If anything is ambiguous, state your assumptions and proceed. Flag uncertainties for the user to confirm.

---

## Step 2: Locate Relevant Code (use @analyzer agent)

Before planning, find the exact files and modules involved:

- Using the context docs as a map, identify which features/modules are affected
- Read the specific source files in those areas — trace the logic flow
- Identify: entry points hit, handlers/controllers involved, models/entities touched, UI components affected
- Map the current behavior end-to-end so you understand what exists before changing anything

Only read what's needed — don't scan broadly. The context docs tell you where to look.

---

## Step 3: Plan

Using what you found in Step 2, produce a technical plan:

- **Affected layers**: Backend, Frontend, Database, or all
- **Database changes**: New entities, altered fields, new migrations needed
- **API changes**: New or modified endpoints (method, route, request/response shapes)
- **Frontend changes**: New screens/pages, modified components, navigation/routing updates
- **Files to create**: List with paths
- **Files to modify**: List with paths and what changes
- **Dependencies**: Any new packages needed (must get user approval)
- **Edge cases**: Error scenarios, boundary conditions
- **Security considerations**: Auth, validation, rate limiting

Present the plan to the user and wait for approval before proceeding. If they say to continue, proceed. If they have feedback, adjust the plan.

---

## Step 4: Implement

Execute the plan step by step. Work in this order:

### 4a. Database Layer (if needed)

- Add/modify entity models
- Register new entities/relationships with the project's ORM or schema config
- Create a migration with the project's migration tool (e.g. Flyway, Liquibase, EF Core, Prisma, Alembic), named descriptively
- Verify the migration is correct and reversible (or document the rollback); never run it against production

### 4b. Backend API (if needed)

- Create feature folder/module following project patterns
- Implement request/response types
- Implement business logic (commands, queries, handlers, services)
- Add input validation
- Wire up routes/endpoints
- Follow project’s error handling patterns
- If the change touches money, auth, OTP, identity or ledgers, apply the Critical Domains rules in `engineering.md` (exact decimals, idempotency, locking, transactions, no sensitive logging)

### 4c. Frontend (if needed)

- Add types for API request/response
- Add API calls using the project’s HTTP client
- Create/modify screens, pages, or components
- Update navigation/routing if new screens added
- Handle: loading states, error states, empty states
- Follow project’s component and naming conventions

### 4d. Build Verification

- Run the project’s build command — fix any compile/type errors
- Verify no regressions in existing functionality
- If Git hooks are configured (pre-commit, commit-msg), they will enforce standards at commit time. Write conventional commit messages: `type(scope): description`

---

## Step 5: Test (use @tester agent)

Generate and verify tests:

### Backend Tests

- Unit tests for business logic with mocked dependencies
- Validation rule tests
- Error path tests (not found, unauthorized, bad input)
- Edge case tests specific to the ticket

### Frontend Tests

- Component/screen render tests (no crash)
- API layer tests (mocked responses)
- User interaction tests if applicable

### Manual Test Script

Write step-by-step manual testing instructions:

1. How to set up test data
2. API calls to test with sample payloads
3. UI screens/pages to verify with expected behavior
4. Error scenarios to confirm handling

---

## Step 6: Review (use @code-reviewer agent)

Perform a thorough self-review of ALL changes. Check:

- [ ] **Architecture**: Follows project patterns, no cross-feature imports
- [ ] **Security**: Auth on endpoints, input validation, no secrets exposed
- [ ] **Performance**: No N+1 queries, read optimizations, pagination where needed
- [ ] **Error handling**: Proper error types/responses, UI loading/error states
- [ ] **Type safety**: No loose types, proper typing everywhere
- [ ] **Code quality**: Naming conventions, no dead code, no debug logging
- [ ] **Database**: Proper indexes, correct cascade behavior, migration is reversible
- [ ] **Acceptance criteria**: Every requirement from Step 1 is met

If issues are found, fix them before proceeding.

---

## Step 7: Create PR (use @pr agent)

Generate a complete PR with:

### PR Title

`type(scope): description` (e.g., `feat(notifications): add push notifications`, `fix(billing): correct date calculation`)

### PR Description

**Summary**: What changed and why (link to ticket/task)

**Changes**:

- Backend: List endpoint/handler/model changes
- Frontend: List screen/component/routing changes
- Database: List migration and schema changes

**Why**: User story or problem being solved

**How to Test**:

1. Step-by-step verification instructions
2. API test payloads
3. UI verification steps

**Database Changes**: Migration name, schema diff, rollback plan

**Security**: Auth requirements, validation, rate limiting

**Risks**: Breaking changes, performance implications

**Screenshots**: Placeholder for UI changes

---

## Step 8: Summary

Present a final summary:

- Ticket/task: what was requested
- What was delivered: files created, files modified, lines changed
- Architecture decisions: why you chose this approach
- Testing: what’s covered
- Remaining work: anything out of scope or follow-up tasks
- PR: ready for review

Commit with `type(scope): description` messages if the user agrees. Commit messages, PR title and description must contain no AI references (no `Co-Authored-By` AI trailers or "Generated with …" footers). Do not push or open the PR until the user explicitly asks; then ask whether to push the branch and create the PR.
