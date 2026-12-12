# QS-07 — Performance regression testing expectations

**Applies to:** changes that affect page load performance, API latency, query cost, or rendering of performance-sensitive surfaces.
**Enforcement:** `peer-review` (QA + Architect) + `automated:lighthouse-ci|k6|jmeter|<query-benchmark>` for projects that have wired automated perf testing; otherwise `manual-audit:per-PR` for performance-sensitive changes.
**Tier alignment:** all tiers when a perf-sensitive surface changes; automated CI perf testing is `tier: standard` and above (aspirational for `tier: minimal`).

## Performance budgets (recommended baselines)

Replace these baselines with project-specific budgets in your project layer.

### Frontend (web)

| Metric | Default budget | Measurement tool |
|--------|---------------|------------------|
| Page JS payload (gzipped) | < 300 KB per route | `<build-cmd>` output; bundle analyzer |
| Largest Contentful Paint (LCP) | < 2.5 s | Lighthouse; PageSpeed Insights |
| Cumulative Layout Shift (CLS) | < 0.1 | Lighthouse |
| Interaction to Next Paint (INP) | < 200 ms | Lighthouse / RUM |

### API endpoints

| Metric | Interactive budget | Batch / background budget |
|--------|-------------------|---------------------------|
| Response time (p95) | < 500 ms | < 5 s |
| Response time (p99) | < 2 s | < 30 s |

Measure against staging or local with **representative data**. Document the tenant ID, date range, and approximate data volume used.

### Database / OLAP queries

| Metric | Interactive | Batch |
|--------|------------|-------|
| Query duration | < 5,000 ms | < 30,000 ms |
| Memory usage | < 1 GB | < 4 GB |
| Rows scanned | < 500 M | < 2 B |

Adjust per project's actual data scale.

## When performance evidence is required

| Trigger | What to measure | Where to record |
|---------|----------------|-----------------|
| New or changed expensive query | Stress test against representative data | Completion Report metrics + threshold pass/fail |
| New page or route | Lighthouse scores (LCP, CLS, INP, JS budget) | Completion Report |
| Changed API endpoint shape or query | Response time at representative scale | Completion Report with p95/p99 + data context |
| Bundle dependency addition | Bundle size delta | Completion Report with before/after |
| Performance-sensitive rendering surface change | Visual + perf check | Completion Report; note visual regression concerns |

## Concrete regression patterns

### Query regression (relational or OLAP)

1. **Before the change:** run the affected query with `EXPLAIN`; record `read_rows`, `read_bytes`, estimated `query_duration_ms`. Save the EXPLAIN output.
2. **After the change:** run the same query with the same data context; record the same metrics.
3. **Comparison:** flag if any metric regresses by more than **20%** or exceeds the threshold table above.

### Frontend INP regression

1. Run Lighthouse Performance audit on the affected page **before and after**. Compare INP, TBT (Total Blocking Time), and LCP.
2. Use Chrome DevTools Performance panel to record a typical user interaction sequence. Compare long-task counts and durations.
3. When Lighthouse CI is wired, set up a comparison job that runs on staging for PRs touching interactive pages.

### API endpoint regression

1. Local benchmark: `curl` or a simple load test (10–50 concurrent requests) against local / staging.
2. Record p95 / p99 with the data context (tenant, dataset size, date range).
3. If p95 regresses by **> 50 ms** or exceeds the budget, investigate before merging.

## Automated CI path (target state)

When CI-based perf testing exists:

1. **Lighthouse CI** for frontend pages, comparing against a stored baseline.
2. **Query benchmark suite** — representative queries against a consistent dataset; compare `EXPLAIN` output against baselines.
3. **API benchmark suite** — representative API calls against staging with consistent data; record p95.
4. **Integration:** add commands to project's `RUN-COMMANDS.md` and wire into CI per [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) validation matrix.
5. **Flake handling:** performance-test flakiness is governed by [QS-04](QS-04-ci-gates-and-flake-discipline.md) — fix the measurement, do not disable the check.

## Anti-patterns

| Anti-pattern | Problem | Fix |
|--------------|---------|-----|
| "It feels fast" without measurement | Subjective; not reproducible | Measure against budgets |
| Testing with empty dataset | Misses real-world performance cliffs | Use representative data per [QS-06](QS-06-test-data-management-and-environment-strategy.md) |
| Ignoring bundle-size growth | Death by a thousand cuts | Check delta on dependency additions |
| One-time stress test, never repeated | Regressions slip in on subsequent changes | Re-test when query-adjacent code changes |

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — evidence and acceptance mapping
- [QS-03](QS-03-smoke-and-manual-journey-verification.md) — smoke testing for performance-sensitive journeys
- [QS-06](QS-06-test-data-management-and-environment-strategy.md) — representative test data for perf testing
- [QS-04](QS-04-ci-gates-and-flake-discipline.md) — flake discipline applied to perf checks
