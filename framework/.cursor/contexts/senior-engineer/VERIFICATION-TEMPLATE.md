# Verification evidence template (Verify phase)

Map each **acceptance criterion** from the brief to **evidence** a reviewer can use. Attach logs, screenshots, or PR comments as needed.

**Brief / ticket link:**

| # | Acceptance criterion (from brief) | Evidence | Pass? (Y/N) | Reviewer notes |
|---|-----------------------------------|----------|---------------|----------------|
| 1 | | e.g. `pnpm lint` output, test name, URL + steps | | |
| 2 | | | | |

## Commands run (local)

Paste abbreviated output or “clean” confirmation:

```text
# always
pnpm lint
pnpm typecheck

# server (Vitest)
pnpm test src/server/...

# client (Vitest, when client touched)
pnpm test src/client/...
pnpm build

# Drizzle (when schema / migrations touched)
pnpm db:migrate:dry-run
```

## Smoke coverage

Document the canonical smoke path for this change. Until a repo-wide automated smoke command exists, list the exact manual coverage used:

| Surface | Steps / URL / API | Result | Notes |
|---------|-------------------|--------|-------|
| Browser flow (React) | | | |
| tRPC procedure (server path, with `agencyId` / `clientId` scoping verified) | | | |
| LLM call site (when touched: Zod parse + cost / latency budget) | | | |
| Outbound integration / webhook (when touched: signature, replay, retry) | | | |
| Risky edge case (if any) | | | |

## Automated / CI

- Pipeline run: (link or “not applicable”)
- Flakes / retries:

## Security / data touchpoints (if any)

- Risk surface:
- Trust boundary:
- `8FA-SEC-*` IDs cited:
- Residual risk / follow-up:

## Sign-off

| Role | Name / date | OK |
|------|-------------|-----|
| Verify (QA / Engineer) | | |
| Optional: Security | | |
