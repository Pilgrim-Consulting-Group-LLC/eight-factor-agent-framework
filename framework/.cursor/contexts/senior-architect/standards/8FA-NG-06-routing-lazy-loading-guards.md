# 8FA-NG-06 — Routing, lazy loading, route guards

**Stack:** Angular Router with standalone components, functional guards, functional resolvers
**Evidence:** `app.routes.ts`, `features/{slice}/{slice}.routes.ts`, `core/guards/`
**Enforcement:** `automated:eslint` (class-based guard check) + `peer-review`

## Intent

The router is both the navigation backbone and the application's lazy-loading boundary. A clear routing layout drives bundle size, code-split fidelity, and authorization clarity.

## Rules

1. **Top-level `app.routes.ts` only lazy-loads slices.** No page components are imported eagerly into `app.routes.ts`.
   ```ts
   export const APP_ROUTES: Routes = [
     {
       path: 'orders',
       canMatch: [authGuard],
       loadChildren: () =>
         import('@features/orders/orders.routes').then(m => m.ORDERS_ROUTES),
     },
   ];
   ```
2. **Each slice exports a `Routes` constant from `{slice}.routes.ts`.** The constant uses `loadComponent` (or eager `component`) for each page within the slice.
3. **Functional guards only.** `CanActivateFn`, `CanMatchFn`, `CanDeactivateFn`, `CanActivateChildFn` are functions injected via `inject()`. Class-based `CanActivate` is forbidden in new code.
4. **`canMatch` over `canActivate` for auth.** `canMatch` runs before the route matches, preventing the chunk from loading at all when the user is unauthenticated. Use `canActivate` only for per-navigation checks within an already-loaded slice.
5. **Resolvers are used sparingly.** Resolvers block navigation until data is ready. Prefer rendering the page with a loading state (8FA-NG-08) and fetching data inside the page component. Use a resolver only when a route's data is needed for the URL itself (e.g. resolving a slug to an ID for a 404 redirect).
6. **Route data is typed.** When passing `data: { roles: ['admin'] }` to a route, define a `RouteData` interface and assert against it in the guard. No untyped `route.data['roles']` access.
7. **Query params and route params are read via `input()` from `withComponentInputBinding()`.** Configure `provideRouter(routes, withComponentInputBinding())` and read params as signal inputs:
   ```ts
   readonly id = input.required<string>(); // matches `:id` in route
   readonly q = input<string>('');          // matches `?q=`
   ```
   `ActivatedRoute.snapshot.params['id']` is forbidden in new code.
8. **Route titles are declarative.** Use the `title` route property + `TitleStrategy`. Never set `document.title` manually from a component.
9. **Navigation is via `Router.navigate` or `routerLink`** — never via `window.location`.
10. **Scroll restoration and same-URL reload are configured globally.**
    ```ts
    provideRouter(
      routes,
      withInMemoryScrolling({ scrollPositionRestoration: 'enabled', anchorScrolling: 'enabled' }),
      withRouterConfig({ onSameUrlNavigation: 'reload' }),
    )
    ```
11. **Route preloading is opt-in per route.** Default is no preloading. For frequently-visited routes, use a custom `PreloadingStrategy` that preloads after idle.
12. **Auth and role guards are composable.** `authGuard` (logged in?) and `roleGuard(['admin'])` (has role?) are separate functions that compose via `canMatch: [authGuard, roleGuard(['admin'])]`. Don't bundle auth + role logic into a single mega-guard.
13. **404 and error routes are explicit.**
    ```ts
    { path: '**', loadComponent: () => import('@features/errors/not-found.page').then(m => m.NotFoundPage) }
    ```
    A wildcard route is mandatory.

## Design guardrails

1. **Single Responsibility (S):** Each guard does one thing; each resolver resolves one piece of data.
2. **Open/Closed (O):** New roles or new auth strategies are new guard functions, not branches inside an existing guard.

## Verification

- `rg "loadComponent|loadChildren" src/app/app.routes.ts` — every non-trivial route uses a `load*` form.
- `rg "ActivatedRoute" src/app/features/**/*.page.ts` — every match reviewed for migration to `withComponentInputBinding()`.
- `rg "@Injectable.*CanActivate" src/app` returns 0 hits in new code.
- A wildcard 404 route is present.

## Companions

8FA-NG-01 (slice structure), 8FA-NG-04 (auth interceptor), 8FA-NG-08 (loading + error states), 8FA-FE-08 (parallel React routing), **8FA-NG-13 (deep-link routing — URL-first navigation, tab-as-route, `?action=` dialog pattern).**

## Owner persona

Senior Architect (top-level routing topology + lazy-loading boundaries) + Senior Engineer (within-slice route definitions).
