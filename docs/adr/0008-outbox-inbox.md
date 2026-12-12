# ADR-0008 — Transactional Outbox and Inbox

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
DB commit and broker publish cannot be atomic by ordinary dual writes.

## Alternatives
Direct publish; CDC outbox; polling outbox.

## Decision
Persist outbox with business changes; polling relay initially; inbox with consumer effect; stable business keys.

## Consequences
At-least-once duplicates and lag; monitor, retain, replay safely; no global exactly-once claim.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
