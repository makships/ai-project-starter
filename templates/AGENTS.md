# Instructions for Codex, Cursor and other tools

Read `CLAUDE.md` in this folder first. It holds the project's instructions.

The skills are plain Markdown files at `~/.claude/skills/<name>/SKILL.md`:
new-project, wrap-up, secrets, arch-diagram. Before a task of that kind, read the
matching file and follow it.

The automatic safety checks (hooks) run only in Claude Code. In other tools,
follow rules 3 and 4 in `CLAUDE.md` by hand:

- Secrets never go in files or chat.
- Ask before deleting, force-pushing or publishing.
