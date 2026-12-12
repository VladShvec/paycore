# C4 level 2 — Container topology

Target topology; each named application is an independently deployable Go service. Database nodes represent logical ownership, not mandatory separate physical servers. Kafka is infrastructure, not a domain owner.

```mermaid
flowchart TB
  C["Customer / Operator"]
  T["Tirg.lv backend · merchant"]
  B["Customer browser"]
  B -->|Orders| T
  B -->|Hosted checkout| X
  X["PSP simulator"]
  Y["Notification provider"]
  subgraph PC["PayCore boundary"]
    G["Gateway · Go / REST"]
    I["Identity · Go"]
    MC["Merchant · Go"]
    WH["Webhook · Go"]
    MCD[("merchant_db")]
    WHD[("webhook_db")]
    MC --> MCD
    WH --> WHD
    G -->|gRPC auth and configuration| MC
    P -->|gRPC merchant policy snapshot| MC
    MC -->|merchant configuration events| K
    K -->|merchant payment facts| WH
    WH -->|gRPC endpoint configuration| MC
    W["Wallet · Go"]
    L["Ledger · Go"]
    P["Payment · Go"]
    V["Provider · Go"]
    R["Routing · Go"]
    M["Limits · Go"]
    N["Notification · Go"]
    Q["Reconciliation · Go"]
    A["Audit · Go"]
    K["Kafka · commands / events"]
    ID[("identity_db")]
    WD[("wallet_db")]
    LD[("ledger_db")]
    PD[("payment_db")]
    VD[("provider_db")]
    RD[("routing_db")]
    MD[("limits_db")]
    ND[("notification_db")]
    QD[("reconciliation_db")]
    AD[("audit_db")]
    RC[("Redis · ephemeral rate counters")]
    G -->|gRPC| I & W & L & P
    G -->|gRPC operator APIs| R & M & Q & A
    G --> RC
    P -->|gRPC: choose route| R
    R -->|gRPC: advisory policy| M
    M -->|versioned hard policy| K
    K -->|apply policy| L
    W -->|commands| K
    K -->|provision / block / close| L
    L -->|results| K
    K -->|results| W
    P -->|commands| K
    K -->|reserve / capture / release / credit| L
    K -->|execute attempt| V
    V -->|provider results| K
    K -->|ledger and provider results| P
    I -->|events| K
    K -->|events| A & N & Q
    Q -->|gRPC: authoritative reads| L & P & V
    I --> ID
    W --> WD
    L --> LD
    P --> PD
    V --> VD
    R --> RD
    M --> MD
    N --> ND
    Q --> QD
    A --> AD
  end
  C -->|Authorized operator / standalone sandbox API| G
  T -->|Merchant HTTPS API| G
  WH -->|Signed HTTPS webhooks| T
  V -->|HTTPS| X
  X -->|authenticated callback via dedicated ingress| V
  N -->|HTTPS| Y
```

All database nodes are PostgreSQL; each service has separate runtime and migration roles. Redis is optional and non-authoritative. Outbox workers publish from service-owned databases; consumers record Inbox and business effects in one local transaction. Gateway has no business database. Provider callback ingress authenticates independently from user JWT ingress. Observability uses OpenTelemetry, Prometheus, Grafana and planned trace/log backends. Deployment details and actual service discovery follow later tasks. Merchant and Webhook services are planned, not yet deployed. Provider selection and all business messages carry authenticated tenant scope; tenant-specific provider configuration is resolved by Provider. See [communication matrix](communication.md) for individual contracts and failure behavior.
