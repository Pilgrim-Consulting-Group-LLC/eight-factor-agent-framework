# 8FA-FE-08 — Routing and navigation (Wouter)

**Stack:** React 19 + Wouter (`src/client/`)
**Evidence:** `src/client/src/App.tsx`, `src/client/src/contexts/AdminClientContext.tsx`

**Status:** Active | **Version:** 1.1 | **Tags:** `react`, `wouter`, `routing`, `navigation`, `url-state`

## Intent

Define how all in-app navigation is structured using Wouter, how URL state is managed as first-class data, and how route guards enforce access control before rendering protected pages. Consistent patterns here prevent route drift (duplicate route tables, inconsistent guard behavior, URL-desync bugs).

## Rules

### Route table

1. **Single route table in `App.tsx`.** All `<Route>` + `<Switch>` definitions live in the `Router()` function in `src/client/src/App.tsx`. No scattered `<Route>` declarations inside slice components — routes are an app-level concern. The exception is a **nested sub-router** for a slice that owns an isolated route sub-tree (e.g. a wizard); if created, it is imported from `features/{slice}/routes/SliceRouter.tsx` and mounted as a single `<Route path="/slice/:rest*">` in the root router.
2. **Import only the page component from a route entry.** The `<Route>` binds a path to a page component. That component is responsible for its layout, data fetching, and guards — the route table itself never contains conditional rendering, data fetching, or business logic.
3. **`<Switch>` at the root router.** Always wrap top-level `<Route>` entries in a Wouter `<Switch>` so that only the first match renders. Failing to wrap causes multiple routes to render simultaneously.
4. **Catch-all 404 route.** The last entry in every `<Switch>` is `<Route component={NotFound} />` (no `path` prop) to catch unmatched URLs.

### Guards and access control

5. **Route guards are React components, not HOCs.** Implement as an inline guard wrapper:
   ```tsx
   function AdminGuard({ children }: { children: React.ReactNode }) {
     const { user, loading } = useAuth();
     if (loading) return null; // or a skeleton
     if (!hasAdminRole(user)) return <Redirect to="/dashboard/watchdog" />;
     return <>{children}</>;
   }
   ```
   `hasAdminRole` (and similar helpers) are defined once in `_core/auth/permissions.ts` (see 8FA-FE-10 R18). Do NOT inline `user?.role === '8fa_admin'` checks inside guard components.
6. **Guards return `null` (not a full page) while auth is loading.** A guard that renders an error page or redirects before `loading` is resolved creates flash-of-wrong-content.
7. **When 3+ consecutive routes share the same guard, group them** under a single nested `<Switch>` inside one `<GuardComponent>` block. Flat repetition of the same guard on 16+ individual routes harms scannability and is a single point of guard-logic drift.
8. **Unauthenticated redirect goes to `/login`.** Guards that detect a logged-out user redirect to `/login` with the current path preserved in `?redirect=`. The login page navigates back after successful auth.
9. **Permission checks in guards use the same role/permission keys as the server.** Do NOT invent client-only role strings. Guard logic is UX only — the server enforces access on every tRPC call.

### Navigation

10. **Navigate via `useLocation`.** Programmatic navigation uses the setter from Wouter's `useLocation()`:
    ```ts
    const [, navigate] = useLocation();
    navigate('/dashboard/watchdog');
    ```
    Do NOT use `window.location.href =` for in-app navigation — it triggers a full page reload and breaks the SPA shell.
11. **Route params via `useParams` — validate immediately.** Access dynamic path segments with `useParams<{ clientId: string }>()`. Numeric route params are parsed with a dedicated helper that returns `number | null`; the page renders a 404 or redirect when the result is null:
    ```ts
    // lib/parseRouteId.ts
    export function parseRouteId(raw: string | undefined): number | null {
      if (!raw) return null;
      const n = parseInt(raw, 10);
      return Number.isFinite(n) ? n : null;
    }
    ```
    Never pass `parseInt(params.id, 10)` directly to a tRPC hook — a malformed URL yields `NaN` and the query silently no-ops.
12. **Search params via `useSearch` — parse and validate with Zod.** Use Wouter's `useSearch()` (returns raw query string) then a Zod schema to coerce and validate:
    ```ts
    const searchParams = SearchParamsSchema.parse(
      Object.fromEntries(new URLSearchParams(useSearch())),
    );
    ```
    Do NOT reach into `window.location.search` directly inside a component, and do NOT pass raw search-param strings to tRPC hooks.

### URL state

13. **Persistent UI state belongs in the URL.** Filters, pagination, tabs, and selected items that a user should be able to bookmark or share go into search params — not into `useState`.
14. **Sync URL state with `window.history.replaceState`, not with a `<Redirect>`.** Silent URL state updates use `replaceState`. A full `<Redirect>` is for access-control redirects — not for URL cleanup.
15. **`localStorage` is a fallback, not a primary.** URL param always wins: URL → `localStorage` → default. Never derive navigation behavior from `localStorage` alone.

### Route metadata (optional pattern)

16. **If a route needs metadata (page title, allowed roles, breadcrumbs), it lives in `routes.config.ts`.** Map over it in `App.tsx`. Do not scatter metadata across page components. This is opt-in — use only when the route table has grown large enough that per-route metadata adds meaningful clarity.

## Design guardrails

1. **The route table is the map.** If you can't find a route in `App.tsx`, it doesn't officially exist.
2. **URL is public API.** Treat each route path as a stable external URL. Changing a path is a breaking change if it's been bookmarked or linked externally.
3. **Wouter is thin — keep it that way.** No custom router lifecycle. Route-level data pre-fetching uses TanStack Query's `prefetchQuery` in the page component's effect.

## Verification

- `rg "<Route" src/client/src` hits only `App.tsx` and slice sub-router files.
- Every `<Route>` in `App.tsx` that renders a restricted page is wrapped in a guard component.
- Guards return `null` while auth is loading.
- `rg "window\.location\.href\s*=" src/client/src` returns 0 hits.
- `rg "window\.location\.search" src/client/src` returns 0 hits inside React component bodies.
- `rg "parseInt.*useParams\|parseInt.*params\." src/client` returns 0 hits — all param parsing goes through `parseRouteId` or equivalent.

## Companions

8FA-FE-10 (auth + authorization UI), 8FA-FE-09 (URL state as part of client-side state model), 8FA-SEC-01 (auth), 8FA-SEC-02 (server-side authorization is the enforcement layer).

## Owner persona

Senior Architect (route table structure + guard discipline) + Senior Engineer (per-route guard usage + URL state sync).
