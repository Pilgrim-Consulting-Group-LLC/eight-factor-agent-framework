# 8FA-FE-17 — Refactor migration register

**Stack:** N/A (process artifact)
**Evidence:** `REFACTOR_REGISTER.md` (to be created at repo root)

## Intent

A refactor of this size needs a single tracker that the standards reference, so future PRs cite specific migration items rather than re-debating them. The register keeps track of which slices are migrated, which anti-patterns remain, and in what order work should proceed.

## Rules

1. **`REFACTOR_REGISTER.md` at the repo root** lists every page/module file currently > 500 LOC with:
   - File path
   - Current LOC
   - Target slice in `features/`
   - Refactor status: `pending` | `in-progress` | `done`
   - Blocker (if any)

2. **Every PR that touches a registered file MUST update its row.** Update status, LOC delta, and notes in the same commit.

3. **The register is the source of truth for "is this slice's refactor done."** Standards verification sections that say "every page is in `features/`" point here for the running checklist.

4. **Migration order is documented** (which slice first, why) so AI-assisted batches don't conflict on shared dependencies. Recommended order:
   1. Auth (Login, AcceptInvite, ForgotPassword, ResetPassword, `useAuth`) — small, clear boundaries, forces form/guard/slice patterns to gel
   2. Smallest dashboard pages (< 250 LOC) — quick wins, build muscle memory
   3. Shared contexts (AdminClientContext, ManagingAgencyContext, ThemeContext)
   4. Mid-size pages (300–800 LOC)
   5. Megaliths (Cro, SeoGeo, Roadmap, Email, ClientBiblePage) — done last when all patterns are established

5. **Sub-registers for tracked anti-patterns.** Separate registers with one row per callsite:
   - `as any` occurrences (each must be resolved or annotated with `// 8fa-allow-any:`)
   - `window.location.href` callsites outside `useAuth`
   - Direct `trpc.X.Y.useQuery` calls in component bodies (instead of slice hook wrappers)

6. **CI fails when a PR adds a tracked anti-pattern without removing one** (requires a Semgrep rule per anti-pattern under `.cursor/standards-checks/`).

## Sub-register format (anti-patterns)

```markdown
## as-any register

| File | Line | Pattern | Status |
|------|------|---------|--------|
| src/client/pages/Cro.tsx | 142 | `data as any` | pending |
| src/client/pages/Email.tsx | 87 | `result as any` | done (PR #123) |
```

## Verification

- `REFACTOR_REGISTER.md` exists at repo root.
- Every row in the page-file register has a valid status and a target slice.
- Anti-pattern sub-register counts decrease (or stay flat) with each sprint.
- `rg "\bas any\b" src/client | wc -l` is tracked and decreasing sprint over sprint.

## Companions

8FA-FE-01 (migration rule), 8FA-FE-18 (AI-friendliness — file size ceiling).

## Owner persona

Senior PM (register maintenance) + Senior Engineer (status updates when touching registered files).
