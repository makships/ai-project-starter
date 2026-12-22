#!/usr/bin/env bash
# Feeds JSON to each hook and checks exit codes. Fake keys are built at runtime.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
H="$ROOT/hooks"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/starter-hooks.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
FAILS=0

# --- helpers ---
payload_write() { python3 -c 'import json,sys; print(json.dumps({"tool_name":"Write","tool_input":{"file_path":"a.txt","content":sys.argv[1]}}))' "$1"; }
payload_edit() { python3 -c 'import json,sys; print(json.dumps({"tool_name":"Edit","tool_input":{"file_path":"a.txt","old_string":"x","new_string":sys.argv[1]}}))' "$1"; }
payload_multi() { python3 -c 'import json,sys; print(json.dumps({"tool_name":"MultiEdit","tool_input":{"file_path":"a.txt","edits":[{"old_string":"x","new_string":"ok"},{"old_string":"y","new_string":sys.argv[1]}]}}))' "$1"; }
payload_bash() { python3 -c 'import json,sys; print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]},"cwd":sys.argv[2]}))' "$1" "${2:-.}"; }

# run_hook <hook.py> <payload> [ENV=VAL ...]; sets CODE and ERR
run_hook() {
  local hook="$1" payload="$2"; shift 2
  ERR="$(printf '%s' "$payload" | env "$@" python3 "$H/$hook" 2>&1 >/dev/null)"
  CODE=$?
}
# expect <name> <want-code> <hook> <payload> [ENV=VAL ...]
expect() {
  local name="$1" want="$2" hook="$3" payload="$4"; shift 4
  run_hook "$hook" "$payload" "$@"
  if [ "$CODE" = "$want" ]; then echo "PASS $name"; else echo "FAIL $name (exit $CODE, wanted $want)"; FAILS=$((FAILS+1)); fi
}

# --- fake secrets, joined at runtime ---
TAIL="Q7vK2mZp9RtLx4NwB8cYd3Fh"
SK="$(printf '%s%s' "sk-" "$TAIL")"
GH="$(printf '%s%s' "ghp_" "${TAIL}Q7vK2mZp9RtLx4")"
GHPAT="$(printf '%s%s' "github_pat_" "${TAIL}Q7vK2mZp9RtLx4")"
AWS="$(printf '%s%s' "AKI""A" "Q7VK2MZP9RTLX4NW")"
SLACK="$(printf '%s%s' "xox""b-" "1234567890-Q7vK2mZp9R")"
GOOG="$(printf '%s%s' "AIz""a" "Q7vK2mZp9RtLx4NwB8cYd3Fh_Q7vK2mZp9R")"
PEMH="$(printf '%s%s%s' "-----" "BEGIN RSA PRIV" "ATE KEY-----")"
ASSIGNED="API_""KEY = \"$TAIL\""

# --- secret_guard: block cases ---
expect "secret: sk- token in Write blocks" 2 secret_guard.py "$(payload_write "k = $SK")"
expect "secret: sk- token in Bash blocks" 2 secret_guard.py "$(payload_bash "curl -H 'Authorization: Bearer $SK' x" .)"
expect "secret: GitHub ghp_ token blocks" 2 secret_guard.py "$(payload_write "$GH")"
expect "secret: GitHub github_pat_ token blocks" 2 secret_guard.py "$(payload_write "$GHPAT")"
expect "secret: AWS access key id blocks" 2 secret_guard.py "$(payload_write "id=$AWS")"
expect "secret: Slack token blocks" 2 secret_guard.py "$(payload_write "$SLACK")"
expect "secret: Google API key blocks" 2 secret_guard.py "$(payload_write "$GOOG")"
expect "secret: PEM header blocks" 2 secret_guard.py "$(payload_write "$PEMH")"
expect "secret: quoted KEY assignment blocks" 2 secret_guard.py "$(payload_write "$ASSIGNED")"
expect "secret: Edit new_string blocks" 2 secret_guard.py "$(payload_edit "$SK")"
expect "secret: MultiEdit second edit blocks" 2 secret_guard.py "$(payload_multi "$SK")"
# message never echoes the value
run_hook secret_guard.py "$(payload_write "$SK")"
case "$ERR" in *"$TAIL"*) echo "FAIL secret: message echoes the value"; FAILS=$((FAILS+1));; *) echo "PASS secret: message does not echo the value";; esac
case "$ERR" in *secrets*) echo "PASS secret: message points to the secrets skill";; *) echo "FAIL secret: message lacks pointer"; FAILS=$((FAILS+1));; esac

# --- secret_guard: allow cases ---
expect "secret: placeholder 'your' allowed" 0 secret_guard.py "$(payload_write "API_""KEY = \"your-api-key-goes-here-12345\"")"
expect "secret: placeholder 'example' allowed" 0 secret_guard.py "$(payload_write "$(printf '%s%s' "AKI""A" "IOSFODNN7EXAMPLE")")"
expect "secret: <angle> placeholder allowed" 0 secret_guard.py "$(payload_write "API_""KEY = \"<paste-your-token-value-here-ok>\"")"
expect "secret: {{template}} allowed" 0 secret_guard.py "$(payload_write "API_""KEY = \"{{ secrets.long_value_name_123 }}\"")"
expect "secret: repeated character allowed" 0 secret_guard.py "$(payload_write "API_""KEY = \"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\"")"
expect "secret: xxx placeholder allowed" 0 secret_guard.py "$(payload_write "$(printf '%s%s' "sk-" "xxxxxxxxxxxxxxxxxxxxxxxx")")"
expect "secret: env read in code allowed" 0 secret_guard.py "$(payload_write 'key = os.environ["API_KEY"]')"
expect "secret: env read in Bash allowed" 0 secret_guard.py "$(payload_bash 'export API_KEY="$MY_STORED_API_KEY_VALUE_1234"' .)"
expect "secret: ordinary text allowed" 0 secret_guard.py "$(payload_write "risk-assessment-of-the-quarterly-plan 2026")"
expect "secret: ordinary Bash allowed" 0 secret_guard.py "$(payload_bash 'ls -la' .)"
expect "secret: bypass env allows" 0 secret_guard.py "$(payload_write "$SK")" STARTER_ALLOW_SECRET=1
expect "secret: garbage stdin fails open" 0 secret_guard.py "not json"
expect "secret: other tool ignored" 0 secret_guard.py '{"tool_name":"Read","tool_input":{"file_path":"x"}}'

# --- discard_guard ---
DIRTY="$TMP/dirty"; CLEAN="$TMP/clean"
for d in "$DIRTY" "$CLEAN"; do
  mkdir -p "$d"
  git -C "$d" init -q
  git -C "$d" config user.email t@example.com
  git -C "$d" config user.name t
  echo one > "$d/tracked.txt"
  git -C "$d" add tracked.txt
  git -C "$d" commit -q -m init
done
echo two >> "$DIRTY/tracked.txt"   # uncommitted change
echo new > "$DIRTY/untracked.txt"  # untracked file

for cmd in "git reset --hard" "git reset --hard HEAD~1" "git clean -f" "git clean -fd" "git clean -xdf" \
           "git checkout -- ." "git checkout ." "git restore ."; do
  expect "discard: '$cmd' blocks when dirty" 2 discard_guard.py "$(payload_bash "$cmd" "$DIRTY")"
  expect "discard: '$cmd' allowed when clean" 0 discard_guard.py "$(payload_bash "$cmd" "$CLEAN")"
done
expect "discard: chained command still blocks" 2 discard_guard.py "$(payload_bash "ls && git reset --hard" "$DIRTY")"
expect "discard: git -C target blocks" 2 discard_guard.py "$(payload_bash "git -C $DIRTY reset --hard" "$CLEAN")"
expect "discard: clean -n dry run allowed" 0 discard_guard.py "$(payload_bash "git clean -nfd" "$DIRTY")"
expect "discard: clean --dry-run allowed" 0 discard_guard.py "$(payload_bash "git clean -f --dry-run" "$DIRTY")"
expect "discard: reset --soft allowed" 0 discard_guard.py "$(payload_bash "git reset --soft HEAD~1" "$DIRTY")"
expect "discard: checkout a branch allowed" 0 discard_guard.py "$(payload_bash "git checkout main" "$DIRTY")"
expect "discard: restore --staged . allowed" 0 discard_guard.py "$(payload_bash "git restore --staged ." "$DIRTY")"
expect "discard: phrase inside commit message allowed" 0 discard_guard.py "$(payload_bash 'git commit -m "docs: explain git reset --hard"' "$DIRTY")"
expect "discard: bypass env allows" 0 discard_guard.py "$(payload_bash "git reset --hard" "$DIRTY")" STARTER_ALLOW_DISCARD=1
expect "discard: inline bypass allows" 0 discard_guard.py "$(payload_bash "STARTER_ALLOW_DISCARD=1 git reset --hard" "$DIRTY")"
expect "discard: not a repo fails open" 0 discard_guard.py "$(payload_bash "git reset --hard" "$TMP")"
expect "discard: garbage stdin fails open" 0 discard_guard.py "not json"
run_hook discard_guard.py "$(payload_bash "git reset --hard" "$DIRTY")"
case "$ERR" in *tracked.txt*stash*|*tracked.txt*) echo "PASS discard: message lists changed files";; *) echo "FAIL discard: message lacks files"; FAILS=$((FAILS+1));; esac

# --- session_context ---
PROJ="$TMP/proj"; mkdir -p "$PROJ/docs" "$TMP/bare"
printf '# Demo Project\n\nbody\n' > "$PROJ/AGENTS.md"; printf '@AGENTS.md\n' > "$PROJ/CLAUDE.md"
{ printf '# Log\n\n## 2026-01-02 newest\nline a\n\n## 2025-12-01 older\nold line\n'; } > "$PROJ/docs/SESSION-LOG.md"
OUT="$(printf '%s' "{\"cwd\":\"$PROJ\"}" | python3 "$H/session_context.py")"; CODE=$?
[ "$CODE" = 0 ] && echo "PASS session: exits 0" || { echo "FAIL session: exit $CODE"; FAILS=$((FAILS+1)); }
case "$OUT" in *"Demo Project"*"newest"*) echo "PASS session: prints title and newest entry";; *) echo "FAIL session: title/entry missing"; FAILS=$((FAILS+1));; esac
case "$OUT" in *"older"*) echo "FAIL session: printed older entry"; FAILS=$((FAILS+1));; *) echo "PASS session: omits older entries";; esac
OUT="$(printf '%s' "{\"cwd\":\"$TMP/bare\"}" | python3 "$H/session_context.py")"
case "$OUT" in *new-project*) echo "PASS session: suggests new-project skill without AGENTS.md";; *) echo "FAIL session: no suggestion"; FAILS=$((FAILS+1));; esac
OLD="$TMP/oldproj"; mkdir -p "$OLD"; printf '# Older Layout\n' > "$OLD/CLAUDE.md"
OUT="$(printf '%s' "{\"cwd\":\"$OLD\"}" | python3 "$H/session_context.py")"
case "$OUT" in *"Older Layout"*) echo "PASS session: older project with only CLAUDE.md still gets its title";; *) echo "FAIL session: older layout title missing"; FAILS=$((FAILS+1));; esac
{ printf '# Big\n'; } > "$PROJ/AGENTS.md"
{ printf '## e\n'; for i in $(seq 1 100); do echo "line $i"; done; } > "$PROJ/docs/SESSION-LOG.md"
N="$(printf '%s' "{\"cwd\":\"$PROJ\"}" | python3 "$H/session_context.py" | wc -l | tr -d ' ')"
[ "$N" -le 40 ] && echo "PASS session: output capped ($N lines)" || { echo "FAIL session: $N lines"; FAILS=$((FAILS+1)); }
printf 'garbage' | python3 "$H/session_context.py" >/dev/null 2>&1 && echo "PASS session: garbage stdin exits 0" || { echo "FAIL session: garbage stdin"; FAILS=$((FAILS+1)); }

echo
if [ "$FAILS" = 0 ]; then echo "ALL CASES PASS"; else echo "$FAILS CASE(S) FAILED"; exit 1; fi
