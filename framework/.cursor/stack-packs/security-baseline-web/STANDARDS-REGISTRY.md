# Stack Pack — `security-baseline-web` — Standards Registry

> Twelve cross-stack web security standards (SEC-01..SEC-12), each shipping with a recommended `enforcement` classification and tier alignment. Drop the rows below into your project's [`standards-enforcement-matrix.md`](../../contexts/pm-framework-core/templates/standards-enforcement-matrix.md) verbatim, then implement the `automated:*` tools your stack supports.

## Pack metadata

| Field | Value |
|-------|-------|
| Pack id | `security-baseline-web` |
| Pack scope | Cross-stack web security baseline (auth, authz, transport, logging, validation, deps, browser surface, secrets, OWASP, CSRF, rate-limiting) |
| Pack version | 1.0.0 |
| Source | Promoted from a real project layer (preserved verbatim under [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) as `HM-SEC-01..12`) and disidentified for general use |
| Default tier alignment | All tiers; some advanced rows (CSP nonces, rotation runbook, bulk-export limits, OWASP review) gate at `tier: standard` and above |

## Standards in this pack

| Standard ID | Title | Default `enforcement` | Tier gate |
|-------------|-------|-----------------------|-----------|
| **SEC-01** | [Auth, sessions, mandatory review triggers](standards/SEC-01-review-triggers-and-auth-baseline.md) | `peer-review` (security manager) | All tiers |
| **SEC-02** | [Authorization, tenant isolation, trust boundaries](standards/SEC-02-authorization-tenant-isolation-and-trust-boundaries.md) | `peer-review` + `automated:integration-test` (cross-tenant denial) | All tiers when authz changes |
| **SEC-03** | [Transport, TLS, cookies, trusted proxies](standards/SEC-03-transport-tls-cookies-and-trusted-proxies.md) | `peer-review` + `automated:integration-test` (header / cookie posture) | All tiers when transport changes |
| **SEC-04** | [Logging, PII, secrets, config hygiene](standards/SEC-04-logging-pii-secrets-and-config-hygiene.md) | `peer-review` + `automated:gitleaks\|trufflehog\|detect-secrets` + `automated:semgrep` (prohibited log fields) | All tiers; structured-log schema `tier: standard`+ |
| **SEC-05** | [Input validation, uploads, injection, outbound trust](standards/SEC-05-input-validation-uploads-injection-and-outbound-trust.md) | `peer-review` + `automated:semgrep` (raw SQL, unescaped HTML, missing SSRF guard) | All tiers |
| **SEC-06** | [Dependencies & supply-chain review](standards/SEC-06-dependencies-and-supply-chain-review.md) | `peer-review` + `automated:<lockfile-audit>` (npm/pnpm/composer/pip/dotnet/cargo audit) | All tiers when deps change; SBOM `tier: standard`+ |
| **SEC-07** | [Browser/API surface, CORS, headers, CSP](standards/SEC-07-browser-api-surface-cors-headers-and-csp.md) | `peer-review` + `automated:integration-test` (baseline headers) + `automated:zap-baseline-scan` per release (optional) | Baseline headers all tiers; full CSP `tier: standard`+ |
| **SEC-08** | [Secrets management & environment handling](standards/SEC-08-secrets-management-and-environment-handling.md) | `peer-review` + `automated:gitleaks\|trufflehog\|detect-secrets` (pre-commit + CI) + `automated:semgrep` (hardcoded creds) | All tiers; rotation runbook `tier: standard`+ |
| **SEC-09** | [OWASP API Security Top 10 alignment](standards/SEC-09-owasp-api-security-alignment.md) | `peer-review` (review aid; cites SEC-01..08 + SEC-11) | `tier: standard`+ |
| **SEC-10** | [CSRF protection](standards/SEC-10-csrf-protection.md) | `peer-review` + `automated:integration-test` (CSRF enforcement on sample endpoint) | All tiers |
| **SEC-11** | [Rate-limiting policy](standards/SEC-11-rate-limiting-and-abuse-prevention.md) | `peer-review` + `automated:integration-test` (`429` on synthetic burst) | All tiers for public/auth endpoints |
| **SEC-12** | [Rate-limiting implementation](standards/SEC-12-rate-limiting-implementation.md) | `peer-review` + `automated:integration-test` (`429` shape + `Retry-After`) | `tier: standard`+ |

## How to adopt this pack in a real project

1. **Copy** `standards/SEC-*.md` into your project's standards collection at `.cursor/contexts/{your-project}-standards/standards/SEC-*.md`.
2. **Add the rows** above to `docs/projects/{slug}/standards-enforcement-matrix.md`, replacing `automated:<tool>` placeholders with the actual tool you've wired up (e.g. `automated:semgrep` if you've configured a Semgrep ruleset; `automated:zap-baseline-scan` if you've added a ZAP step to CI).
3. **Wire each `automated:*` row** to a real local command and a CI step. The agnostic core's [`HOW-TO-APPLY.md` §5b](../../../HOW-TO-APPLY-TO-A-NEW-PROJECT.md) lists this as a mandatory first-sprint hardening task.
4. **Issue the matching Engineer pre-completion check.** Per the agnostic core's [`engineer-core` working contract](../../contexts/engineer-core/CONTEXT.md), the Engineer must run every `automated:*` matrix row plus the WU's `verifier_command` before authoring the Completion Report.
5. **For projects that opt into a Security Plan** (per Sprint Zero), reference these standards from your Security Plan's Per-WU Scope Matrix in [`security-plan-optional.md`](../../contexts/pm-framework-core/handoff-protocols/SECURITY-PLAN-OPTIONAL.md).

## Companions

- **`solid-cross-stack`** stack pack — many SEC-D-class violations (inline secrets, inline HTTP, god services) are also SOLID-DIP / SRP violations.
- **`qa-baseline`** stack pack — provides the integration-test discipline that SEC-02, SEC-07, SEC-10, SEC-11, SEC-12 depend on for their `automated:integration-test` rows.

## Versioning

This pack follows semver. **Major** = breaking change to standard ID, mandatory checklist rows, or default `enforcement`. **Minor** = new optional companion content. **Patch** = wording, examples, anti-pattern table additions.
