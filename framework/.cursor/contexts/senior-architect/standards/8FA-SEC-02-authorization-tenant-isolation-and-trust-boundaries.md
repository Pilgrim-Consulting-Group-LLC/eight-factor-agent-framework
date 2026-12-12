# 8FA-SEC-02 — Authorization, tenant isolation, and trust boundaries

**Applies to:** permission checks, role changes, `agencyId` / `clientId` / tenant behavior in Drizzle queries and tRPC procedures, admin surfaces, and any change where the wrong actor could see or mutate the wrong data.

## Intent

Authentication answers "who are you?"; this shard covers "what are you allowed to do?" and "whose data is this?"

## Rules

1. Treat tenant/account isolation as a server-side guarantee, not a UI convenience.
2. Do not rely on hidden controls, route guards, or client state alone to enforce access.
3. Any change to role logic, ownership checks, or tenant scoping should identify the trust boundary explicitly in the brief, PR, or completion report.
4. Verification must include at least one negative case when permissions or tenant scope changed.
5. `agencyId`, `clientId`, and similar account / tenant selectors arriving from the client are untrusted until the server proves (in tRPC procedure middleware and the Drizzle query) that the caller has access to that resource. UI-only filtering is not sufficient.

## 8figure-specific risk areas

- `agencyId` / `clientId` scoping in tRPC procedures and Drizzle repositories (8FA-TRPC-01, 8FA-DRIZZLE-01)
- admin and settings surfaces under `src/server/admin/`
- report and narrative endpoints that join across tenants
- agent/cron/signal jobs under `src/server/agents/`, `src/server/_core/jobs/` that loop across agencies
- LLM-fronting code (8FA-LLM-01) that may pass cross-tenant context into a prompt or tool call
- webhook handlers (8FA-INTEGRATIONS-01) that derive tenant from external payload rather than from the verified credential

## Common risk prompts

- Can a user access another agency or client by changing an ID, route, or tRPC input?
- Does the server re-check `agencyId` / `clientId` even if the UI already filtered the action?
- Did a new shortcut path bypass `protectedProcedure` / `agencyProcedure` and call a service directly?
- Do all Drizzle queries on shared tables include the tenant predicate (`eq(table.agencyId, ctx.agencyId)`), and does `EXPLAIN` confirm the predicate is push-down?
- Could a background agent, export, or integration sync retrieve data outside the caller's scope?
- Does an LLM call assemble context from multiple tenants in the same prompt?

## Expected evidence

- at least one negative authorization / tenant case
- clear statement of the trusted identity source
- note about where the tenant/resource check lives in the backend

## Companions

- **8FA-SEC-01** — review triggers and public/auth surfaces
- **8FA-SEC-09** — OWASP API checklist for changed API surfaces
- **8FA-SEC-10** — CSRF protection for state-changing authorization endpoints
- **8FA-DATA-01** — store ownership and migration review
- **8FA-TRPC-01** — `protectedProcedure` / `agencyProcedure` base classes where authorization middleware is registered
- **8FA-QS-02** — integration testing and data isolation
