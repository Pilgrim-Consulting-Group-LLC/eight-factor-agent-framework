# Handoff Protocol — PM → Security (Security Plan / Security Audit) — OPTIONAL

> **Layer:** Agnostic
> **Producing persona:** PM (`8fa-senior-pm`)
> **Receiving persona:** Security (`8fa-senior-security-manager`)
> **Receiving Authoring Constraint:** [`../../8fa-senior-security-manager/CONTEXT.md`](../../8fa-senior-security-manager/CONTEXT.md) — section "Authoring Constraint — Security Plan (PM, optional)"
> **Artifacts in scope:** `security-plan.md` (optional), `units-of-work/SECURITY-AUDIT-SUMMARY.md` (conditional)

This protocol governs every PM → Security handoff. The security plan and audit are **optional** for low-risk single-layer projects, but the decision to include or skip MUST be recorded in the project register with a rationale.

---

## When to use

Required when ANY of the following are true:

- Touches auth, session, 2FA, OAuth callbacks, or tenant-isolation boundaries (`agencyId` / `clientId`)
- Touches PII, financial data, or analytics that cross tenant lines
- Touches Drizzle schema or queries that move data across tenant or trust boundaries
- Adds Stripe, Meta / Google ads OAuth, AWS, LLM provider, or other third-party callbacks / secrets
- Adds or changes any external-fetch / proxy / screenshot behavior
- Adds new public API surface — new tRPC procedure that is publicly callable, new Express route, or new webhook handler
- Touches an LLM call site (new prompt, new model, new tool, agent that consumes user-provided text)
- Adds a new third-party dependency with security reach

Skippable when ALL of the following are true:

- Single layer
- No auth, no PII, no public surface, no external integration
- No new dependency
- Architect's security triage came back **clear**

When skipped, set `artifacts.security_plan.included = false` and `artifacts.security_audit.included = false` in the project register, with `rationale` populated.

---

## Hard Constraints (non-negotiable)

1. **Inclusion or exclusion is recorded in the register**, never silently skipped.
2. **The security plan opens with the rendered non-technical executive summary** from [`../templates/non-technical-summary.snippet.md`](../templates/non-technical-summary.snippet.md).
3. **Threats are numbered (T-01, T-02, …)** and each maps to one or more 8FA-SEC-* shards.
4. **The audit cites exact 8FA-SEC-* companions used**, not only 8FA-SEC-01.
5. **The audit verdict is one of**: Approved / Approved with conditions / Needs revision. Conditions are enumerated and traced to specific units.
6. **Disagreement is routed via clarification batch** ([`../templates/clarification-batch.template.md`](../templates/clarification-batch.template.md)).
7. **The PM updates the project register** when the security plan and audit land (or when included is flipped to false).

---

## Inputs (what the PM hands over)

| # | Artifact | Required? | Path |
|---|----------|-----------|------|
| I1 | Project background (with data classification, tenant scope, third-party trust) | Yes | `docs/features/{slug}/project-background.md` |
| I2 | Project plan | Yes | `docs/features/{slug}/project-plan.md` |
| I3 | Architect security triage verdict | Yes | Inside `units-of-work/ARCHITECT-REVIEW-SUMMARY.md` |
| I4 | Units-of-work index + per-unit files | Yes (for audit) | `docs/features/{slug}/units-of-work/` |
| I5 | Project register (current) | Yes | `docs/features/{slug}/project-register.{md,json}` |

---

## Expected outputs (what Security returns)

| # | Artifact | Path | When |
|---|----------|------|------|
| O1 | Security plan with exec summary, data classification, T-NN threats, controls mapped to 8FA-SEC-*, OWASP/compliance alignment, residual risk | `docs/features/{slug}/security-plan.md` | Required projects |
| O2 | Per-unit security matrix populated in each `units-of-work/{PREFIX}-NN-*.md` | (in unit files) | Required projects |
| O3 | Security audit summary with verdict and SEC-NN findings, residual risk per unit | `docs/features/{slug}/units-of-work/SECURITY-AUDIT-SUMMARY.md` | Required projects |
| O4 | Recommended `next_action` for the PM register | Inside O3 summary block | Required projects |
| O5 | "Not required — rationale" note for the register | Returned in chat / summary | Skipped projects |

---

## Definition of Done

For required projects:

- [ ] Security plan exists with non-tech exec summary, data classification, ≥ 1 numbered T-NN, controls mapped to specific 8FA-SEC-* shards.
- [ ] Each unit's security matrix has ≥ 1 row (or explicit "N/A — no security surface" justification).
- [ ] Security audit summary exists with verdict, numbered SEC-NN findings, residual risk per unit.
- [ ] If verdict is "Approved with conditions", conditions are enumerated and traced to specific units.
- [ ] PM has updated `project-register.{md,json}` (`artifacts.security_plan.*`, `artifacts.security_audit.*`) and the global aggregator.

For skipped projects:

- [ ] `artifacts.security_plan.included = false` with `rationale` populated.
- [ ] `artifacts.security_audit.included = false` with `rationale` populated.

---

## Prompt Template (PM uses this when handing off)

```markdown
@security — handoff: Security Plan + Security Audit

Layer: 8figure-specific
Project: {Project Name} (`docs/features/{slug}/`)
Tier: simple | medium | complex | critical
Register: `docs/features/{slug}/project-register.json` (version {N})

I am handing you these artifacts for the security plan and per-unit security audit:

- Background: `docs/features/{slug}/project-background.md`
- Plan: `docs/features/{slug}/project-plan.md`
- Architect security triage: see `units-of-work/ARCHITECT-REVIEW-SUMMARY.md`
- Units of work: `docs/features/{slug}/units-of-work/`

Per the Authoring Constraint in your CONTEXT.md, you MUST:

1. Author `security-plan.md` opening with the non-technical exec summary; number T-NN threats; map controls to specific 8FA-SEC-* companions; record OWASP/compliance alignment and residual risk.
2. Populate the security matrix in each unit file (≥ 1 row, or explicit N/A justification).
3. File `units-of-work/SECURITY-AUDIT-SUMMARY.md` with a verdict (Approved / Approved with conditions / Needs revision), SEC-NN findings, and a recommended next_action for the PM register.

If the project background omits required information (data classification, tenant scope, third-party trust), raise a clarification batch to me using `.cursor/contexts/8fa-senior-pm/templates/clarification-batch.template.md`.

If you judge the project does not warrant a security plan, return a "Not required" verdict with rationale; I will record it as `included: false` in the register.

Reply when O1–O4 (or O5) are complete.
```

---

## After receipt (PM checklist)

- [ ] Read O3 (security audit summary) or O5 (skipped verdict).
- [ ] Update `artifacts.security_plan.*` and `artifacts.security_audit.*` in the per-project register (status, path, last_updated, included, rationale).
- [ ] If verdict is "Approved with conditions", log conditions as `decisions[]` and assign owners.
- [ ] If verdict is "Needs revision", advance `next_action` to the revision owner and re-handoff after revision.
- [ ] Bump `register_version`, `last_updated`, and `next_action`.
- [ ] Mirror to `.cursor/registers/projects.json` + `PROJECT-REGISTER.md`.
