from dataclasses import dataclass, replace


@dataclass(frozen=True)
class Subscription:
    plan: str
    expires: int
    benefits: tuple
    paid: frozenset = frozenset()


def renew(state, *, today, days, plan, payment_id, confirmed):
    """Pure state transition; dates represented as whole days."""
    if days <= 0 or not payment_id:
        raise ValueError("positive days and payment ID required")
    if not confirmed or plan != state.plan or payment_id in state.paid:
        return state
    return replace(
        state,
        expires=max(today, state.expires) + days,
        paid=state.paid | {payment_id},
    )
