# C4 level 1 — System context

PayCore is the system under design. Customers initiate wallet operations and read balances; operators manage policies and investigate exceptions under restricted permissions. External systems are outside the trust boundary even when simulated locally.

```mermaid
flowchart LR
  U["Customer · person"]
  A["Operator · person"]
  P["PayCore · software system"]
  S["PSP simulator · external system"]
  N["Notification provider · external system (planned)"]
  T["Tirg.lv · first merchant system"]
  U -->|Listings and orders| T
  T -->|Authenticated merchant HTTPS API| P
  P -->|Signed payment webhooks| T
  U -->|Hosted checkout redirect| S
  A -->|HTTPS REST: policies and investigation| P
  P -->|HTTPS: submit and query attempts| S
  S -->|Authenticated HTTPS callback| P
  P -->|HTTPS: deliver notifications| N
```

Tirg.lv does not initiate provider operations directly. Hosted checkout may redirect the customer to a provider; this is not a separate merchant payment integration. Live providers are future external systems subject to approval. The PSP simulator owns its own external transaction state; it must emulate timeout-after-success, duplicate and reordered callbacks. Notification delivery is secondary and must never determine financial success. No databases or internal packages are shown at this level.
