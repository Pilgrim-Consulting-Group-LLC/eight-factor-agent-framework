# Skill: Project decomposition

Break a validated project plan into discrete, ordered units of work — each sized between **0.5 and 2 man-days** of engineering effort.

## When to use

After the project background and plan have been written (and optionally feedback-reviewed), and after security, quality, and risk management plans exist. This skill is invoked during **Phase 8** of the PM's `project-inception` orchestration.

## Inputs

- `project-background.md` — scope, goals, constraints
- `project-plan.md` — phases, milestones, dependencies, risk register
- `security-plan.md` — threats and controls (for security-aware boundary decisions)
- `quality-plan.md` — quality objectives (for testability-aware sizing)
- `risk-management-plan.md` — consolidated risks (for risk-aware sequencing)
- Standards registry: [`../../standards/STANDARDS-REGISTRY.md`](../../standards/STANDARDS-REGISTRY.md)

## Outputs

1. **`units-of-work/README.md`** — dependency graph (Mermaid + ASCII) + index table + sequencing rationale
2. **One file per unit** — `{PREFIX}-NN-{slug}.md` using [`../../../prompts/templates/unit-of-work.template.md`](../../../../prompts/templates/unit-of-work.template.md)

**Reference example:** [`../../../prompts/templates/unit-of-work.example.md`](../../../../prompts/templates/unit-of-work.example.md) — a fully worked example (GraphQL auth unit) showing the expected depth and style.

## Steps

### 1. Choose a unit prefix

Select a short, unique prefix for this project's units to avoid collision with other projects. Examples: `AL-` (alignment), `PH2-` (phase 2), `GQL-` (graphql), `CHK-` (checkout). Document the prefix in the README.

### 2. Identify natural boundaries

Scan the project plan's phases and the codebase for clean decomposition seams:

| Boundary type | Where to look |
|---------------|---------------|
| **Layer** | Backend-only vs frontend-only vs full-stack |
| **Domain** | Distinct business concepts or data entities |
| **Data** | Schema changes, migrations, new tables vs existing |
| **Integration** | External APIs, third-party services, cross-system handoffs |
| **Risk** | Auth/tenant changes, PII, financial data — isolate into dedicated units |
| **Decision** | Pending decisions or ADRs that block downstream work |
| **Governance** | Documentation, decision logs, review gates (Phase 0 work) |

### 3. Size each unit

Target: **0.5 to 2 man-days** per unit.

| Signal | Action |
|--------|--------|
| Unit touches > 8 files | Consider splitting by layer or domain |
| Unit has > 5 implementation steps | Consider splitting by logical milestone |
| Unit is < 0.5 day | Merge with an adjacent unit unless it's a decision/governance gate |
| Unit has mixed risk levels | Isolate the high-risk portion into its own unit |

### 4. Determine sequencing

For each unit, identify:
- **Hard dependencies** — unit B cannot start until unit A's exit criteria are met
- **Soft dependencies** — unit B benefits from unit A but can proceed with mocks/stubs
- **Parallel tracks** — units that share no dependencies and can execute concurrently

### 5. Write the README

Include:

1. **Mermaid dependency graph** — show all units and their dependency edges
2. **ASCII alternative** — for environments that don't render Mermaid
3. **Index table** — unit ID, title, primary scope, depends on, estimated size (S/M/L)
4. **Sequencing rationale** — why this order (risk-first, value-first, dependency-driven, or hybrid)
5. **Naming convention** — prefix, numbering scheme

### 6. Write each unit file

Use the unit-of-work template. For each unit:

1. Fill the **metadata table** (ID, type, program, milestones, dependencies, status)
2. Write the **"At a glance"** section first — plain language, numbered deliverables, non-technical
3. Write **why / purpose / outcome / success** — keep each to 1–2 sentences
4. Leave standards matrices as **skeleton tables** (the review personas will fill them in Phase 9)
5. Write the **summary** and **description of work** — concrete implementation steps
6. Write **how to test** — per layer (unit, integration, manual, regression)
7. Define **entry criteria** and **exit criteria** — measurable, tied to milestone IDs
8. Document **rollback** — feature flag, migration revert, or deployment rollback
9. Add **references** — link to background, plan sections, quality objectives, security threats

### 7. Cross-check

Before handing off to persona review:

- [ ] Every phase in `project-plan.md` is covered by at least one unit
- [ ] Every milestone has at least one unit that satisfies it
- [ ] No unit exceeds 2 man-days estimated effort
- [ ] Dependencies form a DAG (no cycles)
- [ ] High-risk items from the risk register are isolated into identifiable units
- [ ] Each unit's entry criteria reference specific predecessor unit IDs or external gates

## 8figure-specific guidance

- **Server units** (`src/server/`): expect 8FA-NODE-*, 8FA-ARCH-*, 8FA-TRPC-*, 8FA-DRIZZLE-* standards in the coding matrix; add 8FA-LLM-01 and/or 8FA-INTEGRATIONS-01 when those surfaces are touched
- **Client units** (`src/client/`): expect 8FA-FE-* standards in the coding matrix
- **Cross-stack units**: both sets of standards apply; split if the unit grows too large or if the server side is risk-bearing (auth, tenant, billing)
- **Data units**: reference 8FA-DATA-* and 8FA-DRIZZLE-01 for migrations, schema, query optimization
- **Auth / security / tenant units**: isolate into dedicated units; reference 8FA-SEC-* companions beyond baseline
- Coordinate unit IDs so they don't collide with existing work units in other projects under `docs/features/`
