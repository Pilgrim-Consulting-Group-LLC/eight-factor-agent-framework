# Skill: Cross-stack risk assessment

Assess structural and integration risks when a change spans multiple layers or data stores. This is the architect's complement to the Security Manager's threat modeling — focused on structural integrity rather than attack surface.

## When to use

- "assess cross-stack risk" / "integration risk" / "multi-layer review"
- Change spans backend + frontend
- Change spans backend + data (new tables, schema changes, query changes)
- Change introduces a new integration boundary (new API, webhook, third-party service)
- Change modifies the contract between two existing layers

## Inputs

- Scope description or PR diff spanning multiple layers
- [`../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md`](../../../../docs/framework/ARCHITECTURE-BOUNDARIES.md)
- [`../../standards/STANDARDS-REGISTRY.md`](../../standards/STANDARDS-REGISTRY.md)
- Brief or unit-of-work file (if available)

## Outputs

1. **Integration surface map** — what connects to what across layers
2. **Risk register** — structural risks with severity and mitigation
3. **Sequencing recommendation** — safe order of implementation and deployment

## Steps

### 1. Map the integration surfaces

For each layer boundary the change crosses, document:

| Boundary | Contract type | Direction | New or existing? |
|----------|--------------|-----------|------------------|
| React client → tRPC server | tRPC procedure (Zod-typed) | Client calls server | New / Modified / Existing |
| Server → MySQL | Drizzle query / migration | Server reads/writes | New / Modified / Existing |
| Server → External provider (Stripe, Meta, Google, AWS, …) | HTTP / Webhook | Outbound / Inbound | New / Modified / Existing |
| Server → LLM provider | Tool-calling completion / structured output | Outbound | New / Modified / Existing |
| Server → Background / agent / cron | Job invocation | Internal | New / Modified / Existing |

### 2. Assess each boundary for structural risk

For each boundary in scope:

| Risk dimension | Question | Risk if "yes" |
|---------------|----------|---------------|
| **Contract drift** | Can the two sides deploy independently and break each other? | High — need contract versioning or deploy-together strategy |
| **Data shape mismatch** | Does the frontend expect a different shape than the backend returns? | High — need shared type definitions or contract tests |
| **Auth boundary gap** | Does the new surface enforce auth at every layer, or does one layer assume another handles it? | Critical — need explicit auth at each boundary (tRPC base procedure + repo predicate) |
| **Tenant isolation gap** | Does every Drizzle query in the chain scope to `agencyId` (and `clientId` where applicable)? | Critical — 8figure multi-tenant violation (8FA-SEC-02 + 8FA-DRIZZLE-01) |
| **Deployment coupling** | Must backend and frontend deploy together for this to work? | Medium — document deploy order or use feature flags |
| **Rollback asymmetry** | Can one side roll back without breaking the other? | Medium — need backward-compatible contracts |
| **Data migration coupling** | Does code depend on a schema change that must run first? | High — need expand-contract migration strategy |

### 3. Evaluate API contract alignment

When the change includes both backend endpoints and frontend consumers:

| Check | What to verify |
|-------|---------------|
| **Request shape** | Frontend service sends the fields the backend expects; no extra or missing fields |
| **Response shape** | Backend response matches the TypeScript types the frontend consumes |
| **Error handling** | Frontend handles all error codes the backend can return (not just 200/500) |
| **Loading/empty states** | Frontend handles null, empty arrays, and partial data from the endpoint |
| **Auth flow** | Token/session handling consistent across the request chain |

### 4. Produce the assessment

```markdown
# Cross-stack Risk Assessment — {scope description}

**Date:** {date}
**Reviewer:** Senior Architect
**Layers involved:** {list}
**Boundaries crossed:** {count}

## Integration surface map

| # | Boundary | Contract | Direction | Status | Standards |
|---|----------|----------|-----------|--------|-----------|
| 1 | {layer A} → {layer B} | {type} | {direction} | New / Modified | {8FA-* IDs} |

## Risk register

### RISK-01 — {risk title}

**Boundary:** {which boundary}
**Dimension:** {contract drift / auth gap / tenant isolation / etc.}
**Severity:** Critical / High / Medium / Low
**Description:** {what can go wrong}
**Mitigation:** {specific action}
**Owner:** {which persona or engineer should handle}

### RISK-02 — …

## API contract alignment (if applicable)

| Check | Result | Notes |
|-------|--------|-------|
| Request shape | Aligned / Misaligned | |
| Response shape | Aligned / Misaligned | |
| Error handling | Complete / Gaps | |
| Loading/empty states | Handled / Missing | |
| Auth flow | Consistent / Gap | |

## Sequencing recommendation

| Step | What | Why this order |
|------|------|----------------|
| 1 | {first action} | {rationale} |
| 2 | {next action} | {rationale} |

## Deploy strategy

- Deploy order: {backend first / frontend first / together / feature-flagged}
- Rollback safe: {yes / no — explain}
- Migration dependency: {none / expand-contract required}

## Summary

- Total risks: {count}
- Critical/High: {count}
- Recommended standards: {8FA-* IDs for implementation}
```

## 8figure-specific checks

- **Tenant isolation chain:** verify `agencyId` (and `clientId` where applicable) flows through every layer — derived from the verified session on the server, enforced via `agencyProcedure`, and applied as a Drizzle predicate in every repo call
- **Single data store:** all writes go through Drizzle repos; flag any introduction of a parallel ORM, raw `mysql2`, or `sql.raw()` with user input
- **tRPC contract:** verify the changed procedure has both `.input(...)` and `.output(...)` Zod schemas; the typed client surface IS the consumer contract (8FA-TEST-01)
- **Heavy queries with client impact:** verify the React side handles potentially slow or large result sets (pagination via keyset, loading states, suspense / skeletons, timeouts) — see 8FA-DATA-04 and 8FA-FE-04
- **External provider impact:** verify outbound HTTP uses the shared client with timeout / retry / allowlist (8FA-INTEGRATIONS-01) and that webhook handlers verify signatures
- **LLM impact:** verify any LLM-fronting procedure has Zod-validated output, prompt-injection delimiters, tool allowlist, and a per-tenant cost cap (8FA-LLM-01)
- **Auth propagation:** verify the session/agency context is available at every layer the request touches via `AppContext`, including agents/cron jobs that act on behalf of a tenant
