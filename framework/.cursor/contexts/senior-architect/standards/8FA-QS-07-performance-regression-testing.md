# 8FA-QS-07 — Performance and regression testing expectations

**Applies to:** changes that affect React page-load performance, tRPC procedure latency, MySQL query cost, LLM call cost / latency, or visual rendering of dashboards, reports, and AI-generated content.

## Intent

Performance is currently validated only ad hoc — typically only at the time of initial merge. This shard establishes repeatable expectations for catching performance regressions across stacks (server, client, database, LLM, integrations) so that degradation is detected before it reaches users, not after.

## Performance budgets

### Client (per 8FA-FE-05)

| Metric | Budget | How to measure |
|--------|--------|----------------|
| Per-route JS payload (gzipped) | < 300 KB | `pnpm build` output / Vite bundle analyzer |
| Largest Contentful Paint (LCP) | < 2.5 s | Lighthouse on staging |
| Cumulative Layout Shift (CLS) | < 0.1 | Lighthouse on staging |
| Interaction to Next Paint (INP) | < 200 ms | Lighthouse on staging |

When a change touches rendering-heavy pages (dashboard, report viewer, AI-generated narrative, charts) include Lighthouse scores in verification evidence or note the gap.

### tRPC procedures

| Metric | Budget (interactive) | Budget (batch / background) |
|--------|---------------------|-----------------------------|
| Response time (p95) | < 500 ms | < 5 s |
| Response time (p99) | < 2 s | < 30 s |

Measure against staging or local with representative data. Document the agency, client, date range, and approximate data volume used.

### MySQL / Drizzle queries (extends 8FA-DATA-04)

| Metric | Interactive threshold | Batch threshold |
|--------|----------------------|-----------------|
| Estimated rows examined (`EXPLAIN`) | < 10,000 with index | < 1,000,000 |
| Wall-clock time (`EXPLAIN ANALYZE`) | < 200 ms | < 5,000 ms |
| Plan must use a key on tenant + lookup column | Required | Required |

These thresholds anchor 8FA-DATA-04. This shard adds the expectation that they are checked not just on initial merge but **also when query-adjacent code changes** (filters, date ranges, JOINs, aggregation logic, new indexes, schema migrations).

### LLM calls (extends 8FA-LLM-01)

| Metric | Interactive threshold | Batch threshold |
|--------|----------------------|-----------------|
| End-to-end latency (p95) | < 6 s | < 60 s |
| Tokens per call | Within the per-procedure budget declared in the call site | Within the per-job budget |
| Cost per call | Within the per-tenant cost budget configured on `AppContext` | Within the per-job budget |

LLM regression must include both latency AND cost. A faster prompt that triples tokens is a regression.

## When performance evidence is required

| Trigger | What to measure | Where to record |
|---------|----------------|-----------------|
| New or changed Drizzle query | `EXPLAIN ANALYZE` per 8FA-DATA-04 | PR notes with plan + key metrics + threshold pass/fail |
| New page or route | Lighthouse scores (LCP, CLS, INP, JS budget) | PR notes or verification template |
| Changed tRPC procedure shape or query | Response time at representative scale | PR notes with p95/p99 and data context |
| Dashboard / chart / narrative renderer change | Visual check + Lighthouse performance score | PR notes; note visual regression concerns |
| Bundle dependency addition | Bundle size delta | PR notes with before/after from `pnpm build` output |
| New or changed LLM prompt / tool / model | Latency p95 + tokens-per-call + estimated cost-per-call | PR notes with side-by-side vs. previous |
| New or changed outbound integration call | Latency p95, retry count, success rate | PR notes; cite 8FA-INTEGRATIONS-01 |

## Visual regression

For changes touching dashboards, charts, AI-generated narratives, or any data-driven rendering:

1. Verify the visual output renders correctly in at least one browser (Chrome preferred).
2. Note any rendering differences from the prior behavior.
3. When automated visual regression tooling (Playwright + screenshot diff, Chromatic, etc.) is added, update this shard and add the command to REPO-COMMANDS.md.

## Baseline tracking

Until automated performance regression CI exists:

1. Record performance metrics in PR evidence using the verification template.
2. When a metric exceeds a budget, the PR must either fix it or get Architect sign-off with a justification.
3. Track recurring budget violations as tech debt items in the standards-gap queue (8FA-SA-02 §C).

When automated performance CI is added (e.g. Lighthouse CI, query benchmark suite, LLM cost dashboard):

1. Add the command to REPO-COMMANDS.md and the 8FA-QS-01 validation matrix.
2. Define pass/fail thresholds in CI config matching the budgets above.
3. Treat flaky performance checks under 8FA-QS-04 flake discipline.

## Concrete regression test harness

### Drizzle / MySQL query regression

When changing query logic (filters, JOINs, aggregation, date range handling) or adding/removing indexes:

1. **Before the change:** Run the affected query with `EXPLAIN ANALYZE` and record `rows`, `key`, `filtered`, and wall-clock time. Save the output in the PR notes.
2. **After the change:** Run the same query with the same data context and record the same metrics.
3. **Comparison:** Calculate the delta. Flag if any metric regresses by more than 20% or exceeds the threshold table above. A change in `key` from "uses tenant index" to "no key" is an automatic fail regardless of wall-clock time.

```sql
EXPLAIN ANALYZE
SELECT id, status, created_at
FROM reports
WHERE agency_id = '<test_agency>'
  AND created_at BETWEEN '2026-01-01' AND '2026-01-31'
ORDER BY created_at DESC
LIMIT 50;
```

Document the test agency, date range, and approximate row count in the PR to make the comparison reproducible.

### Client INP regression

When changing interactive pages (dashboard, report viewer, narrative generator, complex forms):

1. **Lighthouse comparison:** Run Lighthouse Performance audit on the affected page before and after the change. Compare INP, TBT (Total Blocking Time), and LCP.
2. **Interaction profiling:** Use Chrome DevTools Performance panel to record a typical user interaction sequence. Compare long task counts and durations.
3. **Automated option:** When Lighthouse CI is available, set up a comparison job that runs on staging for PRs touching interactive pages.

### tRPC procedure regression

When changing procedure logic or query patterns:

1. **Local benchmark:** Use the typed `createCaller` (per 8FA-NODE-05) or a `curl` against the dev server, with 10–50 sequential calls.
2. **Record p95 / p99:** Document response times at p95 and p99 with the data context (which agency, how many rows, which date range).
3. **Compare:** If p95 regresses by more than 50 ms or exceeds the budget, investigate before merging.

### LLM call regression

When changing prompts, tool sets, models, or output schemas (8FA-LLM-01):

1. **Baseline run:** Capture latency, tokens, and cost from at least 5 runs against the previous prompt/model/tools using the recorded fixture set.
2. **New run:** Capture the same metrics against the new prompt/model/tools using the same fixtures.
3. **Compare:** Flag any of: latency p95 +20%, tokens-per-call +10%, cost-per-call +10%, or any drop in Zod-parse success rate.

## Automated CI path (aspirational)

When CI-based performance testing is added:

1. **Lighthouse CI:** Run on staging for every PR that touches client pages. Compare against a stored baseline. Fail the build if LCP, INP, or JS budget regresses beyond the threshold.
2. **Query benchmark suite:** A set of representative Drizzle queries run against a consistent dataset. Compare `EXPLAIN ANALYZE` output against stored baselines. Alert on regression.
3. **tRPC benchmark suite:** A set of representative procedure calls run against staging with consistent data. Record and compare p95 latency.
4. **LLM cost dashboard:** A nightly run that exercises representative LLM-fronting procedures against a fixture corpus and tracks cost and Zod-parse success over time. Alert on cost spikes or schema-failure spikes.
5. **Integration:** Add benchmark commands to `REPO-COMMANDS.md` and wire them into the CI pipeline per 8FA-QS-01 validation matrix.
6. **Flake handling:** Performance test flakiness is handled per 8FA-QS-04 — if a performance check is unreliable, fix the measurement, do not disable the check.

## Cross-stack performance baselines

| Surface | Baseline metric | Where documented |
|---------|----------------|-----------------|
| Express + tRPC server | Cold-start time, request latency p95 | 8FA-NODE-02 (performance patterns) |
| MySQL via Drizzle | `EXPLAIN ANALYZE` plan + wall-clock | 8FA-DATA-04 |
| LLM provider | Latency p95, tokens-per-call, cost-per-call | 8FA-LLM-01 |
| Outbound integrations | Latency p95, retry count, success rate | 8FA-INTEGRATIONS-01 |
| React client | LCP, INP, CLS, JS budget | 8FA-FE-05 |

When a change affects a shared dependency (e.g. a Drizzle schema change that impacts both a tRPC procedure and an agent job), verify performance baselines in all affected surfaces.

## Anti-patterns

| Anti-pattern | Problem | Fix |
|-------------|---------|-----|
| "It feels fast" without measurement | Subjective, not reproducible | Measure against budgets above |
| Testing with empty dataset | Misses real-world performance cliffs | Use representative data volumes per 8FA-QS-06 |
| Ignoring bundle size growth | Death by a thousand cuts | Check delta on dependency additions |
| One-time benchmark, never repeated | Regressions slip in on subsequent changes | Re-test when query- / prompt- / route-adjacent code changes |
| Optimising latency by raising token usage on LLM calls | Apparent speedup hides a cost regression | Track latency AND tokens AND cost together |

## Companions

- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-QS-03** — smoke testing (performance-sensitive journeys)
- **8FA-QS-06** — test data management (representative data for performance testing)
- **8FA-FE-05** — Core Web Vitals and bundle optimization
- **8FA-DATA-04** — MySQL / Drizzle query optimization
- **8FA-OBS-01** — observability and correlation (duration logging for regression detection)
- **8FA-NODE-02** — Node.js performance patterns
- **8FA-LLM-01** — LLM cost / latency budgets and Zod-parse success
- **8FA-INTEGRATIONS-01** — outbound integration latency and retry budgets
