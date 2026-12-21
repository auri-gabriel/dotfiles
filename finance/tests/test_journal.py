import tempfile
import unittest
from datetime import date
from decimal import Decimal
from pathlib import Path

from accounting.journal import imported_ids, render
from accounting.models import Transaction


class JournalTests(unittest.TestCase):
    def test_render_is_balanced_and_preserves_memo_and_id(self):
        transaction = Transaction(date(2026, 1, 2), Decimal("-10.10"), "FIT-1", "Original description")
        text = render(transaction, "Assets:Bank:Checking", "Expenses:Food", "expense")
        self.assertIn("Original description", text)
        self.assertIn("import-id: itau:FIT-1", text)
        self.assertIn("-10.10 BRL", text)
        self.assertIn("10.10 BRL", text)

    def test_imported_ids_are_read_without_rewriting_journal(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "journal.dat"
            path.write_text("2026-01-01 * Entry ; import-id: itau:A1; kind: expense\n", encoding="utf-8")
            self.assertEqual(imported_ids(path), {"A1"})

