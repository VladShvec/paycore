# ADR-0009 — Saga orchestration

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Payment spans Ledger and external PSP without shared transaction.

## Alternatives
2PC; choreography; persistent orchestration.

## Decision
Payment owns durable saga state; commands/results via Kafka; choreography for secondary consumers.

## Consequences
Explicit pending states and compensation; unknown PSP outcome retains hold; no global ACID rollback.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
