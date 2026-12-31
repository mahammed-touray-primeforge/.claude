# Claude Code toolkit

A portable `.claude/` setup for Claude Code that works in any project, whatever its stack: agents, workflow commands, skills, safety hooks (including one that keeps AI attribution out of commits and PRs), an engineering policy and context-doc templates.

## Install

Requires `jq` for the hooks (`brew install jq`).

```bash
./install.sh /path/to/project   # into <project>/.claude/, shared with the repo
./install.sh --user             # into ~/.claude/, active in every project on this machine
./install.sh --force ...        # overwrite changed files (backups saved as *.bak)
```

- **Project install** copies everything, including the context-doc stubs and `settings.json`. It also adds `.claude/settings.local.json` and `.env*` to the project's `.gitignore`.
- **User install** rewrites the hook paths to `~/.claude/hooks/` and imports the engineering policy from `~/.claude/CLAUDE.md`. If you already have a `~/.claude/settings.json`, the installer leaves it alone and writes `settings.toolkit.json` for you to merge by hand.

Restart Claude Code (or run `/hooks`) after installing.

## Contents

| Path | What it is |
|------|-----------|
| `agents/` | `analyzer` (read-only analysis), `code-reviewer`, `tester`, `documenter`, `pr` |
| `commands/` | `/analyze-project`, `/development` (ticket → PR), `/scaffold` (idea → MVP), `/tool-help` (summary of all tooling) |
| `skills/` | `context-docs`, `review-changes`, `write-tests`, `pr-description` |
| `hooks/block-dangerous.sh` | Blocks: `rm -rf` on root/home/cwd, force push, `reset --hard`, `clean -f`, reading or staging secrets (`.env`, keys, keystores, credentials), anything aimed at production (clusters, AWS profiles, Spring profiles, DB hosts, or a kube context containing `prod`), `terraform apply`, DROP/TRUNCATE, `docker compose down -v`, `curl \| sh` |
| `hooks/ask-new-package.sh` | Asks before a new dependency is added, either with a package manager (npm, pnpm, yarn, pip, cargo, go, gem, dotnet, …) or by editing a manifest (`pom.xml`, `build.gradle*`, `package.json`, `requirements.txt`, `Cargo.toml`, `go.mod`, …) |
| `hooks/no-ai-attribution.sh` | Blocks commits, PR/issue text and reviews that contain AI attribution (`Co-Authored-By` AI trailers, "Generated with …" footers, AI vendor emails or links). Checks the command and any `-F`/`--body-file` file |
| `policies/engineering.md` | Coding, security, critical-domain (money/auth/OTP/ledger), environment and testing rules |
| `context/` | Stubs for `architecture.md`, `api.md`, `database.md`; `/analyze-project` or the `context-docs` skill fills them in |
| `settings.json` | Built-in commit/PR attribution turned off (`includeCoAuthoredBy`, `attribution`), a multi-stack allowlist (git read-only; builds and tests for Node, Maven/Gradle, .NET, Python, Go, Rust), a denylist for secrets, publishing, deploys and destructive commands, and hook registration |

## Customize per project

- Put project facts in the project's `CLAUDE.md`, and import the policy with `@.claude/policies/engineering.md`.
- Put personal overrides in `.claude/settings.local.json` (git-ignored).
- Add project-specific production names to `hooks/block-dangerous.sh` if they don't contain `prod`.

## Testing the hooks

```bash
echo '{"tool_name":"Bash","tool_input":{"command":"cat .env"}}' | hooks/block-dangerous.sh; echo "exit=$?"   # exit=2 (blocked)
echo '{"tool_name":"Bash","tool_input":{"command":"pnpm add zod"}}' | hooks/ask-new-package.sh              # prints an "ask" decision
```
