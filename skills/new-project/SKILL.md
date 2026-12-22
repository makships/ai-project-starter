---
name: new-project
description: Creates a new project folder with instructions, a session log and a safe .gitignore. Use when the user wants to start, create or set up a new personal project.
---

# New project

## Steps

1. Get two things: a name (lowercase letters, digits and hyphens, such as `recipe-box`) and a one-line description. If either is missing, ask once, in one message.
2. Run the script from the folder where the project should live:

   ```
   ~/.claude/starter-kit/scripts/new-project.sh <name> --description "<one line>"
   ```

   Add `--dir <parent>` to put it somewhere else. The script refuses to write into a folder that already has files, so it cannot overwrite your work.
3. Open `AGENTS.md` in the new folder and replace the dated Status line with the real first goal.
4. Show the user the folder list and offer a first commit: `git add -A && git commit -m "docs: start project"`. Commit only if they say yes.

## What it creates

`AGENTS.md` (the project's instructions, read by every tool), `CLAUDE.md` (one line that points Claude Code at it), `README.md`, `.gitignore`, `.env.example`, `docs/SESSION-LOG.md`, and empty `outputs/`, `archive/`, `assets/` and `scripts/` folders. It runs `git init` but makes no commit.

## What it leaves out on purpose

No test skeleton, no licence choice and no CI. Add each one when the project needs it, not before. Say so if the user asks where they are.

## Why this exists

A new project works best when the same few folders and rules exist from the first minute. This sets them up once so you never start from a blank folder.

retire_when: your AI tool ships a built-in project starter that creates these folders, rules and session log.
