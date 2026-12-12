# Failure scenarios and design walkthroughs

These are design-time scenarios and future acceptance tests, not executed application tests.

## Concurrent internal transfer

Initial available 100, commands A=70 and B=60. Ledger locks source/destination accounts in deterministic ID order, reads latest balances and eligibility, validates amount/currency/ownership, writes journal, balances, idempotency and outbox atomically. If A wins, available 30 and B fails; if B wins, available 40 and A fails. Deadlock/serialization errors retry whole transaction with same ID and bounded budget. Ambiguous commit: query operation by stable key; never issue a new transfer ID.

```mermaid
sequenceDiagram
  participant G as Gateway
  participant L as Ledger
  participant D as Ledger DB
  G->>L: Transfer(operation ID)
  L->>D: Begin and lock accounts in ID order
  L->>D: Validate and post journal + balances + outbox
  D-->>L: Commit
  L-->>G: Recorded result
```

## Withdrawal / PSP timeout

Payment creates saga and ReserveFunds command atomically. Ledger reserves once, returns FundsReserved; Payment persists attempt and ExecuteWithdrawal command. Provider records intent before network execution and uses stable PSP key. Timeout after dispatch is UNKNOWN, not FAILED. Persist outcome and query PSP status / reconcile with authoritative external evidence. Keep hold while unknown. Confirmed success triggers CaptureFunds; confirmed terminal failure triggers ReleaseFunds. Payment reports SUCCEEDED only after capture confirmation, FAILED after release confirmation (or rejection before hold). If capture fails transiently after PSP success, retry capture only; never send a second withdrawal. Contradictory terminal outcomes enter manual reconciliation, not automatic reversal. No cascading until prior attempt is conclusively non-executed.

```mermaid
sequenceDiagram
  participant P as Payment
  participant L as Ledger
  participant V as Provider
  participant X as PSP
  P->>L: ReserveFunds (Kafka)
  L-->>P: FundsReserved
  P->>V: ExecuteWithdrawal
  V->>X: Stable attempt key
  X--xV: Timeout / unknown
  V-->>P: ProviderUnknown
  V->>X: Status query
  alt Confirmed success
    V-->>P: ProviderSucceeded
    P->>L: CaptureFunds
    L-->>P: FundsCaptured
  else Confirmed failure
    V-->>P: ProviderFailed
    P->>L: ReleaseFunds
    L-->>P: FundsReleased
  else Still unknown
    Note over P,L: Keep reservation; retry status / reconcile
  end
```

## Duplicate callback

Authenticate before processing, validate attempt/reference/amount/currency, dedup provider callback identity and protect attempt terminal transitions with unique keys/conditional updates. Two replicas race: one commits observed outcome + outbox, the other returns recorded acknowledgment. Payment Inbox and saga state handle duplicate events; Ledger business operation key prevents duplicate posting even when different event IDs represent the same financial effect. Conflicting callback payload is quarantined/audited. Ack only after durable recording.

## Wallet provisioning

Wallet creates PENDING wallet + ProvisionAccount outbox. Ledger dedups on stable wallet ID and provision operation, creates non-spendable account and result in one transaction. Wallet consumes result, records activation request; Ledger activates, emits confirmation; Wallet marks ACTIVE. Lost confirmation is redelivered by outbox/inbox or recovered by authoritative status lookup; repeat commands return same account ID. Failure never marks an unprovisioned wallet active. Block/close follows [ownership protocol](data-ownership.md).

## Additional failure matrix

| Failure | Recovery | Forbidden behavior |
|---|---|---|
| DB commit succeeded, response lost | Lookup/retry same operation key | new debit |
| Outbox publish succeeded, mark-sent failed | republish; inbox dedup | assume once delivery |
| Consumer commit succeeded, offset not committed | redelivery, no second effect | skip durable dedup |
| Kafka unavailable | retain outbox, backpressure, alert | drop financial events |
| Policy / wallet block races with debit | same Ledger lock / activation boundary | rely on stale remote precheck |
| PSP successful, Ledger unavailable | durable capture retry, reconciliation | release hold or resend payout |
| Service crash mid-saga | resume persistent state, stable command IDs | restart workflow with fresh IDs |
| Deposit PSP confirmed success | idempotent credit, then payment success | credit before verified external result |

DLQ is an operational exception queue, not a terminal financial state. Reconciliation corrections are authorized compensating commands, not direct DB writes.

## Merchant checkout and delivery

Tirg.lv creates an order and sends a stable merchant-scoped payment key. PayCore persists intent before calling Provider; on timeout Tirg.lv polls or retries the same key. A browser success redirect is not proof of payment. Verified provider success plus required Ledger posting produces PaymentSucceeded, committed with outbox. Webhook persists delivery and retries the same event ID after timeout; Tirg.lv verifies signature, tenant, order ID, amount/currency and event status, then atomically deduplicates and fulfills once. Out-of-order events use version/status reconciliation. If merchant endpoint is unavailable, payment remains succeeded and delivery remains pending; no second debit. Two merchants using identical external order IDs or idempotency keys cannot read or mutate each other's payments. Refund timeout remains pending and consumes refundable capacity until confirmed. Settlement discrepancy is quarantined and investigated; no automatic balance edit.
