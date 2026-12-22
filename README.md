# AI project starter

A small kit for starting a personal project with an AI coding tool (Claude Code, Codex or Cursor). It gives every project the same folders, the same five rules and the same words, so you and the tool always know where things go.

It is deliberately small: four skills, three hooks, one template. Install takes a few minutes.

## What you need

- macOS, Linux or Windows, with `git` and Python 3. On Windows, run the commands below in Git Bash (it comes with Git for Windows) or in WSL.
- An AI coding tool. The kit is built for and tested in Claude Code. It is designed to be usable from Codex and Cursor too, but that has not been tested yet (see below).
- Optional: Node.js and Google Chrome (or Microsoft Edge on Windows), only if you want to draw diagrams.

New to all of this? Two things to do first:

1. Install Claude Code and sign in: see [claude.com/claude-code](https://claude.com/claude-code).
2. Tell git who you are, once, so your first commit works:

```bash
git config --global user.name "Your Name"
```

```bash
git config --global user.email "you@example.com"
```

## Install

```bash
git clone https://github.com/makships/ai-project-starter.git
```

```bash
cd ai-project-starter && ./install.sh
```

The installer copies files into the `.claude` folder in your home directory, and, if you use Codex, the four skills into `.agents/skills` as well. It does not overwrite anything you already have there: an existing skill with the same name is skipped, your own `CLAUDE.md` is never touched, and your settings file is backed up before three lines are added to it. To see what it would do without changing anything, run `./install.sh --dry-run`. To remove the kit, run `./uninstall.sh`.

## Update

The kit changes over time. To get the latest version, run this inside the `ai-project-starter` folder you cloned:

```bash
git pull && ./install.sh
```

It refreshes the kit's own files and leaves everything else alone. Projects you already created are not changed.

## Which systems this has been tried on

| System | Status |
|---|---|
| macOS | Tested: install, scaffold, diagrams, and the hooks in a live Claude Code session. |
| Linux | Tested by the automated checks on every change (install, hooks, diagram render). |
| Windows | Written for, not yet tried on a real machine. The installer finds Python as `python3` or `python`, and the scripts need Git Bash or WSL. If something breaks, please open an issue. |

## Start your first project

```bash
~/.claude/starter-kit/scripts/new-project.sh my-first-project --description "What it is, in one line"
```

Then open the new folder in your AI tool. In Claude Code you can also just say "start a new project" and it runs the same script.

You get this:

| Path | What goes there |
|---|---|
| `AGENTS.md` | The project's instructions. Claude Code, Cursor and Codex all look for this file at the start of a session. |
| `CLAUDE.md` | One line that points Claude Code at `AGENTS.md`, so there is a single copy to edit. |
| `docs/` | The canonical notes and decisions, updated in place. `docs/SESSION-LOG.md` is the running log. |
| `outputs/` | Generated deliverables, named `Name-YYYY-MM-DD.ext`. |
| `archive/` | Anything superseded. Move it here instead of deleting it. |
| `assets/` | Inputs. `assets/private/` is ignored by git. |
| `scripts/` | Code you run more than once. |

## The five rules

They are in every project's `AGENTS.md`, each with its reason.

1. **One canonical copy, many renders.** A fact lives once in `docs/`.
2. **Verify before you say done.** Run it, and trust a check only after you have seen it fail once.
3. **Secrets never go in files or chat.**
4. **Ask before anything hard to undo.**
5. **Commit messages say what changed**, in the imperative, with a scope.

## What is in the kit

**Skills** (plain Markdown instructions the tool reads when the task comes up):

| Skill | Say this | What happens |
|---|---|---|
| `new-project` | "start a new project" | Creates the folders and files above. |
| `wrap-up` | "wrap up" | Adds Shipped / Ideas / Decisions / Next to the session log, so the next session picks up the thread. |
| `secrets` | anything about an API key or password | Keeps the value in an environment variable or your system's credential store (Keychain on macOS, Credential Locker on Windows, Secret Service on Linux), never in a file or the chat. |
| `arch-diagram` | "draw the architecture" or "draw the process" | Draws a card-and-panel diagram from a layout file, and refuses to render one with overlapping or overflowing text. |

**Hooks** (small checks that run automatically, in Claude Code only):

| Hook | What it does | Turn it off for one command |
|---|---|---|
| Secret guard | Blocks a file write or command that contains something shaped like an API key. | `STARTER_ALLOW_SECRET=1` |
| Discard guard | Blocks `git reset --hard` and similar commands while you have uncommitted work. | `STARTER_ALLOW_DISCARD=1` |
| Session context | Shows the project name and your last log entry when a session starts. Never blocks. | n/a |

The guards are a safety net, not a guarantee. The secret guard checks what is written to files and typed as commands; it does not stop a key you paste into the chat, or one a command prints on screen. The habit in the secrets skill is what keeps keys safe.

Every skill and hook states why it exists and a `retire_when` condition: the point at which you should delete it.

## The diagram standard

One layout file per diagram; the engine draws it. The worked example is in `skills/arch-diagram/examples/`:

![Example architecture diagram of a notes app](skills/arch-diagram/examples/notes-app.png)

To render it yourself after installing:

```bash
node ~/.claude/skills/arch-diagram/render.mjs ~/.claude/skills/arch-diagram/examples/notes-app.layout.mjs --out .
```

Copy the example layout into your project, change the cards, and render again. The same engine draws process flows.

## Codex and Cursor

One file, `AGENTS.md`, carries the project's instructions for every tool. Tried so far: Claude Code and Cursor each loaded it by themselves at the start of a session. Codex is designed to read the same file; that has not been tried.

The skills reach each tool like this:

| Tool | Where it finds the kit's skills | Tried |
|---|---|---|
| Claude Code | `.claude/skills` in your home folder | Yes |
| Cursor | The same folder; it reads Claude Code's skills | Yes, it listed a skill from that folder |
| Codex | `.agents/skills` in your home folder. The installer copies the skills there when it finds Codex's own `.codex` folder | Codex listed a skill from that folder; the kit's own copy has not been tried in a Codex session |

If you install Codex after the kit, run `./install.sh` again to get the copy.

- The scaffold script and the diagram engine are ordinary programs. They work with any tool, or with none.
- The three hooks run only in Claude Code. In other tools, rules 3 and 4 are yours to follow by hand.

## How to work with it

Two short pages go with the kit:

- [Session workflow](docs/SESSION-WORKFLOW.md): the steps of a working session in any tool, from stating the goal to closing the session, with what to say at each step.
- [Method overview](docs/METHOD.md): the principles behind the kit, where each one is applied, and how to review the rules when a new model is released.

## Why so few rules

This kit is reduced from a much larger personal setup. Every instruction a tool loads has a standing cost, and adding more rules made the output worse, so each rule here carries its reason and each check carries the condition for removing it. The [method overview](docs/METHOD.md) explains the principles.

## Words used here

- **Skill**: a Markdown file of instructions for one kind of task.
- **Hook**: a small program the tool runs before or after an action. A hook that can stop the action is a gate.
- **Canonical**: the one copy that is true. Everything else is rendered from it.
- **Render**: a deliverable generated from the canonical copy (a PDF, a diagram, a page).
- **Wrap**: the short log entry at the end of a session.

## Credits

The method (the folder convention, canonical-then-render, the wrap format, the diagram engine and its checks, gates with reasons) is Mohammed Ahmed's own. Four ideas are adapted from other people's public work, with thanks:

- A `retire_when` condition on each rule, from [EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin).
- A check that fails on personal paths, from [affaan-m/ECC](https://github.com/affaan-m/ECC).
- Short skills with only a name and a description up front, from [anthropics/skills](https://github.com/anthropics/skills).
- A skill that sets a project up, from [mattpocock/skills](https://github.com/mattpocock/skills).

Technology logos in `skills/arch-diagram/logos/` are from Simple Icons (CC0); the marks belong to their owners.

## For maintainers

```bash
python3 ci/scrub_check.py && bash tests/test_hooks.sh && bash tests/test_install.sh
```

Before the repository is made public, `ci/go-public.sh` runs these checks on the files and on the whole git history, and changes nothing unless you add `--confirm`.

The scrub check fails on any home path or denied name. Denied names are stored as hashes; add one with `python3 ci/scrub_check.py --add "name"`.

## Licence

MIT. See [LICENSE](LICENSE).
