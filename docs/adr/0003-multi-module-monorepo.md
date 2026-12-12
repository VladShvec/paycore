# ADR-0003 — Multi-module monorepo

Status: Accepted as design baseline (PAY-002; implementation pending)

Date: 2026-12-12

## Context
Services share contracts and development workflow but need independent builds.

## Alternatives
Single Go module; polyrepo; multi-module monorepo.

## Decision
Separate go.mod per service; tracked root go.work; shared modules only when used.

## Consequences
Independent module graphs outside workspace; more CI/versioning complexity. Workspace-aware builds plus GOWORK=off where resolvable.

## References
[Architecture overview](../architecture/overview.md) · [PAY-002](https://github.com/VladShvec/paycore/issues/2)
