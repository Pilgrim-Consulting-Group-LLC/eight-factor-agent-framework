# Skill: Coverage audit

Assess whether the automation, manual evidence, and verification artifacts for a change actually cover the risk surface. Use when evidence looks thin relative to the change's impact.

## When to use

- A PR has verification evidence but the risk seems higher than the evidence depth
- A completion report claims coverage that feels incomplete
- You need a structured gap analysis before sign-off
- Post-merge: something broke and you want to understand what the evidence missed

## Inputs

- Verification evidence from the PR or completion report
- Unit brief or acceptance criteria
- 8FA-QS-01 risk tier for the change
- Diff summary (files changed, stacks touched)

## Assessment dimensions

### 1. Acceptance criteria coverage

| AC # | Criterion | Direct evidence? | Type of evidence | Gap |
|------|-----------|-----------------|------------------|-----|
| 1 | … | Yes / Partial / None | Test / Smoke / CI / Manual / Screenshot | {what's missing} |

Every AC should have at least one evidence row or an explicit waiver.

### 2. Boundary coverage

| Boundary | Exercised? | Evidence |
|----------|-----------|----------|
| React client → tRPC server | Y / N | {test or smoke step} |
| tRPC server → MySQL via Drizzle | Y / N | … |
| Server → external HTTP / OAuth provider | Y / N | … |
| Server → LLM provider | Y / N | … |
| Inbound webhook → handler → MySQL | Y / N | … |
| Agent / cron / integration worker → data store | Y / N | … |

Only assess boundaries actually touched by the change.

### 3. Path coverage

| Path type | Covered? | Evidence |
|-----------|----------|----------|
| Happy path | Y / N | … |
| Error / exception path | Y / N | … |
| Edge case (empty data, max values, null) | Y / N | … |
| Permission denied / unauthorized | Y / N | … |
| Concurrent / race condition | Y / N / N/A | … |

### 4. Evidence quality

| Quality check | Pass? |
|---------------|-------|
| Commands are exact and reproducible (not "ran tests") | Y / N |
| CI-enforced vs local-only is distinguished (8FA-QS-04) | Y / N |
| Data context stated (tenant, fixtures, environment — 8FA-QS-06) | Y / N |
| Gaps are declared explicitly, not omitted | Y / N |
| Evidence matches the risk tier bar (8FA-QS-01) | Y / N |

### 5. Automation vs manual mix

| Layer | Automated | Manual | Gap |
|-------|-----------|--------|-----|
| Static analysis / lint | Y / N | — | … |
| Unit tests | Y / N | — | … |
| Integration tests | Y / N | Y / N | … |
| Smoke / browser | — | Y / N | … |
| Performance | Y / N | Y / N | … |

Is the mix proportionate to the change risk? Flag when a High-tier change relies entirely on manual evidence with no automation.

## Output

```markdown
## Coverage audit — {PR or unit title}

**Risk tier:** {Low / Medium / High / Critical per 8FA-QS-01}

### Coverage summary

| Dimension | Score | Notes |
|-----------|-------|-------|
| AC coverage | {X of Y ACs have evidence} | … |
| Boundary coverage | {covered / gaps} | … |
| Path coverage | {happy + error + edge} | … |
| Evidence quality | {sufficient / weak} | … |
| Automation mix | {proportionate / thin} | … |

### Gaps

| # | Gap | Risk | Recommendation |
|---|-----|------|----------------|
| G-01 | {what is uncovered} | {what could go wrong} | {specific action} |

### Verdict

{Coverage sufficient / Coverage has gaps — address before merge / Coverage insufficient — needs revision}
```

## Escalation triggers

- High/Critical tier change with no automated test evidence
- Boundary-crossing change with only one side verified
- User-visible change with no smoke evidence (8FA-QS-03)
- Drizzle / MySQL query change on a hot path with no EXPLAIN or regression evidence (8FA-DATA-04 + 8FA-QS-07)
- LLM call site change (prompt / model / tool) with no Zod-output, cost-cap, or tenant-scoping evidence (8FA-LLM-01)
- Webhook / outbound integration change with no signature, idempotency, retry, or timeout evidence (8FA-INTEGRATIONS-01)

## Default companion shards

- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-QS-02** — integration testing and data isolation
- **8FA-QS-03** — smoke/browser coverage
- **8FA-QS-04** — CI vs local distinction
- **8FA-QS-06** — test data management
- **8FA-QS-07** — performance regression testing
