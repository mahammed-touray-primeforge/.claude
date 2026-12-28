---
name: context-docs
description: Load, bootstrap or refresh the project context docs in .claude/context/ (architecture, api, database). Use at the start of a task when you need the stack, services, endpoints or data model, and after a change that makes those docs stale.
---

# Context docs

The context docs are the map of the project. Read them instead of scanning source code.

| File | Holds |
|------|-------|
| `CLAUDE.md` | Project overview, dependency map, build/run/test commands, key paths, rules |
| `.claude/context/architecture.md` | Tech stack, structure, services, ports, data flow, deployment |
| `.claude/context/api.md` | Endpoints grouped by service or feature |
| `.claude/context/database.md` | Schemas, entities, relationships |
| `.claude/policies/engineering.md` | Coding standards |

## Read
1. Read only the sections relevant to the task (in a multi-repo workspace, the sections for the repos it touches).
2. Open specific source files only for details the docs do not cover.

## Bootstrap (a doc is missing or still says "Not generated yet")
1. Scan only what the task touches. Use the `analyzer` agent for anything larger than one service or module.
2. Fill in the matching sections. In a multi-repo workspace, use one `## <repo>` heading per repo and keep other sections intact.
3. Never copy secrets, credentials or values from `.env` files into the docs.
4. Tell the user which docs and sections were generated.

## Refresh
After a change that adds or alters services, endpoints, entities or run commands, update the affected section in the same task.
