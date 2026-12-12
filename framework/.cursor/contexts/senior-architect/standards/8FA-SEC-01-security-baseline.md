# 8FA-SEC-01 — Authentication, sessions, and mandatory security review triggers

**Applies to:** `backend/`, `frontend/`, deployment/config work, and any change that alters who can access what.

## Intent

This is the **entry shard** for the Security Manager lane. It answers two questions:

1. Does this work require explicit security review?
2. If so, which deeper `8FA-SEC-*` companions must be loaded?

Use this shard first, then load only the companion shards required by the actual risk surface.

## When security review is mandatory

Use this table in addition to the fast-track rules in [`../../../ORCHESTRATION.md`](../../../ORCHESTRATION.md). If **any** row applies, Phase 5 (Review) or an explicit Security Manager sign-off is required before merge.

| Trigger | Mandatory? | Companion shards to add |
|---------|------------|-------------------------|
| New or changed authentication / session handling | **Yes** | `8FA-SEC-01`, `8FA-SEC-03`, `8FA-SEC-07`, `8FA-SEC-08` |
| Changes to authorization, roles, permissions, or `agencyId` / `clientId` / tenant boundaries | **Yes** | `8FA-SEC-02`, `8FA-DRIZZLE-01`, `8FA-QS-02`, often `8FA-SEC-09` |
| New public HTTP route, webhook, downloader/proxy path, or unauthenticated API surface | **Yes** | `8FA-SEC-05`, `8FA-SEC-07`, `8FA-SEC-09` |
| New handling of PII, payment, health, or account-sensitive data | **Yes** | `8FA-SEC-04`, `8FA-SEC-08`, often `8FA-DATA-01` |
| New or upgraded npm dependency with network, auth, browser-execution, or crypto reach | **Yes** | `8FA-SEC-06`, sometimes `8FA-SEC-05` |
| Secrets, env, config, or trusted-proxy behavior changes | **Yes** | `8FA-SEC-03`, `8FA-SEC-08` |
| CORS, CSP, cookie, TLS, header, or browser trust behavior changes | **Usually** | `8FA-SEC-03`, `8FA-SEC-07` |
| Typo/copy in UI only; no routing or data | **No** | None beyond normal hygiene |
| Format-only / lint-only | **No** | None beyond normal hygiene |

If unsure, treat as **Yes** and load at least one deeper companion shard.

## Authentication and session baseline

1. Follow existing 8figure auth flows; do not invent parallel login/session behavior for one feature.
2. Session and token-bearing data must never be logged in raw form.
3. Any change to login, logout, password-reset, 2FA, cookies, or token propagation should name the user flow, session boundary, and failure/rollback plan.
4. Frontend auth gates improve UX but do not replace backend authorization and session validation.

## Review notes required when this shard applies

- **Entry points touched:** route, controller, middleware, webhook, job, browser surface, or proxy.
- **Risk surface:** auth, tenant, public route, PII, dependency, config, or browser/API trust.
- **Companion shards cited:** the exact `8FA-SEC-*` IDs used for the review.
- **Mitigation summary:** what controls exist, what was verified, and what remains risky.

## Guardrails

1. Fast-track does **not** bypass security review when any mandatory trigger above applies.
2. Security review should cite concrete `8FA-SEC-*` IDs, not only say “security reviewed.”
3. If the work changes who can authenticate, what they can access, or how sensitive data is exposed, the review must include explicit verification notes instead of a generic “manual test passed.”

## Companions

- **8FA-SEC-02** — authorization, tenant isolation, and trust boundaries
- **8FA-SEC-03** — transport, TLS, cookies, and trusted proxies
- **8FA-SEC-04** — logging, PII, secrets, and config hygiene
- **8FA-SEC-05** — input validation, uploads, injection, and outbound trust
- **8FA-SEC-06** — dependencies and supply-chain review
- **8FA-SEC-07** — browser/API surfaces, CORS, headers, and CSP
- **8FA-SEC-08** — secrets management and environment handling
- **8FA-SEC-09** — OWASP API security alignment
- **8FA-SEC-10** — CSRF protection and state-changing request safety
- **8FA-SEC-11** — rate limiting, throttling, and abuse prevention
- **8FA-TRPC-01** — `protectedProcedure` / `agencyProcedure` base classes where auth middleware is registered and enforced
- [`../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md) — layer and trust-boundary summary
