# ADR-0007 — Integer minor units

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Floating-point rounding and currency precision threaten correctness.

## Alternatives
Binary float; arbitrary decimal; int64 minor units.

## Decision
Use checked int64 minor units and currency precision; same-currency fiat MVP.

## Consequences
Exact integer arithmetic within range; explicit rounding/overflow policy; future FX rates need decimal.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
