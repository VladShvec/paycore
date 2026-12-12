# ADR-0010 — Central financial transaction boundary

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Available balances, holds and postings must satisfy invariants under concurrency.

## Alternatives
Separate wallet balance DB; distributed transaction; cohesive Ledger.

## Decision
Ledger owns authoritative balances, eligibility, enforced counters and journals in one PostgreSQL transaction boundary.

## Consequences
Ledger contention is a scaling constraint; row locks and deterministic order; no remote checks as sole enforcement.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
