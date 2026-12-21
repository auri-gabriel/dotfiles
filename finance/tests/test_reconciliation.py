import unittest
from datetime import date
from decimal import Decimal
from types import SimpleNamespace

from accounting.importer import _reconciliation


class ReconciliationTests(unittest.TestCase):
    def test_reconciles_opening_balance_plus_statement_movement(self):
        statement = SimpleNamespace(closing_balance=Decimal("110.00"), transactions=(SimpleNamespace(amount=Decimal("10.00")),))
        result = _reconciliation(statement, (date(2025, 12, 31).isoformat(), Decimal("100.00")))
        self.assertIn("reconciliation: OK", result)

    def test_reports_unavailable_without_opening_balance(self):
        statement = SimpleNamespace(closing_balance=Decimal("110.00"), transactions=())
        self.assertIn("unavailable", _reconciliation(statement, None))

