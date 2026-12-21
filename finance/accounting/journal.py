"""Append-only Ledger journal rendering and duplicate inspection."""

from datetime import date
from decimal import Decimal
from pathlib import Path
import re

from .models import Rule, Transaction

IMPORT_ID = re.compile(r"; import-id: itau:([^\s;]+)")


def imported_ids(path: Path) -> set[str]:
    if not path.exists():
        return set()
    return {match.group(1) for line in path.read_text(encoding="utf-8").splitlines() if (match := IMPORT_ID.search(line))}


def _amount(value: Decimal) -> str:
    return f"{value.quantize(Decimal('0.01')):.2f} BRL"


def render(transaction: Transaction, bank_account: str, account: str, kind: str, review_reason: str | None = None) -> str:
    amount = transaction.amount
    bank_posting = amount
    balancing_posting = -amount
    flag = " ; status: review; " + review_reason if review_reason else ""
    return (
        f"{transaction.date.isoformat()} * {transaction.memo}  ; import-id: itau:{transaction.fitid}; kind: {kind}{flag}\n"
        f"    {bank_account}  {_amount(bank_posting)}\n"
        f"    {account}  {_amount(balancing_posting)}\n"
    )


def render_opening(opening_date: date, amount: Decimal, bank_account: str, marker: str) -> str:
    return (
        f"{opening_date.isoformat()} * Opening balance  ; opening-balance: itau:{marker}\n"
        f"    {bank_account}  {_amount(amount)}\n"
        "    Equity:Opening Balances\n"
    )

