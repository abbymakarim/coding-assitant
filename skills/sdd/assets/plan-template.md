# Plan: <title>

- **Status:** DRAFT | READY
- **Spec:** ./spec.md
- **Run status:** (Phase 3) IN_PROGRESS | DONE | PARTIAL

<!-- Target ≤10 KB. Decides nothing new: behavior and design are in spec.md. Ticket detail lives in tickets/. -->

## Owner summary
<A few plain lines: number of tickets, their order, which can run in parallel, any large ticket and why. Phase 3 adds a "Result" paragraph: what was built, how verified, what's incomplete.>

## Tickets
| Ticket | Repo / branch | Depends | Size (files, ~lines) | Tasks | Snapshot before → after | Status |
|---|---|---|---|---|---|---|
| [TK-1](tickets/TK-1-<slug>.md) | `<repo>` / `<branch>` | — | <n>, ~<n> | T-1, T-2 | — | TODO / IN_PROGRESS / DONE / BLOCKED: reason |

## Tasks
### Baseline (Phase 3 preflight)
- Repo / branch, initial tree ID; `<command>` — <result, pre-existing failures>

| ID | Ticket | Depends | Covers | Files | Acceptance | Progress |
|---|---|---|---|---|---|---|---|
| T-1 | TK-1 | — | AC-1, AC-2 | `<path>` | `<command>` — test `<name>` (or: no good test because <reason>; check: <x>) | TODO / IN_PROGRESS / DONE (failed before: <line>; passes: `<command>`) / BLOCKED: reason |
