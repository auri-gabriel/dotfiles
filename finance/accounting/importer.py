"""Command-line importer for Itaú OFX statements."""

from argparse import ArgumentParser
from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path
import sys

from . import journal
from .ofx import OfxError, parse
from .rules import RulesError, classify, load


def _opening(settings: dict[str, str]) -> tuple[str, Decimal] | None:
    value = settings.get("opening_balance")
    opening_date = settings.get("opening_date")
    if not value and not opening_date:
        return None
    if not value or not opening_date:
        raise RulesError("opening_balance and opening_date must be configured together")
    try:
        return date.fromisoformat(opening_date), Decimal(value).quantize(Decimal("0.01"))
    except (InvalidOperation, ValueError) as error:
        raise RulesError("opening_date or opening_balance is invalid") from error


def _closing(settings: dict[str, str]) -> Decimal | None:
    value = settings.get("closing_balance")
    if value is None:
        return None
    try:
        return Decimal(value).quantize(Decimal("0.01"))
    except InvalidOperation as error:
        raise RulesError("closing_balance is invalid") from error


def _entries(statement, settings, rules, existing):
    entries = []
    review_count = 0
    for transaction in statement.transactions:
        if transaction.fitid in existing:
            continue
        rule, reason = classify(transaction, rules)
        if rule is None:
            review_count += 1
            entries.append(journal.render(transaction, settings["bank_account"], settings["review_account"], "review", reason))
        else:
            entries.append(journal.render(transaction, settings["bank_account"], rule.account, rule.kind))
    return entries, review_count


def _reconciliation(statement, opening, configured_closing=None):
    if opening is None:
        return "reconciliation: unavailable (configure opening_balance and opening_date)"
    _, opening_amount = opening
    movement = sum((item.amount for item in statement.transactions), Decimal("0.00"))
    expected = opening_amount + movement
    statement_balance = configured_closing
    balance_source = "local configuration"
    if statement_balance is None and statement.balance_asof != statement.end:
        return (
            "reconciliation: unavailable (OFX balance is dated "
            f"{statement.balance_asof.isoformat()}, after statement end {statement.end.isoformat()}; "
            "configure closing_balance in config/local.toml)"
        )
    if statement_balance is None:
        statement_balance = statement.closing_balance
        balance_source = "OFX"
    difference = statement_balance - expected
    status = "OK" if difference == 0 else "MISMATCH"
    return f"reconciliation: {status}; expected={expected:.2f} BRL; statement={statement_balance:.2f} BRL; difference={difference:.2f} BRL ({balance_source})"


def import_statement(path: Path, journal_path: Path, rules_path: Path, dry_run: bool) -> int:
    statement = parse(path)
    settings, rules = load(rules_path)
    existing = journal.imported_ids(journal_path)
    entries, review_count = _entries(statement, settings, rules, existing)
    opening = _opening(settings)
    if opening and not any(line.find("; opening-balance: itau:") >= 0 for line in (journal_path.read_text(encoding="utf-8").splitlines() if journal_path.exists() else [])):
        entries.insert(0, journal.render_opening(opening[0], opening[1], settings["bank_account"], statement.start.isoformat()))
    print(f"statement: {path}")
    print(f"transactions: {len(statement.transactions)}; new: {sum(1 for item in statement.transactions if item.fitid not in existing)}; review: {review_count}")
    print(_reconciliation(statement, opening, _closing(settings)))
    if not entries:
        print("no changes")
        return 0
    if dry_run:
        print("dry-run: journal was not modified")
        print("\n".join(entries), end="")
        return 0
    journal_path.parent.mkdir(parents=True, exist_ok=True)
    with journal_path.open("a", encoding="utf-8") as stream:
        if journal_path.stat().st_size:
            stream.write("\n")
        stream.write("\n".join(entries))
    print(f"appended: {journal_path}")
    return 0


def review(journal_path: Path) -> int:
    if not journal_path.exists():
        print(f"journal not found: {journal_path}", file=sys.stderr)
        return 2
    lines = journal_path.read_text(encoding="utf-8").splitlines()
    found = [line for line in lines if "; status: review;" in line]
    if not found:
        print("no transactions require review")
        return 0
    print("transactions requiring review:")
    print("\n".join(found))
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--journal", type=Path, default=Path("journal.dat"))
    parser.add_argument("--rules", type=Path, default=Path("config/rules.toml"))
    parser.add_argument("--dry-run", action="store_true")
    subparsers = parser.add_subparsers(dest="command", required=True)
    import_parser = subparsers.add_parser("import")
    import_parser.add_argument("file", type=Path)
    subparsers.add_parser("review")
    subparsers.add_parser("check")
    args = parser.parse_args(argv)
    try:
        if args.command == "import":
            return import_statement(args.file, args.journal, args.rules, args.dry_run)
        if args.command == "review":
            return review(args.journal)
        if args.command == "check":
            if not args.journal.exists():
                print(f"journal not found: {args.journal}", file=sys.stderr)
                return 2
            print(f"journal ready for Ledger: {args.journal}")
            return 0
    except (OSError, OfxError, RulesError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 2
    return 2


if __name__ == "__main__":
    raise SystemExit(main())

