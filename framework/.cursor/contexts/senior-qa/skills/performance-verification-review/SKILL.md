# Skill: Performance verification review

Review performance evidence against budgets defined in **8FA-QS-07**. Use when a change affects page load, tRPC procedure latency, Drizzle / MySQL query cost, LLM call latency / token cost, bundle size, or visual rendering.

## When to use

- PR touches a Drizzle / MySQL query (new, modified, or changed predicates / JOINs / aggregates / indexes)
- PR adds a new client route or page
- PR changes a tRPC procedure's input / output shape or its underlying query
- PR modifies an LLM call site (prompt, model, tool list, agent, retrieval context)
- PR modifies an outbound integration sync that runs on a hot path
- PR adds a new npm dependency (bundle size impact for the client; cold-start impact for the server)

## Inputs

- PR diff
- Performance metrics from PR notes or verification evidence
- 8FA-QS-07 budgets (loaded automatically)
- 8FA-DATA-04 thresholds (for Drizzle / MySQL query changes)
- 8FA-LLM-01 budgets (for LLM call sites)

## Review dimensions

### Client performance (per 8FA-FE-05 and 8FA-QS-07)

| Metric | Budget | Evidence check |
|--------|--------|----------------|
| Per-route JS payload (gzipped) | < 300 KB | Vite build output or bundle analyzer cited? |
| LCP | < 2.5 s | Lighthouse / PSI scores provided? |
| CLS | < 0.1 | Lighthouse / PSI scores provided? |
| INP | < 200 ms | Lighthouse / PSI scores provided? |

If a rendering-heavy view is touched (dashboards, report viewers, data-grid views) and no Lighthouse scores are provided, flag the gap.

### tRPC procedure performance (per 8FA-TRPC-01 and 8FA-QS-07)

| Metric | Interactive budget | Batch budget | Evidence check |
|--------|-------------------|--------------|----------------|
| Procedure latency (p95) | < 500 ms | < 5 s | Measured against staging or local with representative data? |
| Procedure latency (p99) | < 2 s | < 30 s | `agencyId` / `clientId`, date range, and data volume documented? |

### Drizzle / MySQL query performance (per 8FA-DATA-04)

| Metric | Interactive | Batch | Evidence check |
|--------|-------------|-------|----------------|
| Query duration | < 200 ms (interactive) | < 30,000 ms | `EXPLAIN ANALYZE` output cited? |
| Rows examined / returned ratio | Predicates use indexed columns; tenant predicate (`agency_id`, `client_id`) is leftmost | — | EXPLAIN shows index use, not full scan |
| Pool wait time | < 50 ms p95 | — | Server pool metrics cited (8FA-DATA-07) |

### LLM call performance (per 8FA-LLM-01)

| Metric | Interactive | Batch / agent | Evidence check |
|--------|-------------|---------------|----------------|
| End-to-end latency (p95) | within the call site's budget | within the agent's budget | Measured against the same model/prompt that ships? |
| Tokens per call (p95) | within per-call cap | within per-run cap | Token counts measured and budget cited? |
| Cost per call (p95) | within per-call cap | within per-tenant / per-agent cap | $ figure cited? |

### Bundle size (dependency additions)

- Before/after Vite build output cited?
- Delta within acceptable range?
- Justification provided if delta is significant?

## Review output

```markdown
## Performance review — {PR or unit title}

| Area | Budget | Measured | Pass / Fail / Not measured |
|------|--------|----------|---------------------------|
| {metric} | {threshold} | {value from evidence} | … |

### Gaps

- {what was not measured and why}

### Findings

- {budget violations or missing evidence}

### Verdict

{Pass / Pass with gaps noted / Fail — must provide evidence before merge}
```

## Escalation

- Budget violation without Architect justification: block merge.
- Missing performance evidence on a High/Critical tier change: flag as blocking gap per 8FA-QS-01.
- Recurring budget violations: recommend tracking as tech debt.

## Default companion shards

- **8FA-QS-07** — performance and regression testing expectations
- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-FE-05** — Core Web Vitals and bundle optimization
- **8FA-TRPC-01** — tRPC procedure shape and latency expectations
- **8FA-DRIZZLE-01** — Drizzle repo conventions and tenant predicates
- **8FA-DATA-04** — query optimization and EXPLAIN review
- **8FA-DATA-07** — connection management and pool sizing
- **8FA-NODE-06** — async patterns, timeouts, bounded concurrency
- **8FA-LLM-01** — LLM call latency, tokens, cost caps
- **8FA-INTEGRATIONS-01** — outbound HTTP timeouts and bounded retries
