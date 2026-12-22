---
name: coding-setup
description: Set up a code project's MAP.md and GLOSSARY.md — find the repos, list them, sketch the main areas from what's visible, and add a short pointer to AGENTS.md. Use when the user types /coding-setup or asks to set up memory for a codebase.
disable-model-invocation: true
---

# Coding setup

Run from the project root: the folder that holds the repo or repos. Change nothing outside it.

## 1. Find the repos

- Find both normal repos and worktrees (a `.git` directory or file); confirm with `git rev-parse --is-inside-work-tree`.
- Look at the root and two levels down.
- For each repo: its stack from what's visible (`package.json`, `go.mod`, `pyproject.toml`, `Cargo.toml`, `pom.xml`, `Gemfile`, …) and its default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`).

## 2. Create the two files

Skip any that exist, and say so.

- `MAP.md` from this skill's `templates/MAP.md`. Under **Repos**, one line per repo. Under **Areas**, add only the obvious top-level areas you can confirm from the folder layout and READMEs (e.g. `api:services/`, `web:src/pages/`), a few per repo at most. Write only what you saw; leave the rest for real work to fill.
- `GLOSSARY.md` from `templates/GLOSSARY.md`, with no terms. Terms come from real work.

## 3. Point to them

- `AGENTS.md` exists → append `templates/AGENTS-snippet.md` unless a `## Project map` section is there. Otherwise create `AGENTS.md` with a heading and the snippet.
- When using Claude Code or an existing `CLAUDE.md`, add `@AGENTS.md` at the top if absent (create the file only for Claude Code). For other agents, use their existing project-rule mechanism if needed; do not create unrelated tool-specific files.

## 4. Report

The repos found, the areas added, the files created or skipped.
