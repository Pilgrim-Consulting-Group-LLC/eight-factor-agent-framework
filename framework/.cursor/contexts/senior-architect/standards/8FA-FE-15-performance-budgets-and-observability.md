# 8FA-FE-15 — Performance budgets and observability

**Stack:** Vite 7 + React 19 + `web-vitals` (`src/client/`)
**Evidence:** `src/dist/public/assets/` (build output), `src/client/main.tsx`

## Intent

8FA-FE-05 defines the patterns for performance optimization. This shard defines the numeric budgets and CI enforcement so the refactor has concrete goalposts and regressions are caught automatically.

## Budgets

| Metric | Target | Exceed = |
|--------|--------|----------|
| Initial bundle (auth shell + login + NotFound only) | ≤ 250 KB gzipped | Architect review required |
| Per-route chunk | ≤ 150 KB gzipped | Architect review required |
| Total JS per page (vendor + route + lazy components loaded) | ≤ 600 KB gzipped | Architect review required |
| Largest Contentful Paint (LCP) — fast-3G/Moto-G4 emulation | ≤ 2.5s | Sprint blocker |
| Time to Interactive (TTI) — same target | ≤ 3.5s | Sprint blocker |

## Rules

1. **CI runs a bundle-size check on every PR.** Use `vite-bundle-visualizer` (or `rollup-plugin-visualizer`) to generate a size report and diff it against the previous build. Regressions > 10% of any budget block merge.
2. **Engineer pastes the chunk-size diff** in the completion report when they touched build config or added a heavy dependency.
3. **Lighthouse CI step (or equivalent) runs on the deployed preview** and must pass LCP ≤ 2.5s and TTI ≤ 3.5s for the auth and dashboard-overview routes.
4. **Web Vitals reporting is wired in `main.tsx`.** The `web-vitals` package reports LCP, FID, CLS, and INP to a tRPC procedure on the server. Aggregated dashboards are out of scope for this shard but the client wiring is required:
   ```ts
   import { onLCP, onFID, onCLS, onINP } from 'web-vitals';

   onLCP((metric) => trpcClient.observability.reportWebVital.mutate(metric));
   onFID((metric) => trpcClient.observability.reportWebVital.mutate(metric));
   onCLS((metric) => trpcClient.observability.reportWebVital.mutate(metric));
   onINP((metric) => trpcClient.observability.reportWebVital.mutate(metric));
   ```
5. **Bundle budgets are enforced per-route, not just globally.** A new route that pushes its own chunk past 150 KB gzipped is flagged individually — a passing total budget does not excuse an overweight route.
6. **Performance regressions are documented in the sprint reflection.** The `reassess-after-sprint-NN.md` includes a `## Performance delta` section when the sprint touched routes or added deps.

## Verification

- `pnpm build && ls -lh src/dist/public/assets/` — initial chunk size checked against budget.
- CI `Bundle size diff` step exits 0 (no budget regression > 10%).
- CI `Lighthouse` step passes LCP ≤ 2.5s and TTI ≤ 3.5s.
- `rg "web-vitals" src/client/main.tsx` returns hits for onLCP, onFID, onCLS, onINP.

## Companions

8FA-FE-05 (bundle optimization patterns), 8FA-OBS-01 (server-side observability).

## Owner persona

Senior Architect (budget definitions + CI gates) + Senior Engineer (per-WU size impact awareness).
