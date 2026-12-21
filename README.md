# coding-assistant: project memory for coding agents

A small, self-checking memory for a code project: one repo, a monorepo, or a folder of many repos. It remembers what the codebase's words mean, how its parts connect, and the traps, and it checks those notes against the code so they don't rot.

It's the coding companion to [personal-assistant](https://github.com/abbymakarim/personal-assistant), which remembers *you*. Each works alone. Installed together, they stay apart: facts about you go to `~/.brain`; facts about a codebase go to that project's `MAP.md`.

---

## What it looks like

At the project root, beside your repos:

```
MAP.md        one line per keyword in this codebase, with a size budget
notes/        progress on work that may need resuming
journal/      one short record per finished task
```

`MAP.md`:

```markdown
<!-- map: budget=80 stale_days=90 -->
## Checkouts
- `web/` — Node (package.json), default branch origin/main
- `api/` — Go (go.mod), default branch origin/main

## Keywords
- **Checkout** (cart, payment) — web calls payments-api, which writes orders. → Orders, Refunds. Trap: amounts are in cents. see web:src/checkout/ [2026-12-21]
- **Orders** — owned by payments-api; other services read a replica, never write. → Checkout. see api:services/orders/ [2026-12-21]
```

- **Only what a search would have to rediscover.** What the code, configs or `git log` already say is never written down; derived facts go stale, the code doesn't.
- **Keywords are the links.** Grepping "Orders" also finds "Checkout", because that line mentions it.
- **`see <repo>:<path>`** points into a repo by folder name (`.` for a single repo). Databases and endpoints are plain text and aren't checked.
- **A hard budget.** Full means merge or drop, never grow.

---

## How it works

```
new task ──> past work first ──> work ──> /coding-done ──> map-check
             grep MAP, notes,    notes     archive note,       flags moved paths,
             journal (leads,     only      journal record,     stale lines, budget;
             verify)                       ≤2 map lines        never rewrites
```

- **Past work first.** Before investigating, the agent greps the map, notes and journal for the task's terms. Hits are leads, verified against the code before they're trusted.
- **Nothing is written to the map mid-task.** Consolidation happens once, at `/coding-done`, at most two lines per task.
- **Default branch, not your checkout.** The agent reads how things work in production; your local copy may be on a feature branch.

### map-check

```bash
~/.claude/skills/coding/scripts/map-check            # from the project root
~/.claude/skills/coding/scripts/map-check --fetch    # git fetch every repo first
~/.claude/skills/coding/scripts/map-check --strict   # exit 1 on findings (CI, hooks)
```

```
MISSING  line 10   Ghost: api:old/path.go not on origin/main
STALE    line 9    Tier: last confirmed 2026-01-02 (353 days ago)
map-check: 4 keyword lines, budget 80, stale after 90 days
repos: api(origin/main) web(origin/main)
2 finding(s)
```

- Finds repos by their `.git` directory and **skips worktrees** (a `.git` file), so feature checkouts aren't counted twice.
- Checks each hint on the repo's **default branch** (`origin/HEAD`, else `origin/main`, `origin/master`, `HEAD`).
- Reports `MISSING`, `UNKNOWN` repo, `STALE`, `NODATE`, `OVER` budget. It only reports.
- Plain bash; macOS bash 3.2 and GNU or BSD `date`.

---

## Install

### As a Claude Code plugin

```
/plugin marketplace add abbymakarim/coding-assitant
/plugin install coding@coding-assistant
```

Plugin skills are namespaced, e.g. `/coding:coding-setup`.

### With the install script

```bash
git clone https://github.com/abbymakarim/coding-assitant.git
cd coding-assitant
./install.sh              # into ~/.claude/skills (every project)
./install.sh --project    # into ./.claude/skills (run from your project)
./install.sh --force      # replace an older install
```

### Then, per project

Open Claude Code at the project root and run `/coding-setup`. It lists the repos it finds, creates `MAP.md` (keywords empty), `notes/` and `journal/`, and adds a few lines to `AGENTS.md` (plus `@AGENTS.md` in `CLAUDE.md`).

### Other agents

Plain markdown and one bash script. Any agent that reads `AGENTS.md` follows the snippet; point it at `skills/coding/SKILL.md` for the full rules.

---

## Use

| Command | For |
|---|---|
| `/coding-setup` | Set up memory in a project, once |
| `/coding-task` | A feature or change: goal, "done when", boundary, then implement and verify |
| `/coding-bug` | A bug: one round of intake, a bounded search, root cause with `file:line` |
| `/coding-research` | A question about the codebase or a technical choice, with a stop rule |
| `/coding-done` | Close the task: archive the note, journal record, ≤2 map lines, map-check |

The `coding` skill itself (the rules) loads on its own when a task is about code.

## Settings

`MAP.md` first line: `<!-- map: budget=80 stale_days=90 -->`

## Layout

```
.claude-plugin/        plugin.json, marketplace.json
skills/
  coding/              the rules, and scripts/map-check
  coding-setup/        setup, and templates/ (MAP.md, AGENTS snippet)
  coding-task/  coding-bug/  coding-research/  coding-done/
install.sh
```

## Design notes

- Store only what a grep can't tell you.
- One writer moment (`/coding-done`) instead of note-taking while working.
- One line per keyword, replaced when it changes, under a hard budget.
- Old memory is a lead, verified before it's trusted.
- Checks are a plain script; the agent decides what to change.
