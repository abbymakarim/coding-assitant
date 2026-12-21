---
name: coding-task
description: Intake a feature or change request with a fixed template (goal, done-when, where, out of scope, constraints, reference), asking for missing fields once, then implementing and verifying it. Use when the user types /coding-task.
disable-model-invocation: true
---

# Coding task

## 1. Intake (one round, then go)

| Field | Needed for | If missing |
|---|---|---|
| Goal: what a user or admin can do afterwards | Direction | **Ask** |
| Why / who asked | Judging trade-offs | Treat as unknown |
| Where: repo, app, page, service | Where to change | Check `MAP.md` and `GLOSSARY.md`, then ask |
| Done when: concrete, checkable criteria | Verifying it | **Ask** |
| Out of scope | Preventing scope creep | Ask |
| Constraints: decided approach, deadline, flags | Not re-opening decisions | Treat as none |
| Reference: a similar feature, PR or design | Copying conventions | Ask; it saves the most time |

Ask for every missing **Ask** field in one message. Skip intake for a trivial change. Then state your understanding and the change boundary (files in, files out) in a few lines, and start.

## 2. Do

1. Glossary and map first (the `coding` skill), then read the code there.
2. Read the default branch of the target and its `AGENTS.md`.
3. Implement the smallest change that meets "done when". Run lint and tests.

## 3. Report

- What changed (files), how each "done when" item was verified (command and result), and what's not done.
- Follow-ups found along the way, listed separately and not acted on.
- If you had to search past the map or ask what a word meant, add or update at most 2 lines in `MAP.md` or `GLOSSARY.md` (the `coding` skill), and say which.
