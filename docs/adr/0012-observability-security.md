# ADR-0012 — Observability and security baseline

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Distributed services need correlated diagnostics and uniform trust controls.

## Alternatives
Ad hoc per-service practices; shared baseline.

## Decision
Structured slog, OpenTelemetry, metrics, deadlines, service auth/TLS, least privilege, redaction and vulnerability scans.

## Consequences
Instrumentation and operational overhead; avoid sensitive logs and high-cardinality metrics; validate through tests.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
