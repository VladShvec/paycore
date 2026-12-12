# Communication contracts

REST/OpenAPI at public ingress, gRPC/Protobuf for synchronous operations, Kafka for durable commands and facts, HTTPS for simulated PSP. All contracts are conceptual until implementation.

| Caller | Owner / recipient | Operation | Transport | Failure handling |
|---|---|---|---|---|
| Tirg.lv backend | Gateway | Create checkout/payment, status, refund, supported wallet operations | HTTPS REST | Scoped merchant credentials, stable idempotency key; status lookup |
| Gateway | Merchant | Authenticate merchant and resolve scopes | gRPC | Fail closed; bounded lookup |
| Payment | Merchant | Resolve merchant configuration and fee policy | gRPC | Versioned immutable snapshot; fail closed |
| Webhook | Merchant | Resolve registered endpoint and signing key reference | gRPC | Versioned configuration; no user-supplied callback URL |
| Payment | Webhook | Merchant-facing payment facts | Kafka event | Durable inbox and delivery job |
| Webhook | Tirg.lv | Payment/refund status notification | HTTPS | Signed event, stable event ID, durable retries and replay |
| Client | Gateway | Read / create operation | REST | Explicit deadline; stable idempotency key for mutations |
| Gateway | Identity | Login, session management | gRPC | Fail closed; no blind login retries |
| Gateway | Wallet | Create/list/block/close | gRPC | Durable operation ID; pending lifecycle |
| Gateway | Ledger | Balance, journal, internal transfer | gRPC | Read retry bounded; mutation retry only same key |
| Gateway | Payment | Create/get deposit or withdrawal | gRPC | Return accepted only after durable creation; poll status |
| Gateway | Routing, Limits, Reconciliation, Audit | Authorized operator commands / queries | gRPC | Permission checks; mutation keys |
| Wallet | Ledger | Provision/activate/block/close account | Kafka command | Durable outbox; idempotent command; version check |
| Ledger | Wallet | Account lifecycle result | Kafka event | Inbox; correlate command and version |
| Payment | Routing | Select route | gRPC | No external execution on unavailable route |
| Routing | Limits | Advisory policy evaluation | gRPC | Fail closed for required policy |
| Limits | Ledger | Versioned hard policy snapshot | Kafka command/event | Apply atomically; acknowledgment defines enforcement |
| Payment | Ledger | Reserve/capture/release/credit | Kafka command | Stable operation/hold IDs; persistent saga |
| Ledger | Payment | Financial result | Kafka event | Inbox and state transition guard |
| Payment | Provider | Execute/query external attempt | Kafka command | Stable attempt ID; unknown outcome recovery |
| Provider | PSP simulator | Execute/status | HTTPS | Stable PSP idempotency key; no blind cascading |
| PSP simulator | Provider | Callback | HTTPS | Verify signature, dedup, durable acknowledgment |
| Provider | Payment | External outcome | Kafka event | Correlate attempt; ignore stale duplicates |
| Reconciliation | Ledger/Payment/Provider | Authoritative reads | gRPC | Retry reads; persist cursor and discrepancy |
| Domain services | Audit/Notification/Reconciliation | Relevant facts | Kafka event | Inbox; no financial dependency on consumers |
| Notification | Notification provider | Deliver | HTTPS | Delivery ID, bounded retries, DLQ |

## Budgets and message semantics

Initial design budgets (not measured): public synchronous requests 2s; internal RPC per call <= 500ms and remaining parent budget; PSP attempt 5s with context deadline; long workflows return accepted with status resource. Read retries at most twice within remaining deadline with jitter; mutation retries require stable idempotency and documented outcome semantics. Async transient failures use exponential backoff with jitter, capped delay 60s, up to 10 attempts before durable exception/DLQ; unresolved monetary workflows remain pending and alert operators, never silently discarded or compensated because a retry budget expired.

Command = intent directed to one owner; event = committed fact. Envelope: authenticated tenant scope (merchant_id for merchant-owned messages), message ID, type/version, aggregate ID/version, producer, occurred_at UTC, correlation/causation IDs, operation ID where applicable, trace context and payload. Topics use paycore.<context>.commands.v1 / events.v1. Key by tenant and target aggregate where ordering matters (payment_id, wallet_id, hold/account ID as appropriate); multi-account transfers rely on DB locking, not partition order. Kafka order is per partition; consumer state/version checks handle stale messages and gaps. Relay preserves required per-aggregate order or consumers detect gaps and recover from authoritative reads. Offset advances only after durable local commit and contiguous partition progress. Outbox publication may repeat after broker ack before marking sent. Inbox dedup by consumer + message ID; business operation unique keys protect against different message IDs representing same action. DLQ replay preserves IDs and authorization, audited by operators.

Merchant mutation idempotency scope is merchant_id + operation kind + key, bound to canonical request fingerprint; conflicting reuse is rejected. External references are scoped to merchant and business operation. Provider execution keys also include provider-account scope. Webhook delivery success does not determine payment success. See [merchant integration](merchant-integration.md).

No global exactly-once guarantee. Contract versions and Buf breaking checks follow ADR-0011. Retry ambiguous RPC/PSP outcomes only with a stable key and status reconciliation.
