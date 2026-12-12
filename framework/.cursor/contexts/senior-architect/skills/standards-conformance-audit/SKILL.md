# Skill: Standards conformance audit

Run the **REVIEW-CHECKLIST** against a PR, diff, or completed unit of work. Produce a filled checklist with Y/N/NA per check and findings for any failures.

## When to use

- "audit against standards" / "run the review checklist" / "conformance check"
- Post-implementation review of a completed unit
- PR review gate before merge
- Spot-check of a feature area for standards drift

## Inputs

- PR diff, code files, or completed unit of work
- The 8FA-* IDs cited for the work (from the brief, unit file, or PR description)
- [`../../standards/REVIEW-CHECKLIST.md`](../../standards/REVIEW-CHECKLIST.md)
- Relevant 8FA-* standard shards for any "N" findings that need deeper context

## Outputs

1. **Filled checklist** — Y/N/NA for every check under the cited 8FA-* standards
2. **Failure findings** — for each "N" answer: what failed, why, and recommended fix
3. **Coverage assessment** — whether the cited 8FA-* set was correct or needs additions

## Steps

### 1. Determine the applicable checklist sections

From the cited 8FA-* IDs, identify which sections of REVIEW-CHECKLIST.md apply:

| Cited standard prefix | Checklist sections to fill |
|-----------------------|---------------------------|
| 8FA-NODE-* | Node.js / TypeScript server |
| 8FA-ARCH-* | Vertical slices, ports & adapters, glue, composition root |
| 8FA-TRPC-* | tRPC procedures and routers |
| 8FA-DRIZZLE-* | Drizzle repos and migrations |
| 8FA-FE-* | React 19 + Vite 7 client |
| 8FA-DATA-* | MySQL data stores, lifecycle, DR |
| 8FA-LLM-* | LLM integrations and prompt safety |
| 8FA-INTEGRATIONS-* | Outbound HTTP, webhooks, integration jobs |
| 8FA-SEC-* | Security |
| 8FA-QS-* | QA |
| 8FA-OBS-* | Observability and correlation |
| 8FA-DEPLOY-* | Rollout and feature flags |
| 8FA-TEST-* | Contract / integration testing |
| 8FA-SA-* | Cross-cutting: simplicity, output contracts |
| 8FA-SOLID-01 | Cross-cutting: SOLID |
| 8FA-AI-01 | Cross-cutting: AI output validation |

If no 8FA-* IDs were cited, run **Standards selection** first to determine the correct set.

### 2. Review code against each check

For each applicable check in the checklist:

1. **Read the check statement** — understand what it requires
2. **Examine the code** — look at the diff, affected files, or unit deliverables
3. **Record Y/N/NA** — Y if the check passes, N if it fails, NA if the check genuinely does not apply to this change
4. **For N answers** — open the corresponding 8FA-* standard shard to identify the specific rule being violated

Do not mark NA to avoid work. NA means the check's subject (e.g., caching, file uploads, CORS) is not present in the change at all.

### 3. Assess standards coverage

After filling the checklist, verify that the cited 8FA-* set was complete:

- Are there checklist sections that apply to the code but were not in the cited set?
- Are there cited standards whose checklist sections are entirely NA (possibly over-cited)?
- Should companion standards be added based on what the code actually does?

### 4. Produce the audit

Write the audit in this format:

```markdown
# Standards Conformance Audit — {scope description}

**Date:** {date}
**Reviewer:** Senior Architect
**8FA-* IDs cited:** {list}
**Files reviewed:** {count}

## Checklist results

### {8FA-XX-NN} — {standard title}

| # | Check | Result | Notes |
|---|-------|--------|-------|
| 1 | {check text} | Y / N / NA | {context if N or notable} |

### {8FA-XX-NN} — …

## Failures

### CONF-01 — {standard ID}: {failure title}

**Check:** #{check number} — {check text}
**Result:** N
**Evidence:** {what was found in the code}
**Standard rule:** {specific rule from the 8FA-* shard}
**Recommendation:** {fix}

### CONF-02 — …

## Standards coverage

- Cited set correct: {Yes / Needs additions / Over-cited}
- Missing standards: {list or "none"}
- Over-cited standards: {list or "none"}

## Summary

| Category | Total | Pass | Fail | NA |
|----------|-------|------|------|----|
| {prefix} | {n} | {n} | {n} | {n} |

**Verdict:** {All pass / Pass with minor findings / Needs remediation}
```

## 8figure-specific checks

- Always include 8FA-SEC-01 baseline when the change touches auth, routes, tRPC procedures, or user input
- Drizzle query changes: verify 8FA-DRIZZLE-01 + 8FA-DATA-04 — tenant predicate (`agencyId` and where applicable `clientId`) is present on every query, including JOINs, and `EXPLAIN ANALYZE` confirms an index is used
- Any new public Express route, tRPC procedure family, or webhook surface must trigger 8FA-SEC-07 checks even if not originally cited; webhooks additionally trigger 8FA-INTEGRATIONS-01
- Any new LLM call site must trigger 8FA-LLM-01 even if not originally cited
- Any new outbound HTTP call must trigger 8FA-INTEGRATIONS-01 even if not originally cited
- Multi-tenant queries: verify tenant scoping at the repo level, not just the procedure level (8FA-SEC-02 check #1)
