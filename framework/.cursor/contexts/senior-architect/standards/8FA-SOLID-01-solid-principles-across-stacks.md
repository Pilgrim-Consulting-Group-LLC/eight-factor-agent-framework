# 8FA-SOLID-01 — SOLID principles applied across the 8figure stack

**Stack:** Node.js 24 + TypeScript 5.9 (server) · React 19 + Vite 7 (client) · Drizzle ORM + MySQL 8 (persistence) · tRPC v11 (API surface)
**Evidence:** cross-stack design patterns, architectural review concerns

## Intent

Provide a single reference for how SOLID principles apply concretely to 8figure's tech stack. This shard does not replace stack-specific standards — it connects the design intent that runs through all of them.

## The five principles and their 8figure mappings

### S — Single Responsibility Principle

> A module should have one, and only one, reason to change.

| Layer | What this means here |
|-------|---------------------|
| **Server module** | Each `src/server/modules/<slice>/` slice owns one bounded concept. A `<thing>.service.ts` orchestrates use cases; a `<thing>.repo.ts` owns SQL; a `<thing>.router.ts` parses tRPC input and delegates. None of those three files should grow into the others' responsibilities (**8FA-ARCH-01**, **8FA-NODE-01**). |
| **tRPC router** | Routers are thin: parse input → call service → shape output. A router that encodes business rules or hits Drizzle directly has too many reasons to change (**8FA-TRPC-01**, **8FA-ARCH-01**). |
| **Adapter** | A `*.adapter.ts` (`*.provider.ts`, `*.channel.ts`, `*.signal.ts`) wraps **one** SDK / partner. Authorization, retry, caching, observability live one layer up — not inside the adapter (**8FA-ARCH-02**). |
| **React component** | One component renders one concern. Hooks encapsulate one behavior. Pages orchestrate. A component that fetches data, formats currency, and renders a table has three reasons to change — split it (**8FA-FE-03**). |
| **MySQL table** | Each table owns one entity or event type. Do not overload tables with unrelated data (**8FA-DRIZZLE-01**, **8FA-DATA-02**). |

### O — Open/Closed Principle

> Software entities should be open for extension, closed for modification.

| Layer | What this means here |
|-------|---------------------|
| **Server (ports & adapters)** | New capabilities of an existing concept (a second LLM provider, a new metric source, another notification channel) are added by writing a new adapter against the existing port — **never** by adding `if (slug === 'foo')` branches to glue code (**8FA-ARCH-02**). |
| **tRPC procedures** | New endpoints are new procedures, not switch-cases inside an existing one (**8FA-TRPC-01**). |
| **Server errors** | New error types extend the domain-error hierarchy without modifying the central error formatter (**8FA-NODE-03**). |
| **Server config** | New config values are added to the typed env schema, not to consumers (**8FA-NODE-04**). |
| **React component** | Components accept props (and `children` slots) for customization rather than internal flags for every variation (**8FA-FE-03**). |
| **MySQL schema** | Schema changes are additive — new columns (nullable / with defaults), new tables, new indexes. Do not remove columns or change types in-place; use the expand-then-contract migration pattern that keeps deployed code compatible (**8FA-DRIZZLE-01**, **8FA-DATA-02**). |

### L — Liskov Substitution Principle

> Subtypes must be substitutable for their base types without altering correctness.

| Layer | What this means here |
|-------|---------------------|
| **Port / adapter** | Every adapter MUST satisfy the port's behavioral contract — including timing, error shape, and side-effect promises documented in the port file. A `KlaviyoProvider` and a `Ga4Provider` against the `MetricProvider` port must both throw `ProviderTimeoutError` after the documented deadline (**8FA-ARCH-02**). |
| **Server services** | Service implementations sharing an interface must return the same shape, throw the same domain error types, and handle the same edge cases. Mock implementations in tests must honor these same contracts (**8FA-NODE-01**, **8FA-NODE-05**, **8FA-ARCH-04**). |
| **React component** | Components sharing a prop interface must respond to the same props consistently — same rendering behavior, same emitted callbacks. A drop-in replacement must not break parent expectations (**8FA-FE-03**). |
| **Drizzle repos** | A repo and its mock both return the same domain entity shape, throw the same `NotFoundError` / `ConflictError`, and respect the same transaction semantics (**8FA-DRIZZLE-01**, **8FA-NODE-05**). |

### I — Interface Segregation Principle

> Clients should not be forced to depend on interfaces they do not use.

| Layer | What this means here |
|-------|---------------------|
| **Port shape** | A port is a small, intentional interface. Don't bundle "everything you might want from Klaviyo" into one interface — split by responsibility (`MetricProvider`, `OAuthProvider`, `WebhookHandler`) so consumers depend only on what they use (**8FA-ARCH-02**). |
| **Server modules** | Export only what consumers need from a module's `index.ts` (**8FA-ARCH-01**, **8FA-NODE-01**). Internal helpers stay un-exported. |
| **React props** | Props are minimal — pass only what the component uses (**8FA-FE-03**). Avoid passing full domain entities when one field is needed. |
| **TanStack Query hooks** | Each slice's `queries/` exposes hooks scoped to a single concern; don't ship a god-hook that returns "all the things this page might need" (**8FA-FE-04**). |
| **Drizzle queries** | Queries select only the columns they need — no `SELECT *` in production code paths. Repository methods return narrow shapes scoped to the consumer's requirements (**8FA-DATA-04**, **8FA-DRIZZLE-01**). |

### D — Dependency Inversion Principle

> High-level modules should not depend on low-level modules. Both should depend on abstractions.

| Layer | What this means here |
|-------|---------------------|
| **Composition root** | The only place concrete adapters / clients are constructed is `src/server/_core/composition.ts`. Services, agents, signals, and routers depend on the **port** (`LLMProvider`, `MetricProvider`, `Repository`) — never on a concrete vendor SDK (**8FA-ARCH-04**, **8FA-ARCH-02**). |
| **Server services** | Services receive collaborators via constructor / `AppContext` — never by `import { db } from ...` at module scope. Business logic does not import `mysql2`, `openai`, `undici`, or partner SDKs directly (**8FA-ARCH-04**, **8FA-NODE-04**). |
| **Background jobs / agents** | Schedulers and runtimes inject collaborators; the agent itself is testable without a cron tick or a real partner (**8FA-ARCH-02**, **8FA-NODE-05**). |
| **React component** | Components depend on hooks (TanStack Query, custom slice hooks), not on direct fetch calls or global singletons (**8FA-FE-04**). |

## Principle tensions

SOLID principles can conflict. When they do, use this hierarchy:

| Tension | Resolution |
|---------|-----------|
| **SRP vs DRY** | Prefer duplication over the wrong abstraction. Two focused modules with similar code are better than one module with two reasons to change. Extract only when the shared logic has a single, stable reason to exist. |
| **OCP vs YAGNI** | Do not build extension points for hypothetical future variation. Apply OCP when a second concrete case appears (the "second adapter" rule from **8FA-ARCH-02**), not before. One `if/else` is fine; a *pattern* of growing conditionals is the signal to refactor into a port. |
| **DIP vs simplicity** | Inject dependencies when the class has tests or multiple callers. For leaf-node utilities with one consumer and no tests, direct construction is acceptable — see **8FA-SA-01**. |
| **ISP vs practicality** | A small interface shared by two consumers is fine even if each consumer uses slightly different methods. Split only when the interface forces a consumer to implement methods it cannot meaningfully support. |
| **LSP vs performance** | Subclass / decorator optimizations (caching, batching) are acceptable as long as the observable contract (return types, error behavior, preconditions, latency promises) is preserved. |

When in doubt, prefer the simpler design and document the trade-off in the PR.

## When to cite this shard

Cite 8FA-SOLID-01 in the PR or completion report when any of these apply:

- PR introduces a new **port, base class, or shared interface** that other code will extend (always pair with **8FA-ARCH-02**).
- A service class has **more than three injected dependencies** (potential SRP violation — split or wrap).
- PR adds **mode flags, type-switching, or growing `if/else` chains** to an existing module (potential OCP violation — promote to a port + adapter family).
- A **subclass or adapter overrides** base behavior — verify LSP compliance against the documented port contract.
- PR creates a **new shared module, hook, or composable** consumed by multiple callers — verify ISP.
- Architecture reviews for **cross-stack or multi-module changes**.
- When a specific 8FA-* shard references "see 8FA-SOLID-01" for the broader design rationale.

## Anti-patterns this shard guards against

| Anti-pattern | Violates | Fix |
|-------------|----------|-----|
| God service / god router | S, I | Split by responsibility (slice → service → repo → adapter) |
| Flag-driven behavior (`if (slug === 'x')` cascades) | O | Promote to a port + adapter family per **8FA-ARCH-02** |
| Breaking port contract in an adapter | L | Honor the documented port contract (timing, error shape, idempotency promises) |
| "Kitchen sink" interfaces / exports | I | Narrow exports to what consumers use; split bloated ports |
| Inline instantiation of dependencies / module-level singletons | D | Composition root + constructor injection per **8FA-ARCH-04** |
| Over-abstraction (interfaces for one impl) | SA-01 | Only introduce a port when a second adapter (or a test mock + a real adapter) actually exists |

## Companions

- **8FA-SA-01** — simplicity audit (guard against over-applying SOLID).
- **8FA-ARCH-01** — vertical-slice modular monolith (the structural shape SOLID lives inside).
- **8FA-ARCH-02** — ports & adapters catalog (OCP / DIP made concrete).
- **8FA-ARCH-03** — file-size ceilings + suffix naming (ISP / SRP enforced mechanically).
- **8FA-ARCH-04** — composition root + `AppContext` DI (DIP enforced mechanically).
- **8FA-NODE-01** — Node.js / TypeScript module structure.
- **8FA-NODE-03** — domain errors + structured logging (LSP for thrown error types).
- **8FA-NODE-05** — testing strategy (mocks honor port contracts).
- **8FA-TRPC-01** — thin routers (SRP at the API surface).
- **8FA-DRIZZLE-01** — repo per aggregate (SRP for persistence).
- **8FA-FE-03** — React component composition (SRP / ISP at the client).
- **8FA-FE-04** — tRPC + TanStack Query hooks (DIP at the client).
- **8FA-FE-07** — frontend testing strategy (SOLID enables testability).
- **8FA-DATA-02** — MySQL schema design (OCP for additive migrations, ISP for narrow queries).
