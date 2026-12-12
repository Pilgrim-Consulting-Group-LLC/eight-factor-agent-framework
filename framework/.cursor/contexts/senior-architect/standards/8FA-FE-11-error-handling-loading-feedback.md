# 8FA-FE-11 — Error handling, loading states, and user feedback

**Stack:** React 19 + TanStack Query 5 + tRPC v11 + `sonner` (Toaster) (`src/client/`)
**Evidence:** `src/client/src/components/ErrorBoundary.tsx`, `src/client/src/App.tsx`

**Status:** Active | **Version:** 1.1 | **Tags:** `react`, `errors`, `loading`, `feedback`, `toast`, `error-boundary`

## Intent

Define how the SPA communicates failures, loading progress, and empty outcomes to users in a consistent, accessible way. A clear feedback contract prevents the two most common failure modes: (1) silent errors that leave the user staring at a blank or stale UI, and (2) every developer inventing their own error display pattern.

## Rules

### Error boundaries

1. **One app-level error boundary at the root.** `<ErrorBoundary>` wraps the entire app tree in `App.tsx`. This catches unexpected render-phase exceptions and displays a human-readable fallback with a reload button.
2. **Slice-level error boundaries for contained failures.** Any route or feature that can fail independently wraps its content in a local `<ErrorBoundary>` so that failure in one panel does not tear down the entire page.
3. **Error boundary fallback must be actionable.** Include: a short human description of what failed, and a clear recovery action (Reload, Try again, Go home). Production builds (`import.meta.env.PROD`) MUST NOT render error stack traces, error message strings, or component-stack info. They render a generic message + reload button + a support reference ID. Dev builds may render the stack trace.
4. **Error boundaries log to the backend.** `componentDidCatch` POSTs `{ message, componentStack, url, userId }` to the server's error-ingest tRPC procedure. Failures to log are themselves swallowed. Production stack traces must NOT be embedded in the rendered UI (R3), but they MUST be sent to the server for diagnosis.
5. **Error boundaries do not catch async errors.** Errors thrown inside `useEffect`, event handlers, or `useMutation` callbacks are not caught by error boundaries — handle them explicitly (see Rules 9–13 below).

### Loading states

6. **Model every async operation with a loading indicator.** A component that calls `useQuery` or `useMutation` MUST render a loading state when `isLoading` / `isPending` is true. An empty content area while data loads is not acceptable.
7. **Skeletons are component-co-located.** `OrderRow.skeleton.tsx` lives next to `OrderRow.tsx`; the parent renders it when `isLoading`. No anonymous `<div className="animate-pulse">` boxes inline in page files.
8. **Loading states have a timeout feedback mechanism.** Use the `useSlowQuery` hook when a query may take > 5s:
   ```ts
   // lib/useSlowQuery.ts
   export function useSlowQuery(query: { isLoading: boolean }, { thresholdMs = 5000 } = {}) {
     const [isSlow, setIsSlow] = useState(false);
     useEffect(() => {
       if (!query.isLoading) { setIsSlow(false); return; }
       const t = setTimeout(() => setIsSlow(true), thresholdMs);
       return () => clearTimeout(t);
     }, [query.isLoading, thresholdMs]);
     return { isSlow };
   }
   ```
   The `isSlow` flag triggers a secondary "This is taking longer than usual…" message.
9. **Discriminated state shape for async operations.** For local async operations (forms, mutations, multi-step flows), model the state as a discriminated union:
   ```ts
   type AsyncState<T> =
     | { status: 'idle' }
     | { status: 'loading' }
     | { status: 'success'; data: T }
     | { status: 'error'; message: string };
   ```

### Empty states

10. **Distinguish empty from loading.** `data = []` after a completed query is an empty state — not a loading state. Render a dedicated named empty state component with a message and, where applicable, a call-to-action.
11. **Empty state components are self-contained and actionable.** Do not render just `{data.length === 0 && <p>No results</p>}` inline. Use a named component that carries `role="status"`.

### Toast notifications (sonner)

12. **Use `toast` from `sonner` for all transient user feedback.** Import and call `toast.success(...)`, `toast.error(...)`, `toast.info(...)`, or `toast.promise(...)`. Do NOT render inline `<Alert>` components for transient notifications.
13. **`toast.success` after every successful mutation.** Every `useMutation` whose `onSuccess` path is visible to the user calls `toast.success('...')` with a past-tense, human-readable message: `"Client saved."`, `"Invitation sent."`.
14. **`toast.error` for mutation failures — use the canonical message extractor.** Extract user-visible messages via the `getDisplayMessage` helper:
    ```ts
    // lib/getDisplayMessage.ts
    export function getDisplayMessage(err: unknown, defaultMessage = 'Something went wrong. Please try again.'): string {
      if (err instanceof TRPCClientError) {
        return err.shape?.message ?? err.message ?? defaultMessage;
      }
      return defaultMessage;
    }
    ```
    Never use `(err as any).message`. Never swallow mutation errors silently.
15. **Do not stack multiple toasts for a single user action.** One user action produces at most one success toast.
16. **`toast.promise` for long-running operations** (> 1s).

### tRPC and query errors

17. **Surface query errors in-context.** When a `useQuery` returns `isError: true`, render an inline error state at the component that owns the query with a retry button that calls `.refetch()`.
18. **401 and 403 handling.** A `TRPCClientError` with `data.httpStatus === 401` means the session expired — the global handler in `main.tsx` navigates to `/login` (8FA-FE-10 R13). A 403 means authenticated but not authorized — show a "You don't have permission" inline message; do NOT retry automatically.

### What never to do

19. **No `alert()` or `confirm()` for user feedback.** These block the UI thread and are inaccessible. Use `toast` for notifications and a Radix `<Dialog>` for destructive confirmations.
20. **No silent swallowing of errors.** A `catch` block that does nothing is forbidden. Log at minimum with `console.error` and, if user-facing, show a toast or inline error.
21. **No full-page loading spinners for partial data.** A route fetching three independent queries should show each panel's skeleton independently so users get content progressively.

## BAD / GOOD

| BAD | GOOD |
|-----|------|
| Empty `catch` block | `catch(err) { toast.error(getDisplayMessage(err)); console.error(err); }` |
| Inline `<p style={{color:'red'}}>Error: {err}</p>` | Named `<ErrorInline>` component with `role="alert"` |
| Loading spinner with no timeout feedback | Skeleton + `useSlowQuery` + "Taking longer than usual…" message |
| `toast.success('Success!')` | `toast.success('Report generated.')` |
| Stack trace rendered in production UI | Generic message + support reference ID |
| Anonymous `<div className="animate-pulse h-64">` | `<OrderRow.skeleton />` co-located with `OrderRow` |

## Verification

- `rg "catch\s*{?\s*}" src/client` (empty catch blocks) returns 0 hits.
- `rg "alert\(" src/client` returns 0 hits.
- Every `useMutation` in `src/client` has an `onError` that calls `toast.error`.
- Every `useQuery` result where `isError` is truthy renders a visible in-context error state.
- `rg "error\.stack\|componentStack" src/client/components/ErrorBoundary` — only conditional on dev mode.
- `rg "console\.log" src/client` returns 0 hits.

## Companions

8FA-FE-04 (query/mutation hook patterns), 8FA-FE-06 (accessible `aria-live` regions), 8FA-FE-09 (discriminated async state shapes), 8FA-FE-10 (401/403 handling), 8FA-FE-07 (testing error and loading states).

## Owner persona

Senior Architect (component library feedback primitives) + Senior Engineer (per-WU mutation error + loading wiring) + Senior QA (coverage of error and empty-state paths per 8FA-QS-01).
