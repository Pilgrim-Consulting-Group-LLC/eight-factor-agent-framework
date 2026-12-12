# 8FA-QS-04 — CI gates and flake discipline

**Applies to:** all changes that rely on CI, local validation, or repeated retries to claim confidence.

## Intent

This shard governs the difference between:

- a real quality gate
- a local-only expectation
- a flaky signal that should not be silently retried into acceptance

## Current 8figure baseline

- PR CI is expected to enforce, at minimum, root-level lint (`pnpm lint` / `pnpm typecheck`) covering both `src/server/` and `src/client/`.
- Additional validation such as `pnpm test` (Vitest), `pnpm build`, Drizzle migration dry-run, or browser smoke may still be local-only depending on scope.
- The exact set of enforced steps lives in the repo's CI config; do not infer enforcement from this shard alone.

## Rules

1. Do not imply a gate is enforced if it only ran locally.
2. If CI fails, capture the failing gate and the resolution rather than summarizing with "CI is green now."
3. If a check is flaky, note the flake and create or reference a follow-up item; do not normalize repeated retries without explanation.
4. If a risky change lacks a suitable gate, that gap belongs in the PR or completion report.

## CI promotion criteria

A local-only check should be promoted to a CI-enforced gate when it meets all of the following:

| Criterion | Threshold |
|-----------|-----------|
| **Stability** | < 2% flake rate over the last 30 days of local runs (or initial CI trial period) |
| **Speed** | Adds < 5 minutes to the PR pipeline (including setup) |
| **Independence** | Requires no external service calls, staging credentials, or shared mutable state |
| **Value** | Catches a class of defect that has escaped review at least once, or guards a High/Critical-tier surface per 8FA-QS-01 |

### Promotion process

1. Engineer or QA proposes the promotion in a PR or completion report, citing the criteria above.
2. Architect reviews pipeline impact (total CI time, parallelization options).
3. If approved, add the step to `bitbucket-pipelines.yml`, add a row to the 8FA-QS-01 validation matrix, and update this shard's "Current 8figure baseline" section.

### Current promotion candidates

| Check | Scope | Blocker |
|-------|-------|---------|
| `pnpm test` (Vitest) | server + client | Stability and speed need measurement against the full suite |
| `pnpm build` (Vite + server bundle) | both | Build time may exceed 5-minute threshold; measure first |
| `pnpm typecheck` (`tsc --noEmit`) | both | Verify it is enforced in CI today; if not, promote |
| Drizzle migration dry-run | server | Requires an ephemeral MySQL service in CI; scope TBD |

When a check is promoted, record the date and link the PR that added it.

## Review questions

- Which checks were CI-enforced?
- Which checks were local-only?
- Did any check require retries or environment-specific workarounds?
- Is the current gate strong enough for the risk of the change?
- Should any local-only check be promoted based on the criteria above?

## Companions

- **8FA-QS-01** — evidence mapping
- **8FA-QS-03** — smoke/browser verification
- **8FA-NODE-02** — Node.js quality gates (TypeScript, ESLint, Prettier)
- **8FA-NODE-05** — Node.js testing strategy (Vitest patterns; flake handling for integration tests)
- **8FA-FE-02** — React/Vite lint/format expectations
- **8FA-FE-07** — React testing strategy (component / hook / E2E)
- **8FA-DRIZZLE-01** — Drizzle migration dry-run as a candidate gate
