# SEC-03 — Transport, TLS, cookies, and trusted-proxy assumptions

**Applies to:** HTTPS behavior, cookies, headers set at ingress / app level, trusted-proxy configuration, webhook transport, and any browser / API flow where transport guarantees matter.
**Enforcement:** `peer-review` (security manager). Cookie posture and header presence are good `automated:<tool>` candidates (e.g. `automated:integration-test` asserting headers in the response, `automated:zaproxy` baseline scan).
**Tier alignment:** required across all tiers when any transport / cookie / header behavior changes.

## Intent

Cover how the application moves sensitive data safely across the network and how it interprets transport-related trust signals.

## Rules

1. Production-sensitive surfaces must assume **HTTPS-only** transport. **HSTS** headers must be enabled for production domains.
2. Cookie-bearing auth flows must document the expected `Secure`, `HttpOnly`, and `SameSite` posture when changed.
3. Changes to **trusted-proxy or forwarded-header behavior** must be treated as security-relevant — they affect perceived origin, scheme, and client identity.
4. Webhook and third-party callback flows must document both the **transport expectation** and the **authenticity check** (HMAC signature, mutual TLS, etc.).
5. Browser and proxy changes must not silently weaken transport assumptions or allow mixed-trust operation without review.

## Baseline cookie posture

Session and authentication cookies must use these attributes unless explicitly justified otherwise:

| Attribute | Required value | Rationale |
|-----------|---------------|-----------|
| `Secure` | `true` | Prevents transmission over plain HTTP |
| `HttpOnly` | `true` | Prevents JavaScript access, mitigating XSS-based session theft |
| `SameSite` | `Lax` (minimum) or `Strict` | Prevents cross-origin cookie attachment; use `Strict` for high-sensitivity cookies, `Lax` for general session cookies |
| `Path` | As narrow as practical | Limits cookie scope to relevant routes |
| `Domain` | Omit, or set to the specific production hostname | Do not set to a parent domain that would share cookies across unrelated services |

Deviations from this baseline require explicit justification in the PR or completion report, citing why the weaker posture is necessary and what compensating controls exist.

## Trusted-proxy / forwarded-header guidance

If the app sits behind a load balancer, CDN, or reverse proxy:

1. Configure the framework's trusted-proxy list to include **only** the proxy's IP range. Do not trust forwarded headers from arbitrary clients.
2. The framework's "client IP" function (`request.getIP()`, `request.client.host`, `X-Forwarded-For` parsing) must respect that list. Otherwise, an attacker can spoof their source IP for rate-limiting, audit logs, and IP-based access control.
3. Document which headers (`X-Forwarded-For`, `X-Forwarded-Proto`, `X-Forwarded-Host`, `Forwarded` per RFC 7239) the app trusts and from which origin.

## Webhook authenticity

Inbound webhooks from third parties (payment providers, CRM, analytics) must verify authenticity:

1. **HMAC signature** of the request body using a shared secret stored per [`SEC-08`](SEC-08-secrets-management-and-environment-handling.md).
2. **Replay protection** — reject events older than a documented threshold (typically 5 minutes); track event IDs for idempotency.
3. **Source IP allowlist** if the third party publishes a stable IP range.

## Review prompts

- Does this change affect how the backend interprets client IP, scheme, or forwarded headers?
- Does a login / session flow rely on cookies whose flags or origin assumptions changed?
- Does any callback-style endpoint widen transport trust without documenting compensating controls?
- Could this change produce mixed-content, downgraded trust, or accidental exposure through a less-trusted origin?

## Expected evidence

- Explicit note if cookie or header behavior changed.
- Ingress / app config review when trusted-proxy assumptions changed.
- Webhook authenticity / transport note when relevant (signature verification path, replay protection).

## Companions

- **SEC-01** — auth/session review triggers
- **SEC-07** — browser/API surface protections (CORS, CSP, security headers)
- **SEC-08** — secrets / environment handling for callback keys or cookie config
- **SEC-10** — CSRF protection (SameSite interaction with CSRF defense)
