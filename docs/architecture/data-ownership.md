# Data ownership and consistency

| Service | Authoritative records | Store |
|---|---|---|
| Gateway | None; ephemeral rate counters only | Optional Redis |
| Merchant | Merchant registry, scoped API credentials, external customer mappings, allowed provider references, commercial fee policy, webhook endpoint configuration | merchant_db |
| Webhook | Tenant event delivery and retry state | webhook_db |
| Identity | Users, credentials, roles, sessions | identity_db |
| Wallet | Wallet ID, owner, currency, lifecycle workflow | wallet_db |
| Ledger | Accounts, account operation eligibility, journals, entries, balances, holds, enforced financial counters, financial idempotency | ledger_db |
| Payment | Payment workflow, attempts, saga state, API idempotency | payment_db |
| Provider | Provider requests, external references, callback receipts, observed external outcomes | provider_db |
| Routing | Routing rules, priorities and weights | routing_db |
| Limits | Policy definitions and advisory risk rules | limits_db |
| Notification | Delivery attempts and status | notification_db |
| Reconciliation | Runs, evidence and discrepancies | reconciliation_db |
| Audit | Append-only audit projection | audit_db |

Only the owner writes its data. No cross-service SQL, joins, foreign keys or shared runtime DB credentials. Read via RPC or derived projections; projections identify their version and may be stale. PostgreSQL instances may be shared locally with distinct databases and roles. Ledger monetary state and hard limit enforcement remain in one ACID boundary.

## Tenant isolation

All merchant-owned rows, including accounts, journals, entries, holds, payments, attempts, idempotency, outbox/inbox, policies, reconciliation and audit, carry non-null merchant_id. Global operator and registry records are explicitly separate. Use composite foreign keys and unique constraints including merchant_id; globally unique IDs do not authorize access. Repository methods require explicit tenant scope; enforce tenant predicates on reads, writes, locks and joins. PostgreSQL row-level security may add defense in depth only after connection-pool and migration-role tests; not a substitute for scope checks. Shared DB per service remains the initial deployment, not DB per tenant. Tenant ID derives from verified credentials and trusted service context, never caller-selected body/header alone. Ledger journals and accounts cannot span merchants in MVP, including clearing and fee accounts; provider-level aggregate reconciliation is a separate scoped operator operation. No cross-tenant cache entries or idempotency collisions. Tenant lifecycle and policy changes must not invalidate obligations already created.

## Wallet eligibility protocol

Wallet owns requested lifecycle; Ledger owns the authoritative enforcement flag and owner/currency binding needed to authorize monetary commands. Provision creates a non-spendable account; Wallet records provisioning acknowledgment and requests activation; Ledger activates idempotently, then Wallet reports ACTIVE on confirmation. Block requests set Wallet BLOCK_PENDING and send a versioned command; Ledger serializes the block with financial operations using the same account lock. Wallet reports BLOCKED only after confirmation. A transfer committed before the block's serialization point remains valid; no new user-initiated debit is accepted afterward. Already authorized holds can settle or release under explicit policy; blocking does not erase liabilities. Close requires zero balances and no outstanding holds, checked atomically by Ledger; Wallet reports CLOSED only after confirmation. Commands are monotonic/versioned and stale commands cannot reactivate a blocked or closed account. Account ownership and currency are immutable in MVP. Ledger checks authenticated actor ownership and eligibility in its transaction; a remote precheck is insufficient.

## Policy and audit

Limits owns policy definitions; enforce hard financial thresholds against Ledger-owned counters in the same transaction as reservation/posting. Publish versioned policy updates and acknowledge activation; strict changes become effective at Ledger commit, fail closed if required policy is absent. Redis counters are advisory only. Audit is a derived record, never the authority for financial correctness. Corrections require a new authorized, idempotent journal, not edits to existing entries.
