---
name: coding-bug
description: Intake and diagnose a bug report with a fixed template, asking for missing fields once, then tracing to a root cause with a bounded search. Use when the user types /coding-bug.
disable-model-invocation: true
---

# Coding bug

## 1. Intake (one round, then go)

| Field | Needed for | If missing |
|---|---|---|
| Where: repo or app, page or URL, environment | Where to look | **Ask** |
| Expected vs actual | What "fixed" means | **Ask** |
| Exact error text or screenshot | What to search for | Ask |
| Steps to reproduce: user, data | Reproducing it | Ask |
| A good case and a bad case (IDs) | Comparing what differs | Ask; it's the fastest lead |
| Since when / what changed | Narrowing recent causes | Treat as unknown |
| Already tried or ruled out | Not repeating it | Treat as unknown |
| Scope: diagnose / fix / fix and test | When to stop | Default: diagnose |

Ask for every missing **Ask** field in one message; never drip questions. Skip intake for an obvious one-liner. State your understanding in one line and start.

## 2. Diagnose

1. Glossary and map first (the `coding` skill): look up the feature's terms, pick the area.
2. Read the default branch there, not only the local branch.
3. Search narrow to wide: the error string or a distinctive UI string, then the call chain (UI → endpoint → handler → store). One checkout at a time. Budget: about 10 searches; past that, report what you ruled out and ask.
4. With a good and a bad case, compare them at each hop. The first difference is the lead.
5. Stop at the agreed scope.

## 3. Report

- Root cause in one or two lines, then the chain with `file:line` and any data evidence.
- Verified vs inferred, marked. Negative findings bounded to what was searched.
- Fix options if scope allows, smallest first.
- If you had to search past the map or ask what a word meant, add or update at most 2 lines in `MAP.md` or `GLOSSARY.md`, and say which. A trap that caused the bug is a good glossary line.
