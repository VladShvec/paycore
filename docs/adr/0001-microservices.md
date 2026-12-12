# ADR-0001 — Microservices architecture

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Independent service deployment and distributed systems practice are explicit project goals.

## Alternatives
Monolith; modular monolith; microservices.

## Decision
Use microservices from the start, introducing only needed services.

## Consequences
Independent failure/scaling boundaries; more network, observability and consistency complexity. Ledger remains cohesive.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
