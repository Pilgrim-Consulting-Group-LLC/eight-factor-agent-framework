# 8FA-ARCH-01 — Vertical-slice modular monolith

**Stack:** Node.js 24 + Express + tRPC v11 (`src/server/`) + React 19 (`src/client/`)
**Source of truth:** `docs/plans/refactor/code-review.md` Part 3.1 — "Vertical-slice modular monolith"
**Evidence:** `src/server/integrations/`, `src/server/_core/`, `src/server/auth/` (existing examples that already look like the target)

## Intent

Define the target shape of every module in 8figure: one folder per bounded context, each owning its own domain, ports, repository, service, router, and tests. The horizontal layout (`db.ts`, `routers.ts`, `integrations.ts`) the codebase grew into is the explicit anti-pattern. Every refactor PR moves us toward this target; no PR moves us away from it.

## Rules

1. **One folder per bounded context** under `src/server/modules/`. Examples: `identity/`, `clients/`, `metrics/`, `watchdog/`, `callRecordings/`, `reports/`, `notifications/`, `agents/`, `integrations/` (OAuth + credentials), `scheduling/`. The `_core/` folder hosts framework primitives (`trpc.ts`, `env.ts`, `llm.ts`, `composition.ts`) and is exempt from the modular-monolith rules — it's the kernel.
2. **Each module's standard layout:**
   ```
   modules/<slice>/
     index.ts            — public API (the only file other modules may import)
     domain.ts           — entities, value objects, types
     ports.ts            — interfaces this module REQUIRES from outside (collaborators)
     repository.ts       — all SQL for this module's tables (Drizzle queries)
     service.ts          — use cases (no SQL, no HTTP, no tRPC)
     router.ts           — tRPC procedures (thin: parse input → call service → return)
     <thing>.adapter.ts  — concrete adapter for a port this module IMPLEMENTS
     <thing>.signal.ts   — when applicable (signals, agents, channels — see 8FA-ARCH-02)
     README.md           — purpose + public API + ports + adapters + how-to-extend (≤ 80 lines)
     __tests__/
   ```
3. **Module boundary discipline.** A module exposes **only** its `index.ts` to other modules. Internal files are private. Cross-module imports go through `index.ts` and **only** for service / type usage — **never** repository-to-repository. This is enforced mechanically by a future `8fa-arch-no-cross-slice-imports` Semgrep rule (placeholder in `.cursor/standards-checks/`).
4. **Routers are thin.** A router file is ≤ 200 LOC and contains **only** tRPC procedure definitions: parse Zod input → call a service method → shape the response. **No SQL, no business rules, no inline integration calls** in routers. Anything beyond input/output shaping moves to the service.
5. **Services have no awareness of HTTP, tRPC, or Express.** A service takes typed inputs (already-parsed Zod values), returns typed outputs, and throws domain errors. A service is testable as a plain function/class with mock collaborators — no fastify/express/test-supertest scaffold required.
6. **Repositories own SQL for the module's tables and nothing else.** A repo file does not contain business rules. It returns domain entities (mapped from Drizzle row shape), not raw rows. See 8FA-DRIZZLE-01.
7. **Composition root is the only place that knows about every adapter.** `src/server/_core/composition.ts` builds the registries (`MetricRegistry`, `OAuthRegistry`, `ChannelRegistry`, `AgentRegistry`, …) and assembles the `AppContext`. The dev/prod entry point and the test scaffold both go through it. See 8FA-ARCH-04.
8. **Frontend mirrors the server slicing.** `src/client/features/<slice>/` matches `src/server/modules/<slice>/` 1:1 where applicable (identity, clients, metrics, watchdog, callRecordings, reports, agents, integrations, admin). See 8FA-FE-01.
9. **No "miscellaneous" or "utils" buckets.** Every helper belongs to a module. `util.ts` files become noise that AI has to scan for relevance — they're forbidden in new code. Promote any helper to the smallest module that uses it.
10. **The reference implementations are the templates.** When in doubt, make new code look like one of: `server/integrations/types.ts` (port), `server/integrations/registry.ts` (registry), `server/integrations/ingest.ts` (orchestration), `server/integrations/providers/fireflies.ts` (adapter), `server/_core/trpc.ts` (primitive), `server/cache.ts` (focused class), `server/agencyScope.ts` (single-purpose helper).

## Design guardrails

1. **Single Responsibility:** A module's responsibility must be answerable in one short sentence. "Everything not yet extracted" is not a responsibility — it's a default destination, and 8FA-ARCH-01 forbids it.
2. **Open/Closed:** Adding a new "thing of a kind" (provider, channel, agent, signal) is a one-file change. If a new instance of an existing kind requires editing N existing files, the kind is missing its port + registry — escalate to 8FA-ARCH-02.
3. **Dependency Inversion:** High-level orchestration (services, agents, schedulers) depends only on `ports.ts` interfaces. Concrete adapters depend on the SDKs / drivers they wrap. The dependency graph points inward — never the reverse.

## Verification

- New PRs that add files outside `_core/`, `modules/`, `app/`, or `features/` get questioned in review.
- New cross-slice imports that bypass `index.ts` get flagged: `rg "from ['\"]\\.\\./[^/]+/(?!index)" src/server/modules` returns 0 hits.
- New router files stay ≤ 200 LOC: `wc -l src/server/modules/*/router.ts` shows none over the threshold without an Architect waiver.
- Every new module ships with `index.ts`, `README.md`, and at least one test in `__tests__/`.

## Owner persona

Senior Architect (slice boundaries, port catalog, composition root) + Senior Standards Process Engineer (mechanical enforcement of cross-slice import rule).

## Companions

8FA-ARCH-02 (ports & adapters catalog), 8FA-ARCH-03 (file-size ceilings + suffix naming), 8FA-ARCH-04 (composition root + AppContext DI), 8FA-FE-01 (frontend slicing), 8FA-TRPC-01 (router shape), 8FA-DRIZZLE-01 (repository shape), 8FA-SOLID-01 (general SOLID).
