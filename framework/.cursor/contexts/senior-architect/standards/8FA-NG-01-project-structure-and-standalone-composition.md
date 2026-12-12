# 8FA-NG-01 — Project structure and standalone-first composition

**Stack:** Angular 17+ standalone components, Angular CLI workspace, TypeScript 5.x
**Evidence:** `angular.json`, `src/app/`, `tsconfig.json`, `tsconfig.app.json`
**Enforcement:** `peer-review` + `automated:eslint` (selector prefix, no-NgModule checks)

## Intent

Standardize how an Angular app is organized so navigation, build, lazy loading, and testing stay predictable as the SPA grows. Angular work mirrors the modular-monolith vertical-slice approach used on the server (8FA-ARCH-01): each user-facing slice is self-contained, with cross-slice access going through shared primitives or a public surface index — never deep relative imports into another slice.

## Rules

1. **Standalone components are the default.** All new components, directives, and pipes are `standalone: true`. `NgModule` is forbidden in new code; legacy modules are tracked as a refactor target. The `bootstrapApplication()` API is the only entry point — no `NgModule` bootstrapping.
2. **Vertical-slice layout under `src/app/`.**
   ```
   src/app/
     core/                  — app-level providers, interceptors, guards, base infra
       providers.ts         — provideHttpClient, provideRouter, provideAnimations, app-wide DI
       interceptors/        — auth, error, correlation-id
       guards/              — auth guard, role guard
       services/            — cross-slice singletons (logger, theme, feature flags)
     shared/                — domain-agnostic UI primitives + utilities (no business logic)
       ui/                  — buttons, dialogs, form-field wrappers, icons
       directives/          — cross-slice attribute directives
       pipes/               — cross-slice pure pipes
       util/                — pure helper functions (no Angular runtime)
     features/{slice}/      — vertical slice owning its routes, components, services, types
       pages/               — route-target components
       components/          — slice-internal presentational components
       services/            — slice-scoped data-access and orchestration services
       guards/              — slice-specific route guards (rare)
       models/              — types, DTOs, view-models, discriminated unions
       {slice}.routes.ts    — slice routes (consumed by app routes via lazy loading)
       index.ts             — slice public surface (what other slices may import)
     app.config.ts          — application-wide DI configuration
     app.routes.ts          — top-level route table (lazy-loads each slice)
     app.component.ts       — root shell only (header, router-outlet, toast host)
   ```
3. **Slice imports go through `features/{slice}/index.ts`.** Importing `features/orders/components/OrderRow` from `features/customers/` is forbidden. If you need it, promote it to `shared/` or expose it via the slice's `index.ts`.
4. **Path aliases.** Configure `@app/*`, `@core/*`, `@shared/*`, `@features/*` in `tsconfig.json` `paths`. Never use `../../../` chains beyond two levels.
5. **No default exports.** Always use named exports. Default exports break IDE refactors and AI rename operations across files.
6. **File name matches the symbol it exports.** `order-row.component.ts` exports `OrderRow`; file names are kebab-case. The component selector MUST use the project's chosen prefix (e.g. `app-`) enforced by ESLint (8FA-NG-02).
7. **Suffix-driven naming.**
   - `*.component.ts` — components
   - `*.service.ts` — Injectable services
   - `*.directive.ts` — directives
   - `*.pipe.ts` — pipes
   - `*.guard.ts` — route guards (functional `CanActivateFn`)
   - `*.resolver.ts` — route resolvers
   - `*.interceptor.ts` — HTTP interceptors (functional `HttpInterceptorFn`)
   - `*.model.ts` — DTOs and domain types
   - `*.store.ts` — signal stores or component stores
   - `*.spec.ts` — Jest / Karma tests, co-located with source
   - `*.e2e.ts` — Playwright / Cypress, in a separate `e2e/` tree
8. **Routes live in the slice that owns them.** Each slice exports a `Routes` array via `{slice}.routes.ts`. The top-level `app.routes.ts` lazy-loads slices via `loadChildren: () => import('./features/orders/orders.routes').then(m => m.ORDERS_ROUTES)`. No slice routes are inlined in `app.routes.ts`.
9. **No barrel re-exports of internals.** `features/{slice}/index.ts` re-exports only what other slices may consume — typically the slice's models, public services, and ROUTES constant.
10. **Hard file-size ceiling: 300 LOC soft / 400 LOC hard for components, 500 LOC hard for services.** Files over the hard limit MUST be decomposed before merge. Component template + class together count toward the limit when inline.
11. **Co-located internal components extracted at ~40 LOC.** If a sub-template is duplicated or exceeds ~40 lines and is used by exactly one parent, extract it to a sibling file in the same slice folder.
12. **Functional APIs over class-based APIs.** Use `inject()` over constructor injection for services consumed inside services. Use functional guards (`CanActivateFn`), functional resolvers, and functional interceptors — class-based equivalents are deprecated patterns.

## Design guardrails

1. **Single Responsibility (S):** A slice owns its UI, data access, and types. A component that fetches data, formats currency, and renders a table has three reasons to change — split it.
2. **Dependency Inversion (D):** Components receive data via inputs, signals, or injected services; they don't read global module-level state directly.
3. **Open/Closed (O):** Reusable primitives in `shared/ui/` accept configuration via inputs and content projection (`<ng-content>`), never via deep prop branches or internal feature flags.
4. **Interface Segregation (I):** Slice public surfaces export only what consumers need.

## Verification

- `ng build` succeeds with `strict: true` in `tsconfig.json`.
- `rg "from ['\"]@features/[^/]+/(components|services|pages)/" src/app/features` returns 0 hits (cross-slice deep import check).
- `find src/app -name '*.component.ts' | xargs wc -l | awk '$1 > 400' | grep -v total` returns 0 hits.
- Every page component is mounted from a `*.routes.ts` file.
- `rg "@NgModule" src/app` returns 0 hits in new code.
- ESLint rule `@angular-eslint/component-class-suffix` and `@angular-eslint/directive-class-suffix` enforced.

## Companions

8FA-NG-02 (quality gates), 8FA-NG-06 (routing), 8FA-NG-11 (naming), 8FA-NG-12 (AI-friendliness), 8FA-ARCH-01 (vertical slices), 8FA-ARCH-03 (file-size ceilings).

## Owner persona

Senior Architect (cross-slice boundaries) + Senior Engineer (within-slice layout).
