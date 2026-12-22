---
name: secrets
description: Keeps keys, tokens and passwords out of files, commits, chat and command lines. Use whenever a task involves an API key, token, password or other credential, or an .env file.
---

# Secrets

A key, token or password never goes into a tracked file, a commit, a chat message or a command line argument (other users on the machine can read those).

## Where it goes instead

- The operating system's keychain:
  - macOS: `security add-generic-password -s <name> -a "$USER" -w` with nothing after `-w`, so it prompts for the value. Read it with `security find-generic-password -s <name> -w`.
  - Linux: `secret-tool store` and `secret-tool lookup`.
  - Windows: Credential Manager.
- Or an environment variable set outside the project folder (your shell profile, or the host's settings page).

## In the code

- Read the value at runtime from the environment or the keychain. Never write it into the source.
- `.env.example` lists names only, with no values. The real `.env` is ignored by git.
- Ask the user to type the value into the keychain prompt themselves. Do not ask them to paste it into chat.

## If a key leaked

If it was pasted into chat or committed: rotate it at the provider first, so the old one stops working. Then remove it from the files and history. Cleaning up first gives a false sense of safety.

Do not recommend a particular provider or paid key. Use whatever the user already has.

## Why this exists

A leaked key can be used by anyone within minutes, and tools that read your files and chat make leaks easy. One habit prevents most of them.

retire_when: your AI tool blocks secrets from files, chat and commands by default and manages credentials for you.
