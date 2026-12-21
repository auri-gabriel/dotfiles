import unittest
from datetime import date
from decimal import Decimal
import tempfile
from pathlib import Path

from accounting.models import Rule, Transaction
from accounting.rules import classify, load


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

    def test_local_settings_override_shared_configuration(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "rules.toml").write_text('bank_account = "Assets:Bank:Shared"\n', encoding="utf-8")
            (root / "local.toml").write_text('opening_date = "2026-10-31"\nopening_balance = "1737.76"\n', encoding="utf-8")
            settings, rules = load(root / "rules.toml")
        self.assertEqual(settings["opening_date"], "2026-10-31")
        self.assertEqual(settings["opening_balance"], "1737.76")
        self.assertEqual(settings["bank_account"], "Assets:Bank:Shared")
        self.assertEqual(rules, ())

