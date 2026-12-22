# Plan: subscription renewal
- **Status:** READY
- **Spec:** ./spec.md
- **Run status:** DONE

## Owner summary
Two dependent tickets cover the renewal transition and retry protection. The example suite checks the final behavior; no external payment or database is used.

## Tickets
| Ticket | Repo / branch | Depends | Size | Tasks | Snapshot before → after | Status |
|---|---|---|---|---|---|---|
| [TK-1](tickets/TK-1-transition.md) | example | — | 2 files | T-1 | illustrative fixture | DONE |
| [TK-2](tickets/TK-2-retry.md) | example | TK-1 | 2 files | T-2 | illustrative fixture | DONE |

## Tasks
| ID | Ticket | Depends | Covers | Files | Acceptance | Progress |
|---|---|---|---|---|---|---|
| T-1 | TK-1 | — | AC-1, AC-2, AC-4 | renewal.py, test_renewal.py | python3 -m unittest -v test_renewal.py | DONE |
| T-2 | TK-2 | T-1 | AC-3 | renewal.py, test_renewal.py | python3 -m unittest -v test_renewal.py | DONE |
