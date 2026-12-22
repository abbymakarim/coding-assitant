# TK-1: renewal transition
## Why
Deliver AC-1, AC-2 and AC-4: renew an existing plan without dropping benefits.
## What
Extend from max(today, expiry) by positive days only after confirmed payment. A different plan or unconfirmed payment leaves the original state unchanged.
## Where
renewal.py; test_renewal.py.
## How
Return an immutable replacement with the new expiry; preserve plan and benefits.
## Edge cases
Active, expired, changed plan, missing payment confirmation, invalid duration.
## Done when
The active/expired, no-change, and preserve-benefits tests pass.
