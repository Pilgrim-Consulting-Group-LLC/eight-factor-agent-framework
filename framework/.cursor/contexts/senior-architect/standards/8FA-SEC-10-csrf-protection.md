# 8FA-SEC-10 — CSRF protection and state-changing request safety

**Applies to:** all state-changing endpoints (POST, PUT, PATCH, DELETE), form submissions, session-based API calls, and any flow where a forged cross-origin request could perform actions on behalf of an authenticated user.

## Intent

Prevent cross-site request forgery attacks by ensuring that state-changing operations verify that the request originates from a trusted context, not from a malicious third-party page exploiting the user's active session.

## Rules

1. Every state-changing endpoint that relies on cookie-based session authentication must verify a CSRF token or rely on `SameSite=Strict` cookies as the primary defense.
2. GET requests must not perform state-changing operations. If a legacy GET route mutates state, it must be migrated or explicitly documented with compensating controls.
3. API endpoints authenticated exclusively via bearer tokens (not cookies) may be exempt from CSRF token verification, but the exemption must be explicit and documented.
4. CSRF tokens must be per-session at minimum; per-request tokens are preferred for high-sensitivity operations (password change, account deletion, payment actions).
5. The frontend must include CSRF tokens in request headers or form bodies for all state-changing calls to cookie-authenticated endpoints.

## Stack-specific guidance

### Express + tRPC (server)

- The 8figure server primarily authenticates the React SPA via cookies; therefore tRPC mutations and any raw Express POST/PUT/PATCH/DELETE route MUST be CSRF-protected. Implement protection as a single Express middleware mounted before the tRPC handler so coverage is uniform.
- Preferred pattern is **double-submit cookie**: the server sets a non-`HttpOnly` cookie with a CSRF token; the client mirrors it into the `X-CSRF-Token` header on every state-changing request; the middleware compares them in constant time.
- `SameSite=Lax` cookies (per 8FA-SEC-03) are a defense-in-depth layer, NOT a replacement for explicit CSRF verification — modern attack chains can defeat `Lax` for `POST` from a top-level navigation.
- Webhook endpoints (Stripe, Meta, Google, etc.) are exempt from CSRF tokens because they are not cookie-authenticated; they MUST instead verify provider signatures per 8FA-INTEGRATIONS-01 R7.
- Pure bearer-token API routes (e.g. internal service-to-service) may be CSRF-exempt; the exemption MUST be declared in code (a named middleware bypass) and cited in the PR.

### React 19 (client)

- A single TanStack Query / fetch wrapper (or the tRPC link chain) reads the CSRF cookie and attaches the `X-CSRF-Token` header to every mutation. Per-component `fetch` calls are forbidden by 8FA-FE-04.
- Do not store the CSRF token in `localStorage` or `sessionStorage` — read it from the cookie at request time.
- React Server Action–style helpers, if introduced, must be wrapped to attach the token automatically; otherwise they bypass the protection by default.

## 8figure-specific focus

- Dashboard settings and account management endpoints
- Stripe billing flows triggered via UI actions
- Any admin action that modifies site configuration, user roles, or permissions
- Export or bulk-action triggers that could be abused via forged requests

## Review prompts

- Does this state-changing endpoint verify CSRF origin or token?
- Is a GET route performing side effects?
- If CSRF is exempted, is the exemption justified (bearer-token-only auth)?
- Could a malicious page embed a form or script that triggers this action using the user's session cookies?

## Expected evidence

- CSRF filter configuration noted if changed
- Exemption rationale for any state-changing endpoint without CSRF verification
- Confirmation that the frontend includes CSRF tokens in state-changing requests

## Companions

- **8FA-SEC-01** — authentication and session baseline
- **8FA-SEC-03** — cookie attributes and SameSite posture
- **8FA-SEC-07** — browser/API surface protections and CORS
- **8FA-TRPC-01** — tRPC procedure base classes where CSRF middleware is registered
- **8FA-INTEGRATIONS-01** — webhook handlers (which use signature verification, not CSRF tokens)
