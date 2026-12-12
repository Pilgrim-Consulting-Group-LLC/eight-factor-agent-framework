# Skill: Unit-of-work audit (Security)

Review a unit-of-work file and fill in / validate the **security standards matrix**. Map threats and controls from the project's security plan to the unit. Produce a security audit summary when reviewing multiple units.

## Activation

- "audit my unit of work"
- "review this unit for security"
- "security audit unit"

## Inputs

- One or more `{PREFIX}-NN-*.md` unit-of-work files
- `security-plan.md` from the project folder (threats: T-NN, controls)
- `project-background.md` (for data sensitivity, integration surface)
- Standards registry: [`../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md`](../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md) — **8FA-SEC-*** section

## Outputs

1. **Updated unit file** — security standards matrix filled with applicable 8FA-SEC-* standards and threat mappings
2. **SECURITY-AUDIT-SUMMARY.md** (when auditing multiple units) — threat coverage, residual risk, verdict

## Steps

### 1. Read the unit and project security plan

Load the unit-of-work file. If a `security-plan.md` exists in the project folder, load its threat model (T-NN) and controls. If no security plan exists, assess threats from first principles using the standards registry.

### 2. Assess each security dimension

For the unit, evaluate:

| Dimension | What to check |
|-----------|---------------|
| **Auth / RBAC** | Does the unit create or modify routes, endpoints, or data access? Are permissions checked server-side? |
| **Tenant isolation** | Does the unit touch `agencyId` / `clientId`-scoped data (Drizzle queries, tRPC procedures, agents/cron, LLM context)? Is cross-tenant access prevented at the server, not just the UI? |
| **Input validation** | Does the unit accept user input (forms, API params, file uploads)? Is validation server-side? |
| **Data sensitivity** | Does the unit handle PII, financial data, tokens, or credentials? Is exposure minimized? |
| **Secrets / config** | Does the unit introduce new env vars, API keys, or config values? Are secrets out of source? |
| **Dependencies** | Does the unit add new packages or integrations? Is supply-chain risk considered? |
| **Audit trail** | Are security-relevant operations (auth changes, data mutations, admin actions) logged? |
| **Browser trust** | Does the unit affect CORS, CSP, cookies, headers, or public API surface? |

### 3. Fill the security standards matrix

Select applicable standards from the registry and security plan. For each:

| Standard | Applies | How this unit addresses it | Threat / control mapping | Evidence / exit artifact | Owner |
|----------|---------|----------------------------|--------------------------|--------------------------|-------|
| **8FA-SEC-01** | Y / N / Partial | <specific mitigation or control> | <T-NN from security-plan.md> | <test name, review artifact> | <Engineering / Security> |
| **8FA-SEC-03** | … | … | … | … | … |

**Selection guidance — always start with these questions:**

1. Does the unit create or modify **routes / endpoints**? → **8FA-SEC-01** (baseline) + **8FA-SEC-07** (browser/API surface) + **8FA-SEC-09** (OWASP API)
2. Does the unit touch **auth, sessions, or tokens**? → **8FA-SEC-01** + whichever specific companion applies (auth-session patterns)
3. Does the unit handle **user input** (API params, forms, uploads)? → **8FA-SEC-01** + input validation companions
4. Does the unit touch **PII, financial data, or credentials**? → **8FA-SEC-04** (logging/PII/secrets hygiene)
5. Does the unit change **transport, cookies, or proxy behavior**? → **8FA-SEC-03** (transport/TLS/cookies)
6. Does the unit add **new dependencies**? → dependency/supply-chain review companion
7. Does the unit affect **CSRF-protected flows**? → **8FA-SEC-10** (CSRF)

Map each applicable standard to specific threats (T-NN) from the security plan when one exists.

### 4. Flag gaps and risks

Document:
- Threat surfaces the unit creates that aren't addressed in its description or test plan
- Missing mitigations for identified threats
- Standards that should apply but aren't reflected in the implementation steps
- Residual risk that must be accepted explicitly

### 5. Produce the audit summary (multi-unit only)

When auditing all units in a project, write `units-of-work/SECURITY-AUDIT-SUMMARY.md`:

```markdown
# Security Audit Summary — {Project Name}

**Reviewer:** Senior Security Manager
**Date:** {date}
**Units reviewed:** {PREFIX}-01 through {PREFIX}-NN

## Overall verdict

<Approved / Approved with conditions / Needs revision>

## Findings

### SEC-01 — {unit ID}: {finding title}

**Severity:** Critical / High / Medium / Low
**Threat mapping:** {T-NN from security plan, or new threat identified}
**Description:** {what is missing, exposed, or unmitigated}
**Recommendation:** {specific mitigation}

### SEC-02 — …

## Threat coverage matrix

| Threat (from security plan) | Units that address it | Mitigated? | Residual risk |
|-----------------------------|-----------------------|------------|---------------|
| T-01 | {PREFIX}-02, {PREFIX}-05 | Yes / Partial | {description or "none"} |

## 8FA-SEC-* coverage

| Unit | 8FA-SEC-* applied | Coverage | Gaps |
|------|-------------------|----------|------|
| {PREFIX}-01 | 8FA-SEC-01, 8FA-SEC-07, … | Complete / Partial | {any gaps} |

## Residual risk register

| Risk | Unit | Accepted by | Mitigation timeline |
|------|------|-------------|---------------------|
| {description} | {PREFIX}-NN | <PM / Product> | <date or "before launch"> |

## Conditions for approval (if applicable)

1. {condition}
2. {condition}
```

## 8figure-specific checks

- **`agencyId` / `clientId` tenant isolation** — any unit running Drizzle queries on shared tables must enforce the tenant predicate at the repo layer, not just at the procedure layer (8FA-SEC-02 + 8FA-DRIZZLE-01)
- **Cross-tenant LLM context** — any unit invoking an LLM must not assemble context spanning multiple tenants in the same prompt or tool call (8FA-LLM-01 R11)
- **Stripe / Meta / Google / AWS / LLM callbacks** — webhook endpoints must verify signatures, enforce replay protection, and log no raw secrets (8FA-INTEGRATIONS-01 R7–R9, 8FA-SEC-04)
- **Outbound HTTP** — any unit adding an outbound call needs the shared HTTP client with timeout / retry / allowlist; SSRF protection where the URL is user-supplied (8FA-INTEGRATIONS-01 R5, 8FA-SEC-05)
- **Browser-facing changes** — CORS, CSP, cookie scope, and header changes need explicit review against 8FA-SEC-07
- **2FA / magic-link / OAuth flows** — auth changes must not create bypass paths; verify rate limiting (8FA-SEC-11 + 8FA-SEC-12) and audit logging
