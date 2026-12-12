# SEC-10 — CSRF protection and state-changing request safety

**Applies to:** all state-changing endpoints (POST, PUT, PATCH, DELETE), form submissions, session-based API calls, and any flow where a forged cross-origin request could perform actions on behalf of an authenticated user.
**Enforcement:** `peer-review` (security manager) + `automated:integration-test` (asserts CSRF token enforcement on a sample endpoint).
**Tier alignment:** required across all tiers.

## Intent

Prevent cross-site request forgery attacks by ensuring that state-changing operations verify that the request originates from a trusted context — not from a malicious third-party page exploiting the user's active session.

## Rules

1. **Every state-changing endpoint that relies on cookie-based session authentication must verify a CSRF token** OR rely on `SameSite=Strict` cookies as the primary defense.
2. **GET requests must not perform state-changing operations.** If a legacy GET route mutates state, it must be migrated or explicitly documented with compensating controls.
3. API endpoints **authenticated exclusively via bearer tokens** (Authorization header, not cookies) **may be exempt** from CSRF token verification — but the exemption must be **explicit and documented** per endpoint.
4. CSRF tokens must be **per-session** at minimum; **per-request** tokens are preferred for high-sensitivity operations (password change, account deletion, payment actions).
5. The frontend must include CSRF tokens in **request headers or form bodies** for all state-changing calls to cookie-authenticated endpoints.

## Pattern (framework-agnostic)

| Step | Server | Client |
|------|--------|--------|
| Issue token | Server-rendered form / dedicated `GET /csrf` endpoint / `Set-Cookie` of a non-`HttpOnly` companion cookie | Reads token from form / endpoint / cookie |
| Send token | — | Includes token in `X-CSRF-Token` (or named) request header on every state-changing call |
| Verify | Middleware compares header value against session-stored value; rejects with 403 on mismatch | Handles 403 by re-fetching token + retrying once |
| Rotate | On login / privilege change | Re-fetches token after privilege change |

The "double-submit cookie" pattern (token in `Set-Cookie` + same token echoed in request header) is acceptable when the cookie is `SameSite=Lax` or `Strict`. The "synchronizer token" pattern (token stored in server-side session, compared to a header / form value) is the strongest baseline.

## Stack-family hints

- **OO backends with built-in CSRF middleware** (Laravel, Rails, Django, ASP.NET, CodeIgniter 4) — **enable globally**, exempt only specific bearer-token-only API routes by name.
- **API-only backends** (FastAPI, Express, Gin, Spring Web) — typically run with bearer-token auth and are exempt; if the API is also called from a same-origin web SPA over cookies, **CSRF protection is required** for that path.
- **SPA / SSR frontends** — the API client / `fetch` wrapper attaches the CSRF token header automatically. Do not store CSRF tokens in `localStorage` (XSS-readable); use a non-`HttpOnly` cookie or in-memory.

## Review prompts

- Does this state-changing endpoint verify CSRF origin or token?
- Is a GET route performing side effects?
- If CSRF is exempted, is the exemption justified (bearer-token-only auth)?
- Could a malicious page embed a form / script that triggers this action using the user's session cookies?

## Expected evidence

- CSRF middleware configuration noted if changed.
- Exemption rationale for any state-changing endpoint without CSRF verification.
- Confirmation that the frontend includes CSRF tokens in state-changing requests.

## Companions

- **SEC-01** — authentication and session baseline
- **SEC-03** — cookie attributes and SameSite posture (interacts with CSRF defense)
- **SEC-07** — browser/API surface protections, CORS
