# The method, on one page

This is the thinking behind the kit. It does not depend on any one tool: the files and skills are how it shows up in Claude Code, Cursor or Codex today, and they are expected to change. The principles are the part to keep.

## Principles

1. **Start from intent.** Tell the tool what you want and why, and ask it to challenge the request. The words of an ask are a first guess at the solution; the reason behind it is what has to be met.

2. **One canonical copy, many renders.** Each fact lives in one place, under `docs/`. Everything else (a page, a diagram, a summary) is generated from it and never edited by hand, so copies cannot drift apart.

3. **Proof before done.** Work is finished when you have seen it run. A check counts only after you have watched it fail once, because a check that cannot fail tells you nothing.

4. **Care in proportion to what is hard to undo.** A draft can be loose. Anything that deletes, overwrites, publishes or spends gets a pause and a yes from you first. How casually the request was phrased does not change this.

5. **Small steps, each one saved.** Build one piece, check it, commit it. Small steps keep you able to understand every change and to go back when one is wrong.

6. **Craft over ceremony.** Craft is the discipline that catches a mistake each time something changes: verify, keep secrets out, one canonical copy. Ceremony is process that runs on a schedule whether or not it helps. Keep the craft and drop the ceremony.

7. **Write it down the first time, automate it the second.** When you explain the same thing to the tool twice, put it in `AGENTS.md`. When the same mistake happens again after that, turn the rule into a check that runs by itself.

8. **Every rule carries its reason and its expiry.** A rule without a reason gets followed blindly or ignored. Each skill and hook in the kit states why it exists and a `retire_when` line: the condition under which it should be deleted.

## How each principle shows up in the kit

| Principle | Where it lives |
|---|---|
| Start from intent | Steps 1 and 2 of [How a session goes](HOW-A-SESSION-GOES.md) |
| One canonical copy | Rule 1 in `AGENTS.md`; the `docs/` and `outputs/` folders |
| Proof before done | Rule 2 in `AGENTS.md`; step 4 of the session guide |
| Care for what is hard to undo | Rule 4; the discard guard hook |
| Small steps, each saved | Steps 3 and 5 of the session guide; rule 5 |
| Craft over ceremony | Five rules and four skills, and nothing that runs on a schedule |
| Write down, then automate | `AGENTS.md` first; the secret guard is a rule that became a check |
| Reason and expiry | The "Why this exists" and `retire_when` lines in each skill and hook |

## Keeping it current

The tools improve quickly, and a rule that was needed last year may now be dead weight. Having started down one track is not a reason to stay on it.

When a new model or a new version of your tool arrives, list every expiry condition and read each one against what the tool now does without being told:

```bash
grep -rn "retire_when" ~/.claude/skills ~/.claude/hooks/starter
```

For each line, ask one question: if this rule were removed today, would anything go wrong? If not, remove it. Add a rule only when a real mistake has happened twice.
