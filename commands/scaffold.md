---
description: Scaffold a brand-new project from an idea to a working MVP with the .claude automation framework.
argument-hint: <what you want to build>
---

# Scaffold a New Project

You are helping a user create a brand new project from scratch. Your job is to understand what they want to build, choose the right tools, scaffold everything, wire up the automation framework, and leave them with a ready-to-develop codebase.

IMPORTANT — DEPENDENCY RULES:

- You MAY install packages that the user has explicitly approved as part of the tech stack selection (Step 3).
- You MUST ask for approval before adding any package beyond the agreed stack.
- Always explain why a dependency is needed before installing it.

IMPORTANT — AUTO-APPROVAL RULE:

- Once the user approves the MVP feature list in Step 2, ALL feature builds in Step 7 proceed autonomously.
- Do NOT ask for per-feature confirmation. Build all approved features, reporting a brief summary after each one.

## Input

The user will describe what they want to build. It may be vague ("a todo app") or detailed ("a SaaS platform with Next.js frontend, FastAPI backend, and PostgreSQL"). Use what they give you and ask clarifying questions as needed.

$ARGUMENTS

---

## Step 1: Understand the Project

Interview the user to understand:

- **What** are they building? (app type: web, mobile, API, CLI, library, full-stack, etc.)
- **Who** is it for? (target users or audience)
- **Core features** — what are the 3-5 must-have capabilities for an MVP?
- **Scale expectations** — personal project, startup MVP, enterprise?
- **Constraints** — any tech preferences, platform requirements, or must-use tools?

Summarize your understanding back to the user and get confirmation before proceeding.

---

## Step 2: Define MVP Scope

⚠️ IMPORTANT: Keep the scope SMALL. An MVP is the smallest thing that proves the idea works.

Based on the user's description, define:

- **Core Features (3-5 max)**: The absolute must-haves for a working MVP. If it's more than 5, push back and help the user prioritize.
- **Non-goals**: Explicitly list what is OUT of scope. This prevents scope creep during the build.
- **Success criteria**: How will you know the MVP works? (e.g., "user can sign up, create a plan, and see it on the dashboard")

Present the scope to the user:

```
MVP Scope:
✅ Core Features:
  1. [Feature 1 — brief description]
  2. [Feature 2 — brief description]
  3. [Feature 3 — brief description]

❌ Non-goals (out of scope):
  - [Thing 1]
  - [Thing 2]

🎯 Done when:
  - [Success criteria]
```

Wait for the user to approve the feature list. Once approved, all feature builds in Step 7 are auto-approved — no further confirmation needed per feature.

---

## Step 3: Recommend & Agree on Tech Stack

Based on the project requirements, recommend a tech stack. For each technology, explain:

- What it does in the system
- Why it's a good fit for this project
- Alternatives that were considered

Cover all layers that apply:

- **Language(s)** and version
- **Frontend framework** (if applicable)
- **Backend framework** (if applicable)
- **Database** (if applicable)
- **ORM / data access** (if applicable)
- **Auth approach** (if applicable)
- **UI library / styling** (if applicable)
- **Package manager / build tools**
- **Testing framework(s)**
- **Deployment target** (if known)
- **Infrastructure** (Docker, cloud services, etc.)

Present the full stack to the user and wait for approval. Adjust if they have preferences.

---

## Step 4: Check Prerequisites

Based on the agreed tech stack, check which tools are installed:

- Run version checks ONLY for the tools this stack requires
- Report what's installed vs what's missing
- For anything missing, explain how to install it and wait for the user to confirm before continuing

Do NOT proceed until all required tools are available.

---

## Step 5: Scaffold the Project

Create the project structure using the ecosystem's standard scaffolding tools when available (e.g., `npx create-next-app`, `dotnet new webapi`, `django-admin startproject`, `cargo init`, `go mod init`, etc.).

If no scaffolding tool exists, create the folder structure and boilerplate manually.

### 5a. Initialize the project

- Run the scaffolding command or create the root structure
- Initialize git: `git init` (if not already a repo)
- Create `.gitignore` with appropriate entries for the tech stack

### 5b. Create the folder structure

Organize the project with clear separation of concerns. Follow conventions for the chosen ecosystem:

- Entry points
- Feature/module/route folders
- Shared/common utilities
- Config files
- Test directories

### 5c. Install core dependencies

Install the agreed-upon packages. Group installs logically:

1. Framework / runtime dependencies
2. UI / styling libraries
3. Database / ORM packages
4. Auth packages
5. Dev dependencies (linting, testing, formatting)

Run the install command in the correct directory for each manifest.

### 5d. Create boilerplate files

Set up the minimum viable code so the project runs:

- Entry point / main file
- Basic configuration (database connection, env vars, etc.)
- A health check or hello-world route/page to verify the app starts
- Environment file template (`.env.example`) with placeholder values
- README.md with project name and basic description

### 5e. Verify the project runs

- Run the build command — fix any errors
- Start the dev server — confirm it launches without crashing
- If there's a health endpoint or landing page, verify it responds

### 5f. Set up Git hooks

Install Git hooks to enforce code quality automatically. Choose the right tool for the ecosystem:

**Node.js projects** — use Husky + lint-staged:

```bash
npx husky init
npm pkg set scripts.prepare="husky"
```

Create `.husky/pre-commit`:

```bash
npx lint-staged
```

Create `.lintstagedrc` (adjust commands to the project's linter/formatter):

```json
{
  "*.{js,ts,jsx,tsx}": ["eslint --fix", "prettier --write"],
  "*.{json,md,css}": ["prettier --write"]
}
```

**Python projects** — use pre-commit framework:

```bash
pip install pre-commit
pre-commit install
```

Create `.pre-commit-config.yaml` with hooks for the project's linter/formatter (ruff, black, flake8, mypy, etc.).

**.NET projects** — use a shell-based pre-commit hook:
Create `.git/hooks/pre-commit`:

```bash
#!/bin/sh
dotnet format --verify-no-changes || { echo "Run 'dotnet format' to fix."; exit 1; }
```

**Other ecosystems** — create `.git/hooks/pre-commit` with the appropriate lint/format commands.

**All projects** — add a `commit-msg` hook to enforce conventional commits:
Create `.husky/commit-msg` (or `.git/hooks/commit-msg`):

```bash
#!/bin/sh
commit_regex='^(feat|fix|docs|style|refactor|test|chore|build|ci|perf|revert)(\(.+\))?: .{1,72}'
if ! echo "$1" | head -1 | grep -qE "$commit_regex"; then
  echo "Invalid commit message format. Use: type(scope): description"
  echo "Types: feat, fix, docs, style, refactor, test, chore, build, ci, perf, revert"
  exit 1
fi
```

Verify hooks work by making a test commit.

---

## Step 6: Set Up the Automation Framework

Create the `.claude/` folder with all automation files.

### 6a. Create directory structure

```
.claude/
  agents/
    code-reviewer.md
    tester.md
    analyzer.md
    documenter.md
    pr.md
  commands/
    analyze-project.md
    development.md
    scaffold.md
    tool-help.md
  context/
    architecture.md
    api.md
    database.md
  policies/
    engineering.md
  hooks/
    block-dangerous.sh
    ask-new-package.sh
    no-ai-attribution.sh
  skills/
    context-docs/SKILL.md
    review-changes/SKILL.md
    write-tests/SKILL.md
    pr-description/SKILL.md
  settings.json
```

### 6b. Copy the generic agent files

Create each agent file with the generic agent prompts (context-doc-first approach, no project-specific hardcoding). Include all 5 agents: analyzer, code-reviewer, tester, documenter, pr.

### 6c. Copy the generic command files

Create all 4 commands: `analyze-project.md` (deep analysis + onboarding), `development.md` (ticket-to-PR), `scaffold.md` (this workflow) and `tool-help.md` (summary of all tooling), plus the 4 skills listed above. If this toolkit's repo is available locally, run its `install.sh <project-dir>` instead of writing files by hand.

### 6d. Create the hooks folder

Copy the safety hook scripts (they need `jq`):

| Hook | Event | What it does |
|------|-------|--------------|
| `block-dangerous.sh` | `PreToolUse(Bash)` | Blocks rm -rf on root/home/cwd, force push, hard reset, reading secrets, production clusters/DBs/profiles, DROP/TRUNCATE, curl pipe to shell |
| `no-ai-attribution.sh` | `PreToolUse(Bash)` | Blocks commits, PRs, issues and reviews that contain AI attribution |
| `ask-new-package.sh` | `PreToolUse(Bash, Edit, Write, MultiEdit)` | Asks before installing a new package or adding a dependency to a manifest |

Make hook executable:

```bash
chmod +x .claude/hooks/*.sh
```

### 6e. Create settings.json

Configure permissions based on the tech stack:

- Allow: read, edit, git status/diff/log, version checks, declared dependency installs, build/test/run commands
- Deny: adding new packages without approval, destructive operations (rm -rf, force push, hard reset, drop database)

Turn off Claude Code's built-in commit/PR attribution with `"includeCoAuthoredBy": false` and `"attribution": {"commit": "", "pr": ""}`, and register the hooks (use `$CLAUDE_PROJECT_DIR` so they resolve from any working directory):

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-dangerous.sh" },
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/ask-new-package.sh" },
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/no-ai-attribution.sh" }
        ]
      },
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/ask-new-package.sh" }]
      }
    ]
  }
}
```

Add `.claude/settings.local.json` and `.env` to the project's `.gitignore`.

---

## Step 7: Build Core Features

Now build the 3-5 features defined in the MVP scope (Step 2). The user already approved this list — proceed autonomously.

**For each feature, loop through:**

### 7a. Plan

- Break the feature into implementation steps
- Identify: models/entities, API endpoints, UI screens, routing changes
- Note dependencies on other features (build in the right order)

### 7b. Implement

- Write clean, minimal code following the project patterns established in Step 5
- Database layer first (if needed), then backend API, then frontend
- Handle loading, error, and empty states in UI
- Follow the coding standards from engineering.md

### 7c. Lightweight test (use @tester agent)

- Critical path tests only — no over-testing at MVP stage
- Verify the feature works end-to-end
- Test the most important error case

### 7d. Brief summary

After each feature, output:

```
✅ Feature N: [name]
   - Files created: [list]
   - Files modified: [list]
   - What works: [brief description]
```

Then move to the next feature. Do NOT wait for user confirmation between features.

---

## Step 8: Basic Testing (use @tester agent)

After all features are built, run a holistic test pass:

- Run the project's test command — fix any failures
- Verify the build still succeeds
- Test each critical user path end-to-end:
  1. Can the main user journey complete? (e.g., sign up → create → view)
  2. Do error states display correctly?
  3. Does the app start and respond to requests?
- Note: critical paths only. This is an MVP — no exhaustive test suite.

---

## Step 9: Deployment Setup

Set up the basics for deploying the MVP:

### 9a. Environment config

- Create a production `.env.example` with all required variables
- Document which values need real credentials vs defaults

### 9b. Basic CI/CD (if appropriate for the project)

Create a GitHub Actions workflow (`.github/workflows/ci.yml`) or equivalent:

- Install dependencies
- Run linter
- Run tests
- Build the project
- Do NOT deploy automatically — just verify the build passes

### 9c. Hosting recommendation

Based on the tech stack, recommend a hosting option:

- **Static sites**: Vercel, Netlify, GitHub Pages
- **Full-stack web**: Railway, Render, Fly.io
- **Mobile**: Expo EAS, App Store / Play Store
- **Backend API**: Railway, Render, Fly.io, AWS Lambda
- **Database**: Supabase, Neon, PlanetScale, Railway

Explain the recommendation briefly. Do NOT set up hosting — just recommend.

---

## Step 10: Generate Context Documentation

Since you just built the entire MVP, you know everything about the project. Generate all context docs immediately.

### 10a. Generate CLAUDE.md

Create `CLAUDE.md` in the project root with:

- One-liner project description
- Dependency map (every manifest with directory and install command)
- Build & run commands with correct working directories
- Key file paths (entry points, config, database, API client, etc.)
- Architecture rules and patterns chosen

### 10b. Generate architecture.md

Write `.claude/context/architecture.md` covering:

- Full tech stack with purpose of each technology
- Project folder structure with descriptions
- Backend architecture (patterns, layers, error handling)
- Frontend architecture (state management, routing, components)
- Data flow (trace a request end-to-end)
- Environment / config approach
- Deployment setup (if decided)

### 10c. Generate api.md

If the project has API endpoints:

- Document the initial endpoints (at minimum the health check)
- Note the pattern for adding new endpoints
- Describe auth approach (even if not yet implemented)

If no API, write: "No API — this project does not have a backend API."

### 10d. Generate database.md

If the project uses a database:

- Document any initial entities/tables
- Describe the schema pattern and migration approach
- Note the ORM and connection setup

If no database, write: "No database — this project does not use a database."

### 10e. Generate engineering.md

Write `.claude/policies/engineering.md` with coding standards for the chosen stack:

- Language conventions and style
- Backend patterns and rules
- Frontend patterns and rules
- Security practices
- Testing expectations
- Code review checklist

---

## Step 11: Initial Git Commit

Stage and show the user what will be committed:

```bash
git add -A
git status
```

Before committing, confirm no secrets are staged (`.env`, keys, keystores, credential files); unstage them and add them to `.gitignore` if they are.

Present the file list and ask the user if they want to make the initial commit:

```bash
git commit -m "feat: initial MVP with automation framework"
```

The commit message must contain no AI references (no `Co-Authored-By` AI trailers or "Generated with …" footers). Do NOT push — let the user decide when and where to push.

---

## Step 12: Summary & Next Steps

Present a clear summary:

**1. MVP Definition:**

- Project name and description
- Core features built (list all 3-5)
- Non-goals (what was explicitly excluded)

**2. Architecture:**

- Tech stack chosen (with brief rationale)
- Folder structure overview
- Key architectural patterns

**3. Tech Stack:**

- Every technology with version and purpose

**4. Project Structure:**

- Key directories and what they contain
- Entry points

**5. Setup Instructions:**

- Build command
- Start command (backend and/or frontend)
- Test command
- How to verify it's working

**6. Next Steps:**

- Features to add after MVP (from the non-goals list)
- How to use the automation:
  - `/analyze-project` — deep codebase analysis + onboarding
  - `/development` — ticket-to-PR workflow
  - `/tool-help` — summary of every agent, command, skill, hook, policy and setting
- Remind them: context docs are generated — all future sessions will be token-efficient

**How to add a remote:**

```bash
git remote add origin <repo-url>
git push -u origin main
```

Ask if the user wants to start building their first feature.
