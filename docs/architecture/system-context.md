# C4 level 1 — System context

PayCore is the system under design. Customers initiate wallet operations and read balances; operators manage policies and investigate exceptions under restricted permissions. External systems are outside the trust boundary even when simulated locally.

```mermaid
flowchart LR
  U["Customer · person"]
  A["Operator · person"]
  P["PayCore · software system"]
  S["PSP simulator · external system"]
  N["Notification provider · external system (planned)"]
  U -->|HTTPS REST: wallets and payments| P
  A -->|HTTPS REST: policies and investigation| P
  P -->|HTTPS: submit and query attempts| S
  S -->|Authenticated HTTPS callback| P
  P -->|HTTPS: deliver notifications| N
```

The PSP simulator owns its own external transaction state; it must emulate timeout-after-success, duplicate and reordered callbacks. Notification delivery is secondary and must never determine financial success. No databases or internal packages are shown at this level.
