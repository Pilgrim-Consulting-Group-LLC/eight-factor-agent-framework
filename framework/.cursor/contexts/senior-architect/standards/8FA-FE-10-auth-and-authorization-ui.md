# 8FA-FE-10 — Authentication and authorization UI

**Stack:** React 19 + Wouter + tRPC v11 (`src/client/`)
**Evidence:** `src/client/src/_core/hooks/useAuth.ts`, `src/client/src/App.tsx`, `src/client/src/contexts/AdminClientContext.tsx`

**Status:** Active | **Version:** 1.1 | **Tags:** `react`, `auth`, `authorization`, `guards`, `roles`

## Intent

Define the single, predictable way the React SPA handles authentication state, protected routes, role-based UI visibility, and the redirect lifecycle. Client-side auth is **UX enforcement only** — every tRPC procedure enforces access on the server (8FA-SEC-01, 8FA-SEC-02). The client's job is to give users a clear, consistent experience while trusting the server to be the actual security layer.

## Rules

### The `useAuth` hook

1. **`useAuth` is the sole interface to auth state.** All auth reads — current user, loading flag, error, `isAuthenticated` — come from `useAuth()`. Do NOT access `trpc.auth.me.useQuery` directly in a component; go through the hook.
2. **`useAuth` returns a stable, typed surface.** The contract is:
   ```ts
   {
     user: AuthUser | null;
     loading: boolean;
     isAuthenticated: boolean;
     error: unknown | null;
     logout: () => Promise<void>;
     refresh: () => void;
   }
   ```
   If the shape needs to change, update the hook and all callsites — do not add ad-hoc properties at individual callsites.
3. **`useAuth` may be called in multiple components when needed.** Because `useAuth` wraps a TanStack Query hook, calling it in multiple sibling components is safe (the query is deduplicated). For deeply-nested trees where many components need the user, pass `user` as a prop from the page component down or expose a dedicated context.
4. **`loading` must gate renders that depend on `user`.** Any component or guard that branches on `user` must also branch on `loading`:
   ```tsx
   if (loading) return null;             // or a skeleton
   if (!user) return <Redirect to="/login" />;
   ```
   Rendering based on `user` before `loading` is resolved causes a flash-of-wrong-content.

### Route guards

5. **Auth guard components are the only mechanism for protecting routes.** Use inline React components (not HOCs, not decorator functions) named `XxxGuard`. Guards use the permission helpers from R18 — not inline role string comparisons.
6. **One guard per access tier.** Current tiers: unauthenticated (any logged-in user), `admin` (8fa_admin / client_admin routes), `superAdmin` (super-admin routes). Parameterize or compose existing guards rather than writing a new one for each route.
7. **Guards never call `window.location.href`.** Guards redirect with Wouter's `<Redirect>`. The `redirectOnUnauthenticated` option in `useAuth` that does use `window.location.href` is a deliberate cold-start fallback — do not replicate that pattern in new guard components. Migrate `useAuth`'s own fallback to Wouter `navigate` once auth-loading races are eliminated.
8. **Unauthenticated redirects preserve the intended destination.** When a guard sends an unauthenticated user to `/login`, it includes `?redirect=/the-original-path` so the login page can navigate back after successful auth.

### Permission-check helpers

9. **Role checks use centralized helpers.** All permission predicates are defined once in `_core/auth/permissions.ts` and consumed everywhere:
   ```ts
   // _core/auth/permissions.ts
   export const hasAdminRole = (user: AuthUser | null): boolean =>
     user?.role === '8fa_admin' || user?.role === 'client_admin';
   export const hasSuperAdmin = (user: AuthUser | null): boolean =>
     user?.role === '8fa_admin';
   export const canManageAgency = (user: AuthUser | null): boolean =>
     hasSuperAdmin(user);
   ```
   Scattered `user?.role === '8fa_admin'` inline comparisons are forbidden in component bodies.
10. **Capability-gated UI hides but does not protect.** Hiding a button because `!hasAdminRole(user)` is a UX convenience. The tRPC procedure still enforces `requireAdmin()` middleware.
11. **Use conditional rendering, not `display: none`.** A hidden UI element that remains in the DOM leaks information. Use `{hasAdminRole(user) && <AdminPanel />}`.
12. **Don't check permissions deep in a component tree.** Permission checks belong at the route guard level or at the immediate component that renders the restricted element.

### Session-expiry UX

13. **On 401 from any tRPC procedure, invalidate auth and redirect.** The global error handler in `main.tsx` listens for `TRPCClientError` with `data.httpStatus === 401`, invalidates `auth.me`, clears UI caches that contain user data, and navigates to `/login?redirect=<current-path>`. Mutations do not retry on 401.

### Logout

14. **Logout goes through `useAuth().logout`.** The `logout` function handles the mutation, clears the TanStack Query cache for `auth.me`, and handles errors gracefully. Do not call `trpc.auth.logout.useMutation` directly from UI components.
15. **After logout, redirect to `/login`.** The logout flow ends at `/login`. Avoid redirecting to a page that requires auth — TanStack Query may briefly serve a stale user from cache.

### What the client must never do

16. **Never trust client-side auth as a security boundary.** `user.role` in the React app is informational. Any action that modifies data requires a server-side authorization check. A user who manipulates local state cannot bypass tRPC middleware.
17. **No auth tokens in `localStorage`, component state, or context.** Session management is handled by httpOnly cookies set by the server. The React app never sees or handles raw tokens. See 8FA-SEC-01, 8FA-SEC-08.
18. **`useAuth` MUST NOT write user data, role, or any session info to `localStorage`.** The legacy `manus-runtime-user-info` localStorage key is a refactor target — remove it as part of the auth slice migration. Do not add new instances of writing user data to `localStorage`. See 8FA-SEC-04.

## BAD / GOOD

| BAD | GOOD |
|-----|------|
| `if (user?.role === 'admin')` as the only check before a destructive action | Server middleware + client hiding |
| Guard renders a redirect before `loading` resolves | `if (loading) return null` before any redirect |
| New role string `"superuser"` invented client-side | Consume role strings from `user` object via permission helpers |
| `window.location.href = '/login'` in a guard | `<Redirect to="/login?redirect=..." />` from Wouter |
| Calling `trpc.auth.me.useQuery` directly in a component | `const { user } = useAuth()` |
| `user?.role === '8fa_admin'` inline in a guard | `hasAdminRole(user)` from `_core/auth/permissions.ts` |

## Verification

- `rg "trpc\.auth\.me\.useQuery" src/client` returns only `useAuth.ts`.
- `rg "window\.location\.href.*login" src/client` returns only `useAuth.ts` (no new callsites).
- Every `<Route>` in `App.tsx` that restricts access is wrapped in a guard component.
- Guards branch on `loading` before branching on `user`: reviewer checks each guard file.
- `rg "localStorage.*token\|localStorage.*auth\|localStorage.*jwt" src/client` returns 0 hits.
- `rg "role\s*===\s*['\"]8fa_admin\|role\s*!==\s*['\"]8fa_admin" src/client` returns 0 hits in component bodies (only `_core/auth/permissions.ts` is allowed to compare role strings).

## Companions

8FA-FE-08 (routing + guard placement), 8FA-FE-09 (auth context + state model), 8FA-SEC-01 (auth), 8FA-SEC-02 (authorization + server enforcement), 8FA-SEC-04 (PII in storage), 8FA-SEC-08 (tokens/secrets).

## Owner persona

Senior Architect (guard patterns + permission model) + Security Manager (any auth change triggers security review per 8FA-SEC-01) + Senior Engineer (per-route guard wiring).
