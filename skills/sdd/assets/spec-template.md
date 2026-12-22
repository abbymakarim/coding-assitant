# Spec: <title>

- **Status:** APPROVED <!-- written only after the owner approves the decision summary -->
- **Tier:** NORMAL | HIGH_RISK — <reason>
- **Owner:** <business owner> · **Ticket:** <link> · **Related:** <docs, PRs, prior specs>

<!-- Target ≤18 KB. Each fact appears once: rules as BR, behavior (incl. edge cases and failures) as AC, how in Design. Delete n/a sections. -->

## Owner summary
<Matches the approved decision summary. Plain language, ≤30 lines, no IDs or file:line. Problem today, what users will see, the rules worth knowing, what is not included, what changes in each repo, deploy order, main risk and how it was proven. Phase 3 adds a "Result" paragraph to plan.md, not here.>

## Problem
<Who is affected, what goes wrong today. Cite current behavior with file:line.>

## Scope
- **In:** <outcome, as observable behavior>
- **Out:** <excluded item> — <reason>

## Business rules
- **BR-1:** <exact rule, including numbers, windows, limits>

## Acceptance criteria
<!-- Edge cases (multi-value, missing data, retries, concurrency, boundaries, permissions) and failure behavior are ACs too. -->
- **AC-1** (BR-1): Given <state>, when <action>, then <observable result>.

## Existing data
<Recover already-broken data, or only prevent going forward?>

## Constraints
- <Constraints that bound the solution>

## Design
### Approach
- **<repo / service>:** <what changes and where> — why: <one line> — rejected: <alt, why not>

### Contracts & interfaces
| Change | Where | Backward compatible? | Consumers affected |
|---|---|---|---|

### Claims ledger
<!-- Every fact about the current system the behavior or design depends on. -->
| # | Claim | Status | Evidence |
|---|---|---|---|
| C-1 | <claim> | VERIFIED / RAN / FALSE / ASSUMED / UNVERIFIABLE | <file:line, or command + result for RAN; for ASSUMED, what was checked> |

**Safety fact** (HIGH_RISK): C-<n> — <the claim the change's safety rests on> — proven by `<command>` → <result>.
<!-- Scouts (HIGH_RISK, 2+ repos): one line per repo — CONFIRMED/BROKEN claims, consumers found, what changed. -->

### Sequencing & rollback
1. <What ships first and why>
- Risk: <risk> — mitigation: <x>
- Rollback (HIGH_RISK): <per part: flag, revert, or reversible migration>

## Decision log
<!-- Every decision, including answers given to agents mid-implementation and spec gaps found in the plan, lands here before the reply goes out. -->
- <YYYY-MM-DD> — <decision> — <owner's reason>
