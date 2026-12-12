# ADR-0011 — Contract versioning

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Independent deployments must support compatible evolution.

## Alternatives
Unversioned DTOs; coordinated breaking releases; versioned Protobuf/OpenAPI.

## Decision
Versioned packages/topics, Buf lint/breaking checks, reserve removed fields, additive changes and migration for breaking versions.

## Consequences
More contract maintenance; generated models remain transport-specific; compatibility tests required.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
