# Skill: PR / completion report review

Review delivered work — the diff, completion report, and verification evidence — against the unit brief's acceptance criteria and applicable 8FA-QS standards.

## When to use

- A PR is ready for QA review
- A completion report has been filed for a unit of work
- You need to assess whether evidence is sufficient to merge

## Inputs

- PR diff (file changes)
- Completion report or PR description
- Original unit brief (acceptance criteria, in/out scope)
- Verification evidence (test output, smoke notes, screenshots, CI results)

## Steps

### 1. Map acceptance criteria to evidence

For each numbered AC from the unit brief:

| AC # | Criterion | Evidence provided | Sufficient? | Gap |
|------|-----------|-------------------|-------------|-----|
| 1 | … | {test name, smoke step, CI output, or "none"} | Yes / Partial / No | {what's missing} |

Flag any AC with no evidence or only "it works" claims without specifics.

### 2. Assess evidence quality

| Dimension | What to check |
|-----------|---------------|
| **Commands named** | Are exact commands cited (not "ran tests")? Per 8FA-QS-01 rule 2 |
| **CI vs local** | Is it clear which checks were CI-enforced vs local-only? Per 8FA-QS-04 |
| **Smoke coverage** | For user-visible changes: are browser journeys documented? Per 8FA-QS-03 |
| **Data context** | Does evidence state what data was used (tenant, fixtures, seed)? Per 8FA-QS-06 |
| **Error paths** | Were failure modes exercised, not just happy paths? |
| **Performance** | For query/API/rendering changes: are metrics provided? Per 8FA-QS-07 |
| **Gaps declared** | Are uncovered paths stated explicitly rather than omitted silently? |

### 3. Check scope alignment

- Does the diff match the unit brief's in-scope paths?
- Are there changes outside the declared scope? Flag for PM/Architect awareness.
- Were out-of-scope items correctly excluded?

### 4. Review risk tier alignment

Cross-reference the change against 8FA-QS-01 pre-merge expectations:

| Tier | Bar met? | Notes |
|------|----------|-------|
| Low | Docs/meta — minimal evidence acceptable | |
| Medium | Logic in one layer — run or justify skipping tests | |
| High | Cross-stack/auth/tenant — tests + smoke required | |
| Critical | Core analytics — stress test + Architect sign-off required | |

### 5. Produce review verdict

```markdown
## QA Review — {PR or unit title}

**Verdict:** Approved / Approved with conditions / Needs revision

### Evidence assessment

| AC # | Evidence | Sufficient | Gap |
|------|----------|------------|-----|
| … | … | … | … |

### Findings

#### QA-F01 — {finding title}

**Severity:** Critical / High / Medium / Low
**Description:** {what is missing or insufficient}
**Action:** {what must happen before merge}

### Conditions (if applicable)

1. {condition that must be met before merge}

### Signed off

- [ ] All ACs have evidence or explicit waivers
- [ ] Risk tier bar is met per 8FA-QS-01
- [ ] Gaps are documented, not omitted
```

## 8figure-specific checks

- If the diff touches `agencyId` / `clientId`-scoped data (Drizzle queries, tRPC procedures, agents/cron, LLM context), verify tenant-isolation evidence exists per 8FA-SEC-02 + 8FA-DRIZZLE-01
- If the diff includes Drizzle / MySQL query changes that affect a hot path, verify EXPLAIN / regression evidence is present per 8FA-DATA-04 + 8FA-QS-07
- If the diff modifies a tRPC procedure, verify input/output Zod schemas and request/response evidence per 8FA-TRPC-01
- If the diff modifies an LLM call site (prompt, model, tool list, agent), verify Zod-validated output, cost / latency caps, and tenant scoping per 8FA-LLM-01 (and that the rollout is flag-gated per 8FA-DEPLOY-01)
- If the diff modifies an outbound integration or webhook handler, verify idempotency, signature verification, retry/backoff, and timeout evidence per 8FA-INTEGRATIONS-01
- If the diff adds dependencies, check for 8FA-SEC-06 review

## Default companion shards

- **8FA-QS-01** — verification evidence and acceptance mapping
- **8FA-QS-03** — smoke/browser coverage
- **8FA-QS-04** — CI vs local distinction
- **8FA-QS-07** — performance evidence
