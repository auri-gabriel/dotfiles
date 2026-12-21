"""Domain objects used by the importer."""

from dataclasses import dataclass
from datetime import date
from decimal import Decimal


@dataclass(frozen=True)
class Transaction:
    date: date
    amount: Decimal
    fitid: str
    memo: str


@dataclass(frozen=True)
class Statement:
    currency: str
    start: date
    end: date
    closing_balance: Decimal
    balance_asof: date
    transactions: tuple[Transaction, ...]


@dataclass(frozen=True)
class Rule:
    name: str
    pattern: str
    account: str
    kind: str

