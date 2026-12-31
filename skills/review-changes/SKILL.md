---
name: review-changes
description: Review the current uncommitted or branch changes with the code-reviewer agent against the engineering policy. Use after implementing a change, before committing or opening a PR.
argument-hint: [repo path or file]
---

Review the changes in $ARGUMENTS (default: the current repo; in a multi-repo workspace, every repo with uncommitted changes).

1. For each git repo in scope, find its base branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to `main` or `master`.
2. Collect `git status`, `git diff`, and `git diff <base>...HEAD` if on a feature branch.
3. Delegate the review to the `code-reviewer` agent, passing the repo path and the diff.
4. Report findings (with no AI signatures or attribution in the review text) grouped by severity (🔴 Critical, 🟡 Warning, 🟢 Info) with `file:line` references.
5. Offer to fix the Critical and Warning findings; do not change code until the user agrees.
