# Pre-Deploy API UAT — Reference

Detailed reference for the `pre-deploy-api-uat` gate. Read [SKILL.md](SKILL.md) first.

## Components

| File | Role |
|---|---|
| `scripts/uat/lib/config.mjs` | Target resolution (`UAT_TARGET` local/prod), base URLs, `PROD_SAFE`, per-target `.env.local` loader, `pollBackendHealthy`. |
| `scripts/uat/lib/personas.mjs` | The 3 personas + `authenticate` / `getSession`. Prod mode has no hardcoded password (loaded from env / `prod.env.local`). |
| `scripts/uat/lib/ops.mjs` | Fix-loop actions (restart/migrate/reseed/reset/regenerate). **All hard-disabled when `PROD_SAFE`.** |
| `scripts/uat/generate-catalog.mjs` | Builds `tests/uat/uat-catalog.json` from descriptors + live swagger (target-aware via `UAT_API_BASE`). Also parses `core/services/*.http.service.ts` for the real per-op UI endpoints (`uiCrud`) and flags non-convention endpoints in `customCrud` (e.g. `Tenant/CreateTenant`). |
| `scripts/uat/run-api-uat.mjs` | Per-persona API UAT (surfaced GetAll = 200; zero 403s; gating-risk report). Also runs a strict **CREATE → UPDATE → DELETE lifecycle** on one throwaway record for surfaced custom-mapped CRUD (`customCrud`/`uiCrud` + `CUSTOM_CREATE_FIXTURES`) — each step must be 2xx, any non-2xx = hard NO-GO, delete + a `finally` teardown guarantee zero residual records. |
| `scripts/uat/run-crud-uat.mjs` | Strict-2xx Create→Get→Update→Delete per surfaced entity per persona (FK-resolved throwaways via `run-persona-crud`); writes `persona-crud-matrix.json`. Local-only. |
| `scripts/uat/run-endpoint-sweep.mjs` | Full-surface endpoint × 3-persona sweep over the complete swagger `endpoint-catalog.json`: every CRUD endpoint must be 2xx / clean-4xx (never 5xx) when authorized and a clean 403 when not; adopts the CRUD matrix and directly probes the gaps (e.g. `Association/Create`); enforces product GetAll/Create coverage. Local-only. |
| `scripts/uat/run-impersonation-uat.mjs` | Host → tenant impersonation over the real ABP flow; asserts each association is tenant-linked + a tenant-scoped call is 200 + de-impersonation. Read-only (prod-safe). |
| `scripts/uat/run-browser-uat.mjs` | Playwright Chromium console + network check per persona (`UAT_ONLY_ROUTES` to scope). |
| `scripts/uat/run-ui-pack-uat.mjs` | Human-level interactive UI packs (Create/Edit/Delete + `matrix` editor smoke + nav). Default `UAT_UI_PACK=catalog-setup`. |
| `scripts/uat/packs/catalog-setup.mjs` | Catalog & Setup pack definition (16 entities, nav expectations, fill recipes, `crudMode`s). |
| `scripts/uat/lib/browser.mjs` | Shared Playwright login + error collectors + Vite overlay dismiss. |
| `scripts/uat/lib/ui-forms.mjs` | Role/label form helpers + `waitForMatrixReady` for human UI packs. |
| `scripts/uat/preflight.mjs` | Orchestrator / fix-loop / GO–NO-GO (API → CRUD → endpoint sweep → impersonation → browser → human UI pack). |
| `scripts/uat/targets/prod.env.example` | Template for the gitignored `prod.env.local` (live URLs + handover creds). |

## Target modes

`UAT_TARGET` selects the environment:

| Mode | `UAT_TARGET` | API / SPA defaults | Env mutation | Credentials |
|---|---|---|---|---|
| **local** (default) | `local` (unset) | `:44301` / `:4200` | Fix-loop allowed (opt-in flags) | dev seed (`${SMOKE_TEST_PASSWORD}`) |
| **prod / deployed** | `prod` (or `deployed`) | `set via `UAT_API_BASE` / `UAT_SPA_BASE` | **Hard-disabled (`PROD_SAFE`)** | `targets/prod.env.local` (gitignored) |

Prod mode is used by the **the prod/deployed mode** skill. Real handover passwords live only in
`scripts/uat/targets/prod.env.local` (copy from `prod.env.example`) — never committed.

## Environment variables

| Var | Default | Purpose |
|---|---|---|
| `UAT_TARGET` | `local` | `prod`/`deployed` ⇒ live URLs + `PROD_SAFE` (env mutation off) + loads `targets/prod.env.local`. |
| `UAT_API_BASE` | local `:44301` / prod Azure | Backend base (explicit value overrides the target default). |
| `UAT_SPA_BASE` | local `:4200` / prod Azure SWA | SPA base for the browser check. |
| `UAT_IMPERSONATION_SAMPLE` | `2` | How many associations to fully impersonate (chain test). |
| `UAT_IMPERSONATION_TENANT_ID` | unset | Impersonate only this tenant id (else the first N linked). |
| `UAT_TENANT_ID` | `1` | ABP tenant id for tenant personas. |
| `UAT_API_REPO` | `../new-day-api` | new-day-api repo path for restart/migrate. |
| `UAT_HOST_USER/PASS`, `UAT_FRANCHISE_USER/PASS`, `UAT_STUDIO_USER/PASS`, `SC_DEMO_STAFF_PASSWORD` | seeded defaults | Per-persona credential overrides (use for staging/prod). |
| `UAT_MAX_ITERATIONS` | `3` | Fix-loop cycle cap. |
| `UAT_SKIP_BROWSER` | unset | `1` ⇒ API-only gate (CI without a browser). |
| `UAT_BROWSER_PAGE_MS` | `8000` | Per-page navigation timeout. |
| `UAT_BROWSER_MAX_ROUTES` | `0` (all) | Cap routes per persona (debugging). |
| `UAT_UI_PACK` | `catalog-setup` | Comma-separated human UI pack ids (`none` to select none). |
| `UAT_SKIP_UI_PACK` | unset | `1` ⇒ skip human UI pack (GO-WITH-CONDITION when used from preflight after green smoke). |
| `UAT_UI_PACK_ENTITIES` | unset | Comma-separated `entityKey` filter for the pack (debugging). |
| `UAT_UI_CRUD_PERSONA` | `franchiseAdmin` | Persona that performs mutating Create/Edit/Delete. |
| `UAT_UI_VALIDATION` | on | `0` ⇒ disable the thin required-field validation slice. |
| `UAT_CHROMIUM_LOCALHOST_V6` | on | `0` ⇒ disable `MAP localhost [::1]` Chromium arg (rare). |
| `UAT_ALLOW_INSECURE_TLS` | unset | `1` ⇒ allow Node to accept local self-signed HTTPS (`localhost:44301`). **Forbidden under `UAT_TARGET=prod`.** Local `npm run uat:*` scripts set this; never auto-enabled in library code. |
| `UAT_RESTART_BACKEND` | off | `1` ⇒ loop may `pkill`/`dotnet run` the local backend. |
| `UAT_APPLY_MIGRATIONS` | off | `1` ⇒ loop may `dotnet ef database update` (dev DB). |
| `UAT_RESEED` | off | `1` ⇒ loop may run `Prism.Migrator` seed. |
| `UAT_ALLOW_DB_RESET` | off | `1` ⇒ loop may DROP+recreate `StudioCommanderDevDb` (destructive). |
| `UAT_PSQL` / `UAT_PGPASSWORD` | `psql` / `postgres` | psql binary + password for the dev-DB reset. |

## Catalog schema (`tests/uat/uat-catalog.json`)

Each entry: `entityKey`, `title`, `screenKind`, `routeSegment`, `permissionKey`,
`service`, `getAllPath`, `getPath`, `createPath`, `updatePath`, `deletePath`, `uiCrud`,
`customCrud`, `hasCreateUi`, `apiTestable`, `gatingRisk`.

- `apiTestable=false` ⇒ no `GetAll` endpoint (non-CRUD screens: dashboards, persona
  centers, login, reporting platform). These are route-only (browser check still loads them).
- `gatingRisk=true` ⇒ a client-facing surface with **no** `permissionKey`; it cannot be
  hidden per-persona and must be fixed in the descriptor.
- `service` maps `entityKey`→ABP service by `PascalCase` + a small overrides map (e.g.
  `invoice`→`AccountInvoice`), validated against the live swagger.
- `createPath` / `updatePath` / `deletePath` / `getAllPath` / `getPath` reflect the endpoint
  the UI **truly calls**: the generator parses `core/services/*.http.service.ts` and prefers the
  parsed endpoint, falling back to the `<Service>/<Op>` convention when unparseable.
- `uiCrud` = the parsed per-op UI endpoints (or `null` when the service source wasn't parseable).
- `customCrud` = the subset of ops whose UI endpoint **deviates** from convention (e.g.
  `{ "create": "/api/services/app/Tenant/CreateTenant" }`). `counts.customCrud` reports how many
  entries carry a custom-mapped op.

### Custom-endpoint CRUD lifecycle (`run-api-uat`)

For a surfaced entity with a fixtured `customCrud.create`, `run-api-uat` runs a **CREATE → UPDATE →
DELETE lifecycle on one throwaway record** (no real record is touched):

- **CREATE** the real endpoint (`customCrud.create`), require 2xx, resolve the new record id.
  For `Tenant/CreateTenant` (void response) the fixture resolves the new tenant by `tenancyName`
  and the association Guid from host `Association/GetAll`.
- **UPDATE** via `uiCrud.update` / `customCrud.update` (`?Id=<newId>`), require 2xx.
- **DELETE** via `uiCrud.delete` / `customCrud.delete`, require 2xx, then best-effort verify absent.
- Any non-2xx (incl. 5xx) on create/update/delete = **hard NO-GO** (`kind` = `create`/`update`/`delete`
  in the failure record; `preflight` reports these as code defects, never env drift).
- **Self-cleaning:** delete is the primary cleanup; a `finally` **teardown** (e.g. `Tenant/DeleteTenant`
  by `tenancyName`) guarantees the throwaway record is removed even if update/delete fail.
- Fixtures (`CUSTOM_CREATE_FIXTURES` in `run-api-uat.mjs`) author only payloads / id-resolution /
  teardown; **endpoints stay source-driven** from the catalog. A surfaced custom op with no resolvable
  endpoint or no fixture is a non-blocking **coverage gap**, reported (never blindly probed).
- `run-persona-crud`'s `NO_RAW_CREATE` skip for `association` is intentional and documented — its real
  C/U/D lifecycle is covered by this chain against the endpoints the UI actually calls (not stock
  `Association/Create`, which 500s on `TenantId=0`).

## Exit codes

`uat:preflight` / `uat:api` / `uat:browser`: `0` = GO/pass, `1` = NO-GO/fail, `2` = crash,
`3` = browser skipped (chromium not installed → run `npx playwright install chromium`).

## Persona surface model

- `host` is super-admin (backend grants all permissions) ⇒ surfaces every entity.
- `franchiseAdmin` / `studioStaff` surface only entities whose `permissionKey` is in their
  `grantedPermissions` (from `Session/GetCurrentLoginInformations`).
- An entity a persona does NOT surface is **never called** (no tolerated 403).

## Production note

The gate runs against local `:44301` by default. To validate staging/prod, set
`UAT_API_BASE`/`UAT_SPA_BASE` and the credential env vars. Prod schema changes (e.g.
`20260630150000_AddInvoicePaymentLinksToRefund`) must be applied to `NewDayDb` at deploy
time with the prod connection string — see `docs/devops/platform-system-map.md` §4d.
