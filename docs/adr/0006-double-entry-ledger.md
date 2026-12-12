# ADR-0006 — Double-entry ledger

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Financial history and balanced postings must be auditable.

## Alternatives
Mutable balance only; single-entry; double-entry.

## Decision
Immutable balanced journals, synchronized balances, holds and compensating postings.

## Consequences
Higher schema/write complexity; posting validation and reconstruction needed. Ledger owns monetary truth.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
