# 8FA-UX Governance (UX-21..UX-24)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These rules govern the **process** around screen authoring — routing, testing, reusables, and stub data. Where the previous shards govern what a screen looks like, these govern what is required to declare it done.

---

## 8FA-UX-21 — Routing & navigation registration

**Rule.** Every shippable screen MUST be registered in:

1. The application's **route configuration** (typed routes preferred over string-based).
2. The application's **navigation configuration** if the screen is user-discoverable.
3. The application's **breadcrumb registry** if the navigation has breadcrumbs.

**Forbidden.**
- A screen reachable only via direct URL with no nav entry, unless the screen is intentionally back-channel (admin-only, deep-link-only) AND the WU brief documents the omission.
- Hardcoded route paths in templates (`<a routerLink="/approvals/123">`). Use the typed route helper (e.g. `routes.approvals.detail(123)`).
- Routes that don't lazy-load the feature module/component when the project's other routes do.
- Orphan routes — routes that exist in `app.routes.ts` but reference a non-existent component.

**Permission-gated routes.** A route MUST be guarded by the active domain's permission guard if the underlying screen is permission-gated (per UX-02). Don't gate at the screen level only — that loads the bundle for users who can't see it.

**Rationale.** Untracked routes accumulate. Hardcoded paths break under refactors. Permission gates at the screen-only level waste bundle bytes and produce confusing back-button behavior for unauthorized users.

**Mechanical enforcement.** Lint rule: forbid string-literal `routerLink` attributes (must reference a typed helper or constant). Build-time check: every route's `loadComponent` resolves.

**Bindings.**
- `routes_path` — e.g. `src/app/app.routes.ts`.
- `nav_config_path` — e.g. `src/app/core/navigation/nav-config.ts`.
- `breadcrumb_registry_path` (optional) — e.g. `src/app/core/navigation/breadcrumbs.ts`.
- `route_helper_pattern` — e.g. typed route function exported from feature.
- `permission_guard` — e.g. `permissionGuard` factory.

**Verification.** Route exists, lazy-loads, has guard if needed, has nav entry if user-discoverable, has typed helper, no string-literal `routerLink` references it.

---

## 8FA-UX-22 — Test coverage per archetype

**Rule.** Every screen MUST ship with a spec file that covers, at minimum, the **four mandatory test cases** appropriate to its archetype.

**Mandatory cases (all archetypes):**

| # | Case | Archetype | Test asserts |
|---|---|---|---|
| 1 | **Happy path** | All | Component renders correctly given a valid data dependency |
| 2 | **Permission-denied** | All with permissions | Mutating elements are absent OR disabled when the permission predicate evaluates false |
| 3 | **Validation** | Form, Detail-with-edit | Submitting invalid form surfaces inline errors; valid form invokes the mutation |
| 4 | **Empty state** | List, Table, Dashboard | Component renders the empty state per UX-15 when data is empty |

**Archetype-specific additions:**

- **List / Table:** add **loading state** test and **error state** test (per UX-16).
- **Form:** add **dirty-then-cancel** test (form clears or confirms unsaved changes).
- **Detail:** add **not-found** test (screen handles 404 from the detail fetch).
- **Dashboard:** add **partial-data** test (some panels load, others fail).
- **Kanban:** add **move-with-permission-denied** test (drag from forbidden source produces no mutation).

**Forbidden.**
- A spec file that only tests "component compiles."
- Mock data that doesn't match the model interface.
- Tests that cover only the success path.
- Disabled tests committed without a tracking ticket reference.

**Rationale.** Four cases is the minimum that exercises the rule surface. Without the empty-state test, developers ship blank-screen empty states. Without the permission-denied test, gating regressions go unnoticed.

**Mechanical enforcement.** Custom rule: every screen component file has a sibling `.spec.ts` file. Test runner enforcement: spec file describes block names match the four-case template.

**Bindings.**
- `test_runner` — e.g. Vitest or Jasmine/Karma.
- `test_helpers_path` — domain-owned test helpers (e.g. `signalHarness`, `permissionMock`).
- `mock_factories_path` — domain-owned mock data factories.

**Verification.** Spec file exists and contains all four mandatory cases plus archetype-specific additions. Tests pass.

---

## 8FA-UX-23 — Reusable component extraction policy

**Rule.** A pattern is a candidate for extraction into a shared component when **all three** of the following are true:

1. The pattern has appeared in **three or more screens**, materially identical (not "same shape, different details" — actually identical except for data binding).
2. The pattern has a **stable interface** — the inputs and outputs have not changed in the last two sprints.
3. The pattern carries **non-trivial logic** — it is not a one-line wrapper around a primitive (don't extract `<sc-button>` that just wraps `<button>`).

**Process.**

- Extraction is a **separate WU**, not a side effect of the screen WU that prompted it.
- The WU is owned by the **Architect**, not the UI/UX persona.
- The extraction WU MUST be opened, reviewed, and merged BEFORE any screen migrates to the new component.
- Migrations to use the new component happen one screen at a time, each in its own PR.

**Forbidden.**
- Extracting a reusable in the same PR that authored the screen that motivated it (the abstraction is unproven on a single use).
- Extracting a reusable from the local LLM's output (the LLM has no project-level context).
- "Speculative" reusables — components built before three real use sites exist.
- Wrapping a primitive (`<button>`, `<input>`) in a domain component without behavioral additions.

**Rationale.** Premature extraction is the most expensive shape of code debt. Once a wrong abstraction is committed and three screens depend on it, the migration cost is permanent. Three independent occurrences with stable interfaces is the lower bound that demonstrates the abstraction is real.

**Mechanical enforcement.** None — this is governance. PR review enforces.

**Bindings.**
- `shared_components_path` — where extracted reusables live (e.g. `src/app/shared/`).

**Verification.** PR review confirms: any new shared component cites three pre-existing identical use sites; the use sites' migrations are not in the same PR.

---

## 8FA-UX-24 — Stub / fixture data wiring

**Rule.** Every screen with a backend dependency MUST work against a **stub service** in development AND against the real service in production. The selection MUST be driven by an environment flag, not by code branching at call sites.

**Required structure.**

- A **service interface** (typed) — what the screen consumes.
- A **stub implementation** — synchronous or near-synchronous, deterministic data, lives in a `stubs/` folder or equivalent per the active domain.
- A **real implementation** — the production service.
- A **provider configuration** that selects one or the other at bootstrap based on the environment flag.

**Forbidden.**
- `if (environment.dev) { return stubData; } else { return http.get(...); }` at the call site.
- Stub data inlined in component files.
- Real services that hit production endpoints during local development without a dev-mode override.
- Stub services that don't match the production service's interface (signature drift).

**Stub data quality.**

- Stubs MUST cover the **success, empty, and error** cases. The screen MUST be able to enter each via a stub-only flag (typically a query parameter or stub-service method).
- Stub data MUST be realistic — names, dates, IDs, and edge cases that resemble real-world data. "Foo bar baz" placeholder data hides whitespace and overflow bugs.
- Stub data MUST NOT contain real user data exported from production.

**Rationale.** Stubs are the only way to develop screens reliably without backend coupling. They are also the only way to demo edge cases consistently. Inline branching at call sites turns stubs into a permanent landmine.

**Mechanical enforcement.** Lint rule: forbid `environment.dev` (or equivalent) in component files — environment branching belongs in providers, not in screens. Custom rule: every service interface has both `*.stub.ts` and `*.real.ts` (or equivalent) implementations.

**Bindings.**
- `stub_provider_path` — e.g. `src/app/core/stubs/providers.ts`.
- `environment_flag_name` — e.g. `useStubs`.
- `services_root` — e.g. `src/app/core/services/`.

**Verification.** The screen runs against stubs locally with no environment-specific code in the component. Toggling the environment flag swaps to the real service without code changes.
