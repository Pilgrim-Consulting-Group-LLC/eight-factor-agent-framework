# Skill: Unit-of-work review

Review decomposed units of work and add coding standards matrices. Validate architecture boundaries, dependency direction, and sizing. Produce an architect review summary.

## When to use

After units of work have been decomposed (Phase 8 of `project-inception`). This skill is invoked during **Phase 9** alongside QA and Security persona reviews.

## Inputs

- All `{PREFIX}-NN-*.md` unit files in `units-of-work/`
- `units-of-work/README.md` — dependency graph and index
- `project-background.md` — scope and constraints
- `project-plan.md` — phases and milestones
- Standards registry: [`../../standards/STANDARDS-REGISTRY.md`](../../standards/STANDARDS-REGISTRY.md)
- Architecture boundaries: [`../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md)

## Outputs

1. **Updated unit files** — each unit's **coding standards matrix** filled in
2. **`ARCHITECT-REVIEW-SUMMARY.md`** — findings per unit with ARCH-NN IDs, overall verdict

## Steps

### 1. Review each unit for architecture conformance

For each unit, evaluate:

| Dimension | What to check |
|-----------|---------------|
| **Boundary respect** | Does the unit stay within its declared layer(s)? No backend logic in frontend, no frontend concerns in API controllers |
| **Dependency direction** | Dependencies point inward per architecture boundaries — no circular references between units |
| **Pattern consistency** | Does the implementation approach match existing codebase patterns? |
| **Sizing** | Is 0.5–2 man-days realistic given the scope? Flag if under/over |
| **Completeness** | Are all implementation steps concrete? Are file paths identified? |
| **Isolation** | Can this unit be reviewed and merged independently? |

### 2. Fill the coding standards matrix

For each unit, select the applicable 8FA-* standards from the registry:

**Server units (`src/server/`)** — select from:
- **8FA-NODE-01** through **8FA-NODE-07** (Node.js / TypeScript structure, quality gates, errors, env, testing, async patterns, deps)
- **8FA-ARCH-01** through **8FA-ARCH-04** (vertical slices, ports & adapters, glue rules, composition root)
- **8FA-TRPC-01** when adding/changing tRPC procedures or routers
- **8FA-DRIZZLE-01** when adding/changing repos, schema, or migrations
- **8FA-DATA-01**, **8FA-DATA-04**, **8FA-DATA-05**, **8FA-DATA-08** for schema, queries, lifecycle, DR
- **8FA-LLM-01** for LLM-fronting code (provider port, prompt, tools, output schema)
- **8FA-INTEGRATIONS-01** for outbound HTTP, webhooks, and integration jobs

**Client units (`src/client/`)** — select from:
- **8FA-FE-01** through **8FA-FE-07** (React 19 + Vite 7 layout, lint/format, components, data fetching, performance, accessibility, testing)

**Cross-cutting** — always consider:
- **8FA-SEC-01** baseline for any unit
- Additional **8FA-SEC-*** companions for auth, inputs, dependencies, browser trust
- **8FA-QS-*** if the unit has verification depth requirements
- **8FA-SOLID-01** if design decisions are significant
- **8FA-SA-01** if the unit risks over-architecture

For each applicable standard, fill in:

| Standard | Applies | How this unit satisfies it | Primary rules / artifacts | Engineering evidence |
|----------|---------|----------------------------|---------------------------|----------------------|
| **8FA-XX-NN** | Y / N / Partial | <specific explanation for this unit> | <rules from the shard> | <where the evidence will be — code path, test name, PR artifact> |

### 3. Validate the dependency graph

- Confirm the Mermaid/ASCII graph in `README.md` matches the declared dependencies in each unit file
- Check for missing edges (unit A references unit B's output but doesn't declare a dependency)
- Check for unnecessary edges (dependency declared but not actually needed)
- Confirm no cycles exist
- Validate parallel tracks are genuinely independent

### 4. Produce the architect review summary

Write `units-of-work/ARCHITECT-REVIEW-SUMMARY.md`:

```markdown
# Architect Review Summary — {Project Name}

**Reviewer:** Senior Architect  
**Date:** {date}  
**Units reviewed:** {PREFIX}-01 through {PREFIX}-NN

## Overall verdict

<Ready / Ready with conditions / Needs revision>

## Findings

### ARCH-01 — {unit ID}: {finding title}

**Severity:** Critical / High / Medium / Low  
**Description:** {what is wrong or needs attention}  
**Recommendation:** {specific fix}

### ARCH-02 — …

## Coding standards coverage

| Unit | Standards applied | Coverage | Notes |
|------|-------------------|----------|-------|
| {PREFIX}-01 | 8FA-NODE-01, 8FA-ARCH-01, 8FA-SEC-01, … | Complete / Partial | {any gaps} |

## Dependency graph validation

- [ ] Graph matches unit declarations
- [ ] No cycles
- [ ] Parallel tracks confirmed independent
- [ ] Missing edges: {list or "none"}

## Conditions for approval (if applicable)

1. <condition>
2. <condition>
```

## 8figure-specific checks

- Verify `agencyId` / `clientId` tenant isolation is addressed in any unit touching Drizzle queries (8FA-SEC-02 + 8FA-DRIZZLE-01)
- Verify `src/server/` units do not import from `src/client/` and vice versa
- Verify ports & adapters discipline (8FA-ARCH-02): a second provider for the same capability lives behind the existing port, not a branching `if/else`
- Flag any unit that creates a new public Express route without 8FA-SEC-07 (browser/API surface) and 8FA-INTEGRATIONS-01 (if it is a webhook)
- Flag any unit that modifies auth, sessions, or `agencyProcedure` without 8FA-SEC-01 + specific companions
- Flag any unit that adds an LLM call site without 8FA-LLM-01 in the matrix
- Flag any unit that adds an outbound HTTP call without 8FA-INTEGRATIONS-01 in the matrix
