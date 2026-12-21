"""Load deterministic classification rules from TOML."""

import re
from pathlib import Path
import tomllib

from .models import Rule, Transaction


class RulesError(ValueError):
    """Raised when classification configuration is invalid."""


def load(path: Path) -> tuple[dict[str, str], tuple[Rule, ...]]:
    with path.open("rb") as stream:
        data = tomllib.load(stream)
    local_path = path.with_name("local.toml")
    if local_path.exists():
        with local_path.open("rb") as stream:
            local_data = tomllib.load(stream)
        data = {**data, **local_data}
    settings = {
        "bank_account": data.get("bank_account", "Assets:Bank:Itaú:Checking"),
        "review_account": data.get("review_account", "Equity:Review"),
    }
    for key in ("opening_date", "opening_balance", "closing_balance"):
        if key in data:
            settings[key] = str(data[key])
    rules: list[Rule] = []
    for index, item in enumerate(data.get("rules", []), 1):
        try:
            rule = Rule(str(item["name"]), str(item["pattern"]), str(item["account"]), str(item["kind"]))
            re.compile(rule.pattern)
        except (KeyError, re.error, TypeError) as error:
            raise RulesError(f"Invalid rule {index}") from error
        if rule.kind not in {"expense", "income", "transfer", "credit_card_payment"}:
            raise RulesError(f"Invalid kind in rule {rule.name!r}: {rule.kind!r}")
        rules.append(rule)
    return settings, tuple(rules)


def classify(transaction: Transaction, rules: tuple[Rule, ...]) -> tuple[Rule | None, str]:
    matches = [rule for rule in rules if re.search(rule.pattern, transaction.memo)]
    if len(matches) == 1:
        return matches[0], "matched"
    if not matches:
        return None, "no matching rule"
    return None, "multiple matching rules: " + ", ".join(rule.name for rule in matches)

