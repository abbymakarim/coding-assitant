---
name: coding-done
description: Close a coding task and consolidate project memory — update and archive the note, add or merge at most two MAP.md lines, run map-check, write a journal record. Use when the user types /coding-done or says "mark as done" for coding work.
disable-model-invocation: true
---

# Coding done

The only step that writes the map.

## 1. Note

If `notes/NOTES-<session-id>.md` exists, bring it up to date. No open issues → move it to `notes/archive/`. Open issues → keep it and list them in the record.

## 2. MAP.md (at most 2 lines)

Did this task cost a search to understand a term, a connection between parts, or a trap the next task would hit again? Use the sorting table in the `coding` skill. If yes:

- Line exists → update it and its date.
- No line → add one.
- Over budget → merge or drop a line first.

A task that taught nothing new adds nothing. That's normal.

## 3. map-check

Run the `coding` skill's `scripts/map-check` from the project root (installed by `install.sh`: `~/.claude/skills/coding/scripts/map-check`). For each finding:

- moved path → fix the hint if you can confirm the new place;
- missing path you can't place → drop the hint, keep the meaning;
- stale line this task confirmed → refresh the date.

Don't chase lines this task never touched; mention them in one line.

## 4. Journal

`journal/YYYY-MM-DD-<slug>.md`, plus one line in `journal/INDEX.md`:
`- YYYY-MM-DD — [<name>](<file>.md) — <one-line summary> — session <id>`

```markdown
# <What is done>

- **Done:** YYYY-MM-DD
- **Session:** <id>
- **Repos / PRs:** <branches or PR links>

## Summary
- <what was delivered, key decisions: 2–6 bullets>

## Remaining
- <open issues, or "None">

## Map changes
- <lines added or changed, or "None">
```

No secrets, tokens, credentials or personal data.

## 5. Reply

Three lines at most: what was recorded, what changed in the map, anything map-check flagged that's still open.
