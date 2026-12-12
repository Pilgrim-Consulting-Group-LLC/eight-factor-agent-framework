# Skill: PR architecture review

Review a PR diff or set of code changes for architecture boundary violations, dependency direction, pattern consistency, and escalation triggers. This is the post-implementation complement to the pre-implementation unit-of-work review.

## When to use

- "review this PR" / "architecture review" / "check boundaries"
- Any PR that touches multiple layers (backend + frontend, or backend + data)
- Changes that add new routes, modify auth, or widen API surface
- When QA or Engineer flags a change for architect review
- Phase 2 (Validate) of the unit delivery pipeline

## Inputs

- PR diff or changed files
- [`../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md)
- [`../../standards/STANDARDS-REGISTRY.md`](../../standards/STANDARDS-REGISTRY.md)
- The brief or unit-of-work file (if available)

## Outputs

1. **Boundary assessment** — pass/fail per boundary rule
2. **Escalation trigger evaluation** — which triggers apply and whether they were addressed
3. **Pattern consistency findings** — deviations from established codebase patterns
4. **Verdict** — approve, approve with conditions, or request changes

## Steps

### 1. Map changed files to architecture layers

Categorize every changed file:

| Path prefix | Layer | Boundary owner |
|-------------|-------|----------------|
| `src/server/_core/` | Cross-cutting infra (HTTP, logging, AppContext, LLM, queues) | Server |
| `src/server/<module>/router.ts` | tRPC routing | Server |
| `src/server/<module>/services/` | Business logic | Server |
| `src/server/<module>/repos/` | Drizzle data access | Server |
| `src/server/<module>/ports/` and `adapters/` | Capability ports & adapters (8FA-ARCH-02) | Server |
| `src/server/integrations/providers/<name>/` | External integration adapters | Server |
| `src/server/agents/`, `src/server/_core/jobs/` | Background / agent / cron | Server |
| `src/server/db/schema/` | Drizzle schema | Server |
| `src/client/components/` | React UI primitives | Client |
| `src/client/features/` | Feature-vertical React modules | Client |
| `src/client/hooks/` | Behavior hooks (incl. tRPC + TanStack Query) | Client |
| `src/client/pages/` (or wouter routes) | Routing | Client |
| `scripts/` | Tooling | Scripts |
| `.cursor/` / `docs/` | Meta | No runtime |

Flag any file that doesn't fit cleanly into one layer.

### 2. Check boundary rules

Evaluate each boundary rule from ARCHITECTURE-BOUNDARIES.md:

| Rule | Check | Pass/Fail |
|------|-------|-----------|
| **1. Client → Server via tRPC only** | No direct DB coupling; no shared runtime code that pulls server-only modules into the client bundle; React talks to the server only through generated tRPC types and httpBatchLink | |
| **2. Server owns auth / validation / persistence** | No client-only validation for security-critical rules; Zod input/output schemas are on the server (8FA-TRPC-01); server is the source of truth | |
| **3. Single data store** | All MySQL writes go through Drizzle repos; no parallel ORM, no `sql.raw()` with user input, no direct `mysql2` outside `src/server/db/` (8FA-DRIZZLE-01) | |
| **4. Scripts are not a parallel app layer** | Scripts use documented services / repos; no direct DB writes bypassing tenant predicates | |
| **5. Integrations live behind ports** | New external behavior follows 8FA-ARCH-02: existing port for the capability or a new port with at least one adapter; no `if (provider === 'x')` branching in services | |
| **6. Docs / `.cursor` have no runtime coupling** | Documentation doesn't contain the only copy of a runtime rule | |

### 3. Evaluate escalation triggers

Check if any of these apply (from ARCHITECTURE-BOUNDARIES.md "When to escalate"):

| Trigger | Applies? | Addressed? |
|---------|----------|------------|
| Adds a new public Express route, tRPC procedure family, or webhook surface | | |
| Changes tenant, auth, or permission behavior (`agencyProcedure`, repo predicates, session middleware) | | |
| Moves logic across server / client responsibility lines | | |
| Introduces direct data access (raw SQL, new ORM, bypassing repos) from a new layer | | |
| Changes Drizzle schema or migration ordering | | |
| Adds a new outbound integration provider or widens an existing one | | |
| Adds a new LLM call site, prompt, tool, or model | | |

If any trigger applies and was not addressed in the brief/PR description, flag it.

### 4. Check pattern consistency

For each layer touched, verify the change matches established patterns:

| Layer | Pattern check |
|-------|---------------|
| **tRPC routers** | Router file ≤ 200 LOC; procedure body delegates to a service; uses the correct base procedure (`publicProcedure` / `protectedProcedure` / `agencyProcedure`); has both `.input` and `.output` Zod schemas (8FA-TRPC-01) |
| **Server services** | Constructor / function takes its dependencies via `AppContext` or explicit args; no `new SomeClient()` inline; no direct `process.env` reads (8FA-NODE-04); errors mapped to domain errors (8FA-NODE-03) |
| **Server repos** | All queries go through Drizzle; tenant predicate present; no `db.select()` (selecting all columns); files end in `.repo.ts` (8FA-DRIZZLE-01) |
| **Ports & adapters** | New providers added as adapters under the port; no branching `if (provider === 'x')` in service code (8FA-ARCH-02) |
| **React components** | Function components with explicit prop types; no `React.FC<...>`; data fetched via tRPC + TanStack Query hooks, not raw `fetch` in the component (8FA-FE-03 / 8FA-FE-04) |
| **React hooks** | Named `use*`; single behavior; no parallel global singletons; depend only on the typed tRPC client and other hooks |

### 5. Produce the review

```markdown
# PR Architecture Review — {PR title or scope}

**Date:** {date}
**Reviewer:** Senior Architect
**Files changed:** {count}
**Layers touched:** {list}

## Boundary assessment

| Rule | Result | Notes |
|------|--------|-------|
| 1. Client → Server via tRPC only | Pass / Fail | |
| 2. Server owns auth / validation / persistence | Pass / Fail | |
| 3. Single data store via Drizzle | Pass / Fail / NA | |
| 4. Scripts not a parallel app layer | Pass / Fail / NA | |
| 5. Integrations behind ports | Pass / Fail / NA | |
| 6. Docs have no runtime coupling | Pass / Fail / NA | |

## Escalation triggers

| Trigger | Applies | Addressed |
|---------|---------|-----------|
| New public Express route / tRPC procedure family / webhook surface | Y/N | Y/N/NA |
| Auth / tenant / permission changes | Y/N | Y/N/NA |
| Logic moved across server / client lines | Y/N | Y/N/NA |
| Direct data access from a new layer (raw SQL, new ORM) | Y/N | Y/N/NA |
| Drizzle schema or migration ordering change | Y/N | Y/N/NA |
| New / widened outbound integration provider | Y/N | Y/N/NA |
| New / changed LLM call site, prompt, tool, or model | Y/N | Y/N/NA |

## Pattern consistency

### PATTERN-01 — {file/module}: {finding}

**Layer:** {layer}
**Expected pattern:** {what the codebase does}
**Actual:** {what the PR does}
**Severity:** High / Medium / Low
**Recommendation:** {fix}

## Findings

### ARCH-01 — {finding title}

**Severity:** Critical / High / Medium / Low
**Description:** {what is wrong}
**Boundary rule:** {which rule is violated}
**Recommendation:** {specific fix}

## Verdict

{Approve / Approve with conditions / Request changes}

### Conditions (if applicable)

1. {condition}
2. {condition}
```

## 8figure-specific checks

- `agencyId` / `clientId` tenant isolation in any new Drizzle query — scoping at query level, not just at the procedure level (8FA-SEC-02 + 8FA-DRIZZLE-01)
- New tRPC procedures: verify base procedure (`protectedProcedure` / `agencyProcedure`) is correct and Zod schemas are present (8FA-TRPC-01)
- New Express routes (webhooks, OAuth callbacks): verify signature/CSRF discipline (8FA-INTEGRATIONS-01 R7, 8FA-SEC-10) and that they live under the integration's adapter, not at the top level
- Client `fetch()` / `axios` calls: should go through tRPC + TanStack Query hooks, not directly in components (8FA-FE-04)
- New LLM call sites: verify Zod schema on model output, prompt-injection delimiters, tool allowlist, and per-tenant cost cap (8FA-LLM-01)
- New outbound HTTP: verify it uses the shared HTTP client, has timeout / retry policy / allowlist (8FA-INTEGRATIONS-01)
- New dependencies: flag for Security persona dependency review (8FA-SEC-06)
