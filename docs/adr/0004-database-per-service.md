# ADR-0004 — Database per service

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Independent ownership and schema evolution.

## Alternatives
Shared tables; separate schemas; separate logical databases.

## Decision
Each stateful service owns a logical PostgreSQL database and roles; local physical instance may be shared.

## Consequences
No cross-service joins/transactions; use RPC/events and projections; operational cost grows.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
