---
name: sdd
description: 'Spec-driven development workflow: interview → approved spec → Planner tickets → test-first Implementor sessions, sized LIGHT/NORMAL/HIGH_RISK. Use only when the user asks for SDD ("sdd", "/sdd", "spec this", "spec-driven"), or resumes an existing SDD feature folder (spec.md / plan.md / tickets/). Not for ordinary coding tasks or product PRDs without a codebase.'
---

# Spec-Driven Development (SDD)

Every request is first sized into one tier (see **Step 0 — Size the work**): LIGHT, NORMAL, or HIGH_RISK. LIGHT takes one short file. NORMAL and HIGH_RISK take the FULL track: three phases:

1. **Spec** (Orchestrator) — *what*, *why* and *how*: every uncertainty, behavior and design, settled in one decision tree; the owner approves the decision summary. → `references/spec-phase.md`
2. **Plan** (Planner) — no new decisions: a task table and self-contained tickets (tasks grouped so one Implementor can do them together); large tickets need individual owner approval unless covered by an agreed limit. → `references/plan-phase.md`
3. **Implement** (Implementors, gated by the Orchestrator) — execute the tickets test-first, with gates and review. → `references/implement-phase.md`

Nothing is planned before the spec is approved. Nothing is implemented before the plan is READY and the owner has authorized the build. Approval may be explicit at each gate or covered by the bounded mode below. The gates exist because a wrong assumption is cheapest to fix at the stage where it was made.

## Approval mode

Default: interactive. Optional **bounded autonomy**, only when explicitly requested: agree the target, tier ceiling, allowed behavior/defaults, risk and size limits, and permission to implement within those bounds. Record the owner's authorization in the brief or spec Decision log. Within agreed bounds, the Orchestrator may confirm the tier, close covered decisions and approve the spec/plan without repeated interruptions; checks and review still run. Stop for uncovered business decisions, changed scope, risk above the ceiling, or a new material assumption. A plan being READY never grants permission by itself. No implied permission to commit, push or deploy.

## Roles

The full track (NORMAL/HIGH_RISK) has three roles, preferably in separate agent sessions, working for the business owner (the user: goals, rules, priorities; approves the decision summary and large tickets). Roles are independent of the agent, model or session manager.

| Role | Session | Does |
|---|---|---|
| **Orchestrator** (PM × tech lead) | You, the main session; high effort for the spec, medium after | Maps the system, interviews the owner, settles and verifies the design, writes `spec.md`. Briefs, answers and gates the Planner and Implementors. Only writer of `spec.md`, `qa-impl.md` and the decision log, and of `plan.md` and tickets once the plan is signed off. Runs the review and signs off. In delegated mode, writes no plan or code. Retains responsibility for the whole feature |
| **Planner** (tech lead × senior engineer) | Separate session, high effort | Turns the approved spec into `plan.md` and tickets (`plan-phase.md`): reads the code at the touch points, breaks the Design into tasks, makes every ticket complete enough that an Implementor decides nothing. Decides no behavior; gaps go to the Orchestrator |
| **Implementor** (developer) | Separate sessions, medium effort; one per repo at a time | One ticket per run, test first (`implement-phase.md`), in readable, maintainable code that follows the workspace coding rules and the repo's patterns. Works only from its ticket; asks the Orchestrator when the code doesn't match it |

Sessions are started, briefed and gated per `references/delegated-sessions.md`. The Orchestrator also uses two helpers when available: **scouts** (read-only agents, HIGH_RISK spec phase when 2+ repos; `spec-phase.md`) and a **reviewer** (HIGH_RISK, final diff against `spec.md` + tickets; reports, never approves).

LIGHT has no Planner or Implementor: the Orchestrator does everything, because a handoff costs more than it saves there. If the workspace `AGENTS.md` has a Coding Roles section, it owns these roles and wins on any conflict.

Use the host's session and review tools if available. Otherwise use manually separated sessions or explicitly switch roles in one session, preserving all gates and files. If an independent reviewer is unavailable, do a separate self-review and disclose that limitation.

## Step 0 — Size the work

Before anything else, use available MAP.md/GLOSSARY.md as pointers and read affected code in the target worktree, then propose a tier to the user with a one-line reason. The user confirms or overrides, unless covered by an agreed autonomy boundary. If the tier isn't clear after a first read (e.g. you don't yet know who else calls the code, or whether a contract is involved), keep investigating before proposing — that question is usually answerable from the code. The tier decides everything after it:

| | LIGHT | NORMAL | HIGH_RISK |
|---|---|---|---|
| Files | `brief.md` | `spec.md`, `plan.md`, `tickets/` | `spec.md`, `plan.md`, `tickets/`, `qa-impl.md` |
| Scouts (spec) | — | — | when 2+ repos |
| Safety fact proven by a run | sensitive path only | — | yes |
| Who plans / implements | Orchestrator | Planner / Implementor sessions | Planner / Implementor sessions |
| Diff review | self (independent review optional) | self | independent reviewer, or disclosed self-review |

**LIGHT** — all of these are true:
- One service/repo, roughly ≤3 files, a small diff
- No contract, API, proto, or schema change; no data migration or backfill
- The business rule is already clear (a bug against obvious intended behavior, a config value, a small loop/condition fix)
- The acceptance check fits in one sentence and one command

A change on a money / entitlement / auth / data-loss path still goes LIGHT when every LIGHT criterion holds. Its brief adds a **Sensitive-path check** (see `light-track.md`). Use a higher tier if the rule needs an owner decision, or existing data must be fixed.

**HIGH_RISK** — any of: multiple repos/services; a contract, API, proto or schema change; a data migration or backfill; a money / entitlement / auth / data-loss path beyond a LIGHT fix; anything hard to roll back.

**NORMAL** — everything else. When unsure between two tiers, pick the higher one and say what's still unclear.

Escalate the moment a criterion stops holding (e.g. the "config change" turns out to need a contract change): tell the user, keep the existing file as the starting point (`brief.md` → `spec.md`), and switch. Record the tier and its reason on the **Tier** line of `spec.md`.

If the change is so trivial that even a brief is noise (a typo, a log message), say so and suggest just doing it outside this skill.

## Artifacts

All artifacts live in one folder per feature, `<specs-root>/<YYYY-MM-DD>-<slug>/`. Find `<specs-root>` in this order:
1. The folder the workspace rules name for agent plans or specs (e.g. `AGENTS.md`, `CLAUDE.md`).
2. An existing agent spec folder in the repo.
3. `docs/specs/`.

Never write into a folder the rules mark as team-owned or read-only, even if specs already exist there.

```
brief.md     # LIGHT only — replaces everything below
spec.md      # Phase 1 output: behavior + Design (approach, contracts, claims ledger, deploy order), ≤18 KB (template: assets/spec-template.md)
plan.md      # Phase 2 output: ticket index + task table, ≤10 KB (template: assets/plan-template.md); task status tracked here in Phase 3
tickets/     # Phase 2 output: TK-<n>-<slug>.md, one self-contained brief per ticket, ≤12 KB each (template: assets/ticket-template.md)
qa-impl.md   # HIGH_RISK only: diff review findings and how each was resolved
```

Files, not chat, are the source of truth: the Planner, Implementors and reviewers read the same thing you do, and work can resume in a later session. These files are re-read every phase, so keep them lean:
- **Each fact once.** Reference IDs (AC-3, C-2) instead of restating; never copy spec text into the plan.
- **No side files.** No alternate plans, amendment files, runbooks, or handoffs. Amend `spec.md`/`plan.md` in place and add a decision-log line. A new scope (e.g. a "part B") gets its own dated folder.
- **Delete `impl-*.diff`** once `qa-impl.md` is reconciled; the diff lives in git.
- Over the size cap → cut prose, not facts (tables and bullets over paragraphs).

**Structural validation:** run `bash <skill-dir>/assets/check.sh <feature-folder> <stage>` before each gate (`plan`, `done`; `brief` for LIGHT) and right after writing the approved `spec.md` (`spec`). Fix every FAIL before asking for approval or moving on; WARN lines are judgment calls to mention. A passing checker does not establish semantic correctness or approval.

**Owner summary.** Agents read the whole file; the owner reads the **Owner summary** section at the top of `spec.md` (behavior) and `plan.md` (build approach and, at the end, the result). It is plain language with no IDs or file:line, and every fact in it must be backed by the sections below it. The plan gate presents that section; the owner authorizes implementation explicitly, either at this gate or in advance. `READY` means the plan was reviewed and any large tickets were approved, not permission to start coding. An optional board may combine plan approval and authorization to implement. The spec is approved earlier through the interview's decision summary or the documented bounded authorization; `spec.md` is written only after that, and its Owner summary matches what was approved.

Older feature folders may still have `tasks.md` or `technical-overview.md`; keep using them for that feature rather than migrating.

## Orchestrator mode — decisions and sessions

The Orchestrator holds the live business context; the files hold every decision. That split lets the Planner and Implementors start from files, and lets the Orchestrator's own context be summarized or cleared without losing anything decided.

- **Log before you answer.** When the Planner or an Implementor asks, or the business changes a rule mid-flight: decide (asking the user if it's a business call), write the decision into the decision log of `spec.md` — amending the affected ACs, rules, design, tasks and tickets in place — and only then reply. Tell other affected sessions to re-read their ticket.
- **Sessions start from files**, not handoff notes: the Planner from `spec.md`, an Implementor from its ticket. The session brief adds only identity, channels, resume state and rules.
- **Planner and Implementor sessions** follow `references/delegated-sessions.md`: briefs from `assets/session-brief-template.md`, a gate after each ticket, context budgets, and the available session tools. Herdr and the SDD board are optional adapters (`references/herdr.md`).
- **When to clear.** Keep the orchestrator for the whole feature. Suggest a context reset or new session only between features, or when the orchestrator is getting too long — at a gate, when everything is logged. Never hand off mid-phase through a pasted note: write it into the files first.

## Routing

Figure out where the user is, then read the matching reference file before acting:

- New request → **Step 0** first. LIGHT → `references/light-track.md`. NORMAL/HIGH_RISK → continue below.
- No spec yet, or user describes a need/problem → **Spec phase**. Read `references/spec-phase.md`.
- Spec exists with `Status: APPROVED` → **Plan phase**: brief a Planner session (`references/delegated-sessions.md`); it follows `references/plan-phase.md`.
- Interview unfinished, or an older spec still `DRAFT` → resume the spec phase where it stopped (unanswered questions, then the decision summary).
- User asks to plan without a spec → explain the gate briefly and offer to write a lightweight spec first. If they explicitly insist on skipping, record `Spec: skipped by owner` in `plan.md` and proceed.
- Plan exists → resume at whatever step its `Status` shows.
- `plan.md` is READY, or a LIGHT `brief.md` is APPROVED, and the user wants it built → **Implement phase**. Read `references/implement-phase.md`.
- `plan.md` has tickets or tasks IN_PROGRESS or BLOCKED → resume the implement phase from the ticket index and task table.
- Resuming and more than one feature folder is unfinished → list them and ask which one; don't guess.

## Resolving uncertainty — investigate before asking

Sort each uncertainty first:
- **Code/system facts** (current behavior, callers, whether something exists, field meaning, data shape) → settle them yourself: code, callers/callees, tests, git history, generated contracts, config, docs, read-only commands. Look for evidence that proves you *wrong*, not just evidence that agrees.
- **Business intent** (wanted behavior, priorities, trade-offs) → code shows what is, not what should be. Investigate enough to frame the question, then ask.

Ask about a fact only when investigation can't settle it (the answer is outside the repo, or the evidence conflicts), saying what you checked, what you found, and why it's still open.

Investigate while each check can materially narrow the uncertainty. Stop once settled with file:line or the remaining evidence is inaccessible or unproductive; then ask with what you checked and why.

## Principles that apply to every phase

- **Read before you assert.** Any statement about current code cites `file:line` you actually read. Anything else is labeled ASSUMED.
- **Run what matters.** Reading proves what code says; running proves what it does. The one fact a risky change's safety depends on gets a script or test that runs the real code.
- **Correctness before optimization.** Get the behavior right; performance and elegance come after.
- **Ask the business, don't decide for it.** Product/business choices go to the user with options and a recommendation unless already covered by an explicitly accepted boundary. Record delegated choices; never silently invent a requirement.
- **Disagreement is signal.** When a reviewer or scout disagrees with you, resolve it by reading and running code, not by preference. Adopt the better answer even if it isn't yours.
- **Never hand-edit generated code** (protobuf, mocks, generated clients). Plan for regeneration.
- **Never run commands against shared or remote environments** (staging, prod, shared DBs) unless the user explicitly says so. Respect repo rules files (CLAUDE.md, CODING.md, etc.) — read them at the start.
- **Keep the user's time for decisions.** Summaries to the user are short: what changed, what needs their decision.
