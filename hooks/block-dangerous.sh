#!/usr/bin/env bash
# PreToolUse(Bash): block destructive, secret-leaking and production-touching commands.
# Exit 0 = allow, exit 2 = block (stderr is shown to Claude). Fails open on parse errors.
set -uo pipefail

INPUT=$(cat)

if command -v jq >/dev/null 2>&1; then
  CMD=$(jq -r '.tool_input.command // empty' <<<"$INPUT" 2>/dev/null) || exit 0
elif [[ "$INPUT" =~ \"command\"[[:space:]]*:[[:space:]]*\"(([^\"\\]|\\.)*)\" ]]; then
  CMD="${BASH_REMATCH[1]}"
else
  exit 0
fi
[ -z "${CMD:-}" ] && exit 0

block() { echo "BLOCKED: $*" >&2; exit 2; }
has() { grep -qiE -- "$1" <<<"$CMD"; }

# Start of a command: line start or after ; & | ( or a subshell/backtick.
S='(^|[;&|(`]|\$\()[[:space:]]*'

# --- Destructive filesystem ---
RM_RF='(^|[;&|[:space:]])rm[[:space:]]+(-[a-zA-Z-]+[[:space:]]+)*(-[a-zA-Z]*([rR][a-zA-Z]*f|f[a-zA-Z]*[rR])|-[rR][[:space:]]+-f|-f[[:space:]]+-[rR]|--recursive|--force)'
RM_TARGET='[[:space:]]("|'"'"')?(/|~|\*|\.|\.\.|\$HOME|\$\{HOME\})("|'"'"')?/?\*?([[:space:];&|]|$)'
if has "$RM_RF" && has "$RM_TARGET"; then
  block "Recursive force rm on root, home, cwd or a bare glob."
fi

# --- Git history / working tree ---
has 'git[[:space:]]+push([[:space:]].*)?[[:space:]](--force([[:space:]]|$)|-f([[:space:]]|$)|\+[^[:space:]]+)' \
  && block "Force push. Use --force-with-lease, and only with user approval."
has 'git[[:space:]]+reset[[:space:]]+(.*[[:space:]])?--hard' \
  && block "git reset --hard discards work. Get user approval first."
has 'git[[:space:]]+clean[[:space:]]+(.*[[:space:]])?-[a-zA-Z]*f' \
  && block "git clean -f deletes untracked files. Get user approval first."

# --- Secrets: never read, print, copy or stage key/keystore/.env files ---
# .env.example / .sample / .template / .dist and *.example.yaml are safe templates.
SAFE_STRIPPED=$(sed -E 's/\.env\.(example|sample|template|dist)//g; s/[A-Za-z0-9._-]+\.example\.ya?ml//g' <<<"$CMD")
SECRET_FILE='(\.pem|\.key|\.p12|\.pfx|\.jks|\.keystore|keystore\.properties|\.secret\.ya?ml|(^|[/[:space:]"'"'"'=])\.env(\.[A-Za-z0-9_-]+)?|\.aws/credentials|\.kube/config|id_(rsa|ed25519|ecdsa))(["'"'"'[:space:];|&)]|$)'
SECRET_READER="${S}(sudo[[:space:]]+)?(cat|less|more|head|tail|bat|nl|tac|grep|egrep|rg|ag|awk|sed|cut|sort|strings|xxd|hexdump|od|base64|openssl|keytool|source|\\.|cp|mv|scp|rsync|curl|wget|python3?|node|ruby|perl|jq|yq|vi|vim|nano|code|open|pbcopy|git[[:space:]]+(add|show|diff|grep|blame|log[[:space:]].*-p))([[:space:]]|$)"
if grep -qiE -- "$SECRET_FILE" <<<"$SAFE_STRIPPED" && grep -qiE -- "$SECRET_READER" <<<"$SAFE_STRIPPED"; then
  block "Command reads, copies or stages a secret file (key, keystore, .env, kube/aws credentials). Ask the user to handle it."
fi
has "${S}(printenv|env)[[:space:]]*($|[;&|])" \
  && block "Dumping the environment can leak secrets. Print only the specific non-secret variable you need."

# --- Production: EKS cluster, AWS prod profiles, prod databases ---
has '(cluster|context)/[A-Za-z0-9_.-]*prod|--(name|cluster)[[:space:]=]+[^[:space:]]*prod' \
  && block "References a production cluster. Never run anything against production."
has '(AWS_PROFILE=|--profile[[:space:]=]+)[^[:space:]]*prod' \
  && block "Uses a production AWS profile. Never run anything against production."
has '(SPRING_PROFILES_ACTIVE=|spring\.profiles\.active=|-Dspring-boot\.run\.profiles=|--spring\.profiles\.active=)[^[:space:]]*prod' \
  && block "Runs a service with the production Spring profile."
has '(DATABASE_URL|MONGO(DB)?_URI|SPRING_DATASOURCE_URL|SPRING_DATA_MONGODB_URI|JDBC_URL)=[^[:space:]]*prod' \
  && block "Points at a production database."
if has "${S}(psql|mysql|mongosh|mongo|redis-cli|pg_dump|pg_restore|mysqldump|mongodump|mongorestore|mongoexport|mongoimport)([[:space:]]|$)" \
   && has '(-h|--host)[[:space:]=]*[^[:space:]]*prod|://[^[:space:]]*prod'; then
  block "Database client pointed at a production host."
fi

# kubectl / helm with no explicit context act on the current context: check it.
if has "${S}(kubectl|helm|k9s|kustomize[[:space:]]+build.*\|[[:space:]]*kubectl)([[:space:]]|$)"; then
  has '(--context|--kube-context)[[:space:]=]+[^[:space:]]*prod' \
    && block "kubectl/helm targeting a production context."
  if ! has '(--context|--kube-context)[[:space:]=]' && command -v kubectl >/dev/null 2>&1; then
    CTX=$(kubectl config current-context 2>/dev/null || true)
    if grep -qi 'prod' <<<"$CTX"; then
      block "Current kube context is '$CTX' (production). Switch to a dev context first; never run against production."
    fi
  fi
fi
has "${S}aws[[:space:]]+eks[[:space:]]+update-kubeconfig.*prod" \
  && block "Would add/switch to a production kube context."
has "${S}(terraform|tofu)[[:space:]]+(apply|destroy|import|state[[:space:]]+(rm|mv|push))" \
  && block "Terraform state-changing command requires the user to run it."

# --- Destructive SQL ---
has '(DROP[[:space:]]+(DATABASE|TABLE|SCHEMA|COLLECTION)|TRUNCATE[[:space:]]+(TABLE[[:space:]]+)?[A-Za-z_"`]|\.drop(Database)?\(\)|dropDatabase\(\))' \
  && block "DROP/TRUNCATE requires user approval."

# --- Docker destructive (local volumes often hold database data) ---
has 'docker[[:space:]]+(system[[:space:]]+prune|volume[[:space:]]+(rm|prune)|rm[[:space:]]+(.*[[:space:]])?-[a-zA-Z]*f|rmi[[:space:]]+(.*[[:space:]])?-[a-zA-Z]*f)' \
  && block "Destructive Docker operation requires user approval."
has 'docker([[:space:]]+|-)compose[[:space:]]+(.*[[:space:]])?down[[:space:]]+(.*[[:space:]])?(-v|--volumes)([[:space:]]|$)' \
  && block "docker compose down -v deletes volumes (local DB data). Get user approval first."

# --- Remote code execution ---
has '(curl|wget)[[:space:]].*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh([[:space:]]|$)' \
  && block "Piping a download to a shell. Download and review first."

exit 0
