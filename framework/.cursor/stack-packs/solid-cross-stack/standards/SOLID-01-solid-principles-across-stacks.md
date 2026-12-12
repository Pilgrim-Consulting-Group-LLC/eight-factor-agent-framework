# SOLID-01 — SOLID principles applied across web/service stacks

**Applies to:** all production code — backend services, frontend apps, serverless functions, batch/ETL jobs, data layer.
**Enforcement:** `peer-review` (architect) — mechanical detection of god classes / fat interfaces / inline DI is `automated:semgrep` when paired with the `solid-cross-stack/rules/` ruleset (optional).
**Tier alignment:** required content for `tier: standard` and `tier: enterprise` design-fitness gate; `tier: minimal` enforces only **SRP** and **DIP**.

## Intent

A single reference for how SOLID applies concretely across the most common web/service stacks an adopter is likely to use. This shard does not replace stack-specific standards — it connects the design intent that runs through all of them so an Architect can audit cross-stack consistency.

## The five principles and their cross-stack mappings

### S — Single Responsibility Principle

> A module should have one, and only one, reason to change.

| Stack family | What this means concretely |
|--------------|---------------------------|
| **Object-oriented backend** (PHP CodeIgniter / Laravel, Java Spring, .NET ASP.NET / ABP) | Controllers handle HTTP; application services handle business logic; repositories handle data access. A controller that builds queries, validates business rules, and sends emails has too many reasons to change. |
| **Async/event handlers** (Node.js, Python, Lambda, Cloud Functions) | One handler per event type. The handler is an adapter; business logic lives in a service module that can be unit-tested without the runtime. |
| **Module-style services** (Node.js / TypeScript, Python / FastAPI) | Each module owns one domain concept. Utility modules are pure functions with no side effects. |
| **Batch / ETL** (Spark, Glue, Airflow, Beam) | One job per ETL flow. Transformation logic in separate functions, not inline in the main script. |
| **Component-based frontend** (Vue / React / Angular / Svelte) | Components render one concern. Composables / hooks / stores encapsulate one behavior. Pages orchestrate. |
| **Data layer** (relational + columnar) | Each table owns one entity or event type. Do not overload tables with unrelated columns. |

### O — Open/Closed Principle

> Software entities should be open for extension, closed for modification.

| Stack family | What this means concretely |
|--------------|---------------------------|
| **Object-oriented backend** | New behavior arrives via new controller actions, new services, or strategy patterns — not by growing `if/else` chains in existing methods. New cross-cutting concerns are new middleware / filters / interceptors, not conditionals inside existing ones. |
| **Async/event handlers** | New event sources are new handlers, not branches in existing handlers. New cross-cutting concerns are new middleware modules, not inline additions to every handler. |
| **Module-style services** | New error types extend the hierarchy without modifying the error handler. New config values are added to the schema, not to consumers. |
| **Component-based frontend** | Components accept props and slots / children for customization rather than internal flags for every variation. |
| **Batch / ETL** | New data sources are new jobs, not mode flags in existing scripts. |
| **Data layer** | Schema changes are additive — new columns, new tables, new indexes. Do not remove columns or change types in-place; use migration patterns that keep deployed code compatible. |

### L — Liskov Substitution Principle

> Subtypes must be substitutable for their base types without altering correctness.

| Stack family | What this means concretely |
|--------------|---------------------------|
| **Object-oriented backend** | Controllers extending a base class must honor the contracts that base class establishes (middleware, auth, response format). Subclassed services must not weaken preconditions, strengthen postconditions, or throw unexpected exception types. |
| **Async/event handlers** | Event processor functions handling the same event type must produce consistent output shapes and error behavior. Mock SDK clients in tests must honor the same interface as real clients. |
| **Module-style services** | Service implementations sharing an interface must return the same shape, throw the same error types, and handle the same edge cases. Mock implementations in tests must honor these contracts. |
| **Component-based frontend** | Components sharing a prop interface must respond to the same props consistently — same rendering behavior, same emitted events. A drop-in replacement component must not break parent expectations. |
| **Data layer** | Materialized views and derived tables must honor the contract of the base table they replace in queries — same column names, compatible types, consistent NULL semantics. |

### I — Interface Segregation Principle

> Clients should not be forced to depend on interfaces they do not use.

| Stack family | What this means concretely |
|--------------|---------------------------|
| **Object-oriented backend** | Create interfaces only when there are multiple implementations. Do not create a 20-method interface for a class with one consumer. |
| **Async/event handlers** | Middleware interfaces are narrow and single-purpose — each middleware module handles one concern (auth, validation, logging). Handler contracts accept only the event fields they process. |
| **Module-style services** | Export only what consumers need from a module. |
| **Component-based frontend** | Props are minimal — pass only what the component uses. API service functions return only the data the consumer needs. |
| **Batch / ETL** | Shared utility modules expose focused functions, not monolithic transformation classes. |
| **Data layer** | Queries select only the columns they need — no `SELECT *` in production code. API-facing queries return narrow result sets scoped to the consumer. |

### D — Dependency Inversion Principle

> High-level modules should not depend on low-level modules. Both should depend on abstractions.

| Stack family | What this means concretely |
|--------------|---------------------------|
| **Object-oriented backend** | Services receive dependencies via constructor injection or the framework's DI container, not by instantiating them inline. Business logic does not depend on HTTP or database specifics directly. |
| **Async/event handlers** | SDK clients and config are initialized at module scope and passed to service functions. Business logic is testable without the runtime. |
| **Module-style services** | Services accept clients and config as parameters. The entry point wires dependencies. |
| **Component-based frontend** | Components depend on composables / hooks / stores, not on direct API calls or global singletons. |
| **Batch / ETL** | Transformation functions operate on framework-neutral data structures (DataFrames, dicts), not on the orchestration framework's specific constructs. Testable without the orchestrator. |

## Principle tensions

SOLID principles can conflict. When they do, use this hierarchy:

| Tension | Resolution |
|---------|-----------|
| **SRP vs DRY** | Prefer duplication over the wrong abstraction. Two focused modules with similar code are better than one module with two reasons to change. Extract only when the shared logic has a single, stable reason to exist. |
| **OCP vs YAGNI** | Do not build extension points for hypothetical future variation. Apply OCP when a second concrete case appears, not before. One `if/else` is fine; a pattern of growing conditionals is the signal to refactor. |
| **DIP vs simplicity** | Inject dependencies when the class has tests or multiple callers. For leaf-node utilities with one consumer and no tests, direct construction is acceptable — see the `simplicity-audit-pack`. |
| **ISP vs practicality** | A small interface shared by two consumers is fine even if each consumer uses slightly different methods. Split only when the interface forces a consumer to implement methods it cannot meaningfully support. |
| **LSP vs performance** | Subclass optimizations (caching, batching) are acceptable as long as the observable contract (return types, error behavior, preconditions) is preserved. |

When in doubt, prefer the simpler design and document the trade-off in the PR.

## When to cite this shard

Cite SOLID-01 in the PR or completion report when any of these apply:

- PR introduces a new **base class, shared interface, or abstract module** that other code will extend.
- A service class has **more than three injected dependencies** (potential SRP violation).
- PR adds **mode flags, type-switching, or growing `if/else` chains** to an existing module (potential OCP violation).
- A **subclass or implementation overrides** base behavior — verify LSP compliance.
- PR creates a **new shared module or composable** consumed by multiple callers — verify ISP.
- Architecture reviews for **cross-stack or multi-service changes**.
- When a specific stack-pack standard references "see SOLID-01" for the broader design rationale.

## Anti-patterns this shard guards against

| Anti-pattern | Violates | Fix |
|-------------|----------|-----|
| God class / god controller / god component | S, I | Split by responsibility |
| Flag-driven behavior (`if mode === 'x'`) | O | Strategy pattern or separate modules |
| Breaking base class contracts in subclass | L | Honor parent contracts; extend, don't override |
| "Kitchen sink" interfaces / exports | I | Narrow exports to what consumers use |
| Inline instantiation of dependencies | D | Constructor injection, factory functions, DI container |
| Over-abstraction (interfaces for one implementation) | (simplicity) | Only abstract when polymorphism is real — see `simplicity-audit-pack` |

## Pre-completion checklist

Adopters who declare `enforcement: peer-review` for this standard should embed the following checklist in their WU completion report (mirrors the `acceptance_ids[]` row pattern from the agnostic core's [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md)):

```markdown
## SOLID Fitness Checklist (cite SOLID-01)

- [ ] **SRP** — no class/module/component owns more than one reason to change. Cite the file(s) verified.
- [ ] **OCP** — no new `if/else` ladders or mode flags introduced; extension via new module / strategy / handler. Cite.
- [ ] **LSP** — any subclass / interface implementation honors its base contract (return shape, error behavior, preconditions). Cite.
- [ ] **ISP** — interfaces / exports / props are narrow — consumers depend only on what they use. Cite.
- [ ] **DIP** — dependencies injected, not inline-instantiated. Business logic testable without the runtime. Cite.

Tier: { minimal | standard | enterprise }
Evidence: { Architect review note id | Semgrep run path | Test file paths | "N/A — tier: minimal scope" }
```

For `tier: enterprise`, evidence MUST include either a passing Semgrep / NetArchTest / equivalent run, OR an explicit Architect sign-off recorded in the project register's `decisions[]`.

## Companions in the stack-packs library

- **`simplicity-audit-pack/`** — guard against over-applying SOLID (the simplicity counterweight).
- **`security-baseline-web/`** — many SOLID-D violations (inline secrets, inline HTTP) are also security violations.
- **`qa-baseline/`** — testability is the single best mechanical signal of SOLID compliance; QS-04 / QS-06 enforce coverage gates.

For stack-specific SOLID elaboration, see the matching stack pack (e.g. `dotnet-abp-aspnetzero/`, `nuxt-vue-ts/`, `python-fastapi/`).
