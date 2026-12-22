# Phase 3 — Implementation

Input: `plan.md` with `Status: READY`, its task table and `tickets/` (NORMAL/HIGH_RISK), or `brief.md` with `Status: APPROVED` (LIGHT: its task list is the task list).
Output: working, tested changes on a feature branch per repo, a diff review (HIGH_RISK), and a short report to the user.

**Who does what.** Full track: **Implementor** sessions do Steps 1, 2a and 4 for their ticket; the **Orchestrator** runs them (2b), gates every ticket (3), and owns review, sign-off and the report (5–7). In delegated mode the Orchestrator writes no code: fixes go back to an Implementor. In single-session mode explicitly switch roles at the same gates. LIGHT: the Orchestrator does every step itself. Older features without `tickets/` work from the task table.

## Step 1 — Preflight (Implementor, first run in a repo)

1. Use the target branch/worktree recorded in the spec. Inspect `git status --short --untracked-files=all`. Preserve unrelated owner changes; use an isolated worktree from the agreed base if suitable, or ask before touching overlapping dirty files. Record the initial code baseline. Before **each** ticket record a fresh tree snapshot (below), including accepted prior tickets. Never reset the owner's work.
2. **Baseline**: run the ticket's test/lint/build commands before any change and report pre-existing failures. The Orchestrator records them in `plan.md` under **Tasks → Baseline**; without it a regression can't be told from an old failure.

## Step 2a — Implement, test first (Implementor)

Tasks in dependency order. Per task:
1. **Write the test first**: the one the task's acceptance check names, asserting behavior users of the code can observe, not the implementation.
2. **Watch it fail for the intended reason.** Passing, or failing for an unrelated reason (import error, wrong fixture) → fix the test, not the code. Keep the failing line.
3. **Make the smallest change** that delivers the behavior, in readable, maintainable code that follows the workspace coding rules and the ticket's pattern (`file:line`).
4. **Watch it pass.**

Task marked `no test` → skip 1–2, use the named check, and say so. No new test beats a bad one (mostly mocks, timing-dependent, deleted right after). Report what the ticket's **Done when** asks for, then wait.

## Step 2b — Run Implementor sessions (Orchestrator)

1. Start and brief one session per ticket per `delegated-sessions.md`; the ticket is the scope.
2. **Order**: follow the ticket index; a ticket starts when its dependencies are DONE. Consumers of a pinned contract can start in parallel, building against it with fixtures.
3. **One Implementor per repo at a time**; tickets in the same repo run in sequence (the same session may take the next one after a gate).
4. **You are the only writer of `spec.md`, `plan.md`, `qa-impl.md` and the tickets.** Mark tickets and tasks `IN_PROGRESS` when assigned; record status and evidence as reports arrive.
5. **Questions**: "Log before you answer" (SKILL.md); tell other affected Implementors to re-read their ticket.

LIGHT: no sessions; mark tasks `IN_PROGRESS` yourself so the state survives.

## Step 3 — Gate every ticket (Orchestrator)

- Rerun the ticket's acceptance checks and the repo's relevant suite and build/lint; compare with the baseline. Don't rely on the report alone.
- Compare pre-ticket and post-ticket code snapshots: `git diff --name-status <before> <after>` and `git diff --stat <before> <after>`, plus `git status --short --untracked-files=all`. Every changed code file must be in **Where** or listed generated output. Review SDD artifacts separately; do not hide unrelated files. Record the before/after tree IDs in the ticket index.
- Snapshots: run `bash <skill-dir>/assets/snapshot.sh` from the repo root before work and after verification. It captures tracked and nonignored untracked changes in a temporary Git index, without changing HEAD, the real index or files. Keep IDs in the plan (LIGHT: brief). If the owner explicitly authorized one local checkpoint commit per ticket, record the commit too; never include unrelated work. If a snapshot is no longer available on resume, stop and re-establish a verified baseline rather than guessing.
- Read the risky hunks yourself (queries, access checks, money/credit, contracts, concurrency) against **Edge cases & errors**, and check readability against the repo's conventions.
- **Pass** → mark `DONE` with evidence (failing-before line, passing-after command) and reply "accepted, go TK-n". Leave changes uncommitted unless the owner explicitly authorized local ticket commits.
- **Fail or BLOCKED** → Step 4.

LIGHT: the same checks on your own work.

## Step 4 — Failures and blocks

- **A check keeps failing.** After two failed fixes resting on the same assumption, stop: state the assumption in one sentence and test it directly. False → restart from what the test showed. True and still stuck → the Implementor reports to the Orchestrator with what was tried; the Orchestrator takes it to the owner if needed.
- **The spec or a ticket is wrong** (a false claim, an impossible AC, an uncovered case, code not matching **Where**) → the Implementor stops and asks, never improvises. The Orchestrator pauses dependent tickets (others continue). A behavior change goes to the owner with a proposed amendment; on approval, update the spec (decision log) and the affected tickets, then resume. A ticket merely out of date with the code: the Orchestrator fixes the ticket.

Mark blocked tasks `BLOCKED: <reason>` in the table so the state survives the session.

## Step 5 — Review of the diff (Orchestrator)

NORMAL and LIGHT: no reviewer; self-review the full diff in Step 6 against the ACs, other callers of changed code, and boundary conditions.

HIGH_RISK: when all tickets in a repo are `DONE`, ask an independent reviewer to inspect that repo's full initial-to-final snapshot diff against `<path>/spec.md` and that repo's tickets. Use an available review skill (e.g. `pr-review`) or a fresh agent session; review locally, never post. If neither is available, do a separate self-review and record that it was not independent.

Record each verified finding in `<path>/qa-impl.md` as fixed or rejected with a reason. **A MAJOR or BLOCKER needs a run behind it**: a command and the output showing the wrong behavior; if the reviewer gave none, write and run one before deciding. A "core test passes with the fix reverted" finding: revert just the fix locally, run the test, restore. Accepted findings go to an Implementor as an amended or new ticket, then back through Step 3.

## Step 6 — Sign-off (Orchestrator)

Work from `qa-impl.md` (HIGH_RISK), `git diff --stat <initial-tree> <final-tree>`, and the hunks touching contracts, money/auth or concurrency. Confirm:
- Every AC is covered by a passing test (with failing-before evidence) or an explicit manual check.
- Matches the spec's Design and the tickets; deviations are in the decision log with a reason.
- With 2+ repos: both sides of each contract match, and the deploy order is recorded.
- Readable, maintainable, and in the surrounding code's conventions.
- No hand-edited generated files; regeneration commands were run.
- No debugging leftovers, unrelated changes, or `impl-*.diff` in the folder.

For the full track, record `Run status: DONE` (or `PARTIAL` with reasons) in `plan.md` before running `check.sh <folder> done`. For LIGHT, keep the approved `brief.md` and record the verification in it. Fix every FAIL; update the status if the result changes.

## Step 7 — Report and stop

For the full track, add a short "Result" paragraph to the plan's Owner summary (what was built, how it was verified, what's incomplete). For LIGHT, report from the brief. Give the user a short report:
- what changed per repo and branch,
- test evidence vs baseline,
- review findings accepted/rejected,
- spec/plan amendments made,
- follow-ups and open product questions.

Don't push, open PRs, or deploy unless the user asks; the spec's deploy order applies when they do. Close Planner/Implementor sessions only when the owner asks. When the feature is done the Orchestrator can be cleared: everything decided is in the files.
