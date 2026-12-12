# 8FA-SEC-07 — Browser/API surface protections, CORS, headers, and CSP

**Applies to:** public routes, browser-facing features, cookies/tokens in the client, CORS changes, CSP/security-header work, and API surfaces exposed to third parties.

## Rules

1. CORS, CSP, cookie, and header changes must be treated as security-relevant even when they look like infrastructure-only work.
2. Public or unauthenticated routes must have explicit notes about expected callers, abuse assumptions, and response hygiene.
3. Browser-facing code must avoid exposing secrets or privileged trust assumptions in the client bundle.
4. If a change modifies security headers or browser trust behavior, document the intent and the failure mode it is preventing.
5. Public API and downloader/proxy surfaces must be reviewed for origin, caller, and exposure assumptions together rather than in isolation.

## Baseline security headers

8figure production responses should include these security headers unless explicitly justified otherwise:

| Header | Expected value | Purpose |
|--------|---------------|---------|
| `X-Content-Type-Options` | `nosniff` | Prevents MIME-type sniffing |
| `X-Frame-Options` | `DENY` or `SAMEORIGIN` | Prevents clickjacking; use `SAMEORIGIN` if 8figure dashboards are embedded in same-origin iframes |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Limits referrer leakage to origin only for cross-origin requests |
| `Permissions-Policy` | Restrict unused browser features (camera, microphone, geolocation, etc.) | Reduces browser feature attack surface |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` | Enforces HTTPS for all future requests (see also 8FA-SEC-03) |

### CORS baseline

- Authenticated endpoints must not use wildcard (`*`) CORS origins. Specify exact allowed origins.
- Unauthenticated public endpoints (e.g., tracking pixels, public embeds) may use broader CORS but must document the justification.
- `Access-Control-Allow-Credentials: true` must never be paired with `Access-Control-Allow-Origin: *`.
- Preflight caching (`Access-Control-Max-Age`) should be set to reduce preflight request overhead.

### CSP guidance

- Define a Content-Security-Policy that restricts `script-src`, `style-src`, and `connect-src` to known origins.
- Avoid `unsafe-inline` and `unsafe-eval` in `script-src` — use nonces or hashes if inline scripts are required.
- Third-party scripts (analytics, chat widgets, payment forms) should be loaded from explicitly allowed origins, not via wildcard directives.
- Use `frame-ancestors` directive (CSP Level 2) alongside `X-Frame-Options` for iframe embedding control.

## 8figure-specific focus

- React/Vite client token or cookie use, especially anything stored in `localStorage`/`sessionStorage`
- CSP/CORS behavior affecting dashboards, embeds, AI-generated previews, screenshots, or exports
- unauthenticated/public Express routes and webhook surfaces (Stripe, Meta, Google, etc. — see 8FA-INTEGRATIONS-01)
- screenshot / proxy / scraping endpoints that can look like a harmless CORS workaround but widen the attack surface
- tRPC `httpBatchLink` origin behavior — verify the allowed origins on the server middleware match the deployed client origins

## Review prompts

- Is the API surface wider than before?
- Are browser protections looser, stricter, or merely different?
- Could this change expose data or actions to an unexpected origin or context?
- Is a browser-facing workaround actually creating a new server-side trust problem?

## Expected evidence

- note on changed origins/headers if applicable
- named public surface or endpoint if one was added or widened
- browser/API verification path for the affected flow

## Companions

- **8FA-SEC-03** — transport/TLS/cookie assumptions
- **8FA-SEC-04** — logging, PII, secrets
- **8FA-SEC-09** — OWASP API alignment for changed API surfaces
- **8FA-SEC-10** — CSRF protection (browser trust interaction)
- **8FA-SEC-11** — rate limiting for public/API surfaces
- **8FA-FE-01** — React/Vite frontend layout where browser enforcement shows up
- **8FA-TRPC-01** — tRPC procedure base classes and CORS middleware surface
- **8FA-INTEGRATIONS-01** — webhook signature verification and replay protection (the inbound public surface)
