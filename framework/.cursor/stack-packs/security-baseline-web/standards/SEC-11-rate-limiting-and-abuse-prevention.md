# SEC-11 — Rate limiting, throttling, and abuse prevention (policy)

**Applies to:** public routes, authentication endpoints, webhook receivers, API surfaces, proxy / downloader paths, export / bulk-action endpoints, and any surface where unrestricted consumption could cause denial of service, cost amplification, or data exfiltration.
**Enforcement:** `peer-review` (security manager) + `automated:integration-test` asserting `429` on synthetic burst.
**Tier alignment:** required across all tiers for any public or authentication endpoint; bulk / export limits required for `tier: standard` and above.

## Intent

Ensure public and authenticated surfaces have **resource consumption boundaries** that prevent abuse, brute-force attacks, and cost amplification — whether from external attackers or misbehaving integrations.

This shard defines **policy**. [`SEC-12`](SEC-12-rate-limiting-implementation.md) defines **implementation patterns**.

## Rules

1. **Authentication endpoints** (login, password reset, MFA verification) MUST have rate limiting that prevents brute-force attacks. Limits MUST be **per-IP and per-account**, not only global.
2. **Public and unauthenticated endpoints** MUST have rate limiting at the infrastructure or application layer.
3. **Proxy, downloader, and external-fetch endpoints** MUST enforce per-request resource caps (timeout, response size, concurrent requests) **in addition to** rate limits.
4. **Export and bulk-action endpoints** MUST have bounded execution: maximum record counts, pagination requirements, or queue-based processing for large operations.
5. Rate limit responses MUST use HTTP `429 Too Many Requests` with a `Retry-After` header.
6. The rate-limiting strategy (infrastructure-level, middleware, or application-level) MUST be **documented per surface type**.

## Surface taxonomy (recommended baseline)

| Surface type | Identifier | Recommended starting limit | Notes |
|--------------|-----------|----------------------------|-------|
| Login / password reset / MFA | IP + account | 10 req / 5 min | Brute-force protection |
| Authenticated API (per tenant) | `tenant_id` | 600 req / min | Adjust per plan tier |
| Public unauthenticated read API | IP | 60 req / min | High-volume tracking endpoints get a separate, infra-level rule |
| Webhook receivers | Source IP + signature key | 120 req / min | Burst tolerance for upstream replay |
| Proxy / downloader / scraper paths | `tenant_id` + IP | 30 req / min | High-abuse risk; combine with response-size + concurrency caps |
| Bulk export / large reports | `tenant_id` | 5 jobs / hour, queued | Async + bounded record counts |

These are starting points; tune per project after one quarter of production traffic data.

## Review prompts

- Does this public or auth endpoint have rate limiting? Where is it enforced (LB / WAF / middleware / app)?
- Could an attacker amplify cost or resource consumption through this endpoint?
- Does the export / bulk path have bounded execution, or can it be used to exfiltrate unbounded data?
- Are rate-limit responses using `429` with `Retry-After`?
- Are client retry loops respecting `Retry-After`?

## Expected evidence

- Rate-limiting strategy noted for new public surfaces.
- Resource caps documented for proxy / export / bulk endpoints.
- `429` response handling confirmed in client code when applicable.

## Companions

- **SEC-12** — rate-limiting implementation patterns (algorithms, storage, response shape, monitoring)
- **SEC-01** — mandatory review triggers for public routes
- **SEC-05** — input validation & outbound trust
- **SEC-07** — browser / API surface protections
- **SEC-09** — OWASP API4:2023 Unrestricted Resource Consumption
