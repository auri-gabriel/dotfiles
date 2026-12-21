# Itaú Statement Format Investigation

## Scope

The repository initially contained two Itaú current-account exports. The files were inspected as supplied. No real statement content is copied into this document.

## Observed formats

| Property | OFX export | TXT export |
| --- | --- | --- |
| File type | OFX 1.02 SGML-style document | Semicolon-delimited text |
| Encoding | ASCII content; header declares `USASCII` and code page 1252 | UTF-8 with CRLF line endings |
| Date | `YYYYMMDDHHMMSS` with `-03:EST` offset | `DD/MM/YYYY` |
| Amount | Signed dot-decimal, for example `-28.90` | Signed comma-decimal, for example `-28,90` |
| Description | `MEMO` field | Second column |
| Identifier | `FITID`, one per transaction | None observed |
| Account metadata | Bank ID, account ID, checking account, BRL | None observed |
| Period | `DTSTART` and `DTEND` | No period metadata |
| Balance | `LEDGERBAL/BALAMT` with `DTASOF` | None observed |

The supplied OFX contains 63 transactions for 2026-11-03 through 2026-11-30. The supplied TXT contains the same 63 November transaction rows plus three rows dated in January and February 2027. Transaction descriptions are not byte-identical between the files, and the TXT has no reliable field for matching a row to an OFX transaction. The OFX is therefore the import source.

## Import decision

Ledger's native `convert` command imports CSV. Ledger 3.4.1 does not provide a native OFX importer or a duplicate-aware append operation. The importer will therefore be a small Python standard-library program with these boundaries:

1. Parse only the OFX structures required by this project.
2. Represent money as `Decimal` and require two decimal places for BRL output.
3. Preserve the OFX `MEMO` as the Ledger payee/description.
4. Store the `FITID` in a transaction comment and use it as the duplicate key.
5. Append new transactions to the journal. Never rewrite existing transactions.
6. Use ordered, configurable rules for classification. A transaction with no unique rule match goes to a review account and is flagged.
7. Report statement closing-balance reconciliation. Do not invent an opening balance when Itaú does not provide one.

## Accounting assumptions

The bank account is an asset. A negative bank amount is an expense, transfer, or credit-card payment according to a rule. A positive bank amount is income, a transfer, or a refund according to a rule. A rule must identify the balancing account. Unknown or ambiguous transactions use `Equity:Review` and remain visible for review.

An opening balance is optional configuration. When configured, the importer can create one opening entry and compare the opening balance plus imported statement movements with `BALAMT`. Without that configuration, the importer reports that a numerical reconciliation is unavailable rather than making an unsupported assumption.

## Security and data handling

Statement files, journals, and local configuration are ignored by Git. Synthetic fixtures will be used for automated tests. The importer performs local file operations only.

