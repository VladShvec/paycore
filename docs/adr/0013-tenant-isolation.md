# ADR-0013 — Tenant isolation from first business schema

Status: Accepted design baseline; implementation pending
Date: 2026-12-12

## Context
Tirg.lv is the first intended merchant; future merchants must not share financial resources or credentials. Retrofitting tenant keys after ledger implementation is hazardous.

## Alternatives
Single-merchant platform; database per tenant; shared service-owned database with explicit tenant keys.

## Decision
Use shared service-owned PostgreSQL databases with merchant-scoped rows, composite relations and uniqueness, mandatory repository scope and authenticated tenant propagation. No cross-merchant financial operations in MVP. Merchant owns tenant identity/configuration; Ledger owns tenant-scoped financial invariants. RLS is optional defense in depth after testing, not the primary guarantee.

## Consequences
Lower initial deployment overhead, increased query/constraint and security-test requirements, noisy-neighbor risk. Partition/isolate tenants later if measured need or regulation requires. Extends ADR-0004 and ADR-0010 without replacing their service ownership boundaries.

[Ownership](../architecture/data-ownership.md)
