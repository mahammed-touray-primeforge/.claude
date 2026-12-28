---
description: Deep codebase analysis and onboarding — produces a structured report, generates context docs and gets the project running.
argument-hint: [subproject or focus area]
---

# Analyze Project — Deep Codebase Analysis & Onboarding

You are performing a comprehensive analysis of an existing codebase. Your goal is to understand EVERYTHING about this project like a senior engineer onboarding — then produce a structured report and get the project running.

This command can also be triggered on first encounter with a new repo or after cloning.

IMPORTANT — TOKEN EFFICIENCY RULES:

- Check if context docs already exist and have real content FIRST.
- If they exist AND are up to date, use them as a starting point — augment with deeper analysis, don't re-scan everything from scratch.
- If they are missing or empty, this analysis will generate them as a side effect.
- After this analysis, context docs will be populated so all future sessions skip scanning.

IMPORTANT — DEPENDENCY RULES:

- You MAY run dependency install commands (e.g., `npm ci`, `pnpm install`, `mvn -q dependency:resolve`, `./gradlew build`, `dotnet restore`, `pip install -r requirements.txt`) and version checks automatically.
- You MUST ask the user for approval before installing any NEW package not already declared in the project.

$ARGUMENTS

---

## Step 1: Structure Scan (use @analyzer agent)

Map the entire project structure:

- List all top-level directories and their purpose
- Identify the architecture style: MVC, Clean Architecture, Vertical Slices, Monolith, Microservices, Serverless, Monorepo, etc.
- Map module/feature boundaries — how is code organized?
- Identify shared/common code vs feature-specific code
- Note any unconventional structure choices

**Output section: Project Overview**

---

## Step 2: Tech Stack Detection (use @analyzer agent)

Identify every technology in the project:

- **Languages**: all languages used, with versions if detectable
- **Frameworks**: backend, frontend, mobile, CLI — with versions
- **Key libraries**: state management, ORM, HTTP clients, UI kits, auth, etc.
- **Build tools**: bundlers, compilers, task runners
- **Package managers**: npm, pnpm, yarn, Maven, Gradle, pip, dotnet, cargo, etc.
- **Infrastructure**: Docker, cloud configs, CI/CD, message queues
- **Testing frameworks**: unit, integration, e2e

For each technology, note its role in the system.

**Output section: Tech Stack**

---

## Step 3: Domain Understanding (use @analyzer agent)

Understand the business domain:

- **What problem does this project solve?** Who is the target user?
- **Key entities**: identify the core domain objects (users, orders, products, sessions, etc.)
- **Business logic flows**: trace the main user journeys end-to-end
  - e.g., "User signs up → creates a plan → uploads content → gets a generated curriculum"
- **Domain vocabulary**: note any domain-specific terms and their meaning
- **Feature inventory**: list every feature/capability the app has

Read README, entry points, route definitions, models/entities, and key service files to understand this. This is the step most engineers skip — don't skip it.

**Output section: Domain Breakdown**

---

## Step 4: Dependency Mapping (use @analyzer agent)

Map both internal and external dependencies:

### Internal Dependencies

- Which modules/features depend on each other?
- Are there circular dependencies?
- What is the dependency direction? (e.g., features → shared → core)
- Identify tightly coupled modules

### External Dependencies

- **Databases**: type, connection setup, ORM
- **External APIs**: third-party services called (payment, email, AI, maps, etc.)
- **Message queues / event systems**: if any
- **File storage**: local, S3, cloud storage
- **Auth providers**: OAuth, JWT, OTP services

### Dependency Manifests

Search for ALL dependency manifests:

- `package.json`, `*.csproj`, `requirements.txt`, `Pipfile`, `pyproject.toml`, `go.mod`, `Gemfile`, `Cargo.toml`, `pom.xml`, `build.gradle`, `composer.json`
- Note the EXACT directory of each manifest and its install command.

**Output section: Architecture (dependencies subsection)**

---

## Step 5: Entry Points (use @analyzer agent)

Identify every entry point into the system:

- **Backend**: main server file, startup/bootstrap, middleware pipeline
- **Frontend**: app root, router setup, main layout
- **Mobile**: main entry, navigation root
- **CLI**: main command handler
- **Workers/Jobs**: background task entry points
- **Database**: migration runner, seed scripts

For each entry point, note: file path, what it initializes, and what it connects to.

**Output section: Key Files to Know**

---

## Step 6: Setup Instructions

Determine how to get the project running locally:

- **Prerequisites**: required tools with versions (node, java, maven/gradle, dotnet, python, docker, etc.)
- **Install commands**: for each dependency manifest found in Step 4
- **Environment setup**: required env vars, config files, secrets
- **Database setup**: how to start, migrate, and seed the database
- **Run commands**: how to start backend, frontend, workers, etc.
- **Verify**: how to confirm the app is running (health check, landing page, etc.)

If a README or QUICKSTART exists, cross-reference it — note if it's outdated or incomplete.

**Output section: How to Run Locally**

---

## Step 7: Code Quality Review (use @analyzer agent)

Perform a quality audit:

- **Code smells**: long functions, god classes, deep nesting, magic numbers
- **Dead code**: unused imports, unreachable functions, commented-out blocks
- **Inconsistencies**: mixed naming conventions, different patterns for the same thing across features
- **Missing tests**: which features/modules have no test coverage?
- **Error handling**: are errors properly caught, typed, and propagated? Or silently swallowed?
- **Type safety**: any `any` types, missing validations, untyped boundaries?
- **Security surface**: hardcoded secrets, missing auth checks, unvalidated input, SQL injection risks

Prioritize findings by severity:

- 🔴 Critical: security issues, data loss risks, broken functionality
- 🟡 Warning: performance bottlenecks, maintainability concerns, missing tests
- 🟢 Info: style inconsistencies, minor improvements

**Output section: Risks & Issues**

---

## Step 8: Risk Areas (use @analyzer agent)

Identify the most fragile and critical parts of the codebase:

- **Critical modules**: code that handles money, auth, data integrity, or user safety
- **Complex logic zones**: files/functions with high cyclomatic complexity, many branches, or subtle edge cases
- **Areas likely to break**: tightly coupled code, no tests, frequently changed files
- **Tech debt hotspots**: workarounds, TODOs, deprecated patterns, version pinning issues
- **Scaling concerns**: N+1 queries, missing pagination, unbounded loops, memory leaks

For each risk area, note: file path, why it's risky, and what could go wrong.

**Output section: Risks & Issues (risk subsection)**

---

## Step 9: Structured Report Output (use @documenter agent)

Compile all findings into a single structured report with these 8 sections:

```
## 1. Project Overview
- What it is, who it's for, what it does
- Architecture style and key patterns

## 2. Architecture
- Project structure (folder tree with descriptions)
- Internal dependency graph
- External services and integrations
- Data flow (trace a request end-to-end)

## 3. Tech Stack
- Every technology with version and role
- Build and package tooling

## 4. Domain Breakdown
- Problem being solved
- Key entities and relationships
- Main user journeys / business flows
- Feature inventory

## 5. How to Run Locally
- Prerequisites
- Install commands (per manifest)
- Environment setup
- Database setup
- Run commands
- Verification steps

## 6. Key Files to Know
- Entry points (backend, frontend, mobile, etc.)
- Config files
- Database schemas / migrations
- Route definitions
- Shared utilities

## 7. Risks & Issues
- 🔴 Critical findings
- 🟡 Warnings
- 🟢 Info
- Risk areas (fragile/complex/critical modules)

## 8. Suggested Improvements
- Quick wins (low effort, high impact)
- Medium-term improvements
- Long-term architectural recommendations
```

---

## Step 10: Generate / Update Context Docs

As a side effect of this analysis, create or update the project's context documentation so future sessions don't need to re-scan:

### 10a. CLAUDE.md

Create or update `CLAUDE.md` with:

- One-liner project description
- Dependency map (every manifest with directory and install command)
- Build & run commands with working directories
- Key file paths
- Architecture rules

### 10b. architecture.md

Create or update `.claude/context/architecture.md` with the architecture findings from Steps 1-2, 4-5.

### 10c. api.md

Create or update `.claude/context/api.md` with all API endpoints found (or "No API" if none).

### 10d. database.md

Create or update `.claude/context/database.md` with all entities, relationships, and schemas (or "No database" if none).

### 10e. engineering.md

Create or update `.claude/policies/engineering.md` with coding standards and conventions observed.

Tell the user: "Context docs generated/updated. All future sessions will use these instead of scanning."

---

## Step 11: Setup & Run

Actively set up the project so the developer can start working immediately.

### 11a. Check Prerequisites

Run version checks for all required tools (determined from Steps 2 and 4). Report what's installed vs missing. If anything is missing, explain how to install it and wait for confirmation.

### 11b. Install Dependencies

For each dependency manifest found in Step 4, run the install command in the correct directory. These are declared deps — safe to install automatically.

### 11c. Set Up Database (if applicable)

Start a local database (e.g. via the project's Docker Compose), run migrations and seed data as described in the project. Only ever target local or dev databases — never production.

### 11d. Set Up Environment

Check for `.env.example` or similar. Explain which env vars need real values vs which work with defaults. Never open, print or edit an existing `.env` (or keys/credentials). If one is missing, copy `.env.example` to `.env` and tell the user which values they must fill in themselves.

### 11e. Start the Project

Start backend and frontend (as applicable) and verify they're running.

If any step fails, diagnose and help troubleshoot.

---

## Step 12: Introduce the Automation Tooling

Explain the `.claude/` folder:

**Agents** — invoke standalone for specific tasks:

- `analyzer`: Deep codebase analysis (structure, domain, risks, quality)
- `documenter`: Write READMEs, reports, changelogs, onboarding docs
- `code-reviewer`: Thorough code review (architecture, security, performance, critical domains)
- `tester`: Generate and run tests with edge cases
- `pr`: Generate PR titles and descriptions

**Commands** — full workflows:

- `/analyze-project` — deep analysis + context docs + setup
- `/development` — ticket → plan → code → tests → review → PR
- `/scaffold` — new project → working MVP
- `/tool-help` — summary of all agents, commands, skills, hooks, policies and settings

**Skills** — `context-docs`, `review-changes`, `write-tests`, `pr-description`

**Context docs** — pre-built references that eliminate re-scanning:

- `CLAUDE.md`, `architecture.md`, `api.md`, `database.md`, `engineering.md`

**Hooks** — `block-dangerous.sh` blocks destructive, secret-reading and production-targeting commands; `ask-new-package.sh` asks before any new dependency is added; `no-ai-attribution.sh` blocks AI attribution in commits, PRs and reviews

---

## Step 13: Present the Report

Present the full structured report from Step 9 to the user.

End with:

- "This analysis is saved in context docs. Future sessions skip scanning."
- Ask if they want to dive deeper into any specific area.
- Suggest next actions: `/development` to start working on tasks, or `/scaffold` for new projects.
