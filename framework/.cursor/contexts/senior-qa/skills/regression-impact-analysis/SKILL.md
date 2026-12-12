# Skill: Regression impact analysis

Proactively identify what existing functionality could break when a change is proposed. Maps the change surface to affected journeys, data flows, and integration points.

## When to use

- A unit of work or PR touches shared code, models, services, or API contracts
- A change crosses stack boundaries (frontend ↔ backend ↔ data)
- A migration or schema change affects existing queries or views
- A refactor modifies code consumed by other features

## Inputs

- PR diff or unit brief (files and paths being changed)
- Codebase context (callers, consumers, dependents of changed code)
- Critical-path journey table from 8FA-QS-03

## Steps

### 1. Map the change surface

Identify every file, function, model, endpoint, or query being modified. For each:

| Changed artifact | Type | Consumers / callers |
|-----------------|------|---------------------|
| {file or function} | Controller / Model / Service / Component / Query / Migration | {what depends on this} |

### 2. Identify affected journeys

Cross-reference the change surface against the critical-path journeys (8FA-QS-03):

| Journey | Affected? | How |
|---------|-----------|-----|
| Login → Dashboard | Y / N | {which changed artifact touches this path} |
| 8figure view | Y / N | … |
| Session recordings | Y / N | … |
| Site settings | Y / N | … |
| Billing | Y / N | … |
| Snippet install | Y / N | … |
| API data path | Y / N | … |
| Webhook / ingest | Y / N | … |

### 3. Assess regression risk by category

| Category | Risk signals | Impact if missed |
|----------|-------------|------------------|
| **Data shape** | Drizzle schema / migration change, tRPC output Zod change, column rename | Broken reads/writes, stale TanStack Query cache, UI errors |
| **Auth / tenant** | Permission check changed, session / OAuth handling modified, `agencyId` / `clientId` scoping touched | Privilege escalation, cross-tenant data leak |
| **API contract** | tRPC procedure input/output Zod changed, status codes changed, webhook payload shape changed | Client breakage, integration partner failures |
| **Query behavior** | Drizzle query modified, predicate logic changed, JOIN added, index changed | Wrong results, performance regression, timeout, pool saturation |
| **UI state** | React component props changed, hook/store modified, Wouter route structure changed | Broken pages, stale state, render loops |
| **Background work** | Cron, agent runner, integration worker, or webhook handler logic changed | Silent failures, data drift, missed processing |
| **LLM call site** | Prompt, model, tool list, retrieval context, or output schema changed | Wrong / unsafe output, token/cost regressions, tenant leakage |

### 4. Produce regression risk map

```markdown
## Regression impact — {PR or unit title}

### Change surface summary

{N files changed across M areas}

### Affected journeys

| Journey | Risk | Recommended verification |
|---------|------|-------------------------|
| {journey} | High / Medium / Low | {specific test or smoke step} |

### Regression risks

#### REG-01 — {risk title}

**Area:** {data shape / auth / API / query / UI / background}
**Changed artifact:** {file or function}
**Consumers at risk:** {what depends on this}
**Recommended check:** {specific verification step}
**Severity if missed:** {consequence}

### Recommended test additions

- {test that should exist to guard against this regression in the future}

### Out of scope (no regression risk)

- {areas confirmed unaffected}
```

## 8figure-specific regression signals

- Changes to `agencyId` / `clientId` scoping logic (in tRPC base procedures, Drizzle repos, or LLM context builders): always flag tenant-isolation regression risk
- Changes to Drizzle / MySQL query logic on a hot path: flag accuracy and performance regression (8FA-DATA-04)
- Changes to a service or repo consumed by multiple tRPC procedures: flag all consuming procedures
- Changes to React hooks or shared client state: flag all consuming pages / components
- Changes to tRPC procedure input/output Zod schemas: flag client consumers and any external integrations driven by the same shape
- Changes to LLM prompt / model / tool list: flag dependent agents and downstream consumers of the LLM output
- Changes to webhook handlers or outbound integration adapters: flag the partner contract and any downstream replay / retry assumptions

## Default companion shards

- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-QS-02** — integration testing and data isolation
- **8FA-QS-03** — critical-path journey table
- **8FA-QS-07** — performance regression testing
- **8FA-DATA-01** — data store boundaries
