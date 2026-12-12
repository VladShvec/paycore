# ADR-0005 — REST, gRPC and Kafka

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Public API and internal sync/async interactions differ.

## Alternatives
REST-only; RPC-only; messaging-only.

## Decision
REST at gateway, gRPC for bounded synchronous calls, Kafka for durable async commands/events, HTTPS PSP.

## Consequences
Multiple protocols and tooling; explicit deadlines, schemas, idempotency and recovery required.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
