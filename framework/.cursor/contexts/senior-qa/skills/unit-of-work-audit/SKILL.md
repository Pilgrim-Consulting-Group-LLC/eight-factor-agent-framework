# Skill: Unit-of-work audit (QA)

Review a unit-of-work file and fill in / validate the **quality standards matrix**. Assess testability, verification feasibility, and coverage gaps. Produce a QA audit summary when reviewing multiple units.

## Activation

- "audit my unit of work"
- "review this unit for quality"
- "QA audit unit"

## Inputs

- One or more `{PREFIX}-NN-*.md` unit-of-work files
- `quality-plan.md` from the project folder (quality objectives: QO-NN)
- `project-background.md` (for context on data sensitivity, constraints)
- Standards registry: [`../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md`](../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md) — **8FA-QS-*** section

## Outputs

1. **Updated unit file** — quality standards matrix filled with applicable 8FA-QS-* standards and quality objectives
2. **QA-AUDIT-SUMMARY.md** (when auditing multiple units) — coverage assessment, gaps, verdict

## Steps

### 1. Read the unit and project quality plan

Load the unit-of-work file. If a `quality-plan.md` exists in the project folder, load its quality objectives (QO-NN) and test layer strategy. If no quality plan exists, work from the standards registry directly.

### 2. Assess each quality dimension

For the unit, evaluate:

| Dimension | What to check |
|-----------|---------------|
| **Acceptance criteria** | Are they measurable and verifiable? Can you write a pass/fail check for each? |
| **Test layers** | Is unit testing called for? Integration? Manual/HITL? Is each layer's test described concretely? |
| **Test data** | Does the unit specify fixtures, seed data, or golden files? Are they deterministic and reproducible? |
| **Edge cases** | Are boundary conditions, error paths, and negative cases addressed? |
| **Regression** | Is it clear when re-verification is triggered by upstream changes? |
| **Evidence artifacts** | Does the exit criteria specify what evidence will prove success (CI report, test name, manual sign-off)? |
| **Idempotency** | If the unit involves data processing, is idempotent re-run addressed? |

### 3. Fill the quality standards matrix

Select applicable standards from the registry and quality plan. For each:

| Standard / criterion | Applies | How this unit demonstrates it | Evidence / exit artifact | Owner |
|----------------------|---------|-------------------------------|--------------------------|-------|
| **8FA-QS-01** | Y / N / Partial | <specific explanation for this unit> | <test name, CI report, manual evidence> | <Engineering / QA / Product> |
| **8FA-QS-02** | … | … | … | … |
| **QO-NN** (from quality plan) | … | … | … | … |

**Selection guidance:**
- **8FA-QS-01** (CI expectations) — almost always applies
- **8FA-QS-02** (integration testing) — when the unit crosses service, data, or API boundaries
- **8FA-QS-05** (AI-assisted code review) — when the unit's code will be AI-generated or AI-reviewed
- **8FA-QS-06** (test data management) — when fixtures, seed data, or environment parity matter
- Quality objectives (QO-NN) from the project's `quality-plan.md` — map to the specific unit

### 4. Flag gaps and risks

Document:
- Missing acceptance criteria that should exist
- Test layers described too vaguely ("test it works" instead of specific assertions)
- Quality objectives from the plan that the unit should address but doesn't
- Entry/exit criteria that aren't measurable

### 5. Produce the audit summary (multi-unit only)

When auditing all units in a project, write `units-of-work/QA-AUDIT-SUMMARY.md`:

```markdown
# QA Audit Summary — {Project Name}

**Reviewer:** Senior QA
**Date:** {date}
**Units reviewed:** {PREFIX}-01 through {PREFIX}-NN

## Overall verdict

<Ready / Ready with conditions / Needs revision>

## Findings

### AUD-01 — {unit ID}: {finding title}

**Severity:** Critical / High / Medium / Low
**Description:** {what is missing, vague, or risky from a quality perspective}
**Recommendation:** {specific improvement}

### AUD-02 — …

## Quality coverage matrix

| Unit | QO / 8FA-QS-* applied | Coverage | Gaps |
|------|----------------------|----------|------|
| {PREFIX}-01 | QO-01, 8FA-QS-01, … | Complete / Partial | {any gaps} |

## Test layer coverage

| Unit | Unit tests | Integration | Manual / HITL | Regression trigger |
|------|-----------|-------------|---------------|-------------------|
| {PREFIX}-01 | Yes / No | Yes / No | Yes / No | {description or N/A} |

## Conditions for approval (if applicable)

1. {condition}
2. {condition}
```

## 8figure-specific checks

- Verify that units touching `agencyId` / `clientId`-scoped data (Drizzle queries, tRPC procedures, agents/cron, LLM context) have tenant-isolation test coverage per 8FA-SEC-02 + 8FA-DRIZZLE-01
- Verify that units touching Drizzle migrations include forward + rollback dry-run evidence and `EXPLAIN ANALYZE` for new query shapes per 8FA-DATA-04
- Verify that tRPC-facing units have both success and error response assertions exercising the procedure's input/output Zod schemas (8FA-TRPC-01)
- Verify that units touching LLM call sites (prompt / model / tool list / agent) include Zod-output, cost-cap, latency-cap, and tenant-scoping evidence per 8FA-LLM-01
- Verify that units touching outbound integrations or webhook handlers include idempotency, signature verification, retry/backoff, and timeout evidence per 8FA-INTEGRATIONS-01
- Flag any unit that modifies user-visible behavior without describing browser / UI verification
