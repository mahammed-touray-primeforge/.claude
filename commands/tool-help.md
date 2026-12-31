---
description: Summarize every Claude Code tool available here — agents, commands, skills, hooks, policies, context docs, MCP servers, built-in tools and the main settings — at project and user level.
argument-hint: [section: agents | commands | skills | hooks | policies | context | mcp | tools | settings]
allowed-tools: Read, Glob, Grep, Bash(ls *), Bash(jq *), Bash(test *)
---

# Tool Help

Produce a concise reference of everything configured for Claude Code in this environment. If `$ARGUMENTS` names a section, show only that section, in more detail.

This command is read-only: never edit files, and never open secrets (`.env*`, keys, credential files).

## Where to look

Check both scopes and label every item with where it comes from. When the same name exists in both, the **project** one wins.

| Scope | Root |
|-------|------|
| Project | `.claude/` in the project root (`$CLAUDE_PROJECT_DIR`), plus `CLAUDE.md` and `.mcp.json` at the root |
| User | `~/.claude/`, plus `~/.claude/CLAUDE.md` |

Read only the YAML frontmatter (`name`, `description`, `argument-hint`, `tools`) and the first heading of each file. Use Grep for `^(name|description|argument-hint|tools|allowed-tools):` instead of reading whole files.

## Sections

### 1. Agents — `agents/*.md`
Table: name · scope · what it does (from `description`) · tools it may use. Note how to use it: "ask for it by name, or @-mention it".

### 2. Commands — `commands/*.md`
Table: `/name` · scope · arguments (`argument-hint`) · what it does.

### 3. Skills — `skills/*/SKILL.md`
Table: name · scope · when it triggers (from `description`) · arguments.

### 4. Hooks
Read `hooks` in each `settings.json` and `settings.local.json`. For each entry: event (`PreToolUse`, …) · matcher · script. Then read the comment lines and `block` / `ask` messages in each script under `hooks/` and summarize in one line per rule what it blocks or asks about. Flag any hook whose script is missing or not executable (`test -x`), and say if `jq` is unavailable, since the hooks need it.

### 5. Policies & instructions
List `policies/*.md` and every `CLAUDE.md` (project root, `.claude/`, user). For each, give its `##` section headings and 3–5 of its most important rules. Note `@` imports that pull files in.

### 6. Context docs — `context/*.md`
For each: whether it is generated or still a stub ("Not generated yet"), and its section headings.

### 7. MCP servers
From `.mcp.json`, `mcpServers` in settings files, and `enabledMcpjsonServers` / `disabledMcpjsonServers`: name · scope · type (`stdio`/`http`/`sse`) · command or URL host. Never print env values, headers or tokens. Also list MCP servers whose tools are available to you in this session.

### 8. Built-in tools
List the tools you have in this session (Bash, Read, Edit, Write, Grep, Glob, Agent, WebSearch, …), one line each on what it is for. Group MCP tools by server rather than listing each one.

### 9. Main settings
From each `settings.json` / `settings.local.json`:
- `permissions.allow` — summarize by group (git read-only, builds/tests per ecosystem, file inspection) rather than listing every rule
- `permissions.deny` — list in full; these are the hard limits
- `permissions.defaultMode`, `model`, `env` variable **names** only, `statusLine`, `outputStyle`, and any other top-level keys
- Point out conflicts (a rule both allowed and denied, a hook in one scope overriding another)

## Output

- Start with a one-line count, e.g. "5 agents · 4 commands · 4 skills · 2 hooks · 1 policy · 3 context docs · 2 MCP servers".
- Then one `##` section per category above, using tables. Skip empty categories with one line ("No skills configured").
- End with **Quick start**: 3–5 bullets on the most useful entry points (e.g. `/development <ticket>`, `/analyze-project`, "review my changes").
