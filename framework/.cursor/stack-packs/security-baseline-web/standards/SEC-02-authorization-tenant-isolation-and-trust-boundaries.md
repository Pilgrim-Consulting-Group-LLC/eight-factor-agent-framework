# SEC-02 — Authorization, tenant isolation, and trust boundaries

**Applies to:** permission checks, role changes, tenant-scoping behavior, admin surfaces, and any change where the wrong actor could see or mutate the wrong data.
**Enforcement:** `peer-review` (security manager) + at least one `automated:<tool>` row (integration test asserting cross-tenant denial).
**Tier alignment:** required across all tiers when work touches authorization or tenant scope.

## Intent

Authentication answers "who are you?"; this shard covers "what are you allowed to do?" and "whose data is this?"

## Rules

1. Treat tenant / account isolation as a **server-side guarantee**, not a UI convenience.
2. Do not rely on hidden controls, route guards, or client state alone to enforce access.
3. Any change to role logic, ownership checks, or tenant scoping must identify the trust boundary explicitly in the WU brief, PR, or completion report.
4. Verification MUST include at least one **negative case** when permissions or tenant scope changed.
5. Tenant identifiers passed in URLs / payloads (e.g. `tenant_id`, `account_id`, `org_slug`) are **untrusted** until the backend proves the caller has access to that resource.

## Common risk areas

- Tenant-scoped queries where the tenant filter is added in the application layer (rather than enforced by row-level security at the DB layer).
- Admin and settings surfaces with separate code paths from regular tenant flows.
- Analytics / reporting / export paths that can accidentally cross tenant boundaries because they aggregate from multiple data stores.
- Shortcut or helper endpoints that bypass the main controller / permission flow.
- Background jobs, scheduled tasks, or webhooks that operate outside an authenticated user context.

## Common risk prompts

- Can a user access another tenant's data by changing an ID, route, or request payload?
- Does the backend re-check access even if the UI already filtered the action?
- Did a new shortcut path bypass an existing permission or tenant check?
- Do all data stores (operational DB + analytics DB + cache + search index) enforce the same tenant boundary assumptions?
- Could a background script, export, or downloader / proxy path retrieve data outside the caller's scope?
- Is the tenant filter applied **server-side**, or only via a client-supplied header / cookie?

## Expected evidence

- At least one **negative authorization / tenant case** in the test suite (cross-tenant access attempt → denied with the right status code).
- Clear statement of the **trusted identity source** (e.g. session subject, JWT `sub` claim, mTLS identity).
- Note about **where the tenant / resource check lives** in the backend — middleware? controller? repository? row-level security? — and why that location is the right one.

## Companions

- **SEC-01** — review triggers and public/auth surfaces
- **SEC-09** — OWASP API checklist (Broken Object-Level Authorization, Broken Function-Level Authorization)
- **SEC-10** — CSRF protection for state-changing authorization endpoints
- **`qa-baseline`** stack pack — integration testing and data-isolation discipline
