# TK-2: idempotent retry
## Why
Deliver AC-3: a duplicate confirmed payment never extends the expiry twice.
## What
Track applied payment IDs in immutable state. Repeated IDs leave state unchanged.
## Where
renewal.py; test_renewal.py.
## How
Check the ID before applying the transition; return the updated ID set with the new expiry.
## Edge cases
Repeated ID, distinct successive payment IDs, previously failed payment retried.
## Done when
The duplicate and retry tests pass.
