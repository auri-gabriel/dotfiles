import unittest
from datetime import date
from decimal import Decimal

from accounting.models import Rule, Transaction
from accounting.rules import classify


class RuleTests(unittest.TestCase):
    def test_unique_rule_match_is_deterministic(self):
        rules = (Rule("food", "IFOOD", "Expenses:Food", "expense"),)
        rule, reason = classify(Transaction(date.today(), Decimal("-1.00"), "1", "PIX IFOOD"), rules)
        self.assertEqual(rule.account, "Expenses:Food")
        self.assertEqual(reason, "matched")

    def test_no_match_is_review(self):
        rule, reason = classify(Transaction(date.today(), Decimal("-1.00"), "1", "UNKNOWN"), ())
        self.assertIsNone(rule)
        self.assertEqual(reason, "no matching rule")

    def test_multiple_matches_are_ambiguous(self):
        rules = (Rule("one", "PIX", "Expenses:One", "expense"), Rule("two", "PIX", "Expenses:Two", "expense"))
        rule, reason = classify(Transaction(date.today(), Decimal("-1.00"), "1", "PIX UNKNOWN"), rules)
        self.assertIsNone(rule)
        self.assertIn("multiple matching rules", reason)

