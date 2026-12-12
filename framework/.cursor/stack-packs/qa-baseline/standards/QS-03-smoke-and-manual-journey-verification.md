# QS-03 — Smoke, browser, and manual journey verification

**Applies to:** user-facing flows, route changes, auth flows, dashboards, and other behavior best observed through the browser or an end-to-end path.
**Enforcement:** `peer-review` (QA + reviewer) + `manual-audit:per-PR` for high-risk WUs. Aspirational: `automated:e2e` (Playwright / Cypress) once the project has a stable suite.
**Tier alignment:** required across all tiers when a user-facing surface changes; format of the journey log is `tier: standard` and above.

## Intent

Until the project has stable automated E2E coverage, manual or semi-manual smoke verification must be:

- **explicit**
- **repeatable**
- **scoped to the changed risk surface**

## Expectations

1. Record at least **one primary user journey** touched by the change.
2. Include the **entry point**, **steps taken**, and **expected result**.
3. If backend risk exists without a browser-visible change, include the corresponding **API / data path** in the smoke notes.
4. If a smoke path could not be exercised, **say so explicitly** and capture the gap in the Completion Report.

## Critical-path journey table (project-layer fills in)

Every adopting project should maintain its own list of critical-path journeys in this shape:

| # | Journey | Entry point | Key verification |
|---|---------|-------------|------------------|
| 1 | Login → primary landing | `/login` or SSO entry | Auth succeeds; landing renders with correct tenant data; no permission errors |
| 2 | Primary read flow | (project-specific) | Data loads correctly; tenant scoped; pagination / filters work |
| 3 | Primary write flow | (project-specific) | Mutation persists; UI reflects state; no cross-tenant leakage |
| 4 | Account / settings | (project-specific) | Settings load; save persists; tenant-scoped |
| 5 | Public / unauthenticated surface | (project-specific) | Loads; no PII leak; rate-limited per [SEC-11](../../security-baseline-web/standards/SEC-11-rate-limiting-and-abuse-prevention.md) |
| 6 | Webhook / inbound integration | (project-specific) | Payload accepted; data appears in expected store; error cases return safe responses |

When a journey could not be exercised, record the gap explicitly per expectation 4.

## Browser-flow checklist

- [ ] Route or page loaded successfully
- [ ] Expected loading / error states behaved correctly
- [ ] State change persisted or rendered correctly
- [ ] No obvious regression in permissions, tenant context, or major UX path
- [ ] No visual regression on critical rendering paths
- [ ] Multi-tenant: verified change behaves correctly for the test tenant **without leaking to others**

## Promotion to automated E2E

When the project adds Playwright / Cypress / WebdriverIO / equivalent:

1. Add the command to the project's `RUN-COMMANDS.md`.
2. Add a row to the [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) validation matrix.
3. Treat flaky automated tests under [QS-04](QS-04-ci-gates-and-flake-discipline.md) — retries, quarantine, follow-up items; **do not normalize silent reruns**.

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — evidence and acceptance coverage
- [QS-04](QS-04-ci-gates-and-flake-discipline.md) — CI / flake policy
- **`security-baseline-web/SEC-01`** — auth/public-surface review triggers
- **`security-baseline-web/SEC-02`** — tenant isolation (multi-tenant smoke concerns)
