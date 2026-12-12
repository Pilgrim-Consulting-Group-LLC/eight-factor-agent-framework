# SEC-07 — Browser / API surface protections, CORS, headers, and CSP

**Applies to:** public routes, browser-facing features, cookies / tokens in the client, CORS changes, CSP / security-header work, and API surfaces exposed to third parties.
**Enforcement:** `peer-review` (security manager) + `automated:integration-test` asserting baseline headers + optional `automated:zap-baseline-scan` per release.
**Tier alignment:** baseline headers required across all tiers; full CSP with nonce / hash discipline is `tier: standard` and above.

## Rules

1. CORS, CSP, cookie, and header changes must be treated as security-relevant **even when they look like infrastructure-only work**.
2. Public or unauthenticated routes must have explicit notes about expected callers, abuse assumptions, and response hygiene.
3. Browser-facing code must avoid exposing **secrets or privileged trust assumptions** in the client bundle.
4. If a change modifies security headers or browser trust behavior, document the intent and the failure mode it is preventing.
5. Public API and downloader / proxy surfaces must be reviewed for **origin, caller, and exposure assumptions together**, not in isolation.

## Baseline security headers

Production responses should include these headers unless explicitly justified otherwise:

| Header | Expected value | Purpose |
|--------|---------------|---------|
| `X-Content-Type-Options` | `nosniff` | Prevents MIME-type sniffing |
| `X-Frame-Options` | `DENY` or `SAMEORIGIN` | Prevents clickjacking; use `SAMEORIGIN` only if the app embeds itself in same-origin iframes |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Limits referrer leakage to origin only for cross-origin requests |
| `Permissions-Policy` | Restrict unused browser features (camera, microphone, geolocation, payment, etc.) | Reduces browser feature attack surface |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` (consider `preload` once stable) | Enforces HTTPS for all future requests (also see [SEC-03](SEC-03-transport-tls-cookies-and-trusted-proxies.md)) |
| `Cross-Origin-Opener-Policy` | `same-origin` (where compatible) | Process-level isolation against XS-Leaks |
| `Cross-Origin-Resource-Policy` | `same-origin` or `same-site` | Limits which other origins can embed your responses |

## CORS baseline

- **Authenticated endpoints must not use wildcard (`*`) CORS origins.** Specify exact allowed origins.
- Unauthenticated public endpoints (e.g. tracking pixels, public embeds) may use broader CORS but must document the justification.
- **`Access-Control-Allow-Credentials: true` must never be paired with `Access-Control-Allow-Origin: *`.**
- Preflight caching (`Access-Control-Max-Age`) should be set (typically 86400) to reduce preflight overhead — but balance against the lag of revoking a CORS allow-list change.
- Echo back the request `Origin` only after validating it against an allowlist; never echo unconditionally.

## CSP guidance

- Define a Content-Security-Policy that restricts `script-src`, `style-src`, `connect-src`, `img-src`, `frame-src`, and `frame-ancestors` to known origins.
- **Avoid `unsafe-inline` and `unsafe-eval` in `script-src`** — use **nonces** or **hashes** if inline scripts are required.
- Third-party scripts (analytics, chat widgets, payment forms) should be loaded from explicitly allowed origins, not via wildcard directives.
- Use `frame-ancestors` directive (CSP Level 2) alongside `X-Frame-Options` for iframe embedding control. `frame-ancestors` supersedes `X-Frame-Options` in modern browsers but both are kept for legacy compatibility.
- Start with `Content-Security-Policy-Report-Only` in production; promote to enforcing once reports are clean.

## Review prompts

- Is the API surface wider than before?
- Are browser protections looser, stricter, or merely different?
- Could this change expose data or actions to an unexpected origin or context?
- Is a browser-facing workaround actually creating a new server-side trust problem?
- Are secrets / API keys present in the client bundle (network tab, source map, JS payload)?

## Expected evidence

- Note on changed origins / headers if applicable.
- Named public surface or endpoint if one was added or widened.
- Browser / API verification path for the affected flow.

## Companions

- **SEC-03** — transport / TLS / cookie assumptions
- **SEC-04** — logging, PII, secrets
- **SEC-09** — OWASP API alignment for changed API surfaces
- **SEC-10** — CSRF protection (browser trust interaction)
- **SEC-11** — rate limiting for public / API surfaces
