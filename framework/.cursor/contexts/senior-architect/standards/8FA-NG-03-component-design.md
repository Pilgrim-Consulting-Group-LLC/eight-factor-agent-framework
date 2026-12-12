# 8FA-NG-03 — Component design (presentational vs container, OnPush, signal inputs)

**Stack:** Angular 17+ standalone components with signal-based reactivity
**Evidence:** `*.component.ts` files under `src/app/features/` and `src/app/shared/ui/`
**Enforcement:** `automated:eslint` (ChangeDetectionStrategy check) + `peer-review`

## Intent

Components are the unit of reuse. A clear split between **presentational** and **container** components, signal-first state, OnPush change detection, and content projection over flag-driven behavior makes Angular components testable and AI-rewritable.

## Rules

1. **Presentational vs container split.**
   - **Presentational components** live in `shared/ui/` or `features/{slice}/components/`. They take inputs, emit outputs, project content, and have **no service injections** beyond pure utilities. They are trivially testable in isolation.
   - **Container components** live in `features/{slice}/pages/` (route targets) or `features/{slice}/components/` when explicitly named `*-container.component.ts`. They inject services, orchestrate data flow, and pass plain values to presentational children.
   - A single file MUST NOT mix both responsibilities.
2. **`changeDetection: ChangeDetectionStrategy.OnPush` is the default.** Every new component is OnPush. Default change detection requires a paired comment explaining why.
3. **Signal-first state.**
   - Component inputs use `input()` / `input.required()` (signal inputs).
   - Component outputs use `output()` (typed event emitter).
   - Internal mutable state uses `signal<T>(initial)`.
   - Derived state uses `computed(() => …)`.
   - Side effects use `effect(() => …)` only when necessary; prefer `computed` for derivations.
4. **Two-way binding via model signals.** Use `model<T>()` for two-way bindings in form-like components. Do NOT manually emit `valueChange` from an `output()` paired with an `input()`.
5. **Templates use the new control flow** (`@if`, `@for`, `@switch`). `*ngIf`, `*ngFor`, `*ngSwitch` are forbidden in new code. `@for` MUST declare `track`.
6. **Inputs and outputs are typed and minimal.**
   - No `input<any>()`. Every input has a precise type.
   - Pass primitives / view-models, not full domain entities unless the entire entity is needed.
   - Boolean inputs default to `false`. Avoid trio inputs (`isLoading`, `isError`, `isSuccess`) — model state as a discriminated union (8FA-NG-08).
7. **Content projection over flag inputs for layout variation.** A reusable component takes `<ng-content>` slots, not a `[variant]="'with-header'"` flag. Use `[attr.data-variant]` only for purely visual / styling variation.
8. **Hard ceiling for inline templates: 100 lines.** Above that, move the template to a `*.component.html` file. Templates over 250 lines (in either form) are decomposed before merge.
9. **No methods called from templates** beyond pipes and signal getters. Convert method calls to `computed()` signals or pure pipes.
10. **No `setTimeout` / `setInterval` for change-detection workarounds.** If a component needs to react to data changes, model the source as a signal or observable. `setTimeout(() => this.cdr.detectChanges())` requires Architect sign-off.
11. **Lifecycle hooks are minimal.** Prefer constructor + `inject()` for setup. `ngOnChanges` is forbidden in new code — use `effect()` reading signal inputs instead. `ngOnDestroy` is replaced by `takeUntilDestroyed()` or `DestroyRef.onDestroy(() => …)`.
12. **No subscriptions in templates.** Prefer `toSignal(myObservable$)` to feed a signal into the template over `myObservable$ | async`.
13. **Component selectors are kebab-case with the project prefix.** `<app-order-row>`, never `<orderRow>` or `<OrderRow>`.

## Design guardrails

1. **Single Responsibility (S):** A component renders one concern. Data fetching, formatting, AND rendering in the same file = three reasons to change.
2. **Open/Closed (O):** Reusable primitives accept variants via inputs and content projection. Adding a new variant should not require modifying the component class beyond declaring a new input value.
3. **Liskov Substitution (L):** Components implementing the same input/output contract must behave consistently.
4. **Interface Segregation (I):** Inputs are minimal — pass only what the component uses.

## Verification

- `rg "ChangeDetectionStrategy\\.Default" src/app` flags every default CD component for review.
- `rg "\\*ngIf|\\*ngFor|\\*ngSwitch" src/app` returns 0 hits in new code.
- `rg "@Input\\(\\)|@Output\\(\\)" src/app` is decreasing toward 0 (signal-input migration).
- Template method-call lint rule from 8FA-NG-02 R12 catches calls mechanically.

## Companions

8FA-NG-01 (slice structure), 8FA-NG-05 (state), 8FA-NG-08 (loading/error states), 8FA-FE-03 (parallel React component design), 8FA-SOLID-01.

## Owner persona

Senior Engineer (component-level decisions) + Senior Architect (presentational vs container split when re-used cross-slice).
