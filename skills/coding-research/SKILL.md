---
name: coding-research
description: Investigate a question about a codebase or a technical choice (how something works, where it's used, what would break, which library or approach) with a fixed scope and stop rule, then answer with verified vs inferred evidence. Use when the user types /coding-research.
disable-model-invocation: true
---

# Coding research

## 1. Intake (one round, then go)

| Field | Needed for | If missing |
|---|---|---|
| Question, in one sentence | Focus | **Ask** |
| The decision it feeds | How sure the answer must be | **Ask** |
| Sources: code, data (read-only), docs, web | Boundaries | Default: code and docs |
| Depth: quick best guess / thorough | Budget | Default: quick (about 15 searches) |
| Known or ruled out | Not rediscovering it | Treat as unknown |
| Output: one line, a table, a write-up | Format | Default: short answer with evidence |

Ask for every missing **Ask** field in one message, state the question and stop rule in one line, and start.

## 2. Investigate

1. Glossary and map first (the `coding` skill).
2. Read the default branch in the areas the map points to.
3. Keep a running list: claim → source → verified or inferred.
4. Check callers, tests, failure paths and existing solutions before concluding.
5. At the budget or stop rule, stop and report. Don't widen silently.

## 3. Report

- The answer first, then the evidence (`file:line`, query, link).
- Verified vs inferred, marked; negative findings bounded to what was searched.
- Open questions that would change the decision.
- If a term or place had to be found, add or update at most 2 lines in `MAP.md` or `GLOSSARY.md`, and say which.
