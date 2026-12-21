"""Parse the limited OFX 1.02 SGML subset emitted by Itaú."""

from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path
import re

from .models import Statement, Transaction


class OfxError(ValueError):
    """Raised when an OFX statement does not meet the import contract."""


def _value(text: str, tag: str, required: bool = True) -> str | None:
    match = re.search(rf"<{tag}>([^<\r\n]*)", text)
    if match:
        return match.group(1).strip()
    if required:
        raise OfxError(f"Missing OFX field: {tag}")
    return None


def _date(value: str, field: str) -> date:
    if len(value) < 8 or not value[:8].isdigit():
        raise OfxError(f"Invalid {field}: {value!r}")
    return date(int(value[:4]), int(value[4:6]), int(value[6:8]))


def _money(value: str, field: str) -> Decimal:
    try:
        amount = Decimal(value)
    except InvalidOperation as error:
        raise OfxError(f"Invalid {field}: {value!r}") from error
    if amount.as_tuple().exponent < -2:
        raise OfxError(f"{field} has more than two decimal places: {value!r}")
    return amount.quantize(Decimal("0.01"))


def parse(path: Path) -> Statement:
    raw = path.read_bytes()
    try:
        text = raw.decode("ascii")
    except UnicodeDecodeError:
        text = raw.decode("cp1252")

    if _value(text, "CURDEF") != "BRL":
        raise OfxError("Only BRL statements are supported")
    start = _date(_value(text, "DTSTART"), "DTSTART")
    end = _date(_value(text, "DTEND"), "DTEND")
    closing_balance = _money(_value(text, "BALAMT"), "BALAMT")
    balance_asof = _date(_value(text, "DTASOF"), "DTASOF")

    transactions: list[Transaction] = []
    for block in re.findall(r"<STMTTRN>(.*?)(?=</STMTTRN>|<STMTTRN>|</BANKTRANLIST>)", text, re.S):
        fitid = _value(block, "FITID")
        memo = _value(block, "MEMO")
        amount = _money(_value(block, "TRNAMT"), "TRNAMT")
        transaction_date = _date(_value(block, "DTPOSTED"), "DTPOSTED")
        if not fitid or not memo:
            raise OfxError("Each transaction must have FITID and MEMO")
        transactions.append(Transaction(transaction_date, amount, fitid, memo))

    if not transactions:
        raise OfxError("Statement contains no transactions")
    if len({item.fitid for item in transactions}) != len(transactions):
        raise OfxError("Statement contains duplicate FITID values")
    return Statement("BRL", start, end, closing_balance, balance_asof, tuple(transactions))

