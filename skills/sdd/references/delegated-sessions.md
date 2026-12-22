# Planner and Implementor sessions

Full track (NORMAL/HIGH_RISK): the Planner and Implementors preferably work in separate sessions. The Orchestrator owns decisions, `spec.md`, `qa-impl.md`, and after plan sign-off, `plan.md` and the tickets.

## Choose the available execution mode

- **Native delegation:** use the host's available session/agent controls. Give each agent the complete brief from `assets/session-brief-template.md` and a real communication channel.
- **Manual handoff:** if you cannot start sessions, give the owner a complete brief in one code block to paste into a new session. Use the owner to relay questions and reports when direct messaging is unavailable.
- **Single session:** if separate sessions are unavailable or impractical, explicitly switch roles at the same gates, using the same artifacts and scopes. Record that review is not independent; never claim a delegated session ran.
- **Herdr:** if installed and active, follow `herdr.md` for its optional board and session commands.

Use the workspace's actual root, selected repositories, base branches and tool capabilities; don't assume a particular company, tracker, model, or fixed path. Briefs must not contain unresolved placeholders. Start the Planner only after spec approval; start implementation only when the plan is READY and the owner has authorized building.

## Planner

- Reads the approved spec, plan-phase instructions, templates and the code at the touch points.
- Writes only `plan.md` and `tickets/`; sends gaps to the Orchestrator instead of deciding behavior.
- Reports the ticket index, large tickets and outstanding gaps. The Orchestrator reviews the plan against the spec and follows `plan-phase.md` Step 5.

## Implementors

- One ticket per run; one writer per repo at a time. Use the assigned repo and branch/worktree without resetting other changes. Follow dependency order.
- Read the ticket, applicable workspace/repo rules, and only the code and tests needed for the ticket. Use targeted reads. Stop at a clean point before exhausting the host's context budget; report and request a fresh session if needed.
- Before assigning a ticket that changes a shared rule, recheck callers on the actual target branch. New callers or behavior gaps may need an owner decision.
- Report task IDs, pre/post snapshot IDs, files, failing-first evidence and passing verification. Wait for the Orchestrator to gate the ticket before starting another.

## Communication and resume

- Send questions and reports via the available session channel; if none exists, use the owner's relay or the current session's role transition.
- Log decisions in the durable files before answering. Re-read affected tickets when notified of changes.
- After changes, run `check.sh` and address failures. Plan status stays READY during implementation; record progress in the task table and Run status.
- Resume from the approved files, branch and accepted tickets, not chat history. Do not redo approved work. Use the supported context reset or new session mechanism only at a clean gate.
- Close or restart another session only when authorized by the owner.
