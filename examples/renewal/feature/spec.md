# Spec: subscription renewal

- **Status:** APPROVED
- **Tier:** HIGH_RISK — entitlement behavior
- **Owner:** illustrative example

## Owner summary
Renew for the existing plan only after confirmed payment. Extend from the later of today or current expiry by the requested positive period, keep benefits, and apply each payment ID once. A failed payment or downgrade changes nothing. The example models state transition only; payment authentication, persistence, concurrency and production rollout are excluded.

## Problem
A renewal must work for active and expired subscriptions without dropping benefits or duplicating entitlement.

## Scope
- In: pure renewal state transition.
- Out: network payments, storage, concurrency, plan changes.

## Acceptance criteria
- **AC-1:** Given an active or expired subscription and confirmed payment, when renewing for a positive period, extend from the later of today and expiry.
- **AC-2:** Given unconfirmed payment or a requested change of plan, return the original state.
- **AC-3:** Given an applied payment ID, return the original state on retry.
- **AC-4:** Given successful renewal, preserve the existing plan and benefits.

## Design
### Approach
Use an immutable state value and return replacement state; the caller would persist it atomically. Reject nonpositive periods and empty IDs.

### Claims ledger
| # | Claim | Status | Evidence |
|---|---|---|---|
| C-1 | The fixture has no external side effects | VERIFIED | renewal.py: renew function |

**Safety fact** (HIGH_RISK): repeated confirmed payment IDs leave expiry unchanged; demonstrated by the duplicate-payment unit test.

### Sequencing & rollback
First state transition, then duplicate guard. Rollback: revert the illustrative pure function; no production data.

## Decision log
- Example decisions established by the fixture author; no real owner approval or deployment implied.
