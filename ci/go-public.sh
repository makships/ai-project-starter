#!/usr/bin/env bash
# Make this repository public, after proving it is safe to.
#
# Usage: ci/go-public.sh            run every check and stop (changes nothing)
#        ci/go-public.sh --confirm  run every check, then make the repo public
#
# Why: going public cannot be taken back once someone has cloned the repo, so
# the checks run every time, on the files and on the whole git history.
# retire_when: the repository is public.
set -euo pipefail

cd "$(dirname "$0")/.."
REPO="$(git config --get remote.origin.url | sed -E 's#^.*github\.com[:/]##; s#\.git$##')"
CONFIRM="${1:-}"

step() { printf '\n== %s\n' "$1"; }

# gh must act as the repository's owner. With several accounts signed in, name
# the one to use: GO_PUBLIC_GH_USER=<account> ci/go-public.sh
OWNER="${REPO%%/*}"
if [ "$(gh api user -q .login 2>/dev/null)" != "$OWNER" ]; then
  GH_TOKEN="$(gh auth token -u "${GO_PUBLIC_GH_USER:-$OWNER}" 2>/dev/null || true)"
  export GH_TOKEN
  [ "$(gh api user -q .login 2>/dev/null)" = "$OWNER" ] || {
    echo "gh is not signed in as $OWNER. Run: gh auth login, or set GO_PUBLIC_GH_USER."; exit 1; }
fi

step "Working tree is clean and pushed"
[ -z "$(git status --porcelain)" ] || { echo "uncommitted changes; commit first"; exit 1; }
[ "$(git rev-parse HEAD)" = "$(gh api "repos/$REPO/commits/$(git rev-parse --abbrev-ref HEAD)" -q .sha)" ] || { echo "local and remote differ; push first"; exit 1; }
echo ok

step "Scrub check on the files"
python3 ci/scrub_check.py

step "Scrub check on the whole git history"
HIST="$(mktemp)"
trap 'rm -f "$HIST"' EXIT
git log --all -p --format='commit %H%nAuthor: %an <%ae>%n%B' > "$HIST"
python3 ci/scrub_check.py "$HIST"

step "Tests"
bash tests/test_hooks.sh | tail -1
bash tests/test_install.sh | tail -1

step "Repository details"
gh repo view "$REPO" --json description,repositoryTopics,licenseInfo \
  -q '"description: " + (.description // "MISSING"), "topics: " + ([.repositoryTopics[]?.name] | join(", ")), "licence: " + (.licenseInfo.name // "MISSING")'
[ -n "$(gh repo view "$REPO" --json description -q .description)" ] || { echo "add a description first"; exit 1; }
[ "$(gh repo view "$REPO" --json repositoryTopics -q '.repositoryTopics | length')" -ge 5 ] || { echo "add at least five topics first"; exit 1; }

if [ "$CONFIRM" != "--confirm" ]; then
  printf '\nAll checks passed. Nothing was changed.\nTo publish: ci/go-public.sh --confirm\n'
  exit 0
fi

step "Making $REPO public"
gh repo edit "$REPO" --visibility public --accept-visibility-change-consequences
gh api -X PATCH "repos/$REPO" --input - >/dev/null <<'JSON'
{"security_and_analysis": {"secret_scanning": {"status": "enabled"}, "secret_scanning_push_protection": {"status": "enabled"}}}
JSON
gh api -X PUT "repos/$REPO/vulnerability-alerts" >/dev/null
gh repo view "$REPO" --json visibility,url -q '.visibility + "  " + .url'
gh api "repos/$REPO" -q '.security_and_analysis | "secret scanning: " + .secret_scanning.status, "push protection: " + .secret_scanning_push_protection.status'
