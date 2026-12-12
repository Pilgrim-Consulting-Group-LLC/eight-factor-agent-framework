# 8FA-SEC-11 — Rate limiting, throttling, and abuse prevention

**Applies to:** public routes, authentication endpoints, webhook receivers, API surfaces, proxy/downloader paths, export/bulk-action endpoints, and any surface where unrestricted consumption could cause denial of service, cost amplification, or data exfiltration.

## Intent

Ensure that 8figure's public and authenticated surfaces have resource consumption boundaries that prevent abuse, brute-force attacks, and cost amplification — whether from external attackers or misbehaving integrations.

## Rules

1. Authentication endpoints (login, password reset, 2FA verification) must have rate limiting that prevents brute-force attacks. Limits should be per-IP or per-account, not only global.
2. Public and unauthenticated endpoints must have rate limiting configured at the infrastructure or application layer.
3. Proxy, downloader, and external-fetch endpoints must enforce per-request resource caps (timeout, response size, concurrent requests) in addition to rate limits.
4. Export and bulk-action endpoints must have bounded execution: maximum record counts, pagination requirements, or queue-based processing for large operations.
5. Rate limit responses must use standard HTTP 429 status codes with `Retry-After` headers.
6. Rate limiting strategy (infrastructure-level, middleware, or application-level) must be documented for each surface type.

## Stack-specific guidance

### Express + tRPC (server)

- Implement rate limiting as a single Express middleware mounted before the tRPC handler, **and** as a tRPC middleware applied through `t.middleware(...)` for procedure-level granularity (login, password reset, LLM calls, expensive reports). 8FA-SEC-12 carries the concrete patterns.
- Counters MUST be backed by the shared Redis client on `AppContext` — never in-process memory, which resets on deploy and is per-pod.
- Identify the caller via the verified identity (agency / user / API token) when present, and fall back to IP only for unauthenticated routes. Logging the unredacted IP is governed by 8FA-SEC-04.
- LLM-fronting procedures MUST also enforce per-tenant cost / token budgets per 8FA-LLM-01 R5; rate limiting alone is not sufficient.

### Infrastructure layer

- If rate limiting is handled at the load balancer, CDN, or reverse proxy level, document which surfaces it covers and what the limits are.
- Application-level rate limiting is still required for business-logic abuse (e.g. report exports, mass agency invites, bulk LLM regenerations) that infrastructure-level rules cannot distinguish.

### React 19 (client)

- The shared TanStack Query / tRPC client MUST honour 429 responses and the `Retry-After` header — no immediate retry, no infinite-retry loops.
- Debounce user-triggered actions that map to rate-limited or expensive endpoints (LLM regenerations, bulk syncs, exports).

## 8figure-specific focus

- Login, signup, magic-link, and password-reset endpoints
- LLM-fronting tRPC procedures and report/narrative generation jobs
- Screenshot / proxy / scraping paths (cost and abuse amplification)
- Report export and bulk data retrieval endpoints
- Webhook receivers from Stripe, Meta, Google, and other integrations (inbound flood protection on top of signature verification per 8FA-INTEGRATIONS-01)

## Review prompts

- Does this public or auth endpoint have rate limiting? Where is it enforced?
- Could an attacker amplify cost or resource consumption through this endpoint?
- Does the export or bulk path have bounded execution, or can it be used to exfiltrate unbounded data?
- Are rate limit responses using 429 with `Retry-After`?

## Expected evidence

- Rate limiting strategy noted (infrastructure, middleware, or application) for new public surfaces
- Resource caps documented for proxy/export/bulk endpoints
- 429 response handling confirmed in client code when applicable

## Companions

- **8FA-SEC-01** — mandatory review triggers for public routes
- **8FA-SEC-05** — input validation and outbound trust
- **8FA-SEC-07** — browser/API surface protections
- **8FA-SEC-09** — OWASP "unrestricted resource consumption" mapping
- **8FA-TRPC-01** — tRPC middleware where rate limiting is registered for procedure-level limits
- **8FA-SEC-12** — concrete rate limiting implementation (tRPC middleware + Redis)
- **8FA-INTEGRATIONS-01** — webhook receivers and outbound flood protection
- **8FA-LLM-01** — per-tenant LLM cost / token budgets that complement request-rate limits
