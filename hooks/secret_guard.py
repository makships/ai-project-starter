#!/usr/bin/env python3
"""PreToolUse (Write|Edit|MultiEdit|Bash): block key-shaped strings.

Blocks when the content being written, or a Bash command, contains:
  - a provider-prefixed token (sk- family, GitHub, AWS, Slack, Google API key),
  - a PEM private-key header,
  - a quoted, high-variety value of 24+ characters assigned to a name ending
    in KEY, TOKEN, SECRET or PASSWORD.
Does not fire on placeholders (example, your, xxx, <, {{, changeme, or a value
made of one repeated character) or on values read from the environment.

Why: a key pasted into a file or command ends up in git history and logs, and
cannot be taken back. The message names the pattern family and never echoes
the value. Narrow on purpose: a guard that cries wolf gets switched off.

Bypass for one command: STARTER_ALLOW_SECRET=1.
Fails open: any unexpected input or error exits 0.

retire_when: your tooling (a pre-commit scanner or the platform's own secret
scanning) blocks keys before they are written, or you keep secrets only in a
password manager and never type them into the terminal.
"""
import json
import os
import re
import sys

PEM = "-----" + "BEGIN " + r"(?:[A-Z]+ )*" + "PRIVATE KEY" + "-----"

PROVIDERS = [
    ("OpenAI-style sk- token", re.compile(r"\bsk-[A-Za-z0-9_\-]{20,}"), True),
    ("GitHub token", re.compile(r"\b(?:ghp|gho)_[A-Za-z0-9]{30,}"), False),
    ("GitHub fine-grained token", re.compile(r"\bgithub_pat_[A-Za-z0-9_]{30,}"), False),
    ("AWS access key id", re.compile(r"\bAKIA[0-9A-Z]{16}\b"), False),
    ("Slack token", re.compile(r"\bxox[baprs]-[A-Za-z0-9\-]{10,}"), False),
    ("Google API key", re.compile(r"\bAIza[0-9A-Za-z_\-]{35}"), False),
    ("PEM private key header", re.compile(PEM), False),
]

ASSIGN = re.compile(
    r"""[A-Za-z0-9_]*(?:KEY|TOKEN|SECRET|PASSWORD)["']?\s*[:=]\s*["']([^"'\s]{24,})["']""",
    re.I,
)

PLACEHOLDER_WORDS = ("example", "your", "xxx", "<", "{{", "changeme")


def is_placeholder(value):
    low = value.lower()
    if any(w in low for w in PLACEHOLDER_WORDS):
        return True
    return len(set(value)) <= 6  # one repeated character or near it


def looks_like_secret_value(value):
    if value.startswith("$") or "${" in value or "$(" in value or "://" in value:
        return False  # environment read or a URL
    if is_placeholder(value):
        return False
    return (
        len(set(value)) >= 10
        and any(c.isalpha() for c in value)
        and any(c.isdigit() for c in value)
    )


def find_family(text):
    for name, rx, need_digit in PROVIDERS:
        for m in rx.finditer(text):
            s = m.group(0)
            if is_placeholder(s):
                continue
            if need_digit and not any(c.isdigit() for c in s):
                continue
            return name
    for m in ASSIGN.finditer(text):
        if looks_like_secret_value(m.group(1)):
            return "quoted value assigned to a KEY/TOKEN/SECRET/PASSWORD name"
    return None


def texts(tool, ti):
    if tool == "Write":
        yield ti.get("content") or ""
    elif tool == "Edit":
        yield ti.get("new_string") or ""
    elif tool == "MultiEdit":
        for e in ti.get("edits") or []:
            yield (e or {}).get("new_string") or ""
    elif tool == "Bash":
        yield ti.get("command") or ""


def main():
    try:
        if os.environ.get("STARTER_ALLOW_SECRET") == "1":
            return 0
        data = json.load(sys.stdin)
        tool = data.get("tool_name")
        ti = data.get("tool_input") or {}
        for t in texts(tool, ti):
            if not isinstance(t, str):
                continue
            family = find_family(t)
            if family:
                print(
                    "Blocked: this looks like a real secret (" + family + "). "
                    "Keep keys out of files and commands: see the secrets skill "
                    "(store it in an environment variable or your system's credential store "
                    "and read it at runtime). If this is a false alarm, rerun with "
                    "STARTER_ALLOW_SECRET=1.",
                    file=sys.stderr,
                )
                return 2
    except Exception:
        return 0
    return 0


if __name__ == "__main__":
    sys.exit(main())
