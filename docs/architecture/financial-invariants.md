# Financial invariants

Ledger is the authority for monetary state. MVP fiat, one currency per operation; int64 minor units with currency precision metadata and checked arithmetic. In the simulator, user wallets represent modeled liabilities; live accounting must reflect the actual legally approved funds flow and does not imply PayCore custody. Deposit: debit settlement/clearing asset, credit wallet liability. Internal transfer: debit source liability, credit destination liability. Withdrawal capture: debit wallet liability, credit settlement/clearing asset. Clearing account design and external settlement details are refined in PAY-041; no real funds.

| ID | Guarantee | Owner / enforcement | Verification planned |
|---|---|---|---|
| INV-01 | No floating-point money | Ledger and all monetary contracts: int64 minor units, currency precision | serialization and currency cases |
| INV-02 | User available and reserved >= 0 | Ledger locks balance/hold rows, validates and applies DB checks | competing debits |
| INV-03 | Sum debit = sum credit per posted journal/currency | Ledger posting transaction validates aggregate sums and at least two positive entries; restrict direct writes, enforce posting transition and deferred DB verification | reject unbalanced/mixed currency journal |
| INV-04 | Posted entries immutable | Ledger runtime role cannot update/delete posted rows; DB guard | mutation rejected |
| INV-05 | One financial effect per operation | scoped key + payload fingerprint and unique business reference in same transaction | concurrent retry / conflict |
| INV-06 | Transfer atomic | Ledger one PostgreSQL transaction for both balances, journal, idempotency and outbox | injected rollback |
| INV-07 | Valid transitions | owning service state machine, conditional updates/version | stale and terminal transitions |
| INV-08 | Reversal is new posting | Ledger references original, limits reversed amount and checks funds/eligibility under lock | duplicate / excessive reversal |
| INV-09 | Cache never authoritative | Ledger primary DB for all monetary writes and authoritative reads | Redis failure |
| INV-10 | Traceable operations | stable operation IDs, journal references, local outbox/audit records | correlation walkthrough |
| INV-11 | No implicit FX | same currency across accounts and journal; domain and DB constraints | mismatched currency rejected |
| INV-12 | Hold finalizes at most once | Ledger locks hold and account; capture/release mutually exclusive in MVP | concurrent capture/release |
| INV-13 | No overflow | checked addition/subtraction and checked sums before storage | int64 boundary tests |
| INV-14 | Only authorized eligible accounts can debit | Ledger ownership and eligibility checked under same transaction lock | concurrent block/transfer |
| INV-15 | Projection matches postings and active holds | update balances synchronously with journal/hold; reconciliation compares reconstructed state | rebuild and discrepancy checks |
| INV-16 | No cross-tenant financial effect | Ledger checks merchant scope on every account, hold and journal; composite relationships and tenant-scoped unique operation keys | cross-merchant ID and concurrent replay tests |
| INV-17 | Fees and settlement reconcile | Immutable applied fee policy and checked amounts; balanced per-merchant journal; match provider evidence and settlement currency | fee/refund/settlement reconciliation |
| INV-18 | Refund cannot exceed refundable amount | Payment reserves refundable capacity atomically in its own DB; Ledger independently guards cumulative refund posting against the original journal; stable refund ID; pending/unknown refunds count toward limit | concurrent partial refunds and unknown provider result |

Available + reserved = total user liability balance. Reservation moves available to reserved without changing total or posting a settlement journal; immutable hold transition history enables reconstruction. Capture decreases reserved and total and posts journal; release restores available without settlement posting. MVP full capture/release only. Use deterministic account lock order, then validate current state; avoid network I/O while transaction open. Use Read Committed with explicit row locks/atomic predicates and unique constraints; retry full safe operations on serialization/deadlock with bounded budget. Unknown commit result must be resolved by operation ID against authoritative state, not assumed rollback.

Journal-wide balance cannot be guaranteed by an ordinary row CHECK alone. Posting interface must validate all entries in the same transaction; database guard on posting/finalization and restricted direct writes prevent bypass. Precise DDL follows Financial Core phase. No claim these guarantees are implemented yet.
