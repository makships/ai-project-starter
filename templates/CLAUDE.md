# {{PROJECT_NAME}}

{{DESCRIPTION}}

## Folders

- `docs/`: the canonical notes and decisions. Update them in place.
- `outputs/`: generated deliverables, named `Name-YYYY-MM-DD.ext`.
- `archive/`: anything superseded. Move it here instead of deleting it.
- `assets/`: inputs. `assets/private/` is ignored by git.
- `scripts/`: code that you run more than once.

## Rules

1. One canonical copy, many renders. A fact lives once in `docs/`, never in a hand-edited copy, so copies cannot drift apart.
2. Verify before you say done. Run it, and trust a check only after you have seen it fail once.
3. Secrets never go in files or chat. See the secrets skill. A leaked key has to be replaced.
4. Ask before anything hard to undo: deleting, force-pushing, publishing.
5. Commit messages use the imperative and a scope ("docs: add setup steps"), so the history reads as a list of changes.

## Session continuity

Say "wrap up" at the end of a session. The wrap-up skill adds Shipped / Ideas / Decisions / Next to `docs/SESSION-LOG.md`.

## Status

{{DATE}}: project created. Next step: (fill in).
