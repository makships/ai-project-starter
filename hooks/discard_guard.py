#!/usr/bin/env python3
"""PreToolUse (Bash): block commands that throw away uncommitted work.

Blocks git reset --hard, git clean -f (not with -n/--dry-run), git checkout -- .
or git checkout ., and git restore ., but only when `git status --porcelain`
in the working directory shows uncommitted changes. A clean tree passes. The
message lists up to five changed files and says to commit or stash first.

Why: these commands cannot be undone, and they destroy work that was never
committed. Firing only when something is actually at risk keeps it quiet the
rest of the time, so it keeps getting read.

Bypass for one command: STARTER_ALLOW_DISCARD=1 (as an environment variable or
as a prefix on the command). Fails open: not a repo, no git, parse error or any
exception exits 0.

retire_when: you commit or stash by habit before every destructive git command,
or your team enforces it another way (for example a protected workflow that
never runs these commands in a working tree).
"""
import json
import os
import re
import shlex
import subprocess
import sys

HEREDOC = re.compile(r"<<-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1[^\n]*\n.*?\n\s*\2\b", re.S)
SEPARATORS = {";", "&&", "||", "|", "&", "(", ")", ";;"}
ASSIGN = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")


def segments(command):
    command = HEREDOC.sub(" ", command).replace("\n", " ; ")
    lex = shlex.shlex(command, posix=True, punctuation_chars=True)
    lex.whitespace_split = True
    seg = []
    for tok in lex:
        if tok and set(tok) <= set(";&|()") and tok in SEPARATORS:
            if seg:
                yield seg
            seg = []
        else:
            seg.append(tok)
    if seg:
        yield seg


def git_call(seg):
    """Return (env_assignments, repo_dir, subcommand, args) if seg is a git call."""
    i, env = 0, []
    while i < len(seg) and ASSIGN.match(seg[i]):
        env.append(seg[i])
        i += 1
    if i >= len(seg) or seg[i] != "git":
        return None
    i += 1
    repo = None
    while i < len(seg) and seg[i].startswith("-"):
        if seg[i] == "-C" and i + 1 < len(seg):
            repo = seg[i + 1]
            i += 2
        elif seg[i] == "-c" and i + 1 < len(seg):
            i += 2
        else:
            i += 1
    if i >= len(seg):
        return None
    return env, repo, seg[i], seg[i + 1:]


def is_discard(sub, args):
    if sub == "reset":
        return "git reset --hard" if "--hard" in args else None
    if sub == "clean":
        short = [a for a in args if a.startswith("-") and not a.startswith("--")]
        force = "--force" in args or any("f" in a for a in short)
        dry = "--dry-run" in args or any("n" in a for a in short)
        return "git clean -f" if force and not dry else None
    if sub == "checkout":
        rest = [a for a in args if a != "--"]
        return "git checkout ." if rest == ["."] else None
    if sub == "restore":
        if "." in args and not ("--staged" in args and "--worktree" not in args):
            return "git restore ."
    return None


def changed_files(cwd):
    out = subprocess.run(
        ["git", "status", "--porcelain"], cwd=cwd, capture_output=True, text=True, timeout=10
    )
    if out.returncode != 0:
        return []
    return [ln for ln in out.stdout.splitlines() if ln.strip()]


def main():
    try:
        data = json.load(sys.stdin)
        if data.get("tool_name") != "Bash":
            return 0
        command = (data.get("tool_input") or {}).get("command") or ""
        base = data.get("cwd") or os.getcwd()
        allow_env = os.environ.get("STARTER_ALLOW_DISCARD") == "1"
        for seg in segments(command):
            call = git_call(seg)
            if not call:
                continue
            env, repo, sub, args = call
            label = is_discard(sub, args)
            if not label:
                continue
            if allow_env or "STARTER_ALLOW_DISCARD=1" in env:
                continue
            cwd = os.path.join(base, repo) if repo else base
            files = changed_files(cwd)
            if not files:
                continue
            shown = "\n".join("  " + f for f in files[:5])
            more = "" if len(files) <= 5 else "\n  ... and %d more" % (len(files) - 5)
            print(
                "Blocked: %s would discard uncommitted changes:\n%s%s\n"
                "Commit or stash them first (git stash). If you really mean it, "
                "rerun with STARTER_ALLOW_DISCARD=1." % (label, shown, more),
                file=sys.stderr,
            )
            return 2
    except Exception:
        return 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
