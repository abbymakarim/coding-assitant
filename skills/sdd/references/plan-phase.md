# Phase 2 — Tasks and tickets

Run by the **Planner** session (Steps 1–4 and the first part of 5); the Orchestrator briefs it (`delegated-sessions.md`), answers its questions, and signs off.

In: `spec.md` with `Status: APPROVED` (Design included); otherwise stop and tell the Orchestrator. Out: `plan.md` (task table + ticket index) and `tickets/TK-<n>-<slug>.md`, marked `READY` by the Orchestrator after review and applicable approval. No new decisions here; the Planner never edits `spec.md`.

## Step 1 — Check the input

Read `spec.md` fully. Anything a ticket needs that is missing or unclear (a behavior, edge case, contract field, or an ASSUMED claim a ticket depends on that isn't an accepted risk) is a **spec gap**, not a plan question:
1. Planner: send it to the Orchestrator; wait.
2. Orchestrator: ask it as an interview question, get the changed summary lines approved, amend `spec.md` in place (Decision log line "spec gap (plan)"), rerun `check.sh <folder> spec`, reply.
3. Planner: re-read `spec.md`, update affected tasks/tickets, resume.

## Step 2 — Task table

One row per small, testable change: dependencies, ACs covered (ranges like `AC-1…AC-4` ok), files, and an acceptance check (a test failing before, passing after). If a test is impractical (no test setup, heavy mocks, prod-only state): `no test: <reason>` + the closest real check. Every AC has ≥1 task; every task traces to an AC or Design item.

## Step 3 — Group into tickets

Merge tasks when all hold: same repo and branch/PR; same code area or a direct dependency; ≤5 files and ≤300 changed lines. Order by dependency: the contract-pinning ticket first, consumers in parallel against the pinned contract. A single task over the limit is a **large** ticket: split it, or get owner approval (Step 5), including explicitly agreed size boundaries.

## Step 4 — Write tickets

From `assets/ticket-template.md`:
- **Why**: the problem + ACs delivered (AC text copied).
- **What**: exact behavior and rules, with numbers.
- **Where**: files with line ranges, re-read now on the ticket's start branch (the recorded target branch/worktree, including relevant local changes), plus the pattern to copy (`file:line`). Code a predecessor ticket creates → cite that ticket and the pinned contract.
- **How**: steps per task; contract fields with exact names and types.
- **Edge cases & errors**: each spec case this ticket touches, its handling, and the test proving it.
- **Tasks**: the test to write first (or the `no test` reason + check), its command, and what it fails on before the change.
- **Don't**: off-limits files, generated code (regenerate, never edit), other tickets' scope.
- **Done when**: commands that must pass; how to report.

Self-check: an Implementor holding only this file has nothing left to decide. Fill any gap in, or, if it's behavior, treat it as a spec gap (Step 1).

## Step 5 — Ready

**Planner:** write `plan.md` from `assets/plan-template.md`: ticket index (order, dependencies, repo, size), task table with a Ticket column, short Owner summary (tickets and order). Run `check.sh <folder> plan`, fix every FAIL, then report the ticket index, any large ticket with why it can't split, and open gaps; wait.

**Orchestrator:** review the tickets against the spec (every AC covered, each ticket complete, files and patterns real, nothing left to decide); send fixes back until it holds. Then:
- **Optional board items** (started from a compatible SDD board): leave plan Status DRAFT; the board's Approve sets READY (`herdr.md`, Board messages). Large tickets still need the owner's approval below first.
- **No large tickets** → `Status: READY`, show the owner the Owner summary, if implementation is already authorized within the agreed boundary, continue; otherwise ask and wait.
- **Large tickets** → for each not already covered by the agreed size boundary, ask the owner to approve it (Why, What, Edge cases, why it can't split); wait only for outstanding approvals. Rejected → the Planner splits it and reruns the check, and you show the changed Owner summary (or back to Step 1 if splitting needs a spec change). `READY` only once all are approved. Continue only when implementation is authorized; otherwise ask and wait.
