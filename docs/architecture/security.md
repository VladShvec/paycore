# Security and threat model

MVP only synthetic data and simulated PSP. This is a design baseline, not regulatory certification.

## Merchant trust boundary

Merchant API credentials are server-side only, scoped to tenant and operation, stored as hashes where verification permits, rotated and revocable; signing/PSP keys are references to managed secrets. Tenant identity is derived from verified credentials and propagated through authenticated internal calls, never trusted directly from a request body. Enforce object-level authorization for each resource, tenant-scoped DB queries, caches, events, replay and operator access. Separate merchant and operator permissions; audit support access and credential changes. Test same resource ID/key across tenants, forged tenant headers, cross-tenant reads/writes, webhook misdelivery and event replay.

Hosted checkout keeps PAN/CVV outside PayCore and Tirg.lv backends; no card data in logs, events or databases. PCI scope and provider obligations must still be assessed. Merchant webhooks use TLS and HMAC over timestamp and exact raw body, stable event IDs, key rotation, replay window and durable merchant dedup. Register and verify endpoints; deny private/link-local/reserved addresses and unsafe redirects; revalidate DNS/IP at connection time and restrict egress to mitigate SSRF. Incoming provider callbacks use provider-specific signature verification and verified provider account/reference mapping, not untrusted merchant claims.

## Assets and trust boundaries

Assets: monetary state, credentials, signing keys, payment status, audit trail, availability. Boundaries: public client/Gateway, internal service network, per-service database roles, Kafka topics, external PSP/notification systems, operator access and CI/CD supply chain. Internal network is not trusted by default.

| STRIDE | Threat | Mitigation / planned verification |
|---|---|---|
| Spoofing | forged JWT, PSP callback or service identity | asymmetric JWT validation (issuer, audience, expiry, algorithm), JWKS rotation, service TLS/auth, signed callbacks with timestamp/replay checks; reject invalid signatures |
| Tampering | amount/currency modified, event forged | schema validation, ownership checks, Kafka ACLs, authenticated transport, ledger invariants; reject mismatched callback |
| Repudiation | unauthorized action denied by actor | durable audit references, actor and correlation IDs, restricted immutable records |
| Information disclosure | tokens/PII/DSN in logs, cross-tenant reads | allowlisted logs, least privilege, object-level auth, TLS, secrets outside Git; redaction tests |
| Denial of service | pool exhaustion, event backlog | request size/rate limits, deadlines, bounded workers, backpressure, alerts |
| Elevation of privilege | customer accesses operator API or another wallet | RBAC plus resource ownership at owning service, deny by default, separate admin permissions |

Passwords use Argon2id with reviewed parameters; refresh tokens hashed at rest, rotated and revoked. Gateway verifies identity; downstream validates trusted identity propagation and authorization, never trusts user-supplied owner headers. Ledger checks actor/ownership and account eligibility locally; service commands authenticated with explicit scopes. Provider callback validation uses raw request bytes per provider contract; no raw secrets or sensitive payload in logs. Secrets via environment/secret manager, separate local demo credentials, rotation policy. DB runtime roles no DDL; separate migration roles; Kafka ACLs by producer/consumer topic. Audit access restricted and retention defined before real deployments.

Supply chain: pinned dependencies/tool versions, govulncheck, image scans, least-privilege CI, no secrets in untrusted PR. Operational incident procedures: revoke/rotate keys, quarantine suspect operations, reconcile financial state; no direct journal edits. Security tests include cross-user access, forged callbacks, replay, unsafe input, redaction and dependency failure. Implementation scheduled in later phases.
