# Bounded contexts and ubiquitous language

A bounded context defines the meaning and ownership of a domain model. Service boundaries map to these contexts for this project, but the mapping is not a universal DDD requirement. Gateway is technical infrastructure. Aggregate boundaries below are provisional and refined with business use cases.

| Context / classification | Responsibility and candidate aggregates / value objects | Commands / queries | Published facts |
|---|---|---|---|
| Identity / generic | User, Session; UserID, Role | Register, Authenticate, RevokeSession / GetUser | UserRegistered, SessionRevoked |
| Wallet / core | Wallet; WalletID, CurrencyCode, LifecycleStatus | CreateWallet, BlockWallet, CloseWallet / ListWallets | WalletActivated, WalletBlocked, WalletClosed |
| Ledger / core | Account, Journal, Hold; Money, Currency, EntrySide | ProvisionAccount, Transfer, Reserve, Capture, Release, Credit, Reverse / GetBalance, GetJournal | AccountProvisioned, TransferCompleted, FundsReserved, FundsCaptured, FundsReleased, DepositPosted |
| Payment / core | Payment, PaymentAttempt, Saga; PaymentID, OperationID | CreateDeposit, CreateWithdrawal, AdvanceSaga / GetPayment | PaymentSucceeded, PaymentFailed, PaymentUnknown |
| Provider / supporting | ExternalAttempt, CallbackReceipt; ProviderReference | ExecuteAttempt, RecordCallback, QueryAttempt / GetAttempt | ProviderSucceeded, ProviderFailed, ProviderUnknown |
| Routing / core | RoutingPolicy; ProviderWeight, Priority | UpdatePolicy / SelectRoute | RoutingPolicyChanged |
| Limits / supporting | LimitPolicy; TimeWindow, Threshold | UpdatePolicy / EvaluateAdvisoryRules | LimitPolicyChanged |
| Reconciliation / supporting | ReconciliationRun, Discrepancy; ExternalReference | StartRun, ResolveDiscrepancy / ListDiscrepancies | DiscrepancyDetected, DiscrepancyResolved |
| Notification / generic | Delivery; Channel, Destination | Deliver, RetryDelivery / GetDelivery | NotificationDelivered |
| Audit / supporting | AuditRecord; ActorID, CorrelationID | RecordAudit / QueryAudit | AuditRecorded (only if needed; no feedback loop) |

## Context map

Identity supplies authenticated subject identity; downstream services enforce resource authorization. Wallet requests account provisioning from Ledger; Payment requests monetary operations from Ledger and external execution from Provider. Routing selects eligible providers with advisory Limits input; neither can authorize spending. Reconciliation reads authoritative records and requests corrections through owning services, never directly edits their data. Audit and Notification consume published facts without affecting financial outcomes.

Payment transaction = workflow; ledger journal = immutable accounting posting; provider transaction = external attempt. These are distinct models linked by explicit IDs, not shared Go structs. Money amounts may cross boundaries through versioned transport contracts but are mapped into each context's own types.
