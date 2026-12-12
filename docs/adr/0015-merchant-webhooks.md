# ADR-0015 — Merchant webhooks

Status: Accepted design baseline; implementation pending
Date: 2026-12-12

## Context
Tirg.lv must activate purchased services after verified payment, including retries and network failures.

## Alternatives
Browser return URL as proof (unsafe); polling only; signed durable webhooks with status API fallback.

## Decision
Use Payment outbox, Kafka, Webhook inbox and durable delivery attempts; endpoint-specific HMAC signing, timestamp replay controls, registered verified destinations and stable event IDs. Tirg.lv deduplicates fulfillment in a local transaction and can query authoritative payment status. Webhook failures do not change financial state.

## Consequences
Asynchronous delivery, duplicate/out-of-order events, key rotation, SSRF defenses and operational replay are required. No global exactly-once claim. Extends ADR-0008 and ADR-0011.

[Communication](../architecture/communication.md) · [Security](../architecture/security.md)
