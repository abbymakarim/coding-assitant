import unittest
from renewal import Subscription, renew


class RenewalTests(unittest.TestCase):
    def setUp(self):
        self.state = Subscription("pro", 20, ("reports",))

    def apply(self, state=None, **changes):
        args = dict(today=10, days=30, plan="pro",
                    payment_id="p1", confirmed=True)
        return renew(state or self.state, **(args | changes))

    def test_active(self):
        self.assertEqual(self.apply().expires, 50)

    def test_expired(self):
        self.assertEqual(self.apply(today=25).expires, 55)

    def test_unconfirmed(self):
        self.assertEqual(self.apply(confirmed=False), self.state)

    def test_downgrade(self):
        self.assertEqual(self.apply(plan="basic"), self.state)

    def test_duplicate(self):
        first = self.apply()
        self.assertEqual(self.apply(first), first)
        self.assertEqual(self.apply(first, payment_id="p2").expires, 80)

    def test_retry_failed(self):
        failed = self.apply(confirmed=False)
        self.assertEqual(self.apply(failed).expires, 50)

    def test_preserves_benefits(self):
        result = self.apply()
        self.assertEqual((result.plan, result.benefits),
                         (self.state.plan, self.state.benefits))

    def test_invalid(self):
        with self.assertRaises(ValueError):
            self.apply(days=0)
        with self.assertRaises(ValueError):
            self.apply(payment_id="")
