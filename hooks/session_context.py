#!/usr/bin/env python3
"""SessionStart: print a short project briefing. Advisory, never blocks.

If the working directory has an AGENTS.md (or, in an older project, only a
CLAUDE.md), prints the project title (first
`# ` line), the newest entry of docs/SESSION-LOG.md (first `## ` line to the
next, at most 25 lines) and a one-line count of changed files. With neither
file it prints one line suggesting the new-project skill. At most 40
lines of output.

Why: a fresh session starts warm instead of cold, with no need to re-explain
where the last session stopped.

Always exits 0; any error prints nothing.

retire_when: your sessions already resume with enough context (for example a
memory feature or a handoff note you trust), or this briefing stops being read.
"""
import json
import os
import subprocess
import sys

MAX_LINES = 40
ENTRY_LINES = 25


def read_lines(path):
    with open(path, encoding="utf-8", errors="replace") as f:
        return f.read().splitlines()


def newest_entry(path):
    lines = read_lines(path)
    start = next((i for i, ln in enumerate(lines) if ln.startswith("## ")), None)
    if start is None:
        return []
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    return lines[start:end][:ENTRY_LINES]


def change_count(cwd):
    r = subprocess.run(
        ["git", "status", "--short"], cwd=cwd, capture_output=True, text=True, timeout=10
    )
    if r.returncode != 0:
        return None
    return len([ln for ln in r.stdout.splitlines() if ln.strip()])


def main():
    try:
        try:
            data = json.load(sys.stdin)
        except Exception:
            data = {}
        cwd = data.get("cwd") or os.getcwd()
        names = [os.path.join(cwd, n) for n in ("AGENTS.md", "CLAUDE.md")]
        claude_md = next((p for p in names if os.path.isfile(p)), None)
        out = []
        if claude_md is None:
            out.append(
                "No AGENTS.md here. To start a project with one, ask for the new-project skill."
            )
        else:
            title = next((ln[2:].strip() for ln in read_lines(claude_md) if ln.startswith("# ")), "")
            out.append("Project: " + (title or os.path.basename(cwd)))
            log = os.path.join(cwd, "docs", "SESSION-LOG.md")
            if os.path.isfile(log):
                entry = newest_entry(log)
                if entry:
                    out.append("Latest session-log entry:")
                    out.extend(entry)
            n = change_count(cwd)
            if n is not None:
                out.append("Working tree: %d changed file(s)." % n)
        print("\n".join(out[:MAX_LINES]))
    except Exception:
        pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
