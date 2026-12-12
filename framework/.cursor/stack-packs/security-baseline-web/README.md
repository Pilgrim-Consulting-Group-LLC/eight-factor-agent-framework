# `security-baseline-web` Stack Pack

Twelve cross-stack web security standards (SEC-01..SEC-12) covering the full Security Manager review surface for typical web/service projects. Each standard ships with a recommended `enforcement` classification and tier alignment that drop straight into the agnostic core's [`standards-enforcement-matrix.md`](../../contexts/pm-framework-core/templates/standards-enforcement-matrix.md).

## What this pack covers

| ID | Topic |
|----|-------|
| SEC-01 | Auth, sessions, mandatory review triggers |
| SEC-02 | Authorization, tenant isolation, trust boundaries |
| SEC-03 | Transport, TLS, cookies, trusted proxies |
| SEC-04 | Logging, PII, secrets, config hygiene |
| SEC-05 | Input validation, uploads, injection, outbound trust (incl. SSRF defense) |
| SEC-06 | Dependencies & supply-chain review |
| SEC-07 | Browser/API surface, CORS, headers, CSP |
| SEC-08 | Secrets management & environment handling |
| SEC-09 | OWASP API Security Top 10 alignment |
| SEC-10 | CSRF protection |
| SEC-11 | Rate-limiting policy |
| SEC-12 | Rate-limiting implementation patterns |

## Why use this pack

A new project that runs Sprint Zero with `security_plan: included = true` would otherwise spend an entire sprint authoring this from scratch. Lifting it whole gets your project from "no Security Plan" to "12-shard Security Plan with enforcement classifications, ready for the Per-WU Scope Matrix" in one PR.

## Adoption (15 minutes)

1. Copy `standards/SEC-*.md` into your project's standards collection.
2. Add the matrix rows from [`STANDARDS-REGISTRY.md`](STANDARDS-REGISTRY.md) to your `standards-enforcement-matrix.md`.
3. Wire each `automated:*` row to a real local command and a CI step (this is the mandatory first-sprint hardening task per [`HOW-TO-APPLY.md` §5b](../../../HOW-TO-APPLY-TO-A-NEW-PROJECT.md)).
4. Reference the relevant standards in your Security Plan's Per-WU Scope Matrix.

## Tier mapping

| Tier | What this pack contributes |
|------|----------------------------|
| `lightweight` / `minimal` | SEC-01, SEC-02, SEC-04 (basics), SEC-05 (basics), SEC-08 (basics), SEC-10. Defer SEC-09 (OWASP) and the more elaborate sections of SEC-04 / SEC-07 / SEC-08 / SEC-11 / SEC-12. |
| `standard` | All twelve, peer-review enforcement everywhere, `automated:*` rows wired where the stack supports them. |
| `enterprise` | All twelve, every `automated:*` row wired, additional WAF / SAST / DAST tooling layered on top. |

## Source attribution

Disidentified from a real project layer (see [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) for the source). The originals (`HM-SEC-01..12`) carry concrete examples in CodeIgniter 4 and Nuxt 3 syntax; this pack abstracts the principles for any web/service stack while preserving every concrete control.
