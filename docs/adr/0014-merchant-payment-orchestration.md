# ADR-0014 — Merchant payment orchestration and funds boundary

Status: Accepted design baseline; live use gated
Date: 2026-12-12

## Context
Tirg.lv requires one integration for every supported financial transaction. Technical orchestration does not itself authorize custody or regulated payment services.

## Alternatives
Direct merchant-to-PSP integrations; PayCore orchestration using approved external PSPs; independently regulated custody/payment institution.

## Decision
Use PayCore as sole merchant backend payment interface. Provider adapters execute external operations through authorized providers; hosted checkout isolates card entry. Start simulator-only; first live candidate is payment for merchant's own services. Do not enable real wallet custody, escrow, seller payouts or split settlement before provider/legal approval. Ledger records financial effects based on verified evidence and approved accounting model.

## Consequences
Centralized routing, reconciliation and audit, but PayCore becomes a critical dependency. Provider contracts, merchant-of-record and compliance checks are mandatory; no bypass during outage. Extend ADR-0005/0006/0009 and preserve existing simulation boundary.

[Integration and gates](../architecture/merchant-integration.md)
