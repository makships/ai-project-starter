---
name: secrets
description: Keeps keys, tokens and passwords out of files, commits, chat and command lines, on macOS, Windows and Linux. Use whenever a task involves an API key, token, password or other credential, or an .env file.
---

# Secrets

A key, token or password never goes into a tracked file, a commit, a chat message or a command line argument (other programs on the machine can read those).

## Where it goes instead

Ask which system the user is on if you cannot tell, then use that row. The user types the value themselves at the prompt; never ask them to paste it into chat.

**Simplest, on any system: an environment variable set outside the project.**

| System | How to set it |
|---|---|
| macOS, Linux | Add an `export` line for the name to your shell profile (`~/.zshrc` or `~/.bashrc`), then open a new terminal. |
| Windows | Start menu, search "environment variables", choose "Edit environment variables for your account", add it, then open a new terminal. |

**Stronger: the system's own credential store**, which keeps the value encrypted.

| System | Store | Save (prompts for the value) | Read |
|---|---|---|---|
| macOS | Keychain | `security add-generic-password -s NAME -a "$USER" -w` with nothing after `-w` | `security find-generic-password -s NAME -w` |
| Windows | Credential Locker | `keyring set NAME default` | `keyring get NAME default` |
| Linux | Secret Service | `secret-tool store --label=NAME service NAME` | `secret-tool lookup service NAME` |

`keyring` is a small Python tool (`pip install keyring`) that also works on macOS and Linux, so it is the one command to use when a project is shared across systems. Windows has a built-in `cmdkey`, but it cannot read a stored value back, so it does not help here.

## In the code

- Read the value at runtime from the environment or the store. Never write it into the source.
- `.env.example` lists names only, with no values. The real `.env` is ignored by git.

## If a key leaked

If it was pasted into chat or committed: replace it at the provider first, so the old one stops working. Then remove it from the files and history. Cleaning up first gives a false sense of safety.

Do not recommend a particular provider or paid key. Use whatever the user already has.

## Why this exists

A leaked key can be used by anyone within minutes, and tools that read your files and chat make leaks easy. One habit prevents most of them.

retire_when: your AI tool blocks secrets from files, chat and commands by default and manages credentials for you.
