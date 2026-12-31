#!/usr/bin/env bash
# Install this Claude Code toolkit into a project or into your user config.
#
#   ./install.sh <project-dir>   -> <project-dir>/.claude/   (shared with the repo's team)
#   ./install.sh --user          -> ~/.claude/               (every project on this machine)
#
# Existing files are never overwritten unless --force is given; with --force they are
# backed up to <file>.bak first. settings.json is only written when none exists.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORCE=0
TARGET=""
MODE=""

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --user) MODE=user; TARGET="$HOME/.claude" ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) MODE=project; TARGET="$(cd "$arg" && pwd)/.claude" ;;
  esac
done
[ -z "$MODE" ] && { sed -n '2,9p' "$0"; exit 1; }
[ "$TARGET" = "$SRC" ] && { echo "Target is this toolkit itself; nothing to do."; exit 0; }
command -v jq >/dev/null 2>&1 || echo "WARNING: jq is not installed; the hooks need it (brew install jq)."

copy() { # copy <relative-path>
  local rel="$1" dst="$TARGET/$1"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ]; then
    cmp -s "$SRC/$rel" "$dst" && return 0
    if [ "$FORCE" -eq 0 ]; then echo "skip (exists): $dst"; return 0; fi
    cp "$dst" "$dst.bak"
  fi
  cp "$SRC/$rel" "$dst"
  echo "installed: $dst"
}

cd "$SRC"
for f in agents/*.md commands/*.md skills/*/SKILL.md hooks/*.sh policies/*.md; do copy "$f"; done
chmod +x "$TARGET"/hooks/*.sh

if [ "$MODE" = project ]; then
  for f in context/*.md; do copy "$f"; done
  copy settings.json
  GI="$(dirname "$TARGET")/.gitignore"
  for line in ".claude/settings.local.json" ".env" ".env.*" "!.env.example"; do
    grep -qxF -- "$line" "$GI" 2>/dev/null || echo "$line" >>"$GI"
  done
  echo "updated: $GI"
else
  # User-level hooks live in ~/.claude/hooks, not in the project.
  USER_SETTINGS="$TARGET/settings.json"
  RENDERED=$(sed 's#\\"\$CLAUDE_PROJECT_DIR\\"/\.claude/hooks/#\\"$HOME\\"/.claude/hooks/#g' settings.json)
  if [ -e "$USER_SETTINGS" ]; then
    echo "$RENDERED" >"$TARGET/settings.toolkit.json"
    echo "NOTE: $USER_SETTINGS already exists and was left alone."
    echo "      Merge the permissions and hooks from $TARGET/settings.toolkit.json into it."
  else
    echo "$RENDERED" >"$USER_SETTINGS"
    echo "installed: $USER_SETTINGS"
  fi
  # Make the engineering policy apply in every project.
  IMPORT="@~/.claude/policies/engineering.md"
  grep -qxF "$IMPORT" "$TARGET/CLAUDE.md" 2>/dev/null || printf '\n%s\n' "$IMPORT" >>"$TARGET/CLAUDE.md"
  echo "linked policy from: $TARGET/CLAUDE.md"
fi

echo "Done. Restart Claude Code (or run /hooks) to load the hooks."
