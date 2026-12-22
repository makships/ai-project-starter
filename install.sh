#!/usr/bin/env bash
# Install the starter kit into $HOME/.claude (and the skills into $HOME/.agents/skills
# when Codex is in use). No sudo, no network.
# Usage: ./install.sh [--dry-run] [--force]
set -euo pipefail

DRY=0
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    -h|--help) echo "Usage: ./install.sh [--dry-run] [--force]"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

SRC="$(cd "$(dirname "$0")" && pwd)"
: "${HOME:?HOME is not set}"
CLAUDE="$HOME/.claude"
SETTINGS="$CLAUDE/settings.json"

say() { printf '%s\n' "$*"; }
need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    say "Missing required tool: $1. Install it, then run this again." >&2
    exit 1
  fi
}

# Python 3 is "python3" on macOS and Linux and usually "python" on Windows.
PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; assert sys.version_info[0] == 3' 2>/dev/null; then PY="$c"; break; fi
done
if [ -z "$PY" ]; then
  say "Missing required tool: Python 3. Install it, then run this again." >&2
  exit 1
fi
need git
if ! command -v node >/dev/null 2>&1; then
  say "Note: node is not installed. Everything works except diagrams, which need it."
fi

[ "$DRY" = 1 ] && say "Dry run: nothing will be written."

# Validate settings.json first, so we abort before copying anything.
if [ -f "$SETTINGS" ] && ! "$PY" -c 'import json,sys; json.load(open(sys.argv[1]))' "$SETTINGS" 2>/dev/null; then
  say "Abort: $SETTINGS is not valid JSON. Fix or move it, then run this again. Nothing was changed." >&2
  exit 1
fi

INSTALLED=0
SKIPPED=0
SKIPPED_LIST=""

# --- skills -----------------------------------------------------------------
# Claude Code and Cursor read $HOME/.claude/skills. Codex reads $HOME/.agents/skills,
# so when Codex is installed the same skills are copied there too.
copy_skills() { # $1 = the skills folder to install into
  local skills_home="$1" dir name dest
  for dir in "$SRC"/skills/*/; do
    [ -d "$dir" ] || continue
    name="$(basename "$dir")"
    dest="$skills_home/$name"
    if [ -e "$dest" ] && [ ! -f "$dest/.starter-kit" ] && [ "$FORCE" != 1 ]; then
      say "skip   $dest (already exists; use --force to replace)"
      SKIPPED=$((SKIPPED + 1))
      SKIPPED_LIST="$SKIPPED_LIST $name"
      continue
    fi
    say "install $dest"
    if [ "$DRY" != 1 ]; then
      rm -rf "${dest:?}"
      mkdir -p "$dest"
      cp -R "$dir." "$dest/"
      : > "$dest/.starter-kit"
    fi
    INSTALLED=$((INSTALLED + 1))
  done
}
if [ -d "$SRC/skills" ]; then
  copy_skills "$CLAUDE/skills"
  if [ -d "$HOME/.codex" ]; then  # Codex makes this folder the first time it runs
    say "Codex found: the skills are also copied to $HOME/.agents/skills."
    copy_skills "$HOME/.agents/skills"
  fi
fi

# --- hooks ------------------------------------------------------------------
HOOK_DEST="$CLAUDE/hooks/starter"
say "install hooks -> $HOOK_DEST"
if [ "$DRY" != 1 ]; then
  rm -rf "${HOOK_DEST:?}"
  mkdir -p "$HOOK_DEST"
  for f in "$SRC"/hooks/*.py; do
    [ -f "$f" ] && cp "$f" "$HOOK_DEST/"
  done
fi

# --- templates and scripts --------------------------------------------------
KIT_DEST="$CLAUDE/starter-kit"
say "install templates and scripts -> $KIT_DEST"
if [ "$DRY" != 1 ]; then
  rm -rf "${KIT_DEST:?}"
  mkdir -p "$KIT_DEST"
  for d in templates scripts; do
    if [ -d "$SRC/$d" ]; then
      mkdir -p "$KIT_DEST/$d"
      cp -R "$SRC/$d/." "$KIT_DEST/$d/"
    fi
  done
  if [ -d "$KIT_DEST/scripts" ]; then
    find "$KIT_DEST/scripts" -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod +x {} +
  fi
fi

# --- settings.json merge ----------------------------------------------------
STAMP="$(date +%Y%m%d%H%M%S)"
"$PY" - "$SRC/hooks/hooks.json" "$SETTINGS" "$DRY" "$STAMP" "$PY" <<'PYEOF'
import json, os, shutil, sys

frag_path, settings_path, dry, stamp, py = sys.argv[1:6]
dry = dry == "1"
# The fragment says "python3"; use whichever name this machine has.
frag = json.loads(open(frag_path).read().replace('"command": "python3 ', '"command": "' + py + ' '))
exists = os.path.isfile(settings_path)
settings = json.load(open(settings_path)) if exists else {}
if not isinstance(settings, dict):
    sys.exit("settings.json is not a JSON object; aborting without writing")

hooks = settings.setdefault("hooks", {})
if not isinstance(hooks, dict):
    sys.exit("settings.json 'hooks' is not an object; aborting without writing")

def present(groups, command):
    for g in groups:
        for h in (g or {}).get("hooks", []) or []:
            if (h or {}).get("command") == command:
                return True
    return False

added = 0
for event, groups in frag.get("hooks", {}).items():
    existing = hooks.setdefault(event, [])
    for g in groups:
        for h in g.get("hooks", []):
            if present(existing, h["command"]):
                continue
            entry = {k: v for k, v in g.items() if k != "hooks"}
            entry["hooks"] = [h]
            existing.append(entry)
            added += 1

if added == 0:
    print("settings: hooks already present, no change")
elif dry:
    print("settings: would add %d hook entr%s to %s" % (added, "y" if added == 1 else "ies", settings_path))
else:
    os.makedirs(os.path.dirname(settings_path), exist_ok=True)
    if exists:
        backup = settings_path + ".bak-" + stamp
        shutil.copy2(settings_path, backup)
        print("settings: backup written to " + backup)
    tmp = settings_path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(settings, f, indent=2)
        f.write("\n")
    os.replace(tmp, settings_path)
    print("settings: added %d hook entr%s" % (added, "y" if added == 1 else "ies"))
PYEOF

# --- summary ----------------------------------------------------------------
say ""
if [ "$DRY" = 1 ]; then say "Dry run done. Nothing was written."; else say "Done."; fi
say "Skills installed: $INSTALLED, skipped: $SKIPPED${SKIPPED_LIST:+ ($SKIPPED_LIST )}"
say "Hooks: $HOOK_DEST"
say "Kit files: $KIT_DEST"
say "Your CLAUDE.md was not touched."
say ""
say "Next step:"
say "  ~/.claude/starter-kit/scripts/new-project.sh my-first-project"
