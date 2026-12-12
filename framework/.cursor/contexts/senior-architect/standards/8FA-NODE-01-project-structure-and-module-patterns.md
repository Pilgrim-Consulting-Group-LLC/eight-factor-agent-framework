# 8FA-NODE-01 — Node.js project structure, module patterns, and TypeScript

**Stack:** Node.js 24 + TypeScript 5.9 (ESM) — Express + tRPC server, scripts, agents, integration workers  
**Evidence:** `src/server/`, `scripts/`, agent / cron handlers under `src/server/agents/` and `src/server/_core/jobs/`

## Intent

Standardize how Node.js / TypeScript code is organized across the server, scripts, agent runners, and integration workers so engineers can navigate, test, and deploy any Node artifact consistently. Layout for each module within `src/server/` is governed in detail by **8FA-ARCH-01** (vertical slices) — this shard governs the broader Node-level conventions.

## Rules

1. **TypeScript strict.** All Node code is TypeScript with `"strict": true` in `tsconfig.json`. ESM is the only module system (`"type": "module"`).
2. **Consistent module layout per server module.** Each `src/server/<module>/` follows the vertical-slice layout from 8FA-ARCH-01:
   ```
   src/server/<module>/
     router.ts         — tRPC router (8FA-TRPC-01)
     services/         — business logic (one class/module per concept)
     repos/            — Drizzle repositories (8FA-DRIZZLE-01); files end in *.repo.ts
     ports/            — capability port interfaces (8FA-ARCH-02)
     adapters/         — adapters implementing those ports
     types.ts          — shared module types and Zod schemas
     <module>.test.ts  — Vitest tests, co-located
   ```
   Cross-cutting infra (HTTP, AsyncLocalStorage, logger, `AppContext`, LLM, queues, Redis client) lives under `src/server/_core/`.
3. **ESM everywhere.** Use ESM `import` / `export`. Do not introduce `require()` in new code. File extensions on relative imports follow the project's existing convention (with or without `.js`) — match the neighbours.
4. **Barrel exports with restraint.** `index.ts` re-exports are acceptable for the public API surface of a module. Do not create deeply nested barrel chains; do not re-export everything from a module just to flatten imports.
5. **No circular dependencies.** If module A imports from B and B imports from A, extract the shared concern into a third module (often into `_core/` or a leaf type module).
6. **Explicit entry points.** Every deployable unit (the Express server, each script under `scripts/`, each agent runner) has a clearly named entry file. Do not rely on side effects at import time to bootstrap behavior; the composition root (8FA-ARCH-04) is responsible for wiring.
7. **Package manager consistency.** Use the repo's pinned package manager (`pnpm`). The lockfile (`pnpm-lock.yaml`) must be committed. Do not introduce parallel lockfiles or workspace packages without an architectural decision.

## Design guardrails

1. **Single Responsibility (S):** Each module in `src/` owns one concern. A file that mixes HTTP handling, database queries, and business rules should be split.
2. **Dependency Inversion (D):** Services accept their dependencies (DB clients, HTTP clients, config) as constructor/function parameters. Avoid importing singletons that make testing impossible.
3. **Interface Segregation (I):** Export only what consumers need. Internal helpers stay unexported.

## Verification

- TypeScript strict mode is enabled for new projects.
- No circular dependency warnings from the build tool.
- Entry points are explicit and documented in `package.json` scripts.
- Lock file is committed and up to date.

## Companions

- **8FA-ARCH-01** — vertical-slice module layout (the canonical per-module structure).
- **8FA-ARCH-02** — ports & adapters discipline.
- **8FA-ARCH-04** — composition root.
- **8FA-NODE-02** — quality gates for Node.js / TypeScript.
- **8FA-NODE-04** — configuration and secrets (typed env loader).
- **8FA-NODE-05** — Vitest testing strategy.
- **8FA-NODE-07** — dependency management.
- **8FA-TRPC-01** — tRPC router shape inside each module.
- **8FA-DRIZZLE-01** — Drizzle repo conventions inside each module.
- **8FA-SEC-06** — supply-chain and dependency review.
- **8FA-SOLID-01** — cross-stack SOLID reference.
