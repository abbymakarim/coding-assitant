---
name: coding-setup
description: Set up project memory in a code project — find the repos, create MAP.md, notes/ and journal/, and add a short pointer to AGENTS.md. Use when the user types /coding-setup or asks to set up memory for a codebase.
disable-model-invocation: true
---

# Coding setup

Run from the project root: the folder that holds the repo or repos. Change nothing outside it.

## 1. Find the repos

- A folder with a `.git` **directory** is a repo. A folder with a `.git` **file** is a worktree: list it under its main repo, not as its own.
- Look at the root and two levels down.
- For each repo, note the stack from what's visible (`package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml`, `pom.xml`, `Gemfile`, …) and the default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`).

Write only what you saw. Don't guess what a repo is for.

## 2. Create the files

Skip any that exist, and say so.

- `MAP.md` from this skill's `templates/MAP.md`. Fill **Checkouts** with one line per repo: `` - `<folder>/` — <stack>, default branch <branch> ``. Leave **Keywords** empty.
- `notes/`, `journal/`, and `journal/INDEX.md` with a `# Journal` heading.

## 3. Point to it

- `AGENTS.md` exists → append `templates/AGENTS-snippet.md` unless a `## Project memory` section is there. Otherwise create `AGENTS.md` with a heading and the snippet.
- `CLAUDE.md` exists and doesn't import it → add `@AGENTS.md` at the top. No `CLAUDE.md` → create one with only `@AGENTS.md`.

## 4. Git

If the project root is itself a git repo, ask whether `notes/` and `journal/` should be committed or ignored. Don't edit `.gitignore` without an answer.

## 5. Report

The repos found, the files created or skipped, and: "The map starts empty and fills from real work at /coding-done."
