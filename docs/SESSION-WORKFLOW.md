# Session workflow

A session is one period of work with your AI coding tool in one project folder. This page describes the workflow from start to finish. It is the same in Claude Code, Cursor and Codex.

The workflow is short by design: state the goal, agree a plan, build one step, verify it, commit it, and repeat. Close the session with a summary.

## 1. State the goal and the reason

Open the tool in your project folder and describe the outcome you want, why you want it, and what you already have.

> I want a page that lists my recipes and lets me search by ingredient. It is for me and two friends, on our phones. I have twelve recipes in a spreadsheet.

The reason matters more than the wording. A tool that understands the purpose can tell you when your first idea is not the best approach.

**Expected result:** the tool restates your goal in its own words, and you agree with it.

## 2. Agree a plan before any code is written

> Before you build anything, give me a plan in small steps, and tell me what you would do differently from what I asked.

Review the plan and adjust it in plain language. Ask for a definition of any term you do not know; this is how a shared vocabulary develops.

**Expected result:** a short list of steps, each small enough to complete and verify on its own. If a step is too large to verify, ask for it to be divided.

## 3. Build one step

> Do step 1 only, then stop.

Working one step at a time keeps each change small enough to understand and to reverse. Large changes are harder to review, for you and for the tool.

**Expected result:** the tool changes a small number of files and tells you which ones.

## 4. Verify the result

> Show me it works. Run it and show me the output.

Do not accept a statement that the work is complete without evidence. Open the page, run the script, and read the output. Where a test exists, ask to see it fail once before it passes; a test that has never failed proves nothing. This is rule 2 in your project's `AGENTS.md`.

**Expected result:** you have seen the result yourself.

## 5. Commit the change

> Commit this with a short message.

A commit is a recorded version of the project that you can return to. Commit after each step that works, so that a mistake in the next step is quick to reverse.

Then return to step 3 for the next step.

## 6. Close the session

> Wrap up.

The wrap-up skill adds four short lists to `docs/SESSION-LOG.md`: what was completed, ideas, decisions, and next steps. The next session begins by reading that entry, so you do not need to explain again where you stopped.

## Troubleshooting

- **The tool repeats the same failed attempt.** Stop it. State what you expected and what happened, and ask for the cause before any fix. After three failed attempts, start a new session from the session log; a long conversation that has lost direction rarely recovers.
- **The tool changed more than you asked for.** Say so and ask it to reverse the additional changes. Small steps and frequent commits make this straightforward.
- **The tool proposes to delete, overwrite or publish something.** Rule 4 applies: it asks first and you decide. If you are unsure, decline until you understand the effect.
- **The tool asks for a password or key.** Never enter one in the chat. Tell it to use the secrets skill.
- **You do not understand the answer.** Ask for an explanation without technical terms. Not understanding a change is a reason to pause, never a reason to approve it.

## Terms

The README has a short glossary (skill, hook, canonical, render, wrap). Three more terms appear in every session:

- **Commit**: a recorded version of the project, with a message describing what changed.
- **Plan**: the list of steps the tool intends to take, agreed before it builds.
- **Diff**: the exact lines a change added and removed. Ask to see it when you want to confirm what changed.
