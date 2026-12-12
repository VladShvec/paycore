# PayCore architecture overview

Status: target architecture, not implemented capabilities. PAY-002 establishes design baselines; implementation and verification follow the roadmap.

## Scope

An educational distributed wallet and payment platform: identity, wallet provisioning, same-currency internal transfers, simulated fiat deposits and withdrawals, reservations, routing, transaction limits, reconciliation and audit. A user can own multiple wallets across supported currencies. No real funds, card data, FX, crypto, banking connectivity, KYC/AML compliance or regulatory certification in MVP. External providers are simulated.

## Design priorities

Financial correctness precedes throughput. Ledger owns all authoritative monetary state; Payment coordinates long-running external operations; Wallet owns metadata. Database per service, explicit contracts, at-least-once messaging and idempotent local transactions. All business services use Layered Architecture with domain models. Deploy independently from a multi-module monorepo. Start with Gateway and Ledger; add other services incrementally.

## Reading order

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
