# PAY-002 design verification

Documentation-only review against Issue #2. This records design reasoning, not passing runtime tests.

| Acceptance criterion | Evidence |
|---|---|
| Diagrams and ownership clear | [C1](system-context.md), [C2](container-diagram.md), [ownership](data-ownership.md), [contexts](bounded-contexts.md) |
| Layered and import rules | [service architecture](service-architecture.md) |
| Single financial ACID boundary | [invariants](financial-invariants.md), [ownership](data-ownership.md), [ADR-0010](../adr/0010-financial-transaction-boundary.md) |
| ADR context, decision, alternatives, consequences | [ADR index](../adr/README.md) |
| MVP, invariants, threat model and NFR | [overview](overview.md), [invariants](financial-invariants.md), [security](security.md), [NFR](non-functional-requirements.md) |

## Walkthrough outcomes

- Transfer: both account changes, posting, idempotency and outbox share one local transaction; deterministic locks prevent overdraft under competing requests.
- PSP timeout: unknown result retains hold; authoritative status determines capture or release, no duplicate payout.
- Duplicate callback: provider dedup, saga transition guards and ledger operation uniqueness prevent duplicate effects.
- Provisioning: pending until Ledger confirms activation; stable IDs and durable results recover lost acknowledgment.
- Cross-service SQL: ownership table has a single writer per store and no foreign database access.
- Dependency graph: handler -> service -> domain/contracts; repository and infrastructure implement consumer interfaces; composition root wires concrete dependencies. No planned import cycle.

## Deferred implementation checks

No Go code, migrations, protobuf, infrastructure or runtime tests are added by PAY-002. Actual package graph, SQL enforcement, latency, fault recovery, security and CI are verified when implemented. Mermaid diagrams are textual design artifacts; rendering in GitHub should be inspected separately. NFR numbers, wallet lifecycle policy, retry budgets and aggregate candidates are initial decisions subject to review through ADRs.

## Merchant architecture addendum

Design checks: [tenant ownership](data-ownership.md), [merchant integration](merchant-integration.md), [tenant isolation ADR](../adr/0013-tenant-isolation.md), [orchestration ADR](../adr/0014-merchant-payment-orchestration.md), [webhook ADR](../adr/0015-merchant-webhooks.md). Walk through checkout, duplicate merchant request, provider timeout, refund, duplicate/out-of-order webhook, cross-tenant access and settlement discrepancy. No live provider or runtime isolation tests performed. PAY-003 remains process configuration only; merchant-specific configuration is runtime domain data, not environment variables.
