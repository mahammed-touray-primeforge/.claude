#!/usr/bin/env bash
# PreToolUse(Bash): block commits, PRs, issues and reviews that carry AI attribution
# (Co-Authored-By AI trailers, "Generated with ..." footers, AI vendor emails/links).
# Checks the command text plus any message/body files it passes (-F, --file, --body-file).
# Exit 0 = allow, exit 2 = block. Needs jq; without it the hook allows everything.
set -uo pipefail
command -v jq >/dev/null 2>&1 || exit 0

CMD=$(jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
[ -z "$CMD" ] && exit 0

# Only commands that write commit messages or GitHub/GitLab text.
grep -qE '(^|[;&|(]|\$\()[[:space:]]*(git[[:space:]]+(commit|tag|notes|merge)|gh[[:space:]]+(pr|issue|release|api)|glab[[:space:]]+(mr|issue))([[:space:]]|$)' <<<"$CMD" || exit 0

TEXT="$CMD"
# Append the contents of message/body files referenced by the command.
while read -r f; do
  f="${f%\"}"; f="${f#\"}"; f="${f%\'}"; f="${f#\'}"
  [ -n "$f" ] && [ "$f" != "-" ] && [ -f "$f" ] && TEXT+=$'\n'"$(cat -- "$f")"
done < <(grep -oE '(-F|--file|--body-file|--notes-file)[[:space:]=]+("[^"]+"|'"'"'[^'"'"']+'"'"'|[^[:space:]]+)' <<<"$CMD" | sed -E 's/^(-F|--file|--body-file|--notes-file)[[:space:]=]+//')

AI='claude|anthropic|chatgpt|openai|gpt-[0-9]|copilot|gemini|codeium|tabnine|\bai\b|llm'
PATTERNS="co-authored-by:.*($AI)|generated (with|by|using) .*($AI)|(written|created|authored|assisted|produced) (with|by|using) .*($AI)|\bai[- ](generated|assisted|written)\b|🤖|noreply@anthropic\.com|claude\.(ai|com)/|anthropic\.com"

if MATCH=$(grep -ioE -- "$PATTERNS" <<<"$TEXT" | head -1) && [ -n "$MATCH" ]; then
  echo "BLOCKED: AI attribution found (\"$MATCH\"). Commit messages, PR/issue text and reviews must contain no AI references: remove Co-Authored-By AI trailers, 'Generated with ...' footers and AI links, then retry." >&2
  exit 2
fi
exit 0
