# SEC-01 — Authentication, sessions, and mandatory security review triggers

**Applies to:** any change that alters who can access what — auth, session, role, tenant scope, public endpoints, sensitive data, dependencies with security reach, secrets/config, or transport behavior.
**Enforcement:** `peer-review` (security manager). Project layers may upgrade specific rows to `automated:<tool>` (e.g. `automated:semgrep` for "no raw `$_POST` access", `automated:gitleaks` for committed secrets).
**Tier alignment:** required across all tiers (`minimal`, `standard`, `enterprise`). Pre-completion gate.

## Intent

This is the **entry shard** for the Security Manager lane. It answers two questions:

1. Does this work require explicit security review?
2. If so, which deeper `SEC-*` companions in this pack must be loaded?

Use this shard first, then load only the companion shards required by the actual risk surface.

## When security review is mandatory

If **any** row applies, an explicit Security sign-off is required before merge. The agnostic core's [`security-plan-optional.md`](../../../contexts/pm-framework-core/handoff-protocols/SECURITY-PLAN-OPTIONAL.md) Per-WU Scope Matrix uses essentially this same trigger table.

| Trigger | Mandatory? | Companion shards |
|---------|------------|------------------|
| New or changed authentication / session handling | **Yes** | `SEC-01`, `SEC-03`, `SEC-07`, `SEC-08` |
| Changes to authorization, roles, permissions, or tenant boundaries | **Yes** | `SEC-02`, `SEC-09` |
| New public HTTP route, webhook, downloader/proxy path, or unauthenticated API surface | **Yes** | `SEC-05`, `SEC-07`, `SEC-09` |
| New handling of PII, payment, health, or account-sensitive data | **Yes** | `SEC-04`, `SEC-08` |
| New or upgraded dependency (npm / composer / pip / nuget / cargo / etc.) with network, auth, browser-execution, scraping, or crypto reach | **Yes** | `SEC-06` |
| Secrets, env, config, or trusted-proxy behavior changes | **Yes** | `SEC-03`, `SEC-08` |
| CORS, CSP, cookie, TLS, header, or browser trust behavior changes | **Usually** | `SEC-03`, `SEC-07` |
| Typo / copy-only UI change with no routing or data effect | **No** | None beyond normal hygiene |
| Format-only / lint-only | **No** | None beyond normal hygiene |

If unsure, treat as **Yes** and load at least one deeper companion shard.

## Authentication and session baseline

1. Follow the project's existing auth flows; do not invent parallel login / session behavior for one feature.
2. Session and token-bearing data must never be logged in raw form.
3. Any change to login, logout, password-reset, MFA, cookies, or token propagation must name the user flow, session boundary, and failure / rollback plan.
4. Frontend auth gates improve UX but do **not** replace backend authorization and session validation.

## Review notes required when this shard applies

- **Entry points touched:** route, controller, middleware, webhook, job, browser surface, or proxy.
- **Risk surface:** auth, tenant, public route, PII, dependency, config, or browser/API trust.
- **Companion shards cited:** the exact `SEC-*` IDs used for the review.
- **Mitigation summary:** what controls exist, what was verified, and what remains risky.

## Guardrails

1. Fast-track does **not** bypass security review when any mandatory trigger above applies.
2. Security review must cite concrete `SEC-*` IDs, not only say "security reviewed."
3. If the work changes who can authenticate, what they can access, or how sensitive data is exposed, the review must include explicit verification notes instead of a generic "manual test passed."

## Companions

- **SEC-02..SEC-12** in this pack
- **`solid-cross-stack`** stack pack (auth code is frequently the source of god-class / inline-DI violations)
- **`qa-baseline`** stack pack (negative-case testing is the standing requirement for auth review)
- Project-specific stack pack for backend framework details (e.g. CI4 Filters, ASP.NET Authorize attributes, FastAPI `Depends`, Django middleware) — these belong in the matching stack pack, not in this baseline.
