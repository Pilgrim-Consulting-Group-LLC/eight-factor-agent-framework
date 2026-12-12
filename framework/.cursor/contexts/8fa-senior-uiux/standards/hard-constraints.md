# 8FA-UX Hard Constraints (UX-01..UX-04)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These are the **bright-line constraints** for every CRUD screen. There is no judgment involved in these rules. If any of them are violated, the screen does not ship.

A constraint is "hard" when:

1. The cost of violation compounds (every future screen inherits the deviation).
2. The rule can be stated as a bright line, with no gray area.
3. The rule is mechanically checkable, or can be checked via a single visual inspection.

Hard constraints are deliberately small in number. Rules that require judgment live in subsequent shards (layout, forms, governance) — those are not "hard" and are not enforced as bright lines.

---

## 8FA-UX-01 — Component primitive contract

**Rule.** Every screen-level and shared component MUST be:

- A **standalone** component (no NgModule wrapping).
- Configured with **`ChangeDetectionStrategy.OnPush`**.
- Reactive via **signals** for component state. Component state derived from other state MUST use `computed()`. Lifecycle-bound side effects MUST use `effect()` only when no declarative pattern fits.

**Forbidden.** `ChangeDetectionStrategy.Default`. NgModule registration. Side-effectful `ngOnInit` for data loading (use a route resolver or signal-bound observable). `BehaviorSubject` for component-local state when a signal would suffice.

**Rationale.** OnPush + signals is the only combination that makes performance characteristics knowable at review time. Once any component drops to default change detection, every parent component's perf becomes unverifiable.

**Mechanical enforcement.** Lint rule: `@angular-eslint/prefer-standalone` (warn → error). Custom rule for OnPush requirement (see `lint-stubs/8fa-ux-01-onpush-required.md`). Forbidden-import check for NgModule on screen components.

**Bindings (resolved by domain overlay).**
- `<framework>` — Angular major version baseline (e.g. Angular 19).
- `<signal-import-path>` — typically `@angular/core`.

**Verification.** Reviewer confirms component decorator includes `standalone: true` (or relies on Angular 19+ default standalone) AND `changeDetection: ChangeDetectionStrategy.OnPush`. State is implemented via `signal()`, `computed()`, and `effect()`.

---

## 8FA-UX-02 — Permission gating predicate

**Rule.** Every interactive element that **(a)** initiates a mutation, **(b)** displays tenant-scoped data, or **(c)** exposes PII MUST be guarded by the **domain permission predicate**.

The permission predicate is supplied by the active domain overlay's `BINDINGS.md` under `permission_predicate`. The persona MUST NOT invent or hardcode a predicate.

The permission **string** passed to the predicate MUST come from the **permission registry** (owned by Senior Security). String literals are forbidden.

**Definitions (bright lines).**

- **Mutation** = any HTTP call with method other than GET, OR any state change that will be persisted server-side, OR any local optimistic update of tenant data.
- **Tenant-scoped data** = any data whose visibility is scoped to a specific tenant, organization, studio, account, or user identity. Cross-tenant administrative views are also tenant-scoped (just with a wider scope).
- **PII** = any field defined as PII in the security domain's data classification map. If the field is not in the map, treat it as PII until classified.

**Forbidden.** String-literal permission strings in templates. Permission predicates wrapped around purely cosmetic elements (this dilutes the contract). Custom inline `*ngIf="user.role === 'admin'"` checks.

**Rationale.** The permission predicate is the only audit-friendly enforcement point. String literals defeat refactoring; inline role checks defeat audit; ungated mutating elements defeat the threat model.

**Mechanical enforcement.** Semgrep rule: forbid string literal in the permission directive's first argument (must reference an enum/registry export). Lint rule: detect `(click)` handlers that call methods named `*Save*`, `*Submit*`, `*Delete*`, `*Approve*`, `*Reject*`, `*Update*`, `*Create*`, `*Move*`, `*Archive*` and require an ancestor with the permission predicate.

**Bindings.**
- `permission_predicate` — e.g. `*scHasPermission` (Studio Commander).
- `permission_registry_path` — e.g. `src/app/core/auth/permissions.ts`.
- `permission_registry_symbol` — e.g. `PERMISSIONS`.

**Verification.** Reviewer confirms every action button, mutating form submit, table row action, and PII-exposing field has a predicate ancestor or direct attachment, AND every permission string traces to a registry export.

---

## 8FA-UX-03 — Reactive forms only

**Rule.** All form-bearing screens MUST use `ReactiveFormsModule` with `FormBuilder`. Template-driven forms (`ngModel`, `FormsModule`) are forbidden in screen code.

**Forbidden.**
- `[(ngModel)]` two-way binding.
- `FormsModule` import in any screen or shared component module.
- `ngForm` in templates.

**Allowed exception.** Filter inputs and search boxes that are **not** persisted MAY use a single signal + `[ngModel]` (one-way) IF the binding does not produce server-side state. This exception MUST be documented inline (`// 8FA-UX-03 exception: ephemeral filter`).

**Rationale.** Reactive forms are testable in isolation, support typed value access, and produce predictable validation lifecycles. Template-driven forms produce hidden state and resist unit testing.

**Mechanical enforcement.** Forbidden-import rule for `FormsModule` in screen files. Semgrep rule for `[(ngModel)]` in any non-exempted file.

**Bindings.**
- `form_builder_import` — typically `@angular/forms`.
- `form_typed_helper` (optional) — e.g. project-specific typed-form factory if one exists.

**Verification.** All form construction goes through `fb.group({...})` or `fb.nonNullable.group({...})` with explicit types. No `[(ngModel)]` outside the documented filter exception.

---

## 8FA-UX-04 — Tokens-only styling

**Rule.** All visual values in screen SCSS files MUST resolve to a **design token** from the active domain overlay's token map.

The following are forbidden in screen `.scss` files:

- Literal hex (`#1a73e8`), rgb, hsl, or named color values.
- Literal pixel, rem, em, or % values for spacing, font size, border radius, shadow blur, or border width — outside the spacing scale.
- Literal font-family declarations.
- Tailwind utility classes (the project uses tokens, not utilities).
- New `:root` CSS custom property declarations (only the central token file declares variables).
- New global SCSS variables.

**Allowed.**
- Token references via CSS custom properties (`var(--<token>)`).
- Token references via SCSS imports of the central token file.
- Layout primitives that don't carry visual weight (`display: flex`, `position: relative`, etc.).
- `0` and `100%` and `auto` (these are not visual values; they are layout primitives).

**Rationale.** Tokens are the only mechanism for ensuring that a theme change, a brand refresh, or a dark-mode flip propagates without a screen-by-screen sweep. Every literal value is a future migration cost.

**Mechanical enforcement.** Semgrep rule: forbid hex/rgb/hsl in `.scss` and inline styles. Stylelint rule: forbid `font-family` declarations outside the token file. Custom rule: forbid `:root { --` declarations outside the token file.

**Bindings.**
- `tokens_path` — e.g. `src/styles/_tokens.scss` (Studio Commander).
- `tokens_prefix` — e.g. `--sc-` (Studio Commander).
- `theme_overrides_path` — e.g. `src/styles/_shell-prime-overrides.scss`.

**Verification.** A screen's `.scss` file produces no Stylelint errors under the `8fa-ux-04-tokens-only` ruleset. Reviewer can grep the file for `#`, `rgb`, `hsl`, `font-family` and find zero matches outside imports.
