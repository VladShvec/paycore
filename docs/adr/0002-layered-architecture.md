# ADR-0002 — Layered architecture

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Uniform Go service structure is explicitly chosen.

## Alternatives
Clean; Hexagonal; Onion; Vertical Slice; conventional layered.

## Decision
Use handler/service/repository/domain with explicit DI and consumer-owned interfaces.

## Consequences
Fewer formal layers; guard against service bloat and dependency bypass. See service architecture.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
