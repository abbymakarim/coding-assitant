# LIGHT track

For small, clear, low-risk changes (criteria in SKILL.md Step 0). One file, one approval. The goal is the same discipline as the full track — know the intended behavior, verify facts, have a real acceptance check — without the paperwork.

## Steps

1. **Read the code** around the change. Cite `file:line` for the current behavior.
2. **Write `brief.md`** from `assets/brief-template.md`. Keep it short — if a section would be "n/a", delete it.
   - State current vs intended behavior in one or two lines each.
   - List the exact change(s).
   - Give one or two acceptance checks: a test that fails before the fix and passes after it, plus the command to run.
   - Note any assumption you couldn't verify.
   - Sensitive path (money / entitlement / auth / data-loss): add the **Sensitive-path check** section from the template, each item answered with `file:line` or a test. The item the change's safety mostly rests on is proven by running real code (a test or small script), not only by `file:line`.
3. **Self-check** (no subagent): re-read the brief against the code once, looking specifically for other callers of what you're changing, boundary conditions, and whether the "obvious" intended behavior is actually obvious. Factual doubts (other callers, edge values, what data actually looks like) → keep investigating until settled. Only business questions, or facts you genuinely can't settle from the repo, go to the user — and consider whether this is still LIGHT.
4. **Approval gate**: run `check.sh <folder> brief`, fix every FAIL, then show the user the brief summary (a few lines). On approval (or within a recorded autonomy boundary), set `Status: APPROVED`. Implement only with granted authorization.
5. **Implement**: follow `references/implement-phase.md` (Steps 1, 2a, 3, 4, 6, 7) with the brief's task list as the execution plan; you implement it directly, test first. An independent diff review is optional: the checks plus your sign-off are the review. Use an available reviewer for surprising changes.

## Escalate when

- a contract, schema, or migration shows up,
- other services or repos turn out to be affected,
- a sensitive-path change needs an owner decision on the rule, or existing data must be fixed,
- the intended behavior needs a product decision,
- the diff is growing past a handful of files.

On escalation: tell the user why and which tier it moves to, then start the spec phase using the brief as input.
