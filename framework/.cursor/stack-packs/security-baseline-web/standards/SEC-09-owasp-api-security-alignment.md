# SEC-09 — OWASP API Security Top 10 alignment

**Applies to:** changed API surfaces, public routes, webhook endpoints, downloader / proxy services, and any review where API abuse classes should be checked systematically.
**Enforcement:** `peer-review` (security manager). This is a **review aid**, not a duplicate of SEC-01..08; it adds traceability so reviewers cite OWASP categories alongside the relevant SEC-NN shards.
**Tier alignment:** required for `tier: standard` and `tier: enterprise` API work; optional for `tier: minimal`.

## Intent

Provide a lightweight mapping from the **OWASP API Security Top 10 (2023)** abuse themes to this pack's `SEC-*` shards. Use it during API review to confirm the abuse classes have been considered.

## Mapping

| OWASP API Top 10 (2023) | Theme | Primary SEC shards |
|-------------------------|-------|--------------------|
| **API1:2023** | Broken Object Level Authorization (IDOR) | `SEC-02` |
| **API2:2023** | Broken Authentication | `SEC-01`, `SEC-03` |
| **API3:2023** | Broken Object Property Level Authorization (mass assignment, excessive data exposure) | `SEC-02`, `SEC-04`, `SEC-05` |
| **API4:2023** | Unrestricted Resource Consumption | `SEC-11`, `SEC-05`, `qa-baseline` |
| **API5:2023** | Broken Function Level Authorization | `SEC-02` |
| **API6:2023** | Unrestricted Access to Sensitive Business Flows | `SEC-01`, `SEC-02`, `SEC-05`, `SEC-11` |
| **API7:2023** | Server Side Request Forgery (SSRF) | `SEC-05` (allowlist + private IP block), `SEC-07` |
| **API8:2023** | Security Misconfiguration | `SEC-03`, `SEC-07`, `SEC-08` |
| **API9:2023** | Improper Inventory Management (shadow / deprecated APIs) | `SEC-01` (review trigger on every public route); project-specific API catalog |
| **API10:2023** | Unsafe Consumption of APIs (third-party API trust) | `SEC-05`, `SEC-06`, `SEC-08` |

## Rules

1. **Do not duplicate mitigation text** from `SEC-01..SEC-08`; **cite** those shards in the WU, PR, or review.
2. When a route, public endpoint, webhook, or proxy path changes, reviewers must scan this table and confirm the relevant SEC shards were actually cited.
3. Evidence must map to concrete `SEC-*` IDs, **not** only "OWASP reviewed."

## Expected evidence

- List of cited `SEC-*` IDs for the changed API surface.
- Note of any abuse class that was intentionally not in scope (with rationale).

## Companions

- **SEC-01..SEC-12** in this pack
- **`qa-baseline`** stack pack — integration & abuse-path verification
