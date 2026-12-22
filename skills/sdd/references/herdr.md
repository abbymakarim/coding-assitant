# Optional Herdr and SDD board adapter

Use only when `HERDR_PANE_ID` is set and `herdr-sdd` is available on PATH. Follow `delegated-sessions.md` for the generic role and handoff rules. The commands below are optional, not required by SDD.

## Set up
1. Once the feature folder exists, link yourself: `herdr-sdd link <feature-folder> orchestrator`. Note the agent name. Workers link via `herdr-sdd link <feature-folder> worker <planner|implementor>` and ask via `herdr-sdd ask "<message>"`; `herdr-sdd status` reports phase, tasks, open questions and checks.
2. Identify the orchestrator and worker using the supported session identifiers; use the available message channel. If the host exposes `ListAgents` and `SendMessage`, use the live sender identity; otherwise use the configured worker channel.
3. Write the brief from `assets/session-brief-template.md`, filled in completely (identity, role, channels, resume state, scope, rules). Never send a brief with placeholders.

Start sessions with `herdr-sdd session` (below); `herdr-sdd worker` is retired.

## Delivering a brief
- **You start it** (Herdr, a new session): write the brief from the template to a file in your scratchpad, then run `herdr-sdd session <feature-folder> planner <workdir> --brief <brief-file>` or `herdr-sdd session <feature-folder> implementor <worktree> --brief <brief-file> --label TK-<n>`. Pass every path absolute. It opens a tab in your workspace, starts the worker, links it and sends the one-line brief.
  - `started <agent> in <pane>`: done. `queued: waiting for <folder>`: another feature's Implementor holds that folder; it starts by itself when the folder frees up. Don't retry.
  - Non-zero exit: a Herdr error. Tell the owner.
- **You restart an existing pane** (Herdr, when the owner asks, e.g. a session's `/clear` restart):
  1. Find the pane: `herdr pane list` filtered to your workspace (`jq` on `.result.panes[]`: `pane_id`, `agent_status`, `terminal_title_stripped`). Only act on an idle or `done` pane.
  2. Restarting it: `herdr pane run <pane> "/clear"`, then `herdr pane read <pane>` to check that ctx shows 0k.
  3. Write the brief to your scratchpad, then `herdr pane run <pane> "Read <absolute brief path> and follow it exactly: it is your brief from <owner> for <feature> (you are the <role>, resuming at <task>)."`. Send one line only: multi-line text submits line by line.
  4. Check with `herdr pane read <pane>` that it started reading.
- Close a finished session only when the owner asks: `herdr pane close <pane>`.

## Planner and communication
Start the Planner with the command above from the actual workspace root once the owner approves the spec. Follow `delegated-sessions.md` for scope, context, decision logging and ticket gates. Recheck session identity after restarts.

## Board messages
- The SDD board sends the owner's decisions as one prompt line: `[SDD board] <ACTION> <feature-folder>[: <comment>]`.
- Board items: after your plan review keep plan Status DRAFT with `check.sh plan` passing; the board shows it for approval, and its Approve is the plan gate (`plan-phase.md` Step 5). Get large tickets approved in the terminal first.
- `PLAN_APPROVED`: for each repo the plan touches, create or reuse its worktree. Name slug = folder name without the date; `<base>` = recorded target base SHA or ref from the spec; do not silently replace it with origin/main. If the target includes local changes, preserve them and agree where to work.
  1. Verify the recorded base exists locally; fetch only if a remote ref is needed.
  2. `git -C <repo-dir> worktree add -b feat/<name-slug> ../<repo-dir-name>-<name-slug> <base>`
  3. If the new branch has a configured upstream and the workspace uses local-only feature branches, unset it with `git -C <worktree> branch --unset-upstream`.
  An existing folder of that name is reused, never reset. Then set plan Status READY and start the first Implementor: `herdr-sdd session <feature-folder> implementor <worktree> --brief <brief-file> --label TK-<n>` (absolute paths).
- `PLAN_CHANGES: <comment>`: log it as an owner decision, send it to the Planner (start it again with `herdr-sdd session` if gone), re-review, keep DRAFT.
- `SIGNED_OFF`: finish the feature: final report in the plan.md Result, no commit unless the owner says so.
- `RESUME`, or any message after a restart brief: you are a fresh Orchestrator. Resume from the folder (spec.md, plan.md, tickets/); don't redo approved work.
