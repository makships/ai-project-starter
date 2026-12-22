#!/usr/bin/env python3
"""Fail if the kit carries a personal path or a denied name.

Two checks over every text file git would track:

1. Generic patterns anyone can read below: an absolute home path
   (macOS, Linux or Windows) and a personal folder name.
2. A denylist of names (employer, clients, accounts) stored only as salted
   SHA-256 hashes in ci/scrub-denylist.sha256, so the list can be
   committed and run in CI without publishing the names themselves. Each word
   and each pair of adjacent words in the repo is hashed and compared.

Usage:
  python3 ci/scrub_check.py              check the repo, status 1 on any hit
  python3 ci/scrub_check.py --add "name" add a name (one or two words)
  python3 ci/scrub_check.py PATH...      check only these files

Why: the kit is built from a private setup. A check that runs on every commit
is the only reliable way to keep private names out of a shared repo.
Limit: a hash confirms a guess. Someone who already suspects a name can test
it. The file keeps names out of plain sight; it is not encryption.
retire_when: the kit no longer takes content from any private source.
"""

from __future__ import annotations

import hashlib
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DENYLIST = ROOT / "ci" / "scrub-denylist.sha256"
SALT = "ai-project-starter:scrub:v1:"

# Built from parts so this file does not match its own patterns.
_SEP = "/"
GENERIC = [
    ("home path (macOS)", re.compile(_SEP + "Users" + _SEP + r"[A-Za-z0-9._-]+")),
    ("home path (Linux)", re.compile(_SEP + "home" + _SEP + r"[a-z0-9._-]+")),
    ("home path (Windows)", re.compile(r"[A-Za-z]:\\" + "Users" + r"\\[A-Za-z0-9._-]+")),
    ("personal folder", re.compile("My" + r"[ \\]+" + "Projects")),
]
# Placeholder paths that documentation may use.
ALLOWED_PATHS = {_SEP + "Users" + _SEP + "you", _SEP + "home" + _SEP + "you"}

WORD = re.compile(r"[a-z0-9]+")


def digest(term: str) -> str:
    return hashlib.sha256((SALT + term).encode()).hexdigest()


def normalise(term: str) -> str:
    return " ".join(WORD.findall(term.lower()))


def load_denylist() -> set[str]:
    if not DENYLIST.exists():
        return set()
    return {
        line.strip()
        for line in DENYLIST.read_text().splitlines()
        if line.strip() and not line.startswith("#")
    }


def add_term(term: str) -> int:
    norm = normalise(term)
    if not norm or len(norm.split()) > 2:
        print("give one or two words", file=sys.stderr)
        return 2
    have = load_denylist()
    h = digest(norm)
    if h in have:
        print("already listed")
        return 0
    header = "" if DENYLIST.exists() else (
        "# Salted SHA-256 of each denied name. Add with: "
        'python3 ci/scrub_check.py --add "name"\n'
    )
    with DENYLIST.open("a") as f:
        f.write(header + h + "\n")
    print(f"added ({len(have) + 1} names listed)")
    return 0


def repo_files() -> list[Path]:
    try:
        out = subprocess.run(
            ["git", "ls-files", "-co", "--exclude-standard"],
            cwd=ROOT, capture_output=True, text=True, check=True,
        ).stdout
        return [ROOT / p for p in out.splitlines() if p]
    except (OSError, subprocess.CalledProcessError):
        return [p for p in ROOT.rglob("*") if p.is_file() and ".git" not in p.parts]


def check_lines(label: str, lines: list[str], deny: set[str], where: str = "") -> list[str]:
    hits = []
    for n, line in enumerate(lines, 1):
        at = where or f"{n}"
        for name, pat in GENERIC:
            for m in pat.finditer(line):
                if m.group(0) not in ALLOWED_PATHS:
                    hits.append(f"{label}:{at}: {name}: {m.group(0)}")
        if deny:
            words = WORD.findall(line.lower())
            for i, w in enumerate(words):
                if digest(w) in deny:
                    hits.append(f"{label}:{at}: denied name: {w}")
                if i + 1 < len(words):
                    pair = f"{w} {words[i + 1]}"
                    if digest(pair) in deny:
                        hits.append(f"{label}:{at}: denied name: {pair}")
    return hits


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[0] == "--add":
        return add_term(" ".join(argv[1:]))
    deny = load_denylist()
    files = [Path(a).resolve() for a in argv] if argv else repo_files()
    hits: list[str] = []
    checked = 0
    for path in files:
        if not path.is_file() or path.resolve() == DENYLIST.resolve():
            continue
        try:
            label = str(path.relative_to(ROOT))
        except ValueError:
            label = path.name
        hits += check_lines(label, [label], deny, where="file name")
        data = path.read_bytes()
        if b"\0" in data[:8192]:
            continue  # binary
        checked += 1
        hits += check_lines(label, data.decode("utf-8", errors="replace").splitlines(), deny)
    if hits:
        print("\n".join(hits))
        print(f"\nscrub check FAILED: {len(hits)} hit(s) in {checked} text files")
        return 1
    print(f"scrub check passed: {checked} text files, {len(deny)} denied names, "
          f"{len(GENERIC)} path patterns")
    return 0


if __name__ == "__main__":
    finish = sys.exit  # process status = main's return value
    finish(main(sys.argv[1:]))
