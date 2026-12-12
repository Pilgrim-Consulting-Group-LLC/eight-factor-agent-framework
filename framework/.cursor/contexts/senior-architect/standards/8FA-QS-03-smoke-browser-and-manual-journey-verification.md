# 8FA-QS-03 — Smoke, browser, and manual journey verification

**Applies to:** user-facing flows, route changes, auth flows, dashboards, and other behavior best observed through the browser or an end-to-end path.

## Intent

Until 8figure has stronger automated E2E coverage, manual or semi-manual smoke verification must still be:

- explicit
- repeatable
- scoped to the changed risk surface

## Expectations

1. Record at least one primary user journey touched by the change.
2. Include the entry point, steps taken, and expected result.
3. If backend risk exists without a browser-visible change, include the corresponding API/data path in the smoke notes.
4. If a smoke path could not be exercised, say so explicitly and capture the gap in the PR or completion report.

## Critical-path journeys

When a change touches any of the surfaces below, smoke-test the corresponding journey. You do not need to test all journeys on every PR — only those whose risk surface was affected.

| # | Journey | Entry point | Key verification |
|---|---------|-------------|------------------|
| 1 | **Login → Dashboard** | `/login` or SSO entry | Auth succeeds, dashboard renders with correct tenant data, no permission errors |
| 2 | **8figure view** | Dashboard → site → 8figure page | 8figure overlay renders on the target URL, click/scroll/move data loads, date-range filter works |
| 3 | **Session recording playback** | Dashboard → recordings list → play | Recording player loads, timeline scrubs correctly, events render in sync |
| 4 | **Site settings** | Dashboard → site → settings | Settings load with current values, save persists, tenant-scoped (no cross-site bleed) |
| 5 | **Billing / subscription** | Dashboard → account → billing | Plan displays correctly, upgrade/downgrade flow completes or shows correct gate, no stale cache |
| 6 | **Snippet installation** | Dashboard → setup / install | Tracking snippet displays with correct site ID, copy-to-clipboard works |
| 7 | **API data path** | `curl` / Postman / tRPC client against the changed procedure | Correct status code, response shape matches the procedure's `.output(...)` Zod schema (8FA-TRPC-01), tenant scoping enforced (8FA-SEC-02) |
| 8 | **Public webhook / ingest** | External POST to tracking or webhook endpoint | Payload accepted, data appears in expected store, error cases return safe responses |

When a journey could not be exercised, record the gap explicitly per expectation 4.

## Browser-flow checklist

- route or page loaded successfully
- expected loading/error states behaved correctly
- state change persisted or rendered correctly
- no obvious regression in permissions, tenant context, or major UX path
- no visual regression on 8figure/recording rendering (where applicable)
- multi-tenant: verified change behaves correctly for the test tenant without leaking to others

## Canonical artifact

Use the `## Smoke coverage` section in [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) as the default recording format until a repo-wide automated smoke command exists.

## Companions

- **8FA-QS-01** — evidence and acceptance coverage
- **8FA-QS-04** — CI/flakes once automation exists
- **8FA-SEC-01** — auth/public-surface review triggers
- **8FA-SEC-02** — tenant isolation (multi-tenant smoke concerns)
- **8FA-FE-01** — frontend UX/state conventions
- **8FA-FE-05** — Core Web Vitals and performance budgets (smoke for performance-sensitive pages)
