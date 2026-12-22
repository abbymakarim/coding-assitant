# Example: subscription renewal

Request: "Add subscription renewal." This is a deliberately small, runnable **illustrative** feature (not a production payment integration or an actual customer transcript).

The interview closes five decisions: renew from the later of today/expiry; no plan downgrade during renewal; activate only on confirmed payment; duplicate payment IDs never extend twice; existing benefits remain unchanged. Failed payment leaves state untouched. A paid-but-unactivated payment is retried with the same ID. In a real system, persistence/atomicity, payment authentication, concurrency and rollout must also be specified and verified.

Read the [spec](feature/spec.md), [plan](feature/plan.md) and [tickets](feature/tickets/) for traceability. The example uses a pure function, with atomic persistence explicitly out of scope; it cannot prove production transaction guarantees.

Run from this directory:

```sh
python3 -m unittest -v test_renewal.py
```

Tests cover previous active/expired subscriptions, failed payment, downgrade rejection, duplicate IDs, and preserved benefits. The repository regression suite checks the example artifacts as well as the scripts. The example is a worked fixture, not a claim that an independent AI agent completed a benchmark.
