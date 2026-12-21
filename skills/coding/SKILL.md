---
name: coding
description: The rules for a code project's memory — a small MAP.md of what the codebase's words mean and how its parts connect, session notes, a journal, and a map-check script that verifies hints against each repo's default branch. Use at the start of any coding task in a repo or a folder of repos; when a term, service or folder is unclear; before writing to MAP.md, notes or the journal; or when the user asks how the project memory works.
---

# Coding

A small, self-checking memory for a code project: one repo, a monorepo, or a folder of repos. It holds only what a search of the code would have to rediscover. Everything else is read from the code itself.

If the personal-assistant brain is also installed, keep the two apart: facts about the user go to `~/.brain`; facts about this codebase go to the project's `MAP.md`.

## Where it lives

At the project root, beside the repos:

```
MAP.md        one line per keyword in this codebase, with a size budget
notes/        progress on work that may need resuming
journal/      one short record per finished task
```

Created by `/coding-setup`.

## 1. Past work first

When a task names a feature, term, service, PR, ticket, or says "again", "last time", "continue":

1. Grep `MAP.md`, `notes/`, `journal/` for the task's terms and their aliases.
2. Read only the matching lines, and the Goal / Decisions / Open questions of matching notes.
3. Treat every hit as a **lead, possibly stale**. Verify it against the code before relying on it, and say which note you used.

## 2. Sort what you learn

| What you learned | Where it goes |
|---|---|
| General programming knowledge | Nowhere: you already know it |
| Anything the code, configs, `git log` or docs state clearly | Nowhere: read it again next time |
| What a term means in this codebase, which parts it connects, a trap | `MAP.md`, one line |
| A convention for one repo | That repo's `AGENTS.md`, only when the user asks |
| A procedure that keeps repeating | Offer to make it a skill; don't write one unasked |
| Progress, commands that worked, one-off details | The session note |

## 3. MAP.md: one line per keyword

```markdown
<!-- map: budget=80 stale_days=90 -->
## Keywords
- **Checkout** (cart, payment) — web calls payments-api, which writes orders. → Orders, Refunds. Trap: amounts are in cents. see web:src/checkout/ [2026-12-21]
- **Orders** — owned by payments-api; other services read a replica, never write. → Checkout. see api:services/orders/ [2026-12-21]
```

- Format: `- **Keyword** (aliases) — meaning here. → Linked, Keywords. Trap: … see <repo>:<path> [YYYY-MM-DD]`, about 200 characters at most.
- **Links are keywords.** Grepping one finds its line and every line that mentions it.
- `see <repo>:<path>` points into a repo by its folder name, or `.` in a single-repo project. Databases, endpoints and queues are plain text (`db:orders.status`) and aren't checked.
- **Budget** is in the header. Full means merge or drop, never grow.
- One truth per keyword: replace a line when it changes.
- Write the map only at `/coding-done`. The one exception: a line you find wrong while working is fixed on the spot.

## 4. Notes

- Work that may need resuming gets `notes/NOTES-<session-id>.md` (the harness's session id, or a generated one).
- Sections: Goal, State, Decisions, Open questions, Next step. The Goal line is what later sessions grep: name the repo or service and any ticket or PR.
- Resume state only. Command names and pass or fail, not raw output.
- No secrets, tokens, credentials or personal data in notes, the map or the journal.
- Other sessions' notes are read-only to you.

## 5. Working on code

- Read the **default branch** for how things work in production. A local checkout may be on a feature branch.
- Read the target repo's `AGENTS.md` and README before editing.
- Search one checkout at a time. Worktrees (folders whose `.git` is a file) are copies; don't search them all at once.
- Smallest change that meets the goal. Don't touch public APIs, schemas or generated files unless the task needs it.
- Run the repo's lint and tests. Report the exact commands and results. Never claim a pass you didn't run.
- Commit, push, deploy or change anything shared only when the user asks for that step.

## 6. map-check

`scripts/map-check` (in this skill's folder) finds the repos, skips worktrees, and checks every `see <repo>:<path>` hint against that repo's default branch. It also flags stale or undated lines and a map over budget. It only reports. Run it at `/coding-done`, or whenever the map seems off.

## 7. Precedence

Safety rules can be tightened by a repo, never relaxed. Otherwise the most specific instruction wins: the repo's `AGENTS.md`, then the project's, then this skill.
