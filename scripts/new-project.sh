#!/usr/bin/env bash
# Create a new project folder from the starter templates.
# Usage: new-project.sh <name> [--dir <parent>] [--description "<text>"]
set -euo pipefail

usage() { echo "Usage: new-project.sh <name> [--dir <parent>] [--description \"<text>\"]" >&2; }

name=""; parent="."; desc="A new project."
while [ $# -gt 0 ]; do
  case "$1" in
    --dir) [ $# -ge 2 ] || { usage; exit 2; }; parent="$2"; shift 2 ;;
    --description) [ $# -ge 2 ] || { usage; exit 2; }; desc="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    *) [ -z "$name" ] || { usage; exit 2; }; name="$1"; shift ;;
  esac
done

[ -n "$name" ] || { usage; exit 2; }
case "$name" in
  [a-z0-9]*) ;;
  *) echo "Bad name '$name': use lowercase letters, digits and hyphens, starting with a letter or digit." >&2; exit 2 ;;
esac
case "$name" in
  *[!a-z0-9-]*) echo "Bad name '$name': use lowercase letters, digits and hyphens only." >&2; exit 2 ;;
esac

tpl="$(cd "$(dirname "$0")/.." && pwd)/templates"
[ -d "$tpl" ] || { echo "Templates not found at $tpl" >&2; exit 1; }

mkdir -p "$parent"
target="$(cd "$parent" && pwd)/$name"
if [ -e "$target" ] && [ ! -d "$target" ]; then
  echo "Refusing to write: $target exists and is not a folder." >&2
  exit 1
fi
if [ -d "$target" ] && [ -n "$(ls -A "$target" 2>/dev/null || true)" ]; then
  echo "Refusing to write: $target already exists and is not empty." >&2
  exit 1
fi

# Copy one template, filling the placeholders. awk reads values from the
# environment, so "/", "&" and quotes in the description stay as typed.
fill() {
  P_NAME="$name" P_DESC="$desc" P_DATE="$(date +%Y-%m-%d)" awk '
    function rep(s, key, val,   out, i) {
      out = ""
      while ((i = index(s, key)) > 0) { out = out substr(s, 1, i - 1) val; s = substr(s, i + length(key)) }
      return out s
    }
    { l = rep($0, "{{PROJECT_NAME}}", ENVIRON["P_NAME"])
      l = rep(l, "{{DESCRIPTION}}", ENVIRON["P_DESC"])
      print rep(l, "{{DATE}}", ENVIRON["P_DATE"]) }' "$1" > "$2"
}

mkdir -p "$target/docs"
fill "$tpl/CLAUDE.md" "$target/CLAUDE.md"
fill "$tpl/AGENTS.md" "$target/AGENTS.md"
fill "$tpl/README.md" "$target/README.md"
fill "$tpl/gitignore" "$target/.gitignore"
fill "$tpl/env.example" "$target/.env.example"
fill "$tpl/SESSION-LOG.md" "$target/docs/SESSION-LOG.md"
for d in outputs archive assets scripts; do
  mkdir -p "$target/$d"
  : > "$target/$d/.gitkeep"
done

if command -v git >/dev/null 2>&1; then git -C "$target" init -q; fi

echo "Created $target"
echo "Next:"
echo "  1. cd \"$target\" and start your AI tool there."
echo "  2. Fill in the Status line in AGENTS.md."
echo "  3. Make your first commit: git add -A && git commit -m \"docs: start project\""
