# TK-<n>: <title>

- **Repo / branch:** `<repo>` / `<branch>` · **Depends on:** <TK-n, or none> · **Size:** <files>, ~<lines> lines
- **Feature folder:** `<path>` (for reporting only; everything needed is in this file)

<!-- This file is the agent's whole brief. Complete without spec.md, plan.md or searching. Restating the spec here is intended. -->

## Why
<The problem in 2–3 lines.> This ticket delivers:
- **AC-<n>:** Given <state>, when <action>, then <observable result>. <!-- full text, copied -->

## What
- <Exact behavior and rules, with numbers, windows, limits.>

## Where
| File | Lines | What is there today |
|---|---|---|
| `<path>` | <a–b> | <one line> |

Pattern to follow: `<path:line>` — <what to copy from it>.

## How
### T-<n>: <short name>
1. <Change, precisely: function, field, condition, value.>
- Contract (if any): `<field>`: <type>, <nullable?>, <default>, <who reads it>.

## Edge cases & errors
| Case | Expected handling | Test |
|---|---|---|
| <e.g. user in 2 groups / field empty / retry / at the limit> | <exact result, message, status code> | `<test name>` |

## Tasks (test first)
| Task | Test to write first | Command | Fails before because |
|---|---|---|---|
| T-<n> | `<test name>` in `<file>` | `<command>` | <expected failure> |

## Don't
- Don't edit files not listed in **Where** (generated output of a listed regen command excepted).
- <Generated code: run `<command>` instead of editing.>
- <Other limits.>

## Done when
- `<command>` passes; `<lint/build command>` passes; the pre-ticket to post-ticket snapshot diff shows only **Where** (or listed generated output), including new files.
- Report: task IDs, snapshot IDs, files changed, failing-before line, passing-after command. If anything here doesn't match the code, or a case isn't covered, stop and ask the orchestrator; don't decide it yourself.
