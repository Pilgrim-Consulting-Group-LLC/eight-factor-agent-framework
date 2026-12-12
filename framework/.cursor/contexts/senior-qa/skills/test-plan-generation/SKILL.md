# Skill: Test plan generation

Turn a brief or completion report into a verification plan.

## When to use

- Verify phase starts and ACs need a single mapped plan
- A change touches multiple layers and risk is unclear
- You need a repeatable checklist for reviewers

## Plan outline (use this structure)

Paste or adapt into the PR, ticket, or [`../../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md).

### 1. Scope recap

- Ticket / brief link
- In-scope paths vs out-of-scope (from brief)

### 2. Acceptance criteria → 8FA-QS mapping

For each numbered AC from the brief:

| AC # | Criterion | 8FA-QS shards | Why this shard |
|------|-----------|--------------|----------------|
| 1 | … | 8FA-QS-01, 8FA-QS-03 | … |

Add **8FA-QS-02** when boundaries, APIs, or persistence are involved. Add **8FA-QS-04** when interpreting CI vs local-only results or flakes. Add **8FA-QS-05** when the change is AI-heavy or framework/docs shaped.

### 3. Evidence plan

| Check | Command or action | Expected result | Owner (Eng / QA) |
|-------|-------------------|-----------------|------------------|
| Lint / static | e.g. `pnpm lint`, `pnpm typecheck` | Clean | … |
| Unit / integration (Vitest) | e.g. `pnpm test --run path/to/file.test.ts` | Pass | … |
| Drizzle migration dry-run | `pnpm db:migrate:dry-run` (or equivalent) on disposable schema | Forward + rollback succeed | … |
| tRPC procedure | curl / tRPC client / `createCaller` against the procedure | Matches `.output(...)` Zod (8FA-TRPC-01) | … |
| LLM call site | Vitest with mocked `LLMProvider` covering Zod-parse + tool shape (8FA-LLM-01) | Pass | … |
| Webhook / outbound | Vitest with recorded fixtures: good/bad signature, replay, 429, timeout (8FA-INTEGRATIONS-01) | Pass | … |
| Smoke / browser | URL + steps (**8FA-QS-03**) | … | … |

### 4. Explicit gaps and risks

- What is **not** covered and why (time, env, out of scope)
- What could still fail in production (data volume, tenant edge case, etc.)
- Whether tier from **8FA-QS-01** pre-merge table is met

### 5. Sign-off readiness

- [ ] Every AC has at least one evidence row or an explicit waiver
- [ ] CI-enforced vs local-only is honest (**8FA-QS-04**)

## Default source artifacts

- [`../../../8fa-senior-pm/BRIEF-TEMPLATE.md`](../../../8fa-senior-pm/BRIEF-TEMPLATE.md)
- [`../../../../prompts/templates/completion-report.template.md`](../../../../prompts/templates/completion-report.template.md)
- [`../../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md)
- [`../../../8fa-senior-architect/standards/8FA-QS-01-qa-ci-expectations.md`](../../../8fa-senior-architect/standards/8FA-QS-01-qa-ci-expectations.md) (risk tier + matrix)
