# 8FA-ARCH-04 — Composition root and AppContext dependency injection

**Stack:** Node.js 24 + TypeScript 5.9 (`src/server/_core/composition.ts`)
**Source of truth:** `docs/plans/refactor/code-review.md` Part 3.3 — "Composition root" + Part 6.2 (DI mechanism)

## Intent

Establish a single file — the composition root — as the only place in 8figure that knows about every concrete adapter. Every other file in the system depends on **interfaces** (`ports.ts`) and **typed contexts** (`AppContext`), never on concrete classes or module-level singletons. This is the engine that makes the modular-monolith refactor pay off: tests instantiate `AppContext` with mocks, swapping a provider is a one-line change at the root, and the dependency graph points inward — never outward through hidden imports.

## Rules

1. **Composition root file: `src/server/_core/composition.ts`** (or `src/server/composition.ts` — pick one and don't move it). It is the **only** file that:
   - Imports concrete adapter classes (`new Ga4Provider(...)`, `new SlackChannel(...)`, etc.).
   - Reads environment variables to construct adapters.
   - Builds and registers every registry (`MetricRegistry`, `OAuthRegistry`, `ChannelRegistry`, `AgentRegistry`, …).
   - Constructs the `AppContext` and passes it to the entry point.
2. **`AppContext` lives in `_core/context.ts`** and is a typed object containing the platform's collaborators:
   ```ts
   export interface AppContext {
     db: Database;
     cache: Cache;
     clock: Clock;
     logger: Logger;
     llm: LLMProvider;
     metricRegistry: MetricRegistry;
     oauthRegistry: OAuthRegistry;
     channelRegistry: ChannelRegistry;
     credentials: CredentialStore;
     notifier: NotificationDispatcher;
     // ...
   }
   ```
   Every collaborator is an interface, not a concrete class.
3. **No singleton imports inside business code.** A service / agent / signal / repository receives its collaborators via constructor or function arguments — never via `import { db } from './db'`. The legacy `getDb()`, `cache` (singleton), and `dispatchAlert` patterns are explicitly being migrated out (see refactor Phase 1+).
4. **DI mechanism is plain constructor parameters.** No IoC container (`tsyringe`, `awilix`, etc.) — TypeScript's structural typing + plain factories provide enough wiring without the cognitive overhead. Per-module narrow contexts (e.g. `WatchdogContext = Pick<AppContext, 'db' | 'logger' | 'channelRegistry'>`) are preferred over passing the full `AppContext` everywhere (better ISP).
5. **Test scaffold goes through composition.** `src/server/_core/test-context.ts` exports a `buildTestContext(overrides?: Partial<AppContext>): AppContext` that returns a fully-mocked `AppContext` (in-memory DB or transactional fixture, fake clock, mock LLM, etc.). Tests assemble what they need:
   ```ts
   const ctx = buildTestContext({ llm: new MockLLMProvider({ responses: [...] }) });
   const result = await new MetricService(ctx).refreshAll(client);
   ```
6. **Composition file is read top-to-bottom and tells the story.** Order: env validation → primitive collaborators (db, cache, clock, logger) → port-implementing collaborators (llm, credentials) → registries (metrics, oauth, channels) → `AppContext` literal → agent registry (constructed with ctx) → scheduler → server. No conditional registration based on flags hides at the bottom — feature flags select adapters at the **top** of the relevant section, not at use sites.
7. **Adapter construction is the only place env vars are read.** Adapters take their config as constructor args; the composition root reads `env.GA4_…` once and passes the values in. Services and agents NEVER call `process.env` or `env.X` directly. See 8FA-NODE-04 (config standard).
8. **Per-module narrow contexts go in `<module>/context.ts`** when the full `AppContext` is overkill (better ISP). The composition root passes the full ctx to a narrow `WatchdogContext` factory which extracts what `WatchdogService` needs.

## Design guardrails

1. **The dependency graph points inward.** Adapters depend on ports; services depend on ports; the composition root depends on adapters; nothing depends on the composition root. If you find a file importing from `composition.ts`, it's almost certainly miswired.
2. **Avoid passing the entire `AppContext` to deep functions.** A signal needs `db` and `logger` — not the whole context. Construct the signal with what it needs; the registry / catalog handles the wiring.
3. **Tests should never reach into module internals.** A test that calls `MetricService` does so by constructing it with a `MetricServiceContext`, not by monkey-patching `getDb()`. If the test wants to fake the DB, it constructs the context with a fake DB. This is the whole point of inverting the dependencies.

## Verification

- `rg "import.*from.*['\"]\\./composition" src/server` returns 0 hits outside the entry point and tests.
- `rg "process\\.env\\." src/server/modules` returns 0 hits (env access centralized in `_core/env.ts` + composition).
- New services / agents take their collaborators via constructor args (PR review enforces).
- A test for `MetricService` runs without touching a real DB or external HTTP (smoke check: `pnpm test src/server/modules/metrics` completes in seconds, not minutes).

## Owner persona

Senior Architect (composition shape + AppContext additions) + Senior Engineer (within-module DI usage).

## Companions

8FA-ARCH-01 (modular-monolith layout), 8FA-ARCH-02 (ports & adapters), 8FA-NODE-04 (config / env), 8FA-SOLID-01 (DIP).
