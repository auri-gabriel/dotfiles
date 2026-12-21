# Personal Plain-Text Accounting

Local-first personal accounting with Ledger CLI and Itaú OFX statements.

## Status

The repository is under active MVP implementation. The format investigation is documented in [`docs/format-investigation.md`](docs/format-investigation.md).

## Requirements

- Fedora Linux or another POSIX environment
- Python 3.11 or later
- Ledger CLI

The importer uses only the Python standard library. It does not send statement data to a network service.

## Configuration

Edit `config/rules.toml` to add ordered regular-expression rules. Each rule must define a balancing account and one of `expense`, `income`, `transfer`, or `credit_card_payment`. A transaction that matches zero or more than one rule is posted to `Equity:Review` and is shown by `make review`.

The local file `config/local.toml` overrides settings in `config/rules.toml` and is ignored by Git. The current account opening balance belongs there:

```toml
opening_date = "2026-10-31"
opening_balance = "1737.76"
closing_balance = "2531.73"
```

The importer compares the opening balance plus statement movements with the configured November closing balance. The OFX balance is dated after the exported transaction period, so it is not used for this reconciliation. It reports reconciliation as unavailable when no opening balance is configured.

## Workflow

```bash
make import FILE=statements/statement.ofx
make review
make check
ledger -f journal.dat bal
ledger -f journal.dat reg
ledger -f journal.dat bal Expenses
```

Use `DRY_RUN=--dry-run` with `make import` to preview entries. Repeat imports are safe: the OFX `FITID` is stored in each generated transaction and prevents duplicate entries. `make review` lists transactions that need a classification decision. After updating rules, existing journal entries are preserved; import the statement again only adds transactions that do not already have an imported ID.

Use `ledger -f journal.dat bal`, `reg`, and `bal Expenses` to generate reports. `make check` validates the journal with both the importer checks and Ledger's `source` command.

Original statements and generated journals are ignored by Git. Do not commit real financial data.

