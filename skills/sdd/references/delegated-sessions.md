# Planner and Implementor sessions

Full track (NORMAL/HIGH_RISK): the **Planner** (plan phase) and each **Implementor** (implement phase) run as separate Claude sessions. You are the **Orchestrator**: the source of truth, the only one who records decisions, the only writer of `spec.md` and `qa-impl.md`, and of `plan.md` and the tickets once you sign off the plan.

## Set up
1. In Herdr, link yourself: `herdr-sdd link <feature-folder> orchestrator`. Note the agent name it prints.
2. Find your own session name with `ListAgents` (its first line). The other session uses it for SendMessage.
3. Write the brief from `assets/session-brief-template.md`, filled in completely (identity, role, channels, resume state, scope, rules). Never send a brief with placeholders.

Start sessions with `herdr-sdd session` (below); `herdr-sdd worker` is retired.

## Delivering a brief
- **The owner pastes it** (always, outside Herdr): give the whole brief in one code block, ready to paste. The owner may have no text editor, so never ask them to patch an earlier brief by hand.
- **You start it** (Herdr, a new session): write the brief from the template to a file in your scratchpad, then run `herdr-sdd session <feature-folder> planner <workdir> --brief <brief-file>` or `herdr-sdd session <feature-folder> implementor <worktree> --brief <brief-file> --label TK-<n>`. Pass every path absolute. It opens a tab in your workspace, starts Claude, links it and sends the one-line brief.
  - `started <agent> in <pane>`: done. `queued: waiting for <folder>`: another feature's Implementor holds that folder; it starts by itself when the folder frees up. Don't retry.
  - Non-zero exit: a Herdr error. Tell the owner.
- **You restart an existing pane** (Herdr, when the owner asks, e.g. a session's `/clear` restart):
  1. Find the pane: `herdr pane list` filtered to your workspace (`jq` on `.result.panes[]`: `pane_id`, `agent_status`, `terminal_title_stripped`). Only act on an idle or `done` pane.
  2. Restarting it: `herdr pane run <pane> "/clear"`, then `herdr pane read <pane>` to check that ctx shows 0k.
  3. Write the brief to your scratchpad, then `herdr pane run <pane> "Read <absolute brief path> and follow it exactly: it is your brief from <owner> for <feature> (you are the <role>, resuming at <task>)."`. Send one line only: multi-line text submits line by line.
  4. Check with `herdr pane read <pane>` that it started reading.
- Close a finished session only when the owner asks: `herdr pane close <pane>`.

## Talking to the session
- Its first message gives its session name. Reply with SendMessage, copying the incoming `from` attribute as `to` (names can change after `/clear`; the `from` socket stays the same).
- Tell it which other sessions on this feature are inactive. Never two sessions editing one repo.
- **Log before you answer** (SKILL.md). Business calls go to the owner. If the owner answers a session directly, the session forwards the answer and you log it.
- After each change, run `check.sh`. Fix size-cap FAILs by cutting prose, not facts. Status stays `READY` during implementation; progress goes in "Run status" and the task table.

## Planner
- Start it yourself as soon as the owner approves the decision summary and spec.md is APPROVED: `herdr-sdd session <feature-folder> planner <workspace-root> --brief <brief-file>` (absolute paths; the workspace root is the Ruangguru folder). No owner action.
- Writes only `plan.md` and `tickets/`; never edits `spec.md`. Decides no behavior: a gap is a spec gap and comes to you (`plan-phase.md` Step 1).
- Context: `spec.md`, `plan-phase.md`, the plan and ticket templates, and code only at the spec's touch points, with offset/limit. Stop at a clean point at about 100k.
- Review its tickets and sign off per `plan-phase.md` Step 5. The owner approves only large tickets.

## Board messages
- The SDD board sends the owner's decisions as one prompt line: `[SDD board] <ACTION> <feature-folder>[: <comment>]`.
- Board items: after your plan review keep plan Status DRAFT with `check.sh plan` passing; the board shows it for approval, and its Approve is the plan gate (`plan-phase.md` Step 5). Get large tickets approved in the terminal first.
- `PLAN_APPROVED`: for each repo the plan touches, create or reuse its worktree. Name slug = folder name without the date; `<base>` = origin's default branch (`git -C <repo-dir> remote show origin`, line `HEAD branch`; `main` for fe/source).
  1. `git -C <repo-dir> fetch origin <base>`
  2. `git -C <repo-dir> worktree add -b feat/<name-slug> ../<repo-dir-name>-<name-slug> origin/<base>` (so `fe-…`, `source-…`, `crm-one-…`)
  3. `git -C <worktree> branch --unset-upstream`
  An existing folder of that name is reused, never reset. Then set plan Status READY and start the first Implementor: `herdr-sdd session <feature-folder> implementor <worktree> --brief <brief-file> --label TK-<n>` (absolute paths).
- `PLAN_CHANGES: <comment>`: log it as an owner decision, send it to the Planner (start it again with `herdr-sdd session` if gone), re-review, keep DRAFT.
- `SIGNED_OFF`: finish the feature: final report in the plan.md Result, notes to `notes/archive/`, no commit unless the owner says so.
- `RESUME`, or any message after a restart brief: you are a fresh Orchestrator. Resume from the folder (spec.md, plan.md, tickets/, notes); don't redo approved work.

## Implementor: the ticket gate
- **One ticket per run.** It reports the task IDs, files changed, failing-first output, after counts and verify result, then waits.
- Gate it per `implement-phase.md` Step 3, update Progress, and reply "accepted, go TK-n", adding anything missed to the next ticket.
- Before assigning a ticket that changes a shared rule, grep the current branch for every caller of that rule. Code merged after planning can add consumers (for example, a PTM feature that reused the row-scope rule), and a new consumer may need an owner decision.

## Implementor: context budget (learned the hard way)
Implementors run out of context reading code before they write any. Every brief must:
- name the ticket file as the thing to read (its **Where** section is the code map), not the spec or every rules file;
- say "read only the ticket's files, with offset/limit; grep tests, never read whole test files";
- set a hard stop: finish the task, or stop at a clean point at about 100k, then report and ask for `/clear`.
When it stops, write the next brief (resume state: branch, uncommitted files, accepted tickets; the next ticket file), then restart it as above.
