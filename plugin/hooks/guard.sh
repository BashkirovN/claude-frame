#!/usr/bin/env bash
# frame safety net — PreToolUse guard for Bash commands.
#
# Reads the hook JSON payload on stdin, inspects tool_input.command, and:
#   - DENIES commands that are destructive to git history, databases, or the filesystem
#   - escalates to ASK (explicit user approval prompt) for destructive-but-sometimes-legit ones
#   - allows everything else untouched
#
# Per-project extensions: .claude/frame.json →
#   { "guard": { "denyPatterns": ["<ERE>", ...], "askPatterns": ["<ERE>", ...] } }
# e.g. a production Supabase project ref as a denyPattern blocks any command that names it.
#
# Fail-open by design: if the payload can't be parsed, the command is allowed —
# the permissions.deny list in .claude/settings.json is the independent backstop.

set -uo pipefail

INPUT="$(cat)"

extract_command() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$INPUT" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null
  fi
}

CMD="$(extract_command)" || CMD=""
[ -z "$CMD" ] && exit 0

# Emit a PreToolUse decision. Reasons below are static strings — safe to inline in JSON.
decide() { # $1 = deny|ask, $2 = reason
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"⛔ frame safety net [%s]: %s Ask the user to run this manually if it is genuinely needed."}}\n' "$1" "$1" "$2"
  exit 0
}

matches() { printf '%s' "$CMD" | grep -Eiq "$1"; }

# ── Hard denies ──────────────────────────────────────────────────────────────
# Git history / remote destruction
matches 'git[[:space:]]+push[^|;&]*([[:space:]]--force([[:space:]]|$)|[[:space:]]-f([[:space:]]|$)|--force-with-lease)' \
  && decide deny "Force-pushing rewrites remote history."
matches 'git[[:space:]]+push[[:space:]][^|;&]*(--delete|[[:space:]]:[^[:space:]])' \
  && decide deny "This deletes a remote branch."
matches 'git[[:space:]]+reset[[:space:]][^|;&]*--hard' \
  && decide deny "git reset --hard discards local work irrecoverably."
matches 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f' \
  && decide deny "git clean -f deletes untracked files irrecoverably."
matches 'git[[:space:]]+branch[[:space:]]+(-D([[:space:]]|$)|--delete[[:space:]]+--force)' \
  && decide deny "Force-deleting a branch can discard unmerged commits."
matches 'git[[:space:]]+(filter-branch|filter-repo)' \
  && decide deny "History rewriting affects every collaborator."
matches 'gh[[:space:]]+repo[[:space:]]+delete|gh[[:space:]]+api[^|;&]*-X[[:space:]]+DELETE[^|;&]*/repos/' \
  && decide deny "This deletes a GitHub repository."

# Destructive SQL / database operations.
# Skip for pure git-commit commands (SQL words in a commit message are not SQL)
# unless the command also invokes a database tool.
if ! matches '^[[:space:]]*git[[:space:]]+commit' || matches 'psql|supabase|mysql|sqlite|prisma|drizzle'; then
matches '(^|[^a-zA-Z_])drop[[:space:]]+(table|database|schema|policy)' \
  && decide deny "DROP statements destroy schema objects and data."
matches '(^|[^a-zA-Z_])truncate([[:space:]]+table)?[[:space:]]+[a-zA-Z_"]' \
  && decide deny "TRUNCATE irreversibly empties a table."
if matches '(^|[^a-zA-Z_])delete[[:space:]]+from[[:space:]]' && ! matches '(^|[^a-zA-Z_])where[[:space:]]'; then
  decide deny "DELETE FROM without a WHERE clause empties the table."
fi
matches 'alter[[:space:]]+table[^;|&]*disable[[:space:]]+row[[:space:]]+level[[:space:]]+security' \
  && decide deny "Disabling RLS removes the database access-control layer."
matches 'supabase[[:space:]]+db[[:space:]]+reset[^|;&]*--linked' \
  && decide deny "This resets the LINKED (remote) database, not the local one."
matches '(prisma[[:space:]]+migrate[[:space:]]+reset|prisma[[:space:]]+db[[:space:]]+push[^|;&]*--force-reset)' \
  && decide deny "This drops and recreates the database."
fi

# Filesystem destruction (targeted at roots / globs / repo internals; other rm -rf → ask below)
matches 'rm[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-[a-zA-Z]*[rR][a-zA-Z]*[[:space:]]+("?/"?([[:space:]]|$)|~/?([[:space:]]|$)|\.([[:space:]]|$)|\*|[^[:space:]]*\.git(/|[[:space:]]|$))' \
  && decide deny "Recursive deletion of a root path, home, glob, or .git directory."

# ── Ask tier (forces an explicit approval prompt) ────────────────────────────
matches 'gh[[:space:]]+pr[[:space:]]+merge[^|;&]*--admin' \
  && decide ask "--admin bypasses branch protection and required reviews. Confirm the diff was verified and the user explicitly approved this merge."
matches 'supabase[[:space:]]+db[[:space:]]+push' \
  && decide ask "Pushes migrations to the remote database. In CI-deploy projects this must never be run manually."
matches 'rm[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-[a-zA-Z]*[rR]' \
  && decide ask "Recursive deletion — verify the target path is disposable."

# ── Project-specific patterns from .claude/frame.json ────────────────────────
FRAME_JSON="${CLAUDE_PROJECT_DIR:-.}/.claude/frame.json"
if [ -f "$FRAME_JSON" ]; then
  read_patterns() { # $1 = denyPatterns|askPatterns
    if command -v jq >/dev/null 2>&1; then
      jq -r ".guard.${1} // [] | .[]" "$FRAME_JSON" 2>/dev/null
    elif command -v python3 >/dev/null 2>&1; then
      python3 -c "import json; d=json.load(open('$FRAME_JSON')); print('\n'.join(d.get('guard',{}).get('$1',[])))" 2>/dev/null
    fi
  }
  while IFS= read -r pat; do
    [ -n "$pat" ] && matches "$pat" && decide deny "Matches a project-specific blocked pattern (.claude/frame.json)."
  done <<< "$(read_patterns denyPatterns)"
  while IFS= read -r pat; do
    [ -n "$pat" ] && matches "$pat" && decide ask "Matches a project-specific ask pattern (.claude/frame.json)."
  done <<< "$(read_patterns askPatterns)"
fi

exit 0
