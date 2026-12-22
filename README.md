# coding-assistant: spec-driven development for coding agents

Stop your agent from building the wrong thing. **SDD** resolves behavior and edge cases before coding, turns the agreed specification into executable tickets, and verifies each change against real evidence. It is designed for everyday changes as well as risky multi-repo backend work, and works across coding agents.

An optional companion skill maintains a small **MAP.md** (where things are) and **GLOSSARY.md** (what project terms mean). Use either independently; SDD can consult both during discovery without requiring them. It's the coding companion to [personal-assistant](https://github.com/abbymakarim/personal-assistant).

## SDD: spec-driven development

`/sdd` takes a change from request to sign-off. Every request is sized first: **LIGHT** stays in one session with one `brief.md`; **NORMAL** and **HIGH_RISK** run three phases (Spec, Plan, Implement), with Orchestrator, Planner and Implementor roles. Use separate sessions when possible, or switch roles explicitly in one session. Interactive approval is the default; explicitly agreed bounded autonomy can avoid repeated prompts without inventing requirements. Each ticket is verified against its own snapshot, including new files; no commit or push is required. Files in the feature folder are the source of truth, and `assets/check.sh` must pass before every gate.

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

**See it in action:** [subscription renewal example](examples/renewal/README.md) — illustrative decisions, spec, tickets, implementation and executable tests.

The Bash checker validates structure and traceability, not semantic truth. Run the regression suite with `bash tests/run.sh`.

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
2. **It reads the code there**, in the target worktree; the default branch is for shared or released behavior. The code always wins: correct shared pointers only when the underlying shared fact is confirmed to be wrong.
3. **At the end of the task**, and only if it had to search past the map or ask what a word meant, it adds or updates **at most two lines** across both files, and says which. Most tasks add nothing.

Never written down: anything a file name, README, config or the code already says plainly. Derived facts go stale; the code doesn't.

## map-check

Set `CODING_SKILL_DIR` to the installed `coding` skill directory (for a clone, use its absolute `skills/coding` path).

```bash
bash "$CODING_SKILL_DIR/scripts/map-check"             # from project root
bash "$CODING_SKILL_DIR/scripts/map-check" --fetch     # fetch repos first
bash "$CODING_SKILL_DIR/scripts/map-check" --strict    # exit 1 on findings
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

- Finds normal repositories and linked worktrees (a `.git` directory or file).
- Checks every `<repo>:<path>` on that repo's default branch. A map area must name a real repo; a glossary `see` with another prefix (`db:`, `queue:`) is treated as plain text.
- Flags stale and undated lines, and files over budget. It only reports.
- Plain bash; macOS bash 3.2 and GNU or BSD `date`.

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

For SDD alone, run `/sdd`. For optional project memory, open Claude Code at the project root and run `/coding-setup`. It lists the repos, sketches the obvious top-level areas it can see, creates an empty glossary, and adds a few lines to `AGENTS.md` (plus `@AGENTS.md` in `CLAUDE.md`).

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
