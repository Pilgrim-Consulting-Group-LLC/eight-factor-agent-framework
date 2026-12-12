# 8FA-QS-01 — Verification evidence and acceptance coverage

**Applies to:** all changes; strongest expectations when acceptance criteria, manual verification, and CI/local evidence must be reconciled.

## Intent

This shard is the entry point for **how 8figure proves a change is safe**:

- map acceptance criteria to evidence
- distinguish enforced CI gates from local-only verification
- record smoke/manual coverage honestly when automation is missing

Load companion **8FA-QS-*** shards as needed:

- **8FA-QS-02** — integration testing and data isolation
- **8FA-QS-03** — smoke, browser, and manual journey verification
- **8FA-QS-04** — CI gates and flake discipline
- **8FA-QS-05** — AI-assisted code review expectations
- **8FA-QS-06** — test data management and environment strategy

## What runs in CI today

The repo's CI configuration is the source of truth for what is enforced. As of this shard's last revision, the expected baseline for PR pipelines is:

- TypeScript type-check across the workspace (`pnpm typecheck` or equivalent)
- Lint across server + client (`pnpm lint` or equivalent)

Deeper validation (Vitest suite, build verification, Drizzle migration dry-run, browser smoke) is currently mostly local. The honesty rules below apply when CI does not enforce a check the change actually depends on.

## Verification evidence rules

1. Every non-trivial change should connect acceptance criteria to evidence in [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) or an equivalent PR note.
2. Evidence should name the exact command, browser flow, tRPC procedure / API path, or dataset used.
3. If verification is partial, say what was not covered and why.
4. Do not label a change "verified" only because lint/typecheck passed.

## Validation matrix

Treat this table as the current bar before merge:

| Surface | Command | Expectation | Evidence in PR |
|---------|---------|-------------|----------------|
| Server (`src/server/`) — types | `pnpm typecheck` | **CI enforced** on PRs; also run locally on TypeScript changes | Note pass/fail only if troubleshooting is needed |
| Server (`src/server/`) — lint | `pnpm lint` | **CI enforced** on PRs | Note pass/fail only if troubleshooting is needed |
| Server — unit / integration | `pnpm test src/server/<area>` (Vitest) | Local when server behavior changed; see **8FA-NODE-05** | Paste or summarize test output |
| Server — Drizzle migrations | `pnpm drizzle:generate` and migration dry-run | Local for any schema change; see **8FA-DRIZZLE-01** + **8FA-DATA-01** | Paste generated SQL diff or summarize |
| Client (`src/client/`) — types | `pnpm typecheck` | **CI enforced** on PRs | Note pass/fail only if troubleshooting is needed |
| Client (`src/client/`) — lint | `pnpm lint` | **CI enforced** on PRs | Note pass/fail only if troubleshooting is needed |
| Client — tests | `pnpm test src/client/<area>` (Vitest + Testing Library) | Local when component / hook behavior changed; see **8FA-FE-07** | Paste or summarize test output |
| Client — build (risky) | `pnpm build` | Local for large config / Vite changes | Paste output or summarize |
| Integrations (`src/server/integrations/`) | Vitest with recorded fixtures (per **8FA-TEST-01**, **8FA-INTEGRATIONS-01**) | Required when an outbound integration or webhook handler changed | Paste or summarize; list fixture cases tested (good sig / bad sig / replay / 429) |
| LLM call sites (`src/server/_core/llm.ts`, agents, narratives) | Vitest against the mocked `LLMProvider` (per **8FA-LLM-01**) | Required when prompt / tool / output schema changed | Paste or summarize; show the Zod schema covering the model output |
| MySQL / Drizzle queries | `EXPLAIN ANALYZE` against representative data (per **8FA-DATA-04**) | Required for any new or materially changed tenant-fronting query | Paste plan + key metrics (rows, key, filter, time) and threshold pass/fail |

Flake policy: if a test is flaky, **quarantine with a ticket**; do not silently retry without noting it. Flake handling lives in **8FA-QS-04**.

## Pre-merge expectations by risk tier

CI currently enforces lint + typecheck. The table below states what must still happen **before merge** (locally or in PR notes) when automation does not cover it. If you cannot meet a tier's bar, say so in the PR and cite the gap.

| Tier | Typical change | Vitest (`pnpm test`) | `pnpm build` | Manual smoke / API path (see **8FA-QS-03**) |
|------|----------------|----------------------|--------------|---------------------------------------------|
| **Low** | Docs, `.cursor` meta, copy, format-only | N/A | N/A | N/A unless linked UI |
| **Medium** | Logic in one layer; small server service or React component change | Run or justify skip | N/A unless Vite config / build risk | Optional; one AC-linked check if user-visible |
| **High** | Cross-cutting, tRPC contract, auth, tenant, Drizzle migration, integration, or LLM change | **Required** if server behavior changed | **Required** for large client / routing / Vite-config changes | **Required**: at least one journey + risky API/data note per **8FA-QS-03** |
| **High (MySQL)** | New or changed Drizzle query, JOIN, aggregation, or date-range expansion | N/A | N/A | **Required**: `EXPLAIN ANALYZE` per **8FA-DATA-04** — representative tenant + widest date range, plan + key metrics, threshold pass/fail |
| **High (Integration)** | New or changed outbound provider, webhook handler, or background sync | **Required** with fixtures | N/A | **Required**: covered cases (good sig / bad sig / replay / 429 / timeout) per **8FA-INTEGRATIONS-01** |
| **High (LLM)** | Prompt change, tool-set change, model swap, or new LLM-fronting procedure | **Required** with mocked `LLMProvider` | N/A | **Required**: cost / token budget evidence + Zod schema for the model output per **8FA-LLM-01** |
| **Critical (auth / tenant boundary)** | Any change to `protectedProcedure` / `agencyProcedure`, repo tenant predicate, or session middleware | **Required** with negative-case test | N/A | **Required**: cross-tenant negative case + **mandatory Architect + Security review sign-off** per **8FA-SEC-02** |

Use **8FA-QS-02** when the change crosses boundaries (client ↔ tRPC ↔ DB / external service). Escalate tier if unsure.

## PR description (when automation is weak)

Minimum for reviewers:

1. **What changed** (paths).
2. **How you tested** — browsers, tRPC inputs / `curl`, fixture cases, or test names.
3. **8FA-*** IDs cited (see [`../../../../docs/framework/PR-CHECKLIST.md`](../../../../docs/framework/PR-CHECKLIST.md)).
4. **Security** — if **8FA-SEC-01** triggers apply, say so.

Use [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) for structured evidence on larger units.

## E2E / smoke

No repo-wide automated smoke script is documented in [`../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../8fa-delivery-workflows/REPO-COMMANDS.md). Until one exists, the canonical fallback is:

1. Record manual smoke coverage in [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md).
2. Include at least one affected user flow and one risky API/data path when relevant.
3. Call out gaps explicitly in the PR if a full smoke pass was not feasible.

When Playwright or another E2E suite is added:

1. Add the command to **REPO-COMMANDS.md**.
2. Add a row to the validation matrix above.
3. Treat flaky automated tests under **8FA-QS-04** (retries, quarantine, tickets) — do not normalize silent reruns.

## Companions

- **8FA-QS-02** — deeper guidance on integration surfaces and data isolation.
- **8FA-QS-03** — browser/smoke/manual-journey expectations.
- **8FA-QS-04** — CI and flake policy.
- **8FA-QS-05** — AI-assisted review expectations.
- **8FA-QS-06** — test data management and environment strategy.
- **8FA-NODE-02** — Node.js quality gates (TypeScript, ESLint, Prettier).
- **8FA-NODE-05** — Node.js / Vitest testing strategy.
- **8FA-FE-02** — React/Vite lint/format expectations.
- **8FA-FE-07** — React testing strategy.
- **8FA-DRIZZLE-01** — Drizzle repo + migration discipline.
- **8FA-TEST-01** — contract testing for tRPC and external integrations.
- **8FA-INTEGRATIONS-01** — integration / webhook test expectations.
- **8FA-LLM-01** — LLM call test expectations.
