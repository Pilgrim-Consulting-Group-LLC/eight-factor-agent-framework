# Skill: Standards selection

## Inputs

- short task description
- target paths (`src/server/`, `src/client/`, `src/server/db/schema/`, `scripts/`, `.cursor/`, docs)
- whether the change touches LLM call sites, external integrations / webhooks, or background agents/cron

## Outputs

- 3–7 relevant **8FA-*** IDs
- one-line rationale per ID
- pointer back to the registry rows

## Steps

1. Open [`../../standards/STANDARDS-REGISTRY.md`](../../standards/STANDARDS-REGISTRY.md).
2. Filter by the primary paths and stacks touched.
2a. **If the project has an `architectural-patterns.md`**, read it first. The selected patterns in `§4` determine the *base shard set* — standards selection augments that set rather than replaces it. Every pattern ID in `§4` that maps to a `8FA-*` shard (see `patterns/PATTERNS-REGISTRY.md` column "Maps to 8FA-*") is automatically included. Proceed to step 3 for additional shards beyond the pattern base.
3. Apply the **stack filter** table to select the starting set.
4. Add **8FA-ARCH-*** companions when module layout, ports & adapters, file-size ceilings, or composition-root / `AppContext` wiring are in scope.
5. Add **8FA-NODE-*** companions when server, scripts, agent / cron, or integration-worker code changes — project structure, quality gates, error handling, config/env, testing, or async/concurrency patterns.
6. Add **8FA-TRPC-*** companions when a tRPC router or procedure shape (input/output Zod, base procedure / middleware, error formatter) is added or changed.
7. Add **8FA-DRIZZLE-*** companions when Drizzle schemas, repos, or queries change (especially anywhere a tenant predicate is involved).
8. Add **8FA-FE-*** companions when React components, hooks, TanStack Query usage, Radix/Tailwind composition, performance, or accessibility are affected.
9. Add **8FA-DATA-*** for MySQL schema/migration changes, query optimization (`EXPLAIN ANALYZE`), retention/archival, connection management, or backup/restore.
10. Add **8FA-LLM-01** whenever a prompt, model, tool list, or any code path that calls an `LLMProvider` is touched.
11. Add **8FA-INTEGRATIONS-01** when outbound HTTP, OAuth, webhook handlers, integration credentials, idempotency keys, retries, or background jobs are in scope.
12. Add **8FA-OBS-01** when correlation IDs, structured logs, dashboards, health endpoints, or new metrics are involved.
13. Add **8FA-SEC-*** companions when auth, tenancy (`agencyId` / `clientId`), inputs, dependencies, secrets, public surfaces, browser trust behavior, CSRF, or rate limiting change.
14. Add **8FA-QS-*** companions when verification depth, browser flows, integration boundaries, CI gates, performance regressions, or test data setup matter.
15. Add **8FA-TEST-01** when a contract or integration test surface (tRPC, webhook, LLM provider, Drizzle migration) is added or changed.
16. Add **8FA-DEPLOY-01** when a flag-gated rollout, expand-contract migration, or LLM model/prompt change is involved.
17. Add **8FA-AI-01** when AI-generated code is being reviewed or merged.
18. Add **8FA-SOLID-01** when a design review or cross-stack architecture decision is involved.
19. Add **8FA-SA-01** when a framework or design change risks over-architecture.
20. Check **Known overlaps** table in the registry to avoid loading redundant shards or missing a companion.
