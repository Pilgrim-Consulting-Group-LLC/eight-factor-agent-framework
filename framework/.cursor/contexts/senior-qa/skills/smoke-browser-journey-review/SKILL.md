# Skill: Smoke / browser journey review

Review or author smoke verification evidence for user-facing changes. Operationalizes **8FA-QS-03**.

## When to use

- A PR or completion report touches user-visible behavior, routes, auth, or dashboard rendering
- Manual or semi-automated browser verification is the primary evidence layer
- You need to author structured smoke test cases for an engineer to execute
- You need to review smoke evidence already attached to a PR

### Studio Commander (`tigerrock`) — repo-root Playwright

For **descriptor-shaped Playwright** under repo root **`tests/`** (tagged **`@smoke`** / **`@visual`**, catalog runner, stub anchors), use the QA runbook **[`../../studio-commander-playwright-e2e.md`](../../studio-commander-playwright-e2e.md)** (static gates, functional vs visual commands, evidence). Mirrors **`tests/README.md`** in the repo.

## Inputs

- PR diff or completion report
- Acceptance criteria from the unit brief
- Critical-path journey table from **8FA-QS-03**

## Outputs

### When authoring smoke cases

Produce a structured smoke plan:

```markdown
## Smoke plan — {unit or PR title}

### Journey: {journey name from 8FA-QS-03 table, or custom}

| # | Step | Expected result | Pass / Fail / Skipped |
|---|------|-----------------|-----------------------|
| 1 | Navigate to {entry point} | {expected state} | |
| 2 | {action} | {expected result} | |
| … | … | … | |

### Gaps

- {journey or path that could not be exercised and why}
```

### When reviewing smoke evidence

Assess the evidence against these dimensions:

| Dimension | What to check |
|-----------|---------------|
| **Journey coverage** | Does evidence cover the critical-path journeys affected by the change? (8FA-QS-03 table) |
| **Specificity** | Are entry points, steps, and expected results concrete — not "tested the page" |
| **Tenant scoping** | For multi-tenant changes, was isolation verified with at least two tenants? |
| **Error paths** | Were failure modes exercised (auth denied, missing data, invalid input)? |
| **Gaps declared** | Are uncovered paths stated explicitly per 8FA-QS-03 expectation 4? |
| **Browser checklist** | Does the evidence address the 8FA-QS-03 browser-flow checklist items? |

## Browser-flow checklist (from 8FA-QS-03)

- Route or page loaded successfully
- Expected loading/error states behaved correctly
- State change persisted or rendered correctly
- No obvious regression in permissions, tenant context, or major UX path
- No visual regression on 8figure/recording rendering (where applicable)
- Multi-tenant: verified change behaves correctly for test tenant without leaking to others

## 8figure-specific journeys

When the change touches one of these surfaces, verify the corresponding journey or declare a gap:

| Surface | Journey | Key verification |
|---------|---------|------------------|
| Auth | Login → Dashboard | Auth succeeds, dashboard renders with correct tenant data |
| 8figure view | Dashboard → site → 8figure page | Overlay renders, click/scroll/move data loads, date filter works |
| Session recordings | Dashboard → recordings list → play | Player loads, timeline scrubs, events render in sync |
| Site settings | Dashboard → site → settings | Settings load with current values, save persists, tenant-scoped |
| Billing | Dashboard → account → billing | Plan displays correctly, upgrade/downgrade flow completes |
| Snippet install | Dashboard → setup / install | Snippet shows correct site ID, copy works |
| tRPC path | tRPC client / `curl` against the changed procedure | Correct status, response matches the procedure's `.output(...)` Zod schema (8FA-TRPC-01), tenant scoped (8FA-SEC-02) |
| Webhook / ingest | External POST to endpoint | Payload accepted, data appears in expected store |

## Escalation

- If a change is **High** or **Critical** tier per 8FA-QS-01 and no smoke evidence exists, flag as a blocking gap.
- If smoke reveals a tenant-isolation concern, escalate to **Security** (8FA-SEC-02).

## Default companion shards

- **8FA-QS-01** — evidence and acceptance mapping
- **8FA-QS-03** — smoke, browser, and manual journey verification
- **8FA-SEC-01** — auth/public-surface triggers
- **8FA-SEC-02** — tenant isolation
- **8FA-FE-01** — frontend UX/state conventions
