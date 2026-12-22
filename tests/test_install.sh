#!/usr/bin/env bash
# Installs into throwaway HOME directories and checks the result.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/starter-install.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
FAILS=0

ok() { echo "PASS $1"; }
bad() { echo "FAIL $1"; FAILS=$((FAILS+1)); }
check() { # check <name> <command...>
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi
}
hook_cmds() { python3 -c '
import json,sys
d=json.load(open(sys.argv[1]))
n=0
for groups in d.get("hooks",{}).values():
    for g in groups:
        for h in g.get("hooks",[]):
            if ".claude/hooks/starter/" in h.get("command",""): n+=1
print(n)' "$1"; }

# Temporary copy of the repo, with stand-in files so the test does not depend
# on what the other directories hold right now.
REPO="$TMP/repo"; mkdir -p "$REPO"
cp "$ROOT/install.sh" "$ROOT/uninstall.sh" "$REPO/"
cp -R "$ROOT/hooks" "$REPO/hooks"
for d in skills templates scripts; do
  mkdir -p "$REPO/$d"
  [ -d "$ROOT/$d" ] && cp -R "$ROOT/$d/." "$REPO/$d/"
done
mkdir -p "$REPO/skills/zz-test-skill" "$REPO/skills/zz-clash-skill"
echo "# stand-in" > "$REPO/skills/zz-test-skill/SKILL.md"
echo "# kit version" > "$REPO/skills/zz-clash-skill/SKILL.md"
echo "stand-in" > "$REPO/templates/zz-template.txt"
printf '#!/usr/bin/env bash\necho hi\n' > "$REPO/scripts/zz-script.sh"

# --- Case 1: fresh HOME ---
H1="$TMP/home1"; mkdir -p "$H1"
HOME="$H1" bash "$REPO/install.sh" > "$TMP/out1.txt" 2>&1; RC=$?
[ "$RC" = 0 ] && ok "fresh install exits 0" || { bad "fresh install exits 0 (rc $RC)"; cat "$TMP/out1.txt"; }
check "skill directory copied" test -f "$H1/.claude/skills/zz-test-skill/SKILL.md"
check "skill carries marker file" test -f "$H1/.claude/skills/zz-test-skill/.starter-kit"
check "secret_guard.py installed" test -f "$H1/.claude/hooks/starter/secret_guard.py"
check "discard_guard.py installed" test -f "$H1/.claude/hooks/starter/discard_guard.py"
check "session_context.py installed" test -f "$H1/.claude/hooks/starter/session_context.py"
check "template copied to starter-kit" test -f "$H1/.claude/starter-kit/templates/zz-template.txt"
check "script copied to starter-kit" test -x "$H1/.claude/starter-kit/scripts/zz-script.sh"
check "settings.json is valid JSON" python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$H1/.claude/settings.json"
[ "$(hook_cmds "$H1/.claude/settings.json")" = 3 ] && ok "settings.json has three hook commands" || bad "settings.json has three hook commands"
check "CLAUDE.md not created" test ! -e "$H1/.claude/CLAUDE.md"
grep -q 'new-project.sh my-first-project' "$TMP/out1.txt" && ok "next step printed" || bad "next step printed"

# --- Case 2: idempotent ---
cp "$H1/.claude/settings.json" "$TMP/settings.before"
HOME="$H1" bash "$REPO/install.sh" > /dev/null 2>&1
cmp -s "$TMP/settings.before" "$H1/.claude/settings.json" && ok "second run leaves settings.json byte-identical" || bad "second run leaves settings.json byte-identical"

# --- Case 3: existing settings with other keys and another hook ---
H2="$TMP/home2"; mkdir -p "$H2/.claude/skills/zz-clash-skill"
echo "my own skill" > "$H2/.claude/skills/zz-clash-skill/SKILL.md"
echo "my notes" > "$H2/.claude/CLAUDE.md"
python3 - "$H2/.claude/settings.json" <<'PY'
import json, sys
json.dump({"model": "sonnet", "permissions": {"allow": ["Bash(ls)"]},
  "hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": "echo mine"}]}]}},
  open(sys.argv[1], "w"))
PY
HOME="$H2" bash "$REPO/install.sh" > "$TMP/out2.txt" 2>&1
S="$H2/.claude/settings.json"
check "other keys survive merge" python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["model"]=="sonnet" and d["permissions"]["allow"]==["Bash(ls)"]' "$S"
check "user hook survives merge" grep -q '"echo mine"' "$S"
[ "$(hook_cmds "$S")" = 3 ] && ok "kit hooks added beside user hook" || bad "kit hooks added beside user hook"
ls "$H2/.claude"/settings.json.bak-* >/dev/null 2>&1 && ok "timestamped backup written" || bad "timestamped backup written"
grep -q "my own skill" "$H2/.claude/skills/zz-clash-skill/SKILL.md" && ok "existing skill not overwritten" || bad "existing skill not overwritten"
grep -q 'skip' "$TMP/out2.txt" && ok "skipped skill reported" || bad "skipped skill reported"
[ "$(cat "$H2/.claude/CLAUDE.md")" = "my notes" ] && ok "user CLAUDE.md untouched" || bad "user CLAUDE.md untouched"

# --- Case 4: --force replaces ---
HOME="$H2" bash "$REPO/install.sh" --force > /dev/null 2>&1
grep -q "kit version" "$H2/.claude/skills/zz-clash-skill/SKILL.md" && ok "--force replaces existing skill" || bad "--force replaces existing skill"

# --- Case 5: dry run writes nothing ---
H3="$TMP/home3"; mkdir -p "$H3"
HOME="$H3" bash "$REPO/install.sh" --dry-run > /dev/null 2>&1
[ -z "$(ls -A "$H3")" ] && ok "--dry-run writes nothing" || bad "--dry-run writes nothing"

# --- Case 6: invalid settings.json aborts without writing ---
H4="$TMP/home4"; mkdir -p "$H4/.claude"
echo "{ not json" > "$H4/.claude/settings.json"
HOME="$H4" bash "$REPO/install.sh" > /dev/null 2>&1; RC=$?
[ "$RC" != 0 ] && [ "$(cat "$H4/.claude/settings.json")" = "{ not json" ] && [ ! -d "$H4/.claude/hooks" ] \
  && ok "invalid settings.json aborts, nothing written" || bad "invalid settings.json aborts, nothing written"

# --- Case 7: uninstall ---
HOME="$H2" bash "$REPO/uninstall.sh" > "$TMP/out7.txt" 2>&1; RC=$?
[ "$RC" = 0 ] && ok "uninstall exits 0" || bad "uninstall exits 0"
[ "$(hook_cmds "$S")" = 0 ] && ok "kit hook entries removed" || bad "kit hook entries removed"
check "other keys remain after uninstall" python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["model"]=="sonnet"; assert d["hooks"]["PreToolUse"][0]["hooks"][0]["command"]=="echo mine"; assert "SessionStart" not in d["hooks"]' "$S"
check "hooks/starter removed" test ! -e "$H2/.claude/hooks/starter"
check "starter-kit removed" test ! -e "$H2/.claude/starter-kit"
check "kit skill removed" test ! -e "$H2/.claude/skills/zz-test-skill"
check "user CLAUDE.md still there" test -f "$H2/.claude/CLAUDE.md"
# a same-named skill without the marker must survive uninstall
H5="$TMP/home5"; mkdir -p "$H5/.claude/skills/zz-test-skill"; echo mine > "$H5/.claude/skills/zz-test-skill/SKILL.md"
HOME="$H5" bash "$REPO/uninstall.sh" > /dev/null 2>&1
check "unmarked skill survives uninstall" test -f "$H5/.claude/skills/zz-test-skill/SKILL.md"

# Codex copy: only when the home folder shows Codex has been used
check "no Codex folder, no Codex copy" test ! -e "$H1/.agents"
H6="$TMP/home6"; mkdir -p "$H6/.codex" "$H6/.agents/skills/zz-mine"; echo mine > "$H6/.agents/skills/zz-mine/SKILL.md"
HOME="$H6" bash "$REPO/install.sh" > /dev/null 2>&1
check "Codex copy made" test -f "$H6/.agents/skills/zz-test-skill/SKILL.md"
check "Codex copy carries marker file" test -f "$H6/.agents/skills/zz-test-skill/.starter-kit"
check "Claude copy still made alongside" test -f "$H6/.claude/skills/zz-test-skill/SKILL.md"
HOME="$H6" bash "$REPO/uninstall.sh" > /dev/null 2>&1
check "Codex copy removed by uninstall" test ! -e "$H6/.agents/skills/zz-test-skill"
check "user's own Codex skill survives uninstall" test -f "$H6/.agents/skills/zz-mine/SKILL.md"

echo
if [ "$FAILS" = 0 ]; then echo "ALL CASES PASS"; else echo "$FAILS CASE(S) FAILED"; exit 1; fi
