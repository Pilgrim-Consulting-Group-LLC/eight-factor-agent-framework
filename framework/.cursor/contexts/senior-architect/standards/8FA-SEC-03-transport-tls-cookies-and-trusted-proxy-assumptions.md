# 8FA-SEC-03 — Transport, TLS, cookies, and trusted-proxy assumptions

**Applies to:** HTTPS behavior, cookies, headers set at ingress/app level, trusted proxy configuration, webhook transport, and any browser/API flow where transport guarantees matter.

## Intent

This shard covers how 8figure moves sensitive data safely across the network and how the app interprets transport-related trust signals.

## Rules

1. Production-sensitive surfaces must assume HTTPS-only transport. HSTS headers should be enabled for production domains.
2. Cookie-bearing auth flows must document expected `Secure`, `HttpOnly`, and `SameSite` posture when changed.
3. Changes to trusted-proxy or forwarded-header behavior must be treated as security-relevant because they affect perceived origin, scheme, and client identity.
4. Webhook and third-party callback flows must document both the transport expectation and the authenticity check.
5. Browser and proxy changes must not silently weaken transport assumptions or allow mixed-trust operation without review.

## Baseline cookie posture

Session and authentication cookies in 8figure must use these attributes unless explicitly justified otherwise:

| Attribute | Required value | Rationale |
|-----------|---------------|-----------|
| `Secure` | `true` | Prevents transmission over plain HTTP |
| `HttpOnly` | `true` | Prevents JavaScript access, mitigating XSS-based session theft |
| `SameSite` | `Lax` (minimum) or `Strict` | Prevents cross-origin cookie attachment; use `Strict` for high-sensitivity cookies, `Lax` for general session cookies |
| `Path` | As narrow as practical | Limits cookie scope to relevant routes |
| `Domain` | Omit or set to the specific production domain | Do not set to a parent domain that would share cookies across unrelated services |

Deviations from this baseline require explicit justification in the PR or completion report, citing why the weaker posture is necessary and what compensating controls exist.

### 8figure-specific cookie notes

- Stripe and Meta/Google OAuth callbacks may set their own cookies — review whether those cookies respect the same transport assumptions.
- 8figure's session/auth cookie configuration is set in the Express server bootstrap (`src/server/_core/http/`). Any change to `cookie.secure`, `cookie.httpOnly`, `cookie.sameSite`, `cookie.domain`, `cookie.path`, or to the trusted proxy chain (`app.set('trust proxy', …)`) is security-relevant and must be cited per 8FA-SEC-01 R1.
- When tRPC procedures derive identity from a cookie or `Authorization` header, the `AppContext` helper that does the lookup is the trust boundary — see 8FA-TRPC-01.

## 8figure-specific review prompts

- Does this change affect how the backend interprets client IP, scheme, or forwarded headers?
- Does a login/session flow rely on cookies whose flags or origin assumptions changed?
- Does the downloader/proxy or any callback-style endpoint widen transport trust without documenting compensating controls?
- Could this change produce mixed-content, downgraded trust, or accidental exposure through a less trusted origin?

## Expected evidence

- explicit note if cookie or header behavior changed
- ingress/app config review when trusted proxy assumptions changed
- webhook or callback authenticity/transport note when relevant

## Companions

- **8FA-SEC-01** — auth/session review triggers
- **8FA-SEC-07** — browser/API surface protections
- **8FA-SEC-08** — secrets/environment handling for callback keys or cookie config
- **8FA-SEC-10** — CSRF protection (SameSite interaction with CSRF defense)
- **8FA-TRPC-01** — tRPC procedure base classes where auth/session middleware is registered
