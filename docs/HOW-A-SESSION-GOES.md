# How a session goes

A session is one sitting with your AI coding tool, in one project folder. This page is the loop to follow from opening the tool to closing it. It is the same in Claude Code, Cursor and Codex.

The loop is short on purpose: say what you want, agree a plan, build one small piece, check it, save it, and repeat. Then wrap up.

## 1. Say what you want, and why

Open the tool in your project folder and describe the outcome, the reason, and what you already know.

> I want a page that lists my recipes and lets me search by ingredient. It is for me and two friends, on our phones. I have twelve recipes in a spreadsheet.

The reason matters more than the wording. A tool that knows why can tell you when your first idea is not the best route.

**Good looks like:** the tool repeats your goal back in its own words, and you agree with it.

## 2. Ask for a plan before any code

> Before you build anything, give me a plan in small steps, and tell me what you would do differently from what I asked.

Read the plan. Change it in plain words. Ask what each unfamiliar term means; that is how the shared vocabulary builds up.

**Good looks like:** a handful of steps, each small enough to finish and check in one go. If a step sounds like a whole project, ask for it to be split.

## 3. Build one small piece

> Do step 1 only, then stop.

One piece at a time keeps every change small enough to understand and to undo. Large changes are where beginners lose the thread, and where the tool does too.

**Good looks like:** the tool changes a few files and tells you which ones.

## 4. Check it

> Show me it works. Run it and show me the output.

Do not accept "done" without seeing it. Open the page, run the script, read the result. If something can be tested, ask for the test to be shown failing once before it passes; a check that has never failed proves nothing. This is rule 2 in your project's `AGENTS.md`.

**Good looks like:** you saw the result yourself, on your screen.

## 5. Save it

> Commit this with a short message.

A commit is a save point you can return to. Commit after each piece that works, so a bad next step costs you minutes, not the afternoon.

Then go back to step 3 for the next piece.

## 6. Wrap up

> Wrap up.

The wrap-up skill adds four short lists to `docs/SESSION-LOG.md`: what shipped, ideas, decisions, and what is next. The next session starts by reading it, so you never re-explain where you stopped.

## When it goes wrong

- **The tool is going in circles.** Stop it. Say what you expected and what you saw, and ask for the cause before any fix. After three failed attempts, start a fresh session with the session log; a long, confused conversation rarely recovers.
- **It changed more than you asked.** Say so, and ask it to undo the extra. Small steps and frequent commits make this cheap.
- **It wants to delete, overwrite or publish something.** That is rule 4: it asks first, and you decide. If you are unsure, the answer is no for now.
- **It asks for a password or key.** Never paste one into the chat. Say "use the secrets skill".
- **You do not understand the answer.** Say "explain that as if I have never coded". Not understanding is a reason to slow down, never a reason to approve.

## Words you will hear

The README has a short glossary (skill, hook, canonical, render, wrap). Three more come up in every session:

- **Commit**: a saved version of the project, with a message saying what changed.
- **Plan**: the list of steps the tool intends to take, agreed before it builds.
- **Diff**: the exact lines a change added and removed. Ask to see it when you want to know what happened.
