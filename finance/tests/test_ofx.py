import tempfile
import unittest
from decimal import Decimal
from pathlib import Path

from accounting.ofx import OfxError, parse


OFX = """OFXHEADER:100
DATA:OFXSGML
VERSION:102
ENCODING:USASCII
<OFX><BANKMSGSRSV1><STMTRS><CURDEF>BRL
<DTSTART>20260101100000[-03:EST]<DTEND>20260131100000[-03:EST]
<BANKTRANLIST>
<STMTTRN><TRNTYPE>DEBIT<DTPOSTED>20260102100000[-03:EST]<TRNAMT>-10.10<FITID>A1<MEMO>Test purchase
</STMTTRN>
<STMTTRN><TRNTYPE>CREDIT<DTPOSTED>20260103100000[-03:EST]<TRNAMT>10.10<FITID>A2<MEMO>Test income
</STMTTRN></BANKTRANLIST><LEDGERBAL><BALAMT>100.00<DTASOF>20260131100000[-03:EST]
</STMTRS></BANKMSGSRSV1></OFX>"""


class OfxTests(unittest.TestCase):
    def test_parses_statement_metadata_and_exact_amounts(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "statement.ofx"
            path.write_text(OFX, encoding="ascii")
            statement = parse(path)
        self.assertEqual(statement.currency, "BRL")
        self.assertEqual(statement.start.isoformat(), "2026-01-01")
        self.assertEqual(statement.transactions[0].amount, Decimal("-10.10"))
        self.assertEqual(statement.closing_balance, Decimal("100.00"))

    def test_rejects_non_brl_statement(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "statement.ofx"
            path.write_text(OFX.replace("<CURDEF>BRL", "<CURDEF>USD"), encoding="ascii")
            with self.assertRaises(OfxError):
                parse(path)

