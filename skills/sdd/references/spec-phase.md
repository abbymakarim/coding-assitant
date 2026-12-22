# Phase 1 — Spec

Goal: one approved `spec.md` with **behavior** (owner-agreed, every AC testable) and **design** (approach, contracts, verified claims, deploy order).

## Step 1 — Map the system before asking

Settle facts per SKILL.md "Resolving uncertainty". Cover:
1. **Inputs**: the user's material, relevant MAP.md/GLOSSARY.md entries if present (pointers, not evidence), past specs, repo rules and spec-folder conventions. Identify the actual target branch, base SHA and working-tree changes per repo; use the default branch only for shared/released behavior or comparison.
2. **Current flow, end to end**: entry (screen/API/job) → storage → read-back; the entity's states, who can do each action, what users see.
3. **Touch points**: every place the change lands (all repos) and everything that reads or calls those places (screens, APIs, jobs, reports, exports, other apps).
4. **Mechanisms relied on**: jobs, status transitions, balances/credit/counters, notifications, permissions, caches. Confirm each exists and behaves as the request assumes.
5. **Ownership**: owning service/team per touch point, contracts/protos crossing boundaries, generated code. Re-check the tier (SKILL.md Step 0).
6. **Data shape**: nulls, multi-valued data (a user in 2 groups), legacy rows, data the bug already broke. Use code, schema, migrations, fixtures; shared/prod data only if the user says so.
7. **Candidate design**: changes per repo, contract changes, ship order. Walk the request through it; every choice the build forces becomes a question.
8. **Scouts** (HIGH_RISK, 2+ repos or a contract consumed in another repo): one read-only subagent per repo, max 4, in parallel (more repos → scout the 4 with most touch points, check the rest yourself). Brief: the request, its repo, the claims touching it. Job: *disprove these claims; list every caller/consumer of what changes (endpoints, payloads, tables, events, generated types, cached queries) with file:line; read-only; ≤1 page.* Verify findings before acting. Unavailable, failed or empty scout → check that repo yourself.

**Done when** every claim has `file:line` or is ASSUMED with what was checked, no code-answerable question remains, and you have a seed question list.

## Step 2 — Interview (one decision tree)

Open with 3–6 lines: current behavior, touch points, candidate approach, surprises. Each answer opens the decisions that hang off it.

Ask only questions outside any agreed autonomy boundary. Each round: ≤5 questions, numbered across the interview (Q1, Q2…), most important first, prerequisites already answered; then wait. Per question: current behavior (when it would change), concrete options, your recommendation with a one-line reason, worded so "yes" accepts it.

Topics: each lands in the summary as asked, *(from code)*, or `n/a: <reason>`.
- **Problem & outcome**: who is hurt, what success looks like, how we'll know
- **Actors**: who triggers, who is affected
- **Business rules**: exact numbers, time windows, limits
- **Scope**: what is out
- **Edge cases**: multiple values, missing data, retries, concurrency, exact boundaries, permissions
- **Failure behavior**: reject / warn / allow; what the user sees
- **Side effects** on existing state: credit, counters, statuses, other screens
- **Existing bad data**: recover, or prevent only
- **Ownership**: which service enforces each rule, which team builds what
- **Rollout**: flags, deploy order, compatibility, rollback

Technical choices (rollout included) are yours: decide from evidence and record the rejected alternative. Ask only when the owner would notice the cost (downtime, cross-team deploy order, behavior difference, later rework). Re-check against the code after each answer.

Answers: a default counts only once accepted. "You decide" = accepted, marked *(owner deferred)*. "Don't know" → open risk; ask whether to proceed on your default. If not, mark it open with who can answer, close the other branches, tell the owner, and stop until it's answered.

### Close the design

- **Approach** per repo, with rejected alternatives.
- **Contracts**: each API/proto/schema/type change pinned (fields, types, nullability, compatibility, consumers).
- **Claims ledger**: each fact the design rests on as `VERIFIED (file:line)`, `RAN (command → result)`, `FALSE (file:line)`, or `ASSUMED`/`UNVERIFIABLE` + what was checked. FALSE → revise the design, replace the contradicted claim with the corrected fact and log the rejected premise in the Decision log before going on.
- **Safety fact** (HIGH_RISK): the one claim safety rests on, proven by a script/test running the real code (script kept outside the repo); record command and result. Can't run → UNVERIFIABLE with the reason, flagged as the main risk in the summary; approval accepts it.
- **Sequencing & rollback**: ship order and why; HIGH_RISK adds rollback per part.

### Decision summary = the approval

Show in chat:
- Behavior by topic, rules with exact numbers.
- Build: changes per repo, contract changes, deploy order, main risk and how it was proven.
- One line per decision, no IDs or file:line; code-settled ones marked *(from code)*.
- End with: "Anything wrong or missing?"

A correction reopens that branch; show the summary again. **The owner's confirmation is the spec approval.** In bounded autonomy, close only decisions covered by the recorded authorization; log the decisions and boundary. Write the approved spec only once those conditions hold.

## Step 3 — Write spec.md

From `assets/spec-template.md`, recording only what was approved (so no second review):
- ACs in Given/When/Then with IDs (`AC-1`…). Every rule has ≥1 AC; every edge case and failure behavior is an AC or an explicit out-of-scope line.
- **Design** = the Close-the-design output.
- **Decision log**: every owner decision with its reason, plus the approval date.
- `Status: APPROVED`; **Tier** line with reason; **Owner summary** = the approved decision summary.
- ≤18 KB: tighten prose, never drop an AC, decision or claim; still over → ask the owner.

Run `check.sh <folder> spec` and fix every FAIL. A gap found while writing (a rule with no clear AC, conflicting decisions) → don't fill it: ask it as an interview question and get the changed summary lines approved. Give the owner the `spec.md` path and offer the plan phase; continue only if planning is already authorized.
