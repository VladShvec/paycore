# Non-functional requirements

All values are proposed design targets, not measured performance or contractual guarantees.

| ID | Target | Measurement |
|---|---|---|
| NFR-01 | Read API p95 <= 50 ms | end-to-end successful authorized balance reads under baseline workload |
| NFR-02 | Internal transfer p95 <= 200 ms | end-to-end committed transfers under same workload |
| NFR-03 | 500 requests/s initial target | 30-minute sustained mixed workload after 5-minute warmup |
| NFR-04 | 99.9% monthly availability target | valid in-scope requests completed within deadline; exclude client validation errors, include service faults |
| NFR-05 | Zero duplicate effects, negative user balances or unbalanced posted journals | invariant checks after concurrent/fault-injection tests |
| NFR-06 | RPO <= 5 minutes, RTO <= 60 minutes for catastrophic environment loss | restore drill from backup + WAL; acknowledged transaction loss in disaster is a risk, reconcile before reopening writes |
| NFR-07 | No loss of acknowledged commits on ordinary process restart | durable PostgreSQL commit, restart test |
| NFR-08 | p95 outbox delivery <= 5s during healthy baseline | persisted-to-consumed timestamp; alert on backlog/oldest pending age |
| NFR-09 | Graceful shutdown <= 30s initial budget | SIGTERM with in-flight work, resource cleanup |
| NFR-10 | No known unresolved critical vulnerabilities at release | CI scans and documented triage; not an absolute security guarantee |

## Baseline test profile

Proposed reference environment: Linux x86-64, 8 vCPU/16 GiB total for services and PostgreSQL/Kafka, SSD; load generator separate. Record actual hardware, versions, resource limits and topology when testing. Seed 100k wallets, 1M journals, 80% balance reads / 20% same-currency transfers, 100 concurrent clients, include a hot-account workload separately; 30 minutes steady state, warmup excluded. Report achieved throughput, p50/p95/p99, error rate, CPU, memory, DB pool saturation, locks and Kafka lag. Run at least three repetitions and record variance. Do not compare results from different environments as equivalent.

Strong consistency is required for monetary decisions within Ledger transactions; reads from primary for authoritative balances. Other projections converge asynchronously and expose pending/stale state. Horizontal scaling of stateless service replicas is planned; DB contention and pool budgets measured before sharding. Backup/restore and reconciliation required before declaring recovery complete. Observability: correlation IDs, traces, structured logs, latency/error/throughput, queue lag and financial discrepancy metrics; avoid PII/high-cardinality labels. Maintainability: explicit module boundaries, contract compatibility, unit/integration/contract/E2E checks. Security targets in [threat model](security.md).

## Multi-tenant and merchant delivery targets

Proposed: zero cross-tenant authorization failures in adversarial isolation tests; zero duplicate merchant fulfillment effects in reference integration; p95 webhook first delivery attempt <= 10s after committed payment fact under healthy conditions. Measure delivery lag, pending age and per-tenant throttling without high-cardinality metric labels. Run noisy-neighbor scenario with one merchant saturating quotas while another retains bounded latency; establish measured limits before live traffic. Production SLO/RPO and recovery gates must be reassessed against actual provider contracts and financial risk; simulator targets are not real-money guarantees.
