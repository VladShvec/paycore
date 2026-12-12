# Merchant integration — Tirg.lv

Status: target architecture; no live integration or provider selected. Tirg.lv is the intended first merchant. Every supported financial transaction from its backend must use PayCore; this is an orchestration boundary, not a promise that PayCore can legally hold or move funds itself.

## Responsibility and trust

Tirg.lv owns listings, orders, fulfillment, prices and marketplace customer accounts. PayCore owns merchant registry/authentication, payment intent, checkout orchestration, provider attempts, financial records, routing, limits, refunds, reconciliation and signed notifications. Merchant credentials stay in Tirg.lv backend. Customer browser is untrusted; it may be redirected to PSP hosted checkout. The PSP executes money movement under approved merchant arrangements. No merchant direct backend calls to PSP for supported flows; provider outages fail closed or remain pending, not bypass PayCore.

## Rollout scope

1. Simulator: tenant-scoped fiat payment flows, wallets, transfers and holds using synthetic money only.
2. First live candidate: one-time payments for Tirg.lv's own listing promotion/VIP services, in EUR, via hosted checkout; provider settles directly to the approved merchant account. Refunds and dispute intake required before launch. No stored customer money or seller payout in this stage.
3. Marketplace payments, split commissions, seller onboarding/payouts, escrow-like holds and redeemable wallet balances only with a specifically approved provider product and legal model. Do not treat simulator ledger liabilities as actual custody authority. Subscriptions and recurring mandates require separate provider-supported consent design.

## Merchant-facing API (proposed, not implemented)

| Operation | Endpoint | Notes |
|---|---|---|
| Create checkout | POST /v1/payments | stable Idempotency-Key, external_order_id, customer reference, amount minor units, currency, return URL from registered allowlist |
| Get payment | GET /v1/payments/{id} | tenant-scoped status, version, provider-independent result |
| Refund | POST /v1/payments/{id}/refunds | refund ID, amount, reason; scoped idempotency |
| Get refund | GET /v1/refunds/{id} | pending / succeeded / failed / unknown |
| Payment methods | GET /v1/payment-methods | merchant eligibility and currency |
| Create/read wallet | POST /v1/wallets, GET /v1/wallets/{id}/balance | simulator / gated later capability |
| Deposit / withdrawal / transfer | POST /v1/deposits, /v1/withdrawals, /v1/transfers | simulator / gated later capability |
| Transaction history | GET /v1/transactions | scoped pagination and filters |

Tenant derives from verified credential. External customer mapping is merchant-scoped. Money and policy are validated server-side; never trust browser price. API creation returns durable payment ID and pending state, with hosted checkout URL when available. HTTP timeout is not payment failure; lookup or retry same key. Idempotency conflicts return conflict, not a new intent. API versioning follows ADR-0011.

## Checkout sequence

```mermaid
sequenceDiagram
  participant U as Customer
  participant T as Tirg.lv
  participant G as PayCore Gateway
  participant P as Payment
  participant V as Provider
  participant S as PSP
  participant L as Ledger
  participant W as Webhook
  U->>T: Buy promotion
  T->>G: Create payment with stable order key
  G->>P: Authenticated tenant command
  P->>V: Durable checkout attempt
  V->>S: Create hosted checkout
  S-->>V: Checkout session
  V-->>P: Session reference
  P-->>G: Payment ID and checkout URL or pending
  G-->>T: Payment status
  T-->>U: Redirect when checkout ready
  U->>S: Complete payment
  S->>V: Verified callback
  V-->>P: Provider success
  P->>L: Idempotent posting
  L-->>P: Posting confirmed
  P-->>W: PaymentSucceeded via outbox and Kafka
  W->>T: Signed event with stable ID
  T->>T: Verify and fulfill exactly once locally
  T-->>W: Durable acknowledgment
```

The arrows abstract durable asynchronous messaging and status polling; no open DB transaction spans external calls. A return-page redirect is informational only. Payment success requires verified provider evidence and applicable Ledger posting. Merchant webhook receiver verifies amount/currency/order/tenant and atomically records event and fulfillment. Pull status is fallback when webhook delivery is delayed.

## Merchant configuration and operations

Merchant owns allowed provider references, commercial fee policy and webhook settings. Routing owns per-merchant priorities/weights; Limits owns policy definitions; Ledger enforces hard monetary limits atomically. Provider owns provider-account configuration and secret references. Capture the policy version, fee, currency and provider account on each attempt; changing configuration cannot rewrite an existing attempt. Checkout refunds use an independent state machine and cumulative refundable cap; disputes and chargebacks are new auditable events and compensating postings when required. Reconciliation matches payment/attempt/refund/fee records against provider reports and settlement references; distinguish authorized, captured, refunded, disputed and settled amounts. Settlement is not synonymous with payment success.

Operator UI (future) uses authorized APIs for merchant configuration, payment search, refund approval, provider attempts, limits, disputes, reconciliation and audit. No direct SQL edits or unrestricted impersonation. Merchant dashboards show tenant-scoped data only.

## Delivery contract

Versioned event includes event_id, merchant_id, payment_id, external_order_id, type, status/version, amount_minor, currency, occurred_at. Sign timestamp plus raw payload using endpoint-specific key; retry with stable event ID and fresh timestamp/signature, bounded exponential backoff, durable DLQ and audited replay. Receiver acknowledges only after durable processing. No promise of global exactly-once; local dedup makes business effect idempotent. Webhook failure never rolls back a successful payment.

## Implementation ordering

- PAY-003–010: unchanged foundation; process ENV is not per-merchant configuration. Design contracts with tenant scope before business APIs.
- PAY-011–040: authenticated service context, merchant identity and customer mapping prerequisites before tenant-facing wallet operations.
- PAY-041–050: tenant-aware Ledger schema, keys, locks, idempotency and tests from first migration.
- PAY-051–080: tenant-aware payments, provider account/routing/limits, fees, reconciliation and event ownership.
- PAY-081–100: security, isolation, performance, failure injection and operational controls.
- Planned PAY-101–110: complete merchant onboarding/API keys, checkout API, configurable payment methods, merchant webhooks, dashboard/admin, refunds and isolation E2E.
- Planned PAY-111–120: provider due diligence, approved live contract, hosted checkout adapter, settlement/dispute reconciliation, Tirg.lv integration and rollout gates.

The two later phases are planning ranges, not yet individual GitHub issues. Tenant isolation is an early dependency, not deferred to PAY-101.

## Mandatory live launch gates

Document legal entity/jurisdiction, merchant of record, actual funds flow and provider contract. Obtain qualified legal/compliance assessment for relevant Latvian/EU and other applicable requirements; determine licensing, safeguarding, KYC/AML, consumer, data protection and PCI obligations as applicable. Validate provider support for the actual business model and countries. No card secrets in platform. Complete isolation/authz tests, signature/replay tests, idempotency and concurrency fault tests, reconciliation and restore drills, monitoring/on-call, incident and refund/dispute procedures. Use sandbox acceptance, limited live pilot only after approvals, staged limits and a stop-new-payments control; pending transactions must still reconcile. No live integration or legal approval is asserted here.
