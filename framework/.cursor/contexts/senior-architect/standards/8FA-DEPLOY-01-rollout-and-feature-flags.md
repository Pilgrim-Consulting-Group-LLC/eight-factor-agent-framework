# 8FA-DEPLOY-01 — Rollout and feature flags

**Applies to:** any change that benefits from incremental rollout — new features, risky refactors, auth/tenant changes, schema migrations with new code paths, integration cutovers, and changes to LLM prompts, tools, or models.

## Intent

Provide concrete patterns for feature flags, canary releases, and dark launches in 8figure's stack (Express + tRPC + Drizzle + MySQL on the server, React 19 + Vite 7 on the client). The framework-level `docs/framework/RELEASE-ROLLBACK.md` covers rollback policy; this shard covers **how** to implement safe, incremental rollout.

## Feature flag patterns

### Server (Express + tRPC)

Use a single `FeatureFlagService` exposed on `AppContext`, never direct env reads inside services or routers:

1. **Env-based flags:** Read at boot from the typed env loader (8FA-NODE-04). Suitable for global on/off behavior that does not vary per tenant.
2. **DB-backed flags:** A `feature_flags` table with columns `flag_key`, `enabled` (boolean), `agency_ids` (JSON array, null = all), `client_ids` (JSON array, null = all), `percentage` (0–100), `updated_at`. Suitable for tenant-scoped or percentage-based rollout.
3. **Evaluation:** `ctx.featureFlags.isEnabled(key, { agencyId, clientId })` returns a boolean. Cache flag rows in memory per-request only — never across requests, so flag flips take effect on the next request without a deploy.
4. **Branching:** Both code paths must work in production. Do not delete the old path until cleanup is scheduled.

```ts
if (ctx.featureFlags.isEnabled("new-narrative-pipeline", { agencyId: ctx.agencyId })) {
  return newNarrativeService.generate(input);
}
return legacyNarrativeService.generate(input);
```

### Client (React 19 + Vite 7)

1. **Build-time flags:** Use `import.meta.env.VITE_*` for flags that are environment-specific and do not need to vary per tenant. Verify they are NOT secrets — `VITE_*` ships to the browser bundle.
2. **Server-driven flags:** For tenant-scoped flags, expose evaluation via a tRPC `featureFlags.get` query that returns the flags for the current agency/client. Cache via TanStack Query (8FA-FE-04) and re-fetch on session/tenant change.
3. **Component gating:** Use a single `useFeatureFlag('flag-key')` hook that reads from the TanStack Query cache. Components conditionally render based on the boolean value. No `localStorage` flag overrides in production.

### Flag lifecycle

| Phase | Action |
|-------|--------|
| **Create** | Add flag row with `enabled: false`. Deploy code that reads the flag. Both paths must work. |
| **Roll out** | Enable for specific agencies, then a percentage. Monitor errors, latency, LLM cost, and integration sync success rates. |
| **Full rollout** | Set to 100% / all agencies. Hold for one release cycle. |
| **Clean up** | Remove the flag check and the old code path. Delete the flag row and any `feature_flags` migration scaffolding. Stale flags are tech debt and a footgun for reviewers. |

## Canary and dark launch

### Per-agency canary

Roll out to a small set of agencies before enabling for all:

1. Identify 2–3 representative agencies (mix of data volumes, integration counts, plan tiers, LLM usage patterns).
2. Enable the flag for those agencies only.
3. Monitor for 24–48 hours: error rates, p95 latency, LLM cost / token deltas, integration sync failure deltas, support tickets.
4. If clean, expand to 25% → 50% → 100%.

### Dark launch

Deploy new functionality behind a flag that is never exposed to the UI:

1. New code path executes in parallel with the old one (dual-write to a shadow table, shadow LLM call against an alternative model, etc.).
2. Compare outputs (sample diffs, hash compare) or measure performance without user impact.
3. When confident, switch the flag to expose the new path; only then start the cleanup countdown for the old path.

## Mandatory flag-gated rollout

The following change types MUST use feature flags for rollout:

- Auth or session changes (8FA-SEC-01, 8FA-SEC-02 scope)
- Tenant isolation boundary changes (changes to `agencyProcedure`, repository tenant predicates)
- Drizzle schema migrations that change query behavior (any `expand` step where readers/writers diverge — see 8FA-DATA-01)
- Payment or billing flow changes (Stripe integration)
- New third-party integration activation (Meta, Google, etc. — see 8FA-INTEGRATIONS-01)
- LLM prompt changes, tool-set changes, or model swaps that affect customer-visible output (8FA-LLM-01)

## Rollback

Tie to the existing rollback policy in `{DOCS_ROOT}/framework/RELEASE-ROLLBACK.md`:

1. **Flag-based rollback:** Disable the feature flag. No deployment needed. This is the fastest path and MUST be the default for the change types listed above.
2. **Deployment rollback:** If the flag itself is broken, or if the change is not flag-gated, follow the standard deployment rollback procedure. Drizzle migrations follow `expand-then-contract` (8FA-DATA-01) so a code rollback does not require a schema rollback.
3. **Data rollback:** If the change wrote data in a new format, the rollback plan must address data compatibility (forward fix, dual-read, or backfill). Document this in the unit brief.
4. **LLM rollback:** Prompt / tool / model changes roll back via the flag plus a re-pin of the prompt file revision (8FA-LLM-01 R7). Costs already incurred are not recoverable; confirm the budget cap held during the rollout window.

## Companions

- **8FA-NODE-04** — typed env loader (env-based flags)
- **8FA-DATA-01** — Drizzle migrations and `expand-then-contract` (mandatory companion for schema changes behind a flag)
- **8FA-TRPC-01** — tRPC procedure base classes (where flag evaluation is wired through `AppContext`)
- **8FA-FE-04** — React data fetching (where `useFeatureFlag` reads from TanStack Query)
- **8FA-SEC-02** — authorization, tenant isolation, and trust boundaries (mandatory flag gating)
- **8FA-INTEGRATIONS-01** — outbound integration activation behind flags
- **8FA-LLM-01** — LLM prompt / tool / model rollouts behind flags
- **8FA-OBS-01** — observability and correlation (rollout health metrics)
