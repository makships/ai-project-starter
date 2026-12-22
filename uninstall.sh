#!/usr/bin/env bash
# Remove exactly what install.sh added. Leaves everything else alone.
# Usage: ./uninstall.sh [--dry-run]
set -euo pipefail

DRY=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    -h|--help) echo "Usage: ./uninstall.sh [--dry-run]"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

: "${HOME:?HOME is not set}"
CLAUDE="$HOME/.claude"
SETTINGS="$CLAUDE/settings.json"
say() { printf '%s\n' "$*"; }

PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; assert sys.version_info[0] == 3' 2>/dev/null; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  say "Missing required tool: Python 3." >&2
  exit 1
fi
[ "$DRY" = 1 ] && say "Dry run: nothing will be removed."

# Skills carrying the kit's marker file.
# The second folder is the copy made for Codex.
for skills_home in "$CLAUDE/skills" "$HOME/.agents/skills"; do
  [ -d "$skills_home" ] || continue
  for dir in "$skills_home"/*/; do
    [ -d "$dir" ] || continue
    if [ -f "$dir/.starter-kit" ]; then
      say "remove $dir"
      [ "$DRY" = 1 ] || rm -rf "${dir:?}"
    fi
  done
done

for d in "$CLAUDE/hooks/starter" "$CLAUDE/starter-kit"; do
  if [ -d "$d" ]; then
    say "remove $d"
    [ "$DRY" = 1 ] || rm -rf "${d:?}"
  fi
done

STAMP="$(date +%Y%m%d%H%M%S)"
"$PY" - "$SETTINGS" "$DRY" "$STAMP" <<'PY'
import json, os, shutil, sys

path, dry, stamp = sys.argv[1:4]
dry = dry == "1"
if not os.path.isfile(path):
    print("settings: no settings.json, nothing to do")
    sys.exit(0)
try:
    settings = json.load(open(path))
except Exception:
    sys.exit("settings.json is not valid JSON; left untouched")
hooks = settings.get("hooks") if isinstance(settings, dict) else None
if not isinstance(hooks, dict):
    print("settings: no hooks, nothing to do")
    sys.exit(0)

MARK = ".claude/hooks/starter/"
removed = 0
for event in list(hooks):
    groups = hooks[event]
    if not isinstance(groups, list):
        continue
    kept = []
    for g in groups:
        hs = (g or {}).get("hooks")
        if not isinstance(hs, list):
            kept.append(g)
            continue
        left = [h for h in hs if MARK not in str((h or {}).get("command", ""))]
        removed += len(hs) - len(left)
        if left:
            g = dict(g)
            g["hooks"] = left
            kept.append(g)
        elif len(left) == len(hs):
            kept.append(g)
    if kept:
        hooks[event] = kept
    elif len(kept) != len(groups):
        del hooks[event]
if removed and not hooks:
    del settings["hooks"]

if removed == 0:
    print("settings: no kit hooks found, no change")
elif dry:
    print("settings: would remove %d hook entr%s" % (removed, "y" if removed == 1 else "ies"))
else:
    backup = path + ".bak-" + stamp
    shutil.copy2(path, backup)
    with open(path + ".tmp", "w") as f:
        json.dump(settings, f, indent=2)
        f.write("\n")
    os.replace(path + ".tmp", path)
    print("settings: removed %d hook entr%s (backup: %s)" % (removed, "y" if removed == 1 else "ies", backup))
PY
say "Done. Your CLAUDE.md and everything else were left alone."
