# coding-assistant: a map and a glossary for coding agents

The code is the source of truth, and rereading it is fine. What wastes time is searching the whole project to find the right place, or guessing what a word means in this codebase. This pack gives an agent two small files that fix exactly that, and nothing else:

- **MAP.md**: where things are.
- **GLOSSARY.md**: what the project's words mean, and where each one lives.

No notes, no logs, no history to bloat. The agent reads the map, opens the code, and works. It works for one repo, a monorepo, or a folder of many repos.

It also ships **`sdd`**, a spec-driven development skill for larger changes: size the work, agree a spec, let a Planner write tickets, and build them test first behind approval gates. See [SDD](#sdd-spec-driven-development) below.

It's the coding companion to [personal-assistant](https://github.com/abbymakarim/personal-assistant), which remembers *you*. Each works alone; together they never share files.

---

## The two files

`MAP.md`:

```markdown
<!-- map: budget=60 stale_days=90 -->
## Repos
- `web/` — Node (package.json), default branch origin/main
- `api/` — Go (go.mod), default branch origin/main

## Areas
- `web:src/checkout/` — cart and payment UI; calls api payments. [2026-12-21]
- `api:services/payments/` — payment intents, refunds; owns the orders table. [2026-12-21]
```

`GLOSSARY.md`:

```markdown
<!-- glossary: budget=80 stale_days=90 -->
## Terms
- **Checkout** (cart, payment) — the flow from cart to paid order. → Orders, Refunds. Trap: amounts are in cents. see web:src/checkout/ [2026-12-21]
- **Orders** — paid purchases; written only by api payments. → Checkout. see api:services/payments/ [2026-12-21]
```

- `<repo>:<path>` names a repo by its folder (`.` for a single repo).
- Related terms after `→` are just other terms: grepping "Orders" also finds "Checkout".
- Databases, endpoints and queues are plain text (`db:orders.status`).
- Each file has a hard budget. Full means merge or drop, never grow.

## How it works

1. **Before searching**, the agent looks up the task's terms in the glossary and picks the area from the map.
2. **It reads the code there**, on the default branch, not a local feature branch. The code always wins: if it disagrees with a line, the line gets fixed.
3. **At the end of the task**, and only if it had to search past the map or ask what a word meant, it adds or updates **at most two lines** across both files, and says which. Most tasks add nothing.

Never written down: anything a file name, README, config or the code already says plainly. Derived facts go stale; the code doesn't.

## map-check

```bash
~/.claude/skills/coding/scripts/map-check            # from the project root
~/.claude/skills/coding/scripts/map-check --fetch    # git fetch every repo first
~/.claude/skills/coding/scripts/map-check --strict   # exit 1 on findings (CI, hooks)
```

```
MISSING  MAP.md       line 7    api:old/: api:old not on origin/main
STALE    MAP.md       line 8    web:src/legacy/: last confirmed 2026-01-01 (354 days ago)
NODATE   GLOSSARY.md  line 5    Refunds: no [YYYY-MM-DD] date
MAP.md: 3 lines, budget 60, stale after 90 days
GLOSSARY.md: 3 lines, budget 80, stale after 90 days
repos: api(origin/main) web(origin/main)
3 finding(s)
```

- Finds repos by their `.git` directory and skips worktrees (a `.git` file).
- Checks every `<repo>:<path>` on that repo's default branch. A map area must name a real repo; a glossary `see` with another prefix (`db:`, `queue:`) is treated as plain text.
- Flags stale and undated lines, and files over budget. It only reports.
- Plain bash; macOS bash 3.2 and GNU or BSD `date`.

## SDD: spec-driven development

`/sdd` takes a change from request to sign-off. Every request is sized first: **LIGHT** stays in one session with one `brief.md`; **NORMAL** and **HIGH_RISK** run three phases (Spec, Plan, Implement), with Orchestrator, Planner and Implementor roles. Use separate sessions when possible, or switch roles explicitly in one session. The owner approves the spec and any large tickets, authorizes implementation, and receives the final sign-off. Files in the feature folder are the source of truth, and `assets/check.sh` must pass before every gate.

```mermaid
flowchart TD
    A[Read code and size work] --> B{Risk tier}
    B -->|LIGHT| C[Brief and acceptance check]
    C --> D[Owner approves brief]
    D --> E[Test-first implementation and sign-off]
    B -->|NORMAL or HIGH_RISK| F[Map system and clarify decisions]
    F --> G[Owner approves decision summary]
    G --> H[Write approved spec]
    H --> I[Planner creates tasks and tickets]
    I --> J[Orchestrator reviews plan]
    I -->|Spec gap| F
    J --> K[Owner authorizes implementation]
    K --> L[Implement tickets test-first]
    L --> M[Verify each ticket and review diff]
    M --> N[Report result and sign off]
```

No session manager is required. The workflow uses portable Markdown files and a Bash checker. Herdr and its SDD board are optional integrations ([original Claude/Herdr diagram](docs/sdd-flow.png)); native agent delegation, manual handoffs and a single-session fallback are supported.

---

## Install

### As a Claude Code plugin

```
/plugin marketplace add abbymakarim/coding-assitant
/plugin install coding@coding-assistant
```

Plugin skills are namespaced, e.g. `/coding:coding-setup`.

### With the Claude Code install script

```bash
git clone https://github.com/abbymakarim/coding-assitant.git
cd coding-assitant
./install.sh              # into ~/.claude/skills (every project)
./install.sh --project    # into ./.claude/skills (run from your project)
./install.sh --force      # replace an older install
```

### Then, per Claude Code project

Open Claude Code at the project root and run `/coding-setup`. It lists the repos, sketches the obvious top-level areas it can see, creates an empty glossary, and adds a few lines to `AGENTS.md` (plus `@AGENTS.md` in `CLAUDE.md`).

### Other agents

Use your agent's SKILL.md installation mechanism or point it at the relevant `skills/<name>/SKILL.md` (including `coding-setup` for setup and `sdd` for SDD). Run `coding-setup` in your project to create the portable `AGENTS.md` pointer. The SDD workflow needs local file access and Bash for `assets/check.sh`; role handoffs use whatever session tools are available.

## Use

| Command | For |
|---|---|
| `/coding-setup` | Create `MAP.md` and `GLOSSARY.md` in a project, once |
| `/coding-task` | Any coding request: a change, a bug, or a question. One round of intake, work from the map, report what was verified |
| `/sdd` | Spec-driven development for larger changes: size the work (LIGHT / NORMAL / HIGH_RISK), approved spec, Planner tickets, test-first Implementor sessions, gated sign-off |

The `coding` skill (the rules) loads on its own when a task is about code.

## Layout

```
.claude-plugin/        plugin.json, marketplace.json
skills/
  coding/              the rules, and scripts/map-check
  coding-setup/        setup, and templates/ (MAP.md, GLOSSARY.md, AGENTS snippet)
  coding-task/         change, bug or question
  sdd/                 spec-driven development: references/ (phases), assets/ (templates, check.sh)
install.sh
```
