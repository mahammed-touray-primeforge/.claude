#!/usr/bin/env bash
# PreToolUse(Bash|Edit|Write|MultiEdit): ask the user before adding a NEW dependency.
# Installing already-declared deps passes. Needs jq; without it the hook allows everything.
set -uo pipefail
command -v jq >/dev/null 2>&1 || exit 0

INPUT=$(cat)
TOOL=$(jq -r '.tool_name // empty' <<<"$INPUT" 2>/dev/null) || exit 0

ask() {
  jq -nc --arg r "$1" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}'
  exit 0
}
REASON="Adds a new dependency. Policy requires explicit approval: explain why it is needed and what alternatives exist."

# --- Package-manager commands ---
if [ "$TOOL" = "Bash" ]; then
  CMD=$(jq -r '.tool_input.command // empty' <<<"$INPUT")
  [ -z "$CMD" ] && exit 0
  S='(^|[;&|(]|\$\()[[:space:]]*'
  ARGS='([[:space:]]+[^;&|[:space:]]+)*'
  PKG='[[:space:]]+[^-;&|[:space:]]'
  NEW_PKG="${S}(npm${ARGS}[[:space:]]+(install|i|add)([[:space:]]+-[^[:space:]]+)*${PKG}|pnpm${ARGS}[[:space:]]+(add|install([[:space:]]+-[^[:space:]]+)*${PKG})|(yarn|bun)${ARGS}[[:space:]]+add[[:space:]]|npx[[:space:]]+expo[[:space:]]+install${PKG}|go[[:space:]]+get[[:space:]]|cargo[[:space:]]+add[[:space:]]|poetry[[:space:]]+add[[:space:]]|uv[[:space:]]+add[[:space:]]|gem[[:space:]]+install[[:space:]]|bundle[[:space:]]+add[[:space:]]|composer[[:space:]]+require[[:space:]]|dotnet[[:space:]]+add[[:space:]].*package[[:space:]]|brew[[:space:]]+install[[:space:]]|mvn[[:space:]]+.*dependency:get)"
  PIP="${S}(python3?[[:space:]]+-m[[:space:]]+)?pip3?[[:space:]]+install[[:space:]]"
  if grep -qE -- "$NEW_PKG" <<<"$CMD" \
     || { grep -qE -- "$PIP" <<<"$CMD" && ! grep -qE '[[:space:]](-r|--requirement|-e|--editable)[[:space:]]' <<<"$CMD"; }; then
    ask "$REASON"
  fi
  exit 0
fi

# --- Direct edits to dependency manifests ---
FILE=$(jq -r '.tool_input.file_path // empty' <<<"$INPUT")
case "$(basename -- "${FILE:-}")" in
  pom.xml|build.gradle|build.gradle.kts|libs.versions.toml|package.json|requirements*.txt|pyproject.toml|Cargo.toml|go.mod|Gemfile|composer.json|*.csproj|Directory.Packages.props) ;;
  *) exit 0 ;;
esac

# Lines that declare a dependency: Maven, Gradle, version catalogs, package.json, pip, Cargo, Go, Ruby, .NET, Composer.
DEP_LINE='<artifactId>|(^|[[:space:]])(implementation|api|compileOnly|runtimeOnly|testImplementation|testRuntimeOnly|androidTestImplementation|kapt|ksp|annotationProcessor|classpath)[[:space:]]*[("'"'"']|^[[:space:]]*[A-Za-z0-9_.-]+[[:space:]]*=[[:space:]]*\{[^}]*(module|group)[[:space:]]*=|^[[:space:]]*"[@A-Za-z0-9][^"]*"[[:space:]]*:[[:space:]]*"([~^<>=]*[0-9*]|workspace:|npm:|file:|link:|git|https?:|latest)|^[[:space:]]*[A-Za-z0-9_.-]+[[:space:]]*(==|>=|~=|<=|!=|$)|<PackageReference|<PackageVersion|^[[:space:]]*gem[[:space:]]|^[[:space:]]*require[[:space:]]+[^ (]|^[[:space:]]+[a-z0-9.-]+/[^[:space:]]+[[:space:]]+v[0-9]|^[[:space:]]*[A-Za-z0-9_-]+[[:space:]]*=[[:space:]]*("[~^<>=]*[0-9*]|\{[^}]*version)'
count() { grep -cE -- "$DEP_LINE" || true; }

case "$TOOL" in
  Edit)
    OLD=$(jq -r '.tool_input.old_string // ""' <<<"$INPUT" | count)
    NEW=$(jq -r '.tool_input.new_string // ""' <<<"$INPUT" | count) ;;
  MultiEdit)
    OLD=$(jq -r '[.tool_input.edits[]?.old_string] | join("\n")' <<<"$INPUT" | count)
    NEW=$(jq -r '[.tool_input.edits[]?.new_string] | join("\n")' <<<"$INPUT" | count) ;;
  Write)
    OLD=$( [ -f "$FILE" ] && count <"$FILE" || echo 0 )
    NEW=$(jq -r '.tool_input.content // ""' <<<"$INPUT" | count) ;;
  *) exit 0 ;;
esac

[ "${NEW:-0}" -gt "${OLD:-0}" ] && ask "$REASON (edit to $(basename -- "$FILE") adds dependency declarations)"
exit 0
