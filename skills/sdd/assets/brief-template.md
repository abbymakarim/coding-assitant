# Brief: <title>

- **Status:** DRAFT | APPROVED
- **Track:** LIGHT — <one-line reason it qualifies>
- **Ticket:** <link>

## Behavior
- **Now:** <current behavior> (`file:line`)
- **Intended:** <intended behavior>

## Change
- `<path>`: <exact change>

## Acceptance
- <test that fails before the fix and passes after> — `<command>`

## Sensitive-path check
<!-- Only for money / entitlement / auth / data-loss paths; delete otherwise. Each line: file:line or test name. -->
- **Failure leaves state unchanged:** <evidence>
- **Boundaries** (zero, exact limit, missing value): <evidence>
- **Retries / double calls:** <evidence>
- **Who may call it:** <evidence>
- **Proven by a run:** <the item the safety mostly rests on> — `<command>` → <result>

## Tasks
### T-1: <title>
- **Files:** `<exact/path>` — pattern to follow: `<path:line>`
- **Change:** <what to change>
- **Acceptance:** `<exact command>`

## Notes
- <unverified assumptions, anything the reviewer should look at>
