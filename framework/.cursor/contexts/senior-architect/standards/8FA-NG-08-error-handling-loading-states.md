# 8FA-NG-08 — Error handling, loading states, empty states, toasts

**Stack:** Angular signals + RxJS catchError + global ErrorHandler + a toast library (e.g. `ngx-sonner` or in-house)
**Evidence:** `core/services/logger.service.ts`, `core/error-handler.ts`, `shared/ui/skeleton/`, `shared/ui/empty-state/`
**Enforcement:** `automated:eslint` (console.* check) + `peer-review`

## Intent

The most visible difference between a "polished" and "broken" Angular app is how it handles in-flight, empty, and error states. Make these states first-class, named, and typed — not last-minute `*ngIf="isLoading"` afterthoughts.

## Rules

### Global error handler

1. **A custom `ErrorHandler` is provided at the app root.** It intercepts uncaught errors, logs them via `LoggerService`, sends them to the backend error-ingest endpoint, and shows a generic toast. It does NOT render error stack traces in production.
2. **Error boundaries via `@if` blocks.** Each page component wraps its main content in `@if (state(); as s)` and renders a typed error component when `s.status === 'error'`. The fallback shows a short human description + recovery action (Reload, Try again, Go home). Production builds NEVER render error stack traces — they render a generic message + reload button + a support reference ID derived from the correlation ID.
3. **Errors log to the backend.** The global `ErrorHandler` POSTs `{ message, stack, url, userId, correlationId }` to a server error-ingest endpoint.
4. **Async errors propagate through RxJS / signals.** Errors thrown inside an `effect()`, an HTTP call, or a `subscribe()` callback are caught and converted to the discriminated `AsyncState` union — never swallowed silently.

### Loading states

5. **Model every async operation with a loading indicator.** A page component that issues a query MUST render a loading state when the query is loading.
6. **Skeletons are component-co-located.** `OrderRowSkeleton` lives next to `OrderRow`; the parent renders it when loading. No anonymous `<div class="animate-pulse">` boxes inline in page files.
7. **Loading states have a slow-feedback mechanism.** Use a signal-based slow-query helper for queries that may take > 5 s to trigger a secondary "This is taking longer than usual…" message.
8. **Discriminated `AsyncState<T>` for local async operations.**
   ```ts
   type AsyncState<T> =
     | { status: 'idle' }
     | { status: 'loading' }
     | { status: 'success'; data: T }
     | { status: 'error'; error: ApiError };
   ```
   Four parallel booleans (`isLoading`, `isError`, `isSuccess`, `isIdle`) are forbidden.

### Empty states

9. **Distinguish empty from loading.** `data = []` after a completed query is an empty state — not a loading state. Render a dedicated named empty-state component with a message and, where applicable, a call-to-action.
10. **Empty-state components are self-contained.** Do not render `@if (data().length === 0) { <p>No results</p> }` inline. Use a named component (`<app-orders-empty-state>`) that carries `role="status"`.

### Toast notifications

11. **One toast library, one set of conventions.**
    - `toast.success('Order created')` — for completed actions.
    - `toast.error('Failed to create order', { description: error.message })` — for surfaced failures.
    - `toast.info(...)` — for non-action notices.
    - Loading toasts: `const id = toast.loading('Saving…'); … toast.success('Saved', { id });`
12. **Toasts are NOT how the app communicates persistent failures.** A persistent error (network down, auth lost) is rendered in the page UI as a banner or full error state.
13. **Error messages in toasts are user-facing strings, not technical errors.** The error interceptor (8FA-NG-04 R5) translates technical errors into human-readable messages before they surface to the toast.

### Logging

14. **`LoggerService` is the only logging surface.** It wraps `console.*` for dev and forwards to a backend / observability tool in production. Components and services NEVER call `console.*` directly outside this service. The logger emits structured fields: `{ level, message, timestamp, correlationId, ...context }`.

## Design guardrails

1. **Single Responsibility (S):** The error handler logs and shows a toast. It does NOT decide business behavior (retry, redirect to login). Slice-level logic decides those.
2. **Liskov (L):** All API errors derive from `ApiError`; downstream code can catch the base type and reliably access `code`, `message`, `correlationId`.

## Verification

- `rg "console\\.(log|info|warn|error)" src/app` — only `core/services/logger.service.ts` is allowed to match.
- `rg "isLoading|loading\\s*=\\s*true" src/app` — every match reviewed for migration to `AsyncState`.
- `rg "ErrorHandler" src/app/core` exists exactly once (the custom handler).

## Companions

8FA-NG-04 (API), 8FA-NG-05 (state), 8FA-NG-10 (a11y for status messages), 8FA-FE-11 (parallel React patterns), 8FA-OBS-01 (correlation IDs).

## Owner persona

Senior Engineer (per-slice loading/empty/error UX) + Senior Architect (global error handler, logger, toast contract).
