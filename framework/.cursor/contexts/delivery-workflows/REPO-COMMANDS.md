# 8figure (`mentionstack-portal`) — Repo commands

Paths relative to **repository root** (`/Users/.../8figure/`). The actual application lives under `src/`. Use these when running compile/lint/test checks or **fix-ci**-style validation.

## Working directory

The project's `package.json` lives at `src/package.json`. Almost every command runs from `src/`:

```bash
cd src
```

## Stack-mandatory verifier gates

Run **all three** before declaring a WU complete (in addition to the WU's own `verifier_command`):

| Action | Command | Notes |
|--------|---------|-------|
| Type check | `pnpm check` | `tsc --noEmit` over the whole `src/` tree. Must be clean — no `// @ts-ignore` patches without a paired comment explaining why. |
| Tests | `pnpm test` | `vitest run` (non-watch). |
| Format check | `pnpm format -- --check` | Confirm Prettier hasn't drifted. To auto-fix: `pnpm format`. |

## Dev / build / run

| Action | Command | Notes |
|--------|---------|-------|
| Install | `pnpm install` | Uses `pnpm@10`; respects `pnpm-lock.yaml`. |
| Dev server | `pnpm dev` | `tsx watch` against `server/_core/index.ts` with `NODE_ENV=development`. |
| Production build | `pnpm build` | `vite build` for the SPA + `esbuild` bundle for the server into `dist/`. |
| Production run | `pnpm start` | `node dist/index.js`. |

## Database

Drizzle ORM against MySQL 8 via `mysql2`. Schema + migrations live under `src/drizzle/` (or `drizzle/` per `drizzle.config.ts`).

| Action | Command | Notes |
|--------|---------|-------|
| Generate + apply migrations | `pnpm db:push` | Wraps `drizzle-kit generate && drizzle-kit migrate`. **All schema changes go through this** — no hand-written `ALTER TABLE` in app code. |
| Generate only | `pnpm exec drizzle-kit generate` | Use when you want to inspect the generated SQL before applying. |
| Apply only | `pnpm exec drizzle-kit migrate` | Replays already-generated migrations. |

## Operational scripts

`src/*.mjs` (Klaviyo, Shopify, Slack, sentiment) are stand-alone Node scripts. Run them with `node src/<script>.mjs` after the relevant `.env` is in place. They live under `src/` and `scripts/` — read the script header for required env vars.

## CI quality gates

The 8figure CI matrix should run, at minimum:

| Gate | Command in CI | Why enforced first |
|------|----------------|--------------------|
| Type check | `cd src && pnpm install --frozen-lockfile && pnpm check` | Fast feedback on TS regressions across client / server / shared. |
| Tests | `cd src && pnpm test` | Vitest unit + integration. |
| Format | `cd src && pnpm format -- --check` | Prevents Prettier drift. |
| Standards checks | `bash .cursor/standards-checks/run.sh --changed` | Enforces 8FA-* mechanical rules (currently `8fa-sec-08-no-hardcoded-secrets`). Will grow as more rules are authored. |

Use these same commands locally before opening a PR. CI is the **minimum enforced bar**, not the full validation matrix.

## Security-focused local checks

Use when `8FA-SEC-*` review touches dependency, secret/config, or risky runtime surfaces:

| Surface | Command | Notes |
|---------|---------|-------|
| All dependencies | `cd src && pnpm audit` | Uses `src/pnpm-lock.yaml`. |
| Hardcoded-secrets scan | `bash .cursor/standards-checks/run.sh --ruleset 8fa-sec` | Runs the `8fa-sec-08-no-hardcoded-secrets-ts` Semgrep rule. |
| Dependency licenses (optional) | `cd src && pnpm licenses list` | Useful when adding a new third-party package. |

## CI smoke / E2E

**Status:** No verified repo-wide smoke or Playwright script in `src/package.json` yet. The current canonical fallback is **documented manual smoke evidence** in [`../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) for affected user flows and risky APIs. **8FA-QS-03** and **8FA-QS-04** track how this should evolve.

When a suite is added, expose **one** canonical command and document the exact command plus working directory here (e.g. `cd src && pnpm exec playwright test` or `cd src && pnpm smoke`).
