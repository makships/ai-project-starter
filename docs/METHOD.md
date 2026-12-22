# Method overview

This page sets out the principles behind the kit. They do not depend on any one tool: the files and skills are how the principles are applied in Claude Code, Cursor or Codex today, and those are expected to change. The principles are the lasting part.

## Principles

1. **Start from intent.** State what you want and why, and ask the tool to challenge the request. The wording of a request is a first attempt at a solution; the purpose behind it is what must be met.

2. **One canonical copy, many renders.** Each fact lives in one place, under `docs/`. Everything else (a page, a diagram, a summary) is generated from it and never edited by hand, so copies cannot drift apart.

3. **Evidence before completion.** Work is complete when you have seen it run. A check counts only after you have seen it fail once, because a check that cannot fail proves nothing.

4. **Care in proportion to what is hard to reverse.** A draft needs little review. Any action that deletes, overwrites, publishes or spends requires your explicit approval first. How informally the request was phrased does not change this.

5. **Small steps, each one committed.** Build one step, verify it, commit it. Small steps let you understand every change and return to the last working version when one is wrong.

6. **Craft over ceremony.** Craft is the discipline that catches a mistake each time something changes: verify, keep secrets out, one canonical copy. Ceremony is process that runs on a schedule whether or not it adds value. Keep the craft and remove the ceremony.

7. **Record it the first time, automate it the second.** When you explain the same thing to the tool twice, record it in `AGENTS.md`. If the same mistake occurs again after that, turn the rule into a check that runs automatically.

8. **Every rule carries its reason and its expiry.** A rule without a stated reason is either followed without thought or ignored. Each skill and hook in the kit states why it exists and a `retire_when` line: the condition under which it should be deleted.

## Where each principle is applied in the kit

| Principle | Where it lives |
|---|---|
| Start from intent | Steps 1 and 2 of the [session workflow](SESSION-WORKFLOW.md) |
| One canonical copy | Rule 1 in `AGENTS.md`; the `docs/` and `outputs/` folders |
| Evidence before completion | Rule 2 in `AGENTS.md`; step 4 of the session workflow |
| Care for what is hard to reverse | Rule 4; the discard guard hook |
| Small steps, each committed | Steps 3 and 5 of the session workflow; rule 5 |
| Craft over ceremony | Five rules and four skills, and nothing that runs on a schedule |
| Record, then automate | `AGENTS.md` first; the secret guard is a rule that became a check |
| Reason and expiry | The "Why this exists" and `retire_when` lines in each skill and hook |

## Keeping the method current

The tools improve quickly, and a rule that was necessary a year ago may no longer be needed. An earlier decision is not, by itself, a reason to keep a rule.

When a new model or a new version of your tool is released, list every expiry condition and compare each one with what the tool now does without instruction:

```bash
grep -rn "retire_when" ~/.claude/skills ~/.claude/hooks/starter
```

For each line, ask one question: if this rule were removed today, would anything go wrong? If not, remove it. Add a rule only after the same mistake has occurred twice.
