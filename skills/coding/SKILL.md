---
name: coding
description: The rules for a code project's two memory files — MAP.md (where things are) and GLOSSARY.md (what the project's words mean) — so the agent knows where to look and then reads the code itself. Use at the start of any coding task in a repo or a folder of repos, when a term, service or folder is unclear, and before changing MAP.md or GLOSSARY.md.
---

# Coding

The code is the source of truth, and rereading it is fine. What's expensive is searching everywhere to find the right place, or guessing what a word means. Two small files fix that:

- **MAP.md**: where things are. Areas of the codebase and what each is for.
- **GLOSSARY.md**: what words mean in this project, and where each one lives.

Nothing else is kept: no notes, no logs, no history. Read the map, open the code, work.

If the personal-assistant brain is also installed, facts about the user stay in `~/.brain`; facts about the codebase stay here.

## 1. Use them first

At the start of a coding task:

1. Look up the task's terms in `GLOSSARY.md` (grep, including aliases).
2. Use `MAP.md` to pick the area to open.
3. Read the code there in the actual target worktree, including current local changes. Compare with the default branch only when checking released behavior or a shared baseline. Don't search the whole project unless the map gives you nothing.

Lines are pointers, not facts to trust blindly: if the code says otherwise, the code wins. Update durable pointers only for confirmed shared facts, not feature-branch experiments.

## 2. MAP.md: where things are

```markdown
<!-- map: budget=60 stale_days=90 -->
## Repos
- `web/` — Node (package.json), default branch origin/main
- `api/` — Go (go.mod), default branch origin/main

## Areas
- `web:src/checkout/` — cart and payment UI; calls api payments. [2026-12-21]
- `api:services/payments/` — payment intents, refunds; owns the orders table. [2026-12-21]
- `api:migrations/` — schema changes; one file per change. [2026-12-21]
```

- **Repos**: one line per repo found by `/coding-setup`. Both normal repos and valid linked worktrees are listed.
- **Areas**: one line per place worth knowing, as `` `<repo>:<path>` `` (repo folder name, or `.` for a single repo), what it's for, and the date it was confirmed. Not every folder: only the ones a task would otherwise have to hunt for.

## 3. GLOSSARY.md: what words mean

```markdown
<!-- glossary: budget=80 stale_days=90 -->
## Terms
- **Checkout** (cart, payment) — the flow from cart to paid order. → Orders, Refunds. Trap: amounts are in cents. see web:src/checkout/ [2026-12-21]
- **Orders** — paid purchases; written only by api payments, read elsewhere. → Checkout. see api:services/payments/ [2026-12-21]
```

- One line per term: aliases, what it means *here*, `→` related terms, an optional trap, an optional `see <repo>:<path>`, the date.
- Related terms are just other terms: grepping one finds every line that mentions it.
- Databases, endpoints and queues go as plain text (`db:orders.status`); they aren't checked.

## 4. Keeping them small and true

- **Only what costs a search.** Never write what a file name, README, config or the code already says plainly.
- **Write at the end of a task, not during it**, and only when you had to search past the map or ask what a word meant. At most two lines per task, across both files. Update an existing line before adding one.
- **Fix on the spot**: correct confirmed shared facts in place; a branch-only difference is not a stale shared pointer.
- **Budget** is in each file's header. Full means merge or drop, never grow.
- **One truth per line**: replace it when things change; never keep the old version next to it.
- No secrets, tokens or personal data, ever.

## 5. map-check

`scripts/map-check` (in this skill's folder), run from the project root, checks every `<repo>:<path>` in both files against that repo's default branch, and flags stale or undated lines and files over budget. It only reports. Run it when a line you rely on looks off, or every so often.

## 6. Working on code

- Inspect the actual target branch and working tree first; use the default branch for comparison or shared facts. Do not switch branches, discard changes, or overwrite unrelated work.
- Read the target repo's `AGENTS.md` and README before editing.
- Smallest change that meets the goal. Don't touch public APIs, schemas or generated files unless the task needs it.
- Run the repo's lint and tests; report the exact commands and results. Never claim a pass you didn't run.
- Commit, push, deploy or change anything shared only when the user asks for that step.

## 7. Precedence

Safety rules can be tightened by a repo, never relaxed. Otherwise the most specific instruction wins: the repo's `AGENTS.md`, then the project's, then this skill.
