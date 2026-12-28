---
name: pr-description
description: Generate a pull request title and description for the current branch using the pr agent. Use when a change is ready to be proposed for review.
argument-hint: [repo path]
---

Prepare a PR for $ARGUMENTS (default: the current repo, or the repo with the current changes in a multi-repo workspace).

1. Find the base branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to `main` or `master`.
2. Collect `git log <base>..HEAD --oneline` and `git diff <base>...HEAD --stat`.
3. Delegate to the `pr` agent to write the title (`type(scope): description`) and the description. Neither may contain AI references (no `Co-Authored-By` AI trailers, "Generated with …" footers or AI links).
4. Show the result. Do not push or open the PR unless the user asks.
