---
name: wrap-up
description: Writes a short end-of-session entry in docs/SESSION-LOG.md and keeps the project notes current. Use when the user says "wrap up" or "log this session", or finishes a block of work.
---

# Wrap up

Do this in the main session, without a helper agent. You were there, so you know what happened.

## Steps

1. Run `git log --oneline -5` and `git status --short` to see what changed.
2. Add a new entry at the top of `docs/SESSION-LOG.md`, just under the header, in exactly this shape:

   ```
   ## YYYY-MM-DD: <one-line headline>

   ### Shipped
   - ...

   ### Ideas
   - ...

   ### Decisions
   - ...

   ### Next
   - ...
   ```

3. Under each heading write two to four short bullets, or `(none)`.
   - Shipped: what now works, in plain words.
   - Ideas: things worth trying that nobody has committed to.
   - Decisions: choices made and the reason.
   - Next: only what waits on a person or a date. Work you can do right now is not "Next"; do it.
4. If anything said this session changes a rule or fact in `AGENTS.md` or `docs/`, update it there too, so the fact lives in one place. Update the Status line in `AGENTS.md`.
5. Tell the user what you wrote. Do not commit unless they ask.

## Why this exists

An AI tool forgets everything between sessions. A short log gives the next session, and you, the thread to pick up.

retire_when: your AI tool keeps reliable per-project memory that records what shipped, what was decided and what is next.
