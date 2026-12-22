---
name: coding-task
description: Take on any coding request — a change, a bug, or a question about the code — by getting the missing pieces in one round, working from the map and glossary, and reporting what was verified. Use when the user types /coding-task.
disable-model-invocation: true
---

# Coding task

## 1. Intake (one round, then go)

Work out which kind it is: **change**, **bug**, or **question**. Ask for whatever is missing in one message; skip this for anything obvious.

| Always | Change | Bug | Question |
|---|---|---|---|
| Where: repo, app, page (check the map first) | Done when: checkable criteria | Expected vs actual, exact error | The decision it feeds |
| Out of scope | A similar feature to copy | A good case and a bad case | Quick or thorough |

State your understanding in one line, and for a change the boundary (files in, files out), then start.

## 2. Work

1. Look up the terms in `GLOSSARY.md`, pick the area from `MAP.md`, read the code there in the target worktree (the `coding` skill).
2. Search narrow to wide: a distinctive string, then the call chain (UI → endpoint → handler → store). Keep searching while each step can narrow the answer; ask only once evidence runs out or progress stalls, with what you ruled out.
3. **Change**: smallest change that meets "done when"; run lint and tests.
   **Bug**: compare the good and bad case at each hop, the first difference is the lead; diagnose unless asked to fix.
   **Question**: claim → source → verified or inferred; stop when it's answered.

## 3. Report

- The result first: what changed, the root cause with `file:line`, or the answer.
- How it was verified (exact commands and results); verified vs inferred marked; negative findings bounded to what was searched.
- Follow-ups, listed and not acted on.
- If you had to search past the map or ask what a word meant, add or update at most 2 lines in `MAP.md` or `GLOSSARY.md`, and say which.
