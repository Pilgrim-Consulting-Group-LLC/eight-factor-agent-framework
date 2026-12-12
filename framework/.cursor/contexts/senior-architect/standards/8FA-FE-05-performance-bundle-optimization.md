# 8FA-FE-05 — Frontend performance and bundle optimization

**Stack:** Vite 7 + React 19 (with the React Compiler) + Wouter + TanStack Query 5
**Evidence:** `src/vite.config.ts`, `src/dist/public/` build output

## Intent

Keep the SPA's initial load and navigation snappy as the surface grows. Vite + React 19's compiler do most of the heavy lifting; the engineer's job is to (a) split routes, (b) defer expensive client work to the right boundary, (c) avoid waterfalls, and (d) keep an eye on bundle weight before regressions land. Numeric budgets live in 8FA-FE-15; this shard defines the patterns.

## Rules

1. **Route-level code splitting via `React.lazy` is mandatory.** Every route registered in `app/routes.tsx` whose page component or its transitive imports exceed 30 KB gzipped MUST be `React.lazy`-imported with a `<Suspense fallback={…}>` wrapper at the route boundary. Inline `import` is reserved for the auth shell, NotFound, and the root redirect. This is the single sanctioned `await import()` pattern (8FA-FE-02 R7):
   ```tsx
   const OrdersPage = React.lazy(() => import('@/features/orders/routes/OrdersPage'));
   ```
2. **No dynamic import in component bodies for non-route reasons.** If a heavy component (chart, PDF viewer, code editor) is below the fold, lazy-load it at the slice boundary — never inside an event handler or `useEffect`.
3. **Sidebar/menu links to lazy-loaded routes use hover-prefetching.** Mask lazy-load latency on first navigation:
   ```tsx
   <Link
     to="/orders"
     onMouseEnter={() => import('@/features/orders/routes/OrdersPage')}
   >
     Orders
   </Link>
   ```
4. **Co-locate heavy deps with the route that uses them.** `recharts`, `pdfkit`, `framer-motion` heavy patterns: imported only by the slice/route that needs them so route splitting actually drops them from the initial bundle. For libraries with a known tree-shaking footprint (`recharts`, `framer-motion`), import only from the entry path published as tree-shakable in their docs.
5. **Vendor chunk awareness.** Inspect `pnpm build` output before merging a WU that adds a heavyweight dependency. If a new dep adds > 50 KB gzipped to the initial chunk, raise it with the Architect before merging.
6. **Images via `<img>` with `loading="lazy"` and explicit `width`/`height`.** No layout shift. SVG icons are React components from `lucide-react`. Informative content images use `srcset`/`sizes` for responsive delivery; icon-only image slots use `alt=""` (decorative).
7. **Lists rendering > 200 rows in the DOM MUST be virtualized.** Use TanStack Virtual or `react-window`. "Thousands of items" is not a meaningful threshold — 200 is.
8. **TanStack Query cache is the request waterfall control.** For routes with multiple sequential queries, prefer parallel `useQueries(...)` (8FA-FE-04 R9) or pre-fetching (`queryClient.prefetchQuery` in a route's first `useEffect`) over chained `useEffect → fetch → setState` patterns.
9. **No `useMemo` / `useCallback` ceremony.** React 19's compiler memoizes automatically. Reach for them only when the React DevTools Profiler shows a real problem; document the reason in a comment.
10. **Avoid client-side analytics blobs at init.** Analytics SDKs that ship > 20 KB on first paint must be loaded after the route has rendered, behind `requestIdleCallback` or `setTimeout(... , 0)`.
11. **Preload critical assets in `index.html`.** Web fonts and the route splash image, when present, ship `<link rel="preload">` tags. Vite's manifest can be queried at build time for hashed names.

## Design guardrails

1. **Measure before optimizing.** Performance regressions are detected by inspecting `pnpm build` output (chunk sizes) or running Lighthouse on a deployed preview — not by hunches. Numeric budgets are enforced in CI (8FA-FE-15).
2. **Backpressure on data, not UI.** When a list grows large, virtualize — don't disable rendering.
3. **The server is the cache.** Don't reach for service workers / IndexedDB / `localStorage` caches as a substitute for getting the tRPC procedure right.

## Verification

- `pnpm build` succeeds and the initial chunk size is checked against the previous build.
- All top-level routes are lazy-loaded: `rg "lazy\\(\\(\\) =>" src/client/app/routes.tsx` matches every `<Route>` whose page is non-trivial.
- No `await import()` outside `app/routes.tsx`: `rg "await import\\(" src/client | grep -v 'app/routes'` returns 0 hits.
- `rg "<img" src/client | grep -v 'loading="lazy"'` returns 0 hits for non-icon imagery.

## Companions

8FA-FE-15 (numeric budgets + CI bundle checks), 8FA-FE-04 (parallel queries), 8FA-FE-01 (route-level code splitting boundary).

## Owner persona

Senior Architect (architectural perf decisions: split points, dep adds) + Senior Engineer (within-route perf tuning).
