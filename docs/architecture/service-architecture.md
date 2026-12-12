# Service architecture — Layered Go

All application services follow the same logical layers; create packages only when needed. Libraries are not applications.

```text
services/<service>/
  cmd/server/
  cmd/worker/              # when needed
  cmd/migrate/             # when needed
  internal/app/
  internal/config/
  internal/domain/
  internal/handler/
  internal/service/
  internal/repository/
  internal/infrastructure/
  db/migrations/
  db/queries/
  bin/                    # ignored
  go.mod
```

| Layer | Responsibility | Allowed source dependencies |
|---|---|---|
| handler | HTTP/gRPC/Kafka input, authentication context, DTO mapping, transport validation, error mapping | service contracts, domain values as needed, generated transport types |
| service | Business use cases, authorization, transaction orchestration, dependency interfaces | domain, small consumer-owned interfaces, standard library |
| domain | Entities, aggregates, value objects, invariants, domain errors | standard library and justified pure libraries |
| repository | Persistence queries, mapping, atomic operations | domain, infrastructure, pgx/sqlc |
| infrastructure | Client setup, external RPC/PSP adapters, messaging | technical dependencies, contracts; implements service interfaces |
| config | Typed ENV parsing and validation | configuration tooling |
| app | Composition root, constructors, lifecycle | all required components |

```mermaid
flowchart TD
  App["app · composition root"] --> H["handler"]
  App --> S["service"]
  App --> R["repository implementation"]
  App --> I["infrastructure clients"]
  App --> C["config"]
  H --> S
  S --> D["domain"]
  S --> P["consumer-owned dependency contracts"]
  R -. implements .-> P
  I -. implements .-> P
  R --> D
  R --> I
```

Contracts in the diagram are logical interfaces, not a mandatory package. If a concrete implementation imports a service-owned interface for compile-time assertion, service must not import that implementation. Runtime calls go downward through injected dependencies. Go's implicit interface satisfaction allows small consumer-defined interfaces; use concrete types where substitution is unnecessary. Explicit constructors and app wiring replace global singletons and reflection DI. No cyclic imports, handler-to-repository bypass, generated protobuf/sqlc models in domain, or direct service-to-service package imports. Each service has its own internal tree and go.mod. Shared contracts and platform packages are public library packages; platform contains technical helpers only, not business entities. Transaction boundary is defined by service, implemented by repository/transaction abstraction; no network I/O inside monetary transactions.

Gateway uses handler/service/client layers only as needed; it does not need a fake repository. Test domain rules without infrastructure, service orchestration with small fakes, repository with real disposable PostgreSQL, and transport with contract tests. Enforce imports in CI later (PAY-010).
