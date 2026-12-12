# PayCore architecture overview

Status: target architecture, not implemented capabilities. PAY-002 establishes design baselines; implementation and verification follow the roadmap.

## Scope

A multi-tenant payment orchestration and wallet platform, with Tirg.lv as the intended first merchant: identity, wallet provisioning, same-currency internal transfers, simulated fiat deposits and withdrawals, reservations, routing, transaction limits, reconciliation and audit. A user can own multiple wallets across supported currencies. No real funds, card data, FX, crypto, banking connectivity, KYC/AML compliance or regulatory certification in MVP. External providers are simulated.

## Merchant integration scope

Tirg.lv owns customers, listings, orders, prices and fulfillment; PayCore owns the payment workflow, monetary records, provider selection, refunds, status and delivery of payment notifications. All supported Tirg.lv transaction flows enter PayCore; no direct Tirg.lv-to-PSP backend integration. Real money is executed and held by authorized providers under the applicable merchant arrangement, not automatically by PayCore. Initial live candidate: payment for Tirg.lv's own services via hosted checkout. Seller payouts, escrow, redeemable wallets, chargebacks and split settlement require separate provider and legal approval. The simulator MVP still excludes real funds.

Merchant scope is a foundational requirement now, not a future schema retrofit. See [merchant integration](merchant-integration.md) and [ADR-0013](../adr/0013-tenant-isolation.md).

## Design priorities

Financial correctness precedes throughput. Ledger owns all authoritative monetary state; Payment coordinates long-running external operations; Wallet owns metadata. Database per service, explicit contracts, at-least-once messaging and idempotent local transactions. All business services use Layered Architecture with domain models. Deploy independently from a multi-module monorepo. Start with Gateway and Ledger; add other services incrementally.

## Reading order

- [Merchant integration and launch gates](merchant-integration.md)
- [System context](system-context.md)
- [Container topology](container-diagram.md)
- [Bounded contexts](bounded-contexts.md)
- [Data ownership](data-ownership.md)
- [Service architecture](service-architecture.md)
- [Communication](communication.md)
- [Financial invariants](financial-invariants.md)
- [Failure scenarios](failure-scenarios.md)
- [Security](security.md)
- [Non-functional requirements](non-functional-requirements.md)
- [Architecture decisions](../adr/README.md)
- [Design verification](verification.md)

Public documentation contains only synthetic examples. No credentials or actual financial records belong in Git.
