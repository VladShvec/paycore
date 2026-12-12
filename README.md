# PayCore

**A production-oriented digital wallet and payment processing platform built with Go.**

PayCore is a distributed financial platform designed to explore scalable microservices, reliable event-driven communication, transactional consistency, and production-grade backend engineering.

## Architecture

Detailed design: [Architecture documentation](docs/architecture/overview.md) · [Architecture Decision Records](docs/adr/README.md).

The platform follows the following architectural principles:

- Microservices Architecture
- Layered Architecture
- Event-Driven Architecture (EDA)
- Domain-Driven Design (DDD)
- Database per Service
- Double-entry Accounting
- Multi-module Monorepo

### System Design

```mermaid
flowchart TD
    Client --> Gateway[API Gateway]

    Gateway --> Identity[Identity Service]
    Gateway --> Wallet[Wallet Service]
    Gateway --> Ledger[Ledger Service]
    Gateway --> Payment[Payment Service]

    Wallet --> Ledger
    Payment --> Ledger
    Payment --> Routing[Routing Service]
    Payment --> Provider[PSP Adapter Service]
    Routing --> Limits[Limits Service]

    Provider --> PSP[External PSP Simulator]

    Identity <--> Kafka
    Wallet <--> Kafka
    Ledger <--> Kafka
    Payment <--> Kafka
    Provider <--> Kafka

    Kafka --> Notification[Notification Service]
    Kafka --> Reconciliation[Reconciliation Service]
    Kafka --> Audit[Audit Service]
```

The diagram represents the target architecture. Services and infrastructure are introduced incrementally throughout the project roadmap.

## Core Features

Planned platform capabilities:

- User authentication and authorization
- Multi-currency digital wallets
- Double-entry financial ledger
- Internal wallet transfers
- Deposit and withdrawal processing
- Funds reservation and settlement
- Payment provider integrations
- Intelligent payment routing
- Transaction and velocity limits
- Financial idempotency
- Payment reconciliation
- Event-driven notifications
- Financial audit trail

## Technology Stack

| Component | Technology |
|---|---|
| Language | Go |
| Architecture | Microservices, Layered, EDA, DDD |
| Dependency Management | Go Modules, Go Workspace |
| HTTP Router | Chi |
| API Contracts | OpenAPI |
| RPC | gRPC |
| Serialization | Protocol Buffers |
| Contract Management | Buf |
| Message Broker | Apache Kafka |
| Kafka Client | franz-go |
| Database | PostgreSQL |
| Database Driver | pgx |
| SQL Generation | sqlc |
| Migrations | golang-migrate |
| Cache | Redis |
| Logging | slog |
| Configuration | caarlos0/env |
| Observability | OpenTelemetry |
| Metrics | Prometheus |
| Dashboards | Grafana |
| Distributed Tracing | Grafana Tempo |
| Log Aggregation | Grafana Loki |
| Integration Testing | Testcontainers |
| Load Testing | k6 |
| Containerization | Docker |
| Orchestration | Kubernetes |
| CI/CD | GitHub Actions |

The technology stack represents the planned platform infrastructure. Dependencies are introduced only when required.

## Project Structure

```text
paycore/
├── services/
│   ├── gateway/
│   │   ├── cmd/
│   │   │   └── server/
│   │   ├── internal/
│   │   ├── bin/
│   │   └── go.mod
│   └── ledger/
│       ├── cmd/
│       │   └── server/
│       ├── internal/
│       ├── bin/
│       └── go.mod
├── contracts/
├── libs/
│   └── platform/
├── deployments/
├── docs/
│   └── adr/
├── tests/
├── .github/
├── .gitignore
├── go.work
├── Makefile
└── README.md
```

The project structure evolves incrementally. Directories are introduced when their corresponding functionality is implemented.

### Services

| Service | Responsibility |
|---|---|
| Gateway | Public API and request routing |
| Identity | Authentication and authorization |
| Wallet | Wallet lifecycle management |
| Ledger | Financial accounting and balance management |
| Payment | Payment processing and orchestration |
| Provider | External payment provider integrations |
| Routing | Payment provider selection |
| Limits | Transaction and velocity limits |
| Notification | Event-driven notifications |
| Reconciliation | Financial transaction reconciliation |
| Audit | System and financial audit trail |

### Shared Modules

- **contracts** — versioned Protobuf definitions, generated Go packages, and OpenAPI specifications.
- **libs/platform** — reusable infrastructure components without shared business logic.

## Service Architecture

Each microservice follows Layered Architecture.

```text
service/
├── cmd/
│   ├── server/
│   ├── worker/
│   └── migrate/
├── internal/
│   ├── app/
│   ├── config/
│   ├── domain/
│   ├── handler/
│   ├── service/
│   ├── repository/
│   └── infrastructure/
├── db/
│   ├── migrations/
│   └── queries/
├── bin/
├── go.mod
├── go.sum
└── Dockerfile
```

### Layer Responsibilities

| Layer | Responsibility |
|---|---|
| Handler | Transport, request validation, response mapping |
| Service | Business logic and transaction orchestration |
| Repository | Data persistence and retrieval |
| Domain | Entities, value objects, and business invariants |
| Infrastructure | External clients and technical dependencies |
| Config | Typed application configuration |
| App | Dependency injection and application lifecycle |

### Dependency Rules

- Handlers communicate with services.
- Services depend on repository contracts and domain models.
- Repositories implement persistence contracts.
- Domain models remain independent of infrastructure and transport.
- Microservices must not import each other's internal packages.
- Cross-service database access is prohibited.
- Shared libraries must not contain service-specific business logic.

## Communication

| Communication Type | Protocol |
|---|---|
| External client communication | REST |
| Synchronous inter-service communication | gRPC |
| Asynchronous inter-service communication | Kafka |
| External payment provider communication | HTTP |

## Financial Consistency

The Ledger Service is the authoritative source of financial balances and accounting records.

Financial operations follow these invariants:

- Monetary amounts are represented using integer minor units.
- Every posted journal must be balanced.
- Posted accounting entries are immutable.
- Internal transfers are atomic.
- Available balances must not become negative.
- Financial operations must be idempotent.
- Reversals use compensating accounting entries.
- Funds reservations cannot be captured or released twice.
- Redis must never be the authoritative source of financial balances.
- Cross-currency operations require explicit conversion rules.

## Distributed System Patterns

The platform introduces the following patterns throughout its development:

- Transactional Outbox
- Transactional Inbox
- Saga Orchestration
- Idempotent Consumers
- Circuit Breaker
- Retry with Exponential Backoff
- Dead Letter Queue
- Eventual Consistency
- CQRS
- Distributed Tracing
- Graceful Shutdown

## Go Workspace

PayCore uses a multi-module monorepo managed through Go Workspace.

Each microservice maintains its own Go module and can be compiled into an independent executable.

Shared modules are registered within the workspace when introduced.

### Module Paths

| Module | Path |
|---|---|
| Gateway | `github.com/VladShvec/paycore/services/gateway` |
| Ledger | `github.com/VladShvec/paycore/services/ledger` |
| Contracts | `github.com/VladShvec/paycore/contracts` |
| Platform | `github.com/VladShvec/paycore/libs/platform` |

### Dependency Management

- Each module maintains its own `go.mod` and generated `go.sum`.
- The root `go.work` defines the shared development workspace.
- Absolute local replacement paths are prohibited.
- Dependency versions must be reproducible.
- Independently resolvable modules must support builds with `GOWORK=off`.
- Shared dependencies are introduced only when required.

## Getting Started

### Prerequisites

- Go — version specified in the module files
- Git
- GNU Make

Docker and additional infrastructure dependencies will be introduced in subsequent development phases.

### Clone Repository

```bash
git clone https://github.com/VladShvec/paycore.git
cd paycore
```

### Build

Build all available services:

```bash
make build
```

Build individual services:

```bash
make -C services/gateway build
make -C services/ledger build
```

Compiled binaries are stored in the corresponding service's `bin/` directory.

### Run

Run the Gateway:

```bash
./services/gateway/bin/gateway-server
```

Run the Ledger:

```bash
./services/ledger/bin/ledger-server
```

### Testing

```bash
make test
```

### Formatting

```bash
make fmt
```

### Clean Build Artifacts

```bash
make clean
```

## Development Standards

The project follows production-oriented engineering practices:

- Idiomatic Go
- Constructor-based dependency injection
- Consumer-defined interfaces
- Explicit error handling
- Context propagation
- Structured logging
- Typed configuration
- Reproducible builds
- Automated testing
- Secure defaults
- Graceful resource cleanup
- Architecture Decision Records
- Dependency and vulnerability scanning

## Development Workflow

Development is organized around GitHub Issues and Pull Requests.

Each technical task contains:

- Business Context
- Technical Specification
- Dependencies
- Architecture Constraints
- Go-specific Focus
- Acceptance Criteria
- Test Scenarios
- Definition of Done

Feature branches follow the convention:

```text
feature/pay-XXX-description
```

Commit messages are free-form. Pull request descriptions are optional; code review and acceptance criteria remain mandatory.

## Roadmap

- [ ] Phase 01 — Production & Microservices Foundation
- [ ] Phase 02 — Service Communication
- [ ] Phase 03 — Reliable Event-driven Architecture
- [ ] Phase 04 — Identity & Wallet Management
- [ ] Phase 05 — Financial Core
- [ ] Phase 06 — Payment Processing
- [ ] Phase 07 — Routing, Limits & Reconciliation
- [ ] Phase 08 — Supporting Services
- [ ] Phase 09 — Production Engineering
- [ ] Phase 10 — High-load & Distributed System Design

Track development progress in [GitHub Issues](https://github.com/VladShvec/paycore/issues).

## Project Status

**Under active development — Phase 1: Production & Microservices Foundation.**

PayCore is an educational, production-oriented engineering project. It does not process real financial transactions and is not intended for use as a regulated financial platform.
