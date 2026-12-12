# Skill: CI gates review

Review which quality checks were CI-enforced, which were local-only, which were skipped, and whether the gate profile matches the change's risk tier. Operationalizes **8FA-QS-04**.

## When to use

- A PR claims "CI is green" but the change is higher risk than lint
- You need to verify whether local-only checks were actually run
- A CI failure was resolved and you need to confirm the resolution was legitimate
- Assessing whether a local-only check should be promoted to CI

## Inputs

- PR CI results (current CI provider output — e.g. GitHub Actions, Bitbucket Pipelines)
- PR notes or verification evidence
- The current CI workflow file (e.g. `.github/workflows/*.yml` or `bitbucket-pipelines.yml`)
- REPO-COMMANDS.md (available local commands)
- 8FA-QS-04 (CI promotion criteria)

## Review steps

### 1. Map what actually ran

| Check | CI-enforced? | Local-only? | Skipped? | Evidence |
|-------|-------------|-------------|----------|----------|
| `pnpm lint` (root: server + client) | Y / N | Y / N | Y / N | {CI output or PR note} |
| `pnpm typecheck` (root: `tsc --noEmit` for server + client) | Y / N | Y / N | Y / N | … |
| `pnpm test` (Vitest — server) | Y / N | Y / N | Y / N | … |
| `pnpm test` (Vitest — client) | Y / N | Y / N | Y / N | … |
| `pnpm build` (Vite client build) | Y / N | Y / N | Y / N | … |
| Drizzle migration dry-run on disposable schema | Y / N | Y / N | Y / N | … |
| Integration tests against real MySQL | Y / N | Y / N | Y / N | … |
| Webhook / outbound integration fixture tests | Y / N | Y / N | Y / N | … |
| LLM call-site tests against mocked `LLMProvider` | Y / N | Y / N | Y / N | … |
| Smoke / browser journey | Y / N | Y / N | Y / N | … |

Only include rows relevant to the stacks touched by the change.

### 2. Assess gate sufficiency

Cross-reference the gate profile against 8FA-QS-01 pre-merge tiers:

| Risk tier | Required gates | Met? |
|-----------|---------------|------|
| **Low** | Lint/static (CI) | … |
| **Medium** | Lint/static (CI) + run or justify skipping deeper checks | … |
| **High** | Lint/static (CI) + tests + smoke + boundary evidence | … |
| **Critical** | All High gates + stress test + Architect sign-off | … |

### 3. Check for flake signals

| Signal | Found? | Details |
|--------|--------|---------|
| CI check required retries to pass | Y / N | {how many retries, which check} |
| "Rerun pipeline" without explanation | Y / N | … |
| Known flaky test present | Y / N | {test name, ticket reference} |
| Environment-specific workaround used | Y / N | {what and why} |

Per 8FA-QS-04: flaky checks must be quarantined with a ticket, not silently retried.

### 4. Assess promotion candidates

If a local-only check consistently ran and caught issues, evaluate against 8FA-QS-04 promotion criteria:

| Criterion | Threshold | Met? |
|-----------|-----------|------|
| Stability | < 2% flake rate over 30 days | … |
| Speed | < 5 min added to pipeline | … |
| Independence | No external services or shared state | … |
| Value | Guards a High/Critical surface or caught an escaped defect | … |

## Output

```markdown
## CI gates review — {PR or unit title}

### Gate profile

| Check | Ran in CI | Ran locally | Skipped | Notes |
|-------|-----------|-------------|---------|-------|
| … | … | … | … | … |

### Risk tier alignment

**Change tier:** {Low / Medium / High / Critical}
**Gates sufficient:** {Yes / No — gaps below}

### Findings

- {gap, flake concern, or promotion recommendation}

### Verdict

{Gates sufficient / Local checks need evidence / Gate profile too weak for risk tier}
```

## Default companion shards

- **8FA-QS-04** — CI gates and flake discipline
- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-NODE-02** — Node.js / TypeScript quality gates
- **8FA-NODE-05** — Node.js testing strategy
- **8FA-FE-02** — frontend lint/format expectations
- **8FA-FE-07** — frontend testing strategy
- **8FA-TEST-01** — contract and integration testing
- **8FA-DRIZZLE-01** — Drizzle migration dry-run expectations
- **8FA-INTEGRATIONS-01** — outbound / webhook test patterns
- **8FA-LLM-01** — LLM call-site test patterns
