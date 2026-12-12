---
name: pre-deploy-api-uat
description: >-
  Mandatory pre-deploy UAT gate for Studio Commander. Runs an exhaustive,
  persona-driven UAT of every client-facing entity API and page across all three
  user types (host, franchiseAdmin, studioStaff) and BLOCKS promotion until every
  surfaced call returns 200, there are zero 403s, and zero browser console/network
  errors. Use this BEFORE any production promotion — whenever the user asks to
  deploy, promote, ship, release, or "go live" (Azure SWA frontend + Azure New Day
    API). Operates as an automated rebuild→migrate→restart→regenerate→re-test
  fix-loop and emits GO / NO-GO.
---

# Pre-Deploy API UAT Gate

This skill is a **mandatory gate**. When the user asks to **deploy / promote / ship /
release / go live** (Azure SWA SC Frontend or Azure New Day API), run this gate FIRST.
**Do not deploy unless the gate emits `GO`.**

## One-command kickoff

```bash
cd new-day
# Prerequisites: API on :44301, SPA on :4200, seeded personas (admin / tenantadmin / studiostaff)
npm run uat:preflight
```

Catalog & Setup human UI pack only (while iterating on the pack):

```bash
npm run uat:ui:catalog-setup
# scope: UAT_UI_PACK_ENTITIES=program,rolePermissionTemplate npm run uat:ui:catalog-setup
```

With local fix-loop remediations enabled:

```bash
UAT_RESTART_BACKEND=1 UAT_APPLY_MIGRATIONS=1 UAT_RESEED=1 npm run uat:preflight
```

## Target modes

| Mode | When | Target | Command |
|---|---|---|---|
| **local** (default) | BEFORE deploy — the gate | LOCAL (`:44301` + `:4200`) | `npm run uat:preflight` |
| **prod / deployed** | AFTER deploy — certify live | your deployed API + SPA (set `UAT_API_BASE`/`UAT_SPA_BASE`) | `npm run uat:preflight:prod` |

Both modes share the same `scripts/uat/` runner. Run the local gate before deploying, then
re-run against the deployed site after deploying. In prod/deployed mode
(`UAT_TARGET=prod`) every environment-mutating fix-loop action is **hard-disabled** (read-only).
Human UI packs are also skipped under `PROD_SAFE` (they mutate data).

## Prerequisites

| Requirement | How |
|---|---|
| **API up** | `new-day-api` on **https://localhost:44301** (swagger `200`). Local `npm run uat:*` sets `UAT_ALLOW_INSECURE_TLS=1` (forbidden under `UAT_TARGET=prod`). |
| **SPA up** | `cd frontend && npm run start:local-api` → **http://localhost:4200** (proxy → :44301). Required for browser smoke **and** human UI packs. |
| **Seed users** | `admin` / `tenantadmin` / `studiostaff` with password `${SMOKE_TEST_PASSWORD}` (local). Missing `studiostaff` → reseed Migrator (`UAT_RESEED=1`), never skip the persona. |
| **Playwright Chromium** | `npx playwright install chromium` (missing → UI pack / browser = GO-WITH-CONDITION). |
| **DB** | Local `StudioCommanderDevDb` migrated + seeded. |

Chromium is launched with `--host-resolver-rules=MAP localhost [::1]` so IPv6-only `ng serve` still works without changing the page origin (CORS stays on `localhost:4200`).

## Contract (what "pass" means)

For **each** persona — `host`, `franchiseAdmin`, `studioStaff`:

1. Every API call the persona's UI actually surfaces returns **200 OK** (or the documented expected status).
   This includes **every CRUD endpoint the UI truly calls** — not just descriptor-convention
   `<Entity>/Create|GetAll|Update|Delete`, but also **custom-mapped endpoints** parsed from the
   hand-authored `core/services/*.http.service.ts` (e.g. create-association posts to
   `Tenant/CreateTenant`, not `Association/Create`). A **5xx on any surfaced CRUD endpoint is a
   hard NO-GO** — never a soft/non-blocking warning. Genuinely *unsurfaced* negative paths
   (an entity a persona never renders a Create/Edit control for) remain non-blocking.
2. **Zero 403s.** A 403 is NOT acceptable: if a persona lacks a permission, the UI must
   not render the nav/route/widget and must never issue the call. A 403 = a **frontend
   gating bug to fix** (gate via the descriptor `navigation.permissionKey` / permission
   registry / `*scHasPermission` / route guard), descriptor-driven where possible.
3. **Zero browser console errors and zero failed/non-2xx network requests** on every page the persona surfaces.
4. **Host → tenant impersonation works.** Every association is linked to a tenant (an
   association with no tenant link is a FAIL — the exact "This association is not linked to
   a tenant" UI condition), and the real impersonation flow
   (`Tenant/GetTenantAdminUserId` → `Account/ImpersonateTenant` →
   `TokenAuth/ImpersonatedAuthenticate`) yields a tenant-scoped token whose `Member/GetAll`
   returns 200, and `BackToImpersonator` de-impersonates. See `run-impersonation-uat.mjs`.
5. **Human-level UI packs (local)** — interactive Playwright flows that mirror a QA person:
   navigate → Create (unique data) → assert row → Edit → assert update → Delete (confirm) →
   assert gone, plus persona **nav visibility** assertions, plus **matrix/editor** smokes for
   non-CRUD catalog screens. The first pack is **Administration → Catalog & Setup**
   (`UAT_UI_PACK=catalog-setup`). Failures are **NO-GO** locally unless the pack is explicitly
   skipped (`UAT_SKIP_UI_PACK=1` → GO-WITH-CONDITION). Prod/deployed mode skips the pack
   (mutating). Honest conditioned skips (rare) are reported with reasons — never fake-passed.

Permission-gating is verified at the **UI/descriptor level** (every client-facing entity
has a `navigation.permissionKey`; a persona without that permission does not surface it),
never by hitting the API and tolerating a 403.

### Full preflight stages (order)

| # | Stage | Script / entry | Local | Prod |
|---|---|---|---|---|
| 1 | Health + catalog regen | `generate-catalog.mjs` → `tests/uat/uat-catalog.json` + `endpoint-catalog.json` | yes | yes |
| 2 | API UAT (surfaced GetAll + custom C/U/D lifecycle) | `run-api-uat.mjs` | yes | yes |
| 3 | Persona CRUD matrix (strict 2xx) | `run-crud-uat.mjs` / `run-persona-crud` | yes | skipped (mutating) |
| 4 | Endpoint × 3-persona sweep | `run-endpoint-sweep.mjs` | yes | skipped (mutating) |
| 5 | Host → tenant impersonation | `run-impersonation-uat.mjs` | yes | yes |
| 6 | Browser smoke (console + network) | `run-browser-uat.mjs` | yes | yes |
| 7 | **Human UI packs** (Catalog & Setup) | `run-ui-pack-uat.mjs` | yes | **skipped (`PROD_SAFE`)** |

Orchestrator: `scripts/uat/preflight.mjs`. GO only when every required stage passes.

### Full-surface endpoint sweep (endpoint × 3-persona matrix)

The descriptor-driven stages only exercise the surfaces the SPA renders — so a raw 500 on
a conventional-but-UI-unused endpoint (the `Association/Create` class: a generic
"An internal error occurred" with **no validationErrors**, where the UI actually creates via
`Tenant/CreateTenant`) sails straight through. The **endpoint sweep** closes that hole:

1. **Complete catalogue from the source of truth.** `generate-catalog.mjs` parses the live
   swagger and writes `tests/uat/endpoint-catalog.json` — EVERY
   `/api/services/app/<Service>/<Op>` the backend exposes (Create/Get/GetAll/Update/Delete +
   custom actions), classified by op. It is regenerated every run so it can never go stale.
2. **Matrix = every CRUD endpoint × all 3 personas.** For each endpoint and persona:
   - **Authorized** → must be **2xx** or a clean, well-formed **4xx** (validationErrors / ABP
     error envelope). It must **NEVER be a 5xx** — any 500 (including generic-message 500s
     with no validationErrors) is a **HARD FAIL**.
   - **Not authorized** → must be a clean **401/403**, never a 5xx (a crash instead of a gate
     is a fail).
3. **No duplicated work / no false 500s.** For product entities whose Create/Update/Delete the
   FK-resolved CRUD matrix (`run-persona-crud`) already classified, the sweep **adopts** that
   result. It **directly probes only the gaps** — the conventional endpoints the other stages
   skip (e.g. `Association/Create`, which `run-persona-crud` marks `NO_RAW_CREATE`).
4. **Coverage enforcement.** Every product GetAll/Create endpoint must be classified for a
   persona or the gate **FAILS** (coverage can never silently regress). Get/Update/Delete for
   entities that cannot be created standalone (association, failed-create entities) are
   reported as **delegated** (their lifecycle is covered by the api-uat custom-endpoint chain /
   CRUD matrix). Framework/aux services (stock ABP, reporting scaffolding, demo endpoints) are
   catalogued and read-probed but are **report-only** (they need bespoke args/fixtures) — they
   never block the gate.
5. **Safety.** The sweep MUTATES, so it is **local-only** (hard-disabled under `UAT_TARGET=prod`).
   It never fabricates ids for Update/Delete (an EntityNotFound update itself 500s in ABP — a
   framework artifact), never echoes/mutates a real seed row (an `Association/Update` flipping
   `associationStatus` would deactivate a live tenant), and only deletes a throwaway it created.

The GO/NO-GO output includes a per-persona coverage summary (product 2xx / clean-4xx / 403 /
5xx-FAIL counts, GetAll+Create hard coverage, Get/Update/Delete delegated, framework
report-only).

## Personas (discovered, not guessed)

Persona resolution is `SessionAppService.ResolvePersona`: no tenant ⇒ `host`; tenant +
StudioAdmin/StudioStaff role ⇒ `studioStaff`; tenant + no studio role ⇒ `franchiseAdmin`.
Login: `POST /api/TokenAuth/Authenticate` (`userNameOrEmailAddress`/`password`, header
`Abp-TenantId` for tenant personas). Seeded local-dev creds:

| Persona | Username | Password | Abp-TenantId |
|---|---|---|---|
| host | `admin` | `${SMOKE_TEST_PASSWORD}` | (none) |
| franchiseAdmin | `tenantadmin` | `${SMOKE_TEST_PASSWORD}` | `1` |
| studioStaff | `studiostaff` | `${SMOKE_TEST_PASSWORD}` (or `SC_DEMO_STAFF_PASSWORD`) | `1` |

`studiostaff` is created by `StudioCommanderDemoStaffSeeder` (skipped in Production). If it
is missing, reseed (see loop) — never weaken the gate to skip a persona.

**Prod credentials differ** (the local `${SMOKE_TEST_PASSWORD}` was rotated off on prod). The live handover
passwords are supplied via the gitignored `scripts/uat/targets/prod.env.local` in prod mode
(never committed) — see the prod/deployed mode.

## How to run the gate

```bash
cd new-day
npm run uat:preflight          # full gate: catalog → API → CRUD → endpoints → impersonation → browser → human UI pack → GO/NO-GO
```

Granular steps (for debugging):

```bash
npm run uat:catalog        # regenerate tests/uat/uat-catalog.json + endpoint-catalog.json (descriptors + live swagger)
npm run uat:api            # per-persona API UAT (surfaced GetAll must be 200; zero 403s)
npm run uat:endpoints      # full-surface endpoint × 3-persona sweep (every CRUD endpoint; fail-closed on any 5xx)
npm run uat:impersonation  # host → tenant impersonation over the real ABP flow
npm run uat:browser        # Playwright: per-persona console + network errors must be zero
npm run uat:ui:catalog-setup   # human-level Catalog & Setup pack only (franchiseAdmin CRUD + 3-persona nav)
# or: UAT_UI_PACK=catalog-setup npm run uat:ui
# scope entities: UAT_UI_PACK_ENTITIES=program,tag npm run uat:ui:catalog-setup
```

### Human-level UI pack (Catalog & Setup)

| Concern | Behavior |
|---|---|
| **Pack id** | `catalog-setup` (default `UAT_UI_PACK`; packs live under `scripts/uat/packs/`) |
| **When it runs** | Inside `uat:preflight` after browser smoke, **local only** (skipped under `UAT_TARGET=prod` / `PROD_SAFE`) |
| **Primary CRUD persona** | `franchiseAdmin` (`UAT_UI_CRUD_PERSONA` override) |
| **Nav assertions** | All 3 personas: host must **not** see Administration → Catalog & Setup; franchiseAdmin sees group + all granted leaves; studioStaff sees only session-granted subset |
| **Per entity (`full`)** | Deep-link list → Add → fill required → Create → assert identity → Edit/Save → Delete/confirm → assert removed; console/network ≥400 fail the entity. With `UAT_KEEP_DATA=1`, Delete is skipped so the edited row remains for human inspection. |
| **Identity names** | Realistic Tigerrock Martial Arts Studio labels with a short `TR-MMDD-xxxx` suffix (see `scripts/uat/packs/catalog-setup.mjs`) — not `UAT-uuid` junk |
| **Matrix mode** | Non-CRUD editors (e.g. `rolePermissionTemplate`): load page → open first role → assert permission tree → **Save permissions** no-op. Broken page/API/empty roles = **hard FAIL** (not a silent skip). |
| **Conditioned skips** | `crudMode: 'skip'` only when truly out of pack scope — reported with reason; prefer `matrix` so failures still fail the gate. |
| **Validation slice** | One representative empty Create (program) — soft-skip if flaky (`UAT_UI_VALIDATION=0` to disable) |
| **Gate** | Pack failure → **NO-GO**. `UAT_SKIP_UI_PACK=1` or playwright missing → **GO-WITH-CONDITION** |
| **API matrix** | Catalog entities including `achievementCategory` are in `tools/generator/backend/api-test-catalog.json` (`npm run api:generate-catalog --prefix tools/generator`) so `run-crud-uat` matrices them like peers |

#### Catalog & Setup entity modes (current)

| entityKey | UI mode | Notes |
|---|---|---|
| Most list catalogs (program, tag, …) | `full` | Create → Edit → Delete |
| `contractTemplate` | `full` | List Edit/Delete are not TipTap-gated; franchiseAdmin has Templates.Edit. Create navigates to detail — runner returns to list. |
| `roleTypeDefinition` | `full` | Search forwarded as ABP `Search` (name contains) via scaffold-once HTTP service. |
| `rolePermissionTemplate` | `matrix` | Hand-authored Role Permissions editor (not generated CRUD list). |

#### Env flags (UI pack)

| Var | Default | Purpose |
|---|---|---|
| `UAT_UI_PACK` | `catalog-setup` | Comma-separated pack ids (`none` to select none) |
| `UAT_SKIP_UI_PACK` | unset | `1` ⇒ skip pack (GO-WITH-CONDITION from preflight) |
| `UAT_UI_PACK_ENTITIES` | unset | Comma-separated `entityKey` filter |
| `UAT_UI_CRUD_PERSONA` | `franchiseAdmin` | Mutating persona |
| `UAT_UI_VALIDATION` | on | `0` ⇒ disable required-field slice |
| `UAT_KEEP_DATA` | unset | `1` ⇒ skip Delete after Create/Edit so one row per screen remains visible in the app (alias: `UAT_SKIP_DELETE=1`). Use for human inspection — not a seed/fixture path. |

Leave-data (human inspection) run — real UI Create/Edit via Playwright, Delete skipped:

```bash
UAT_KEEP_DATA=1 npm run uat:ui:catalog-setup
```

#### How to add a future UI pack

1. Create `scripts/uat/packs/{pack-id}.mjs` exporting a pack object:
   `{ id, title, entities[], nav, validationEntityKey?, makeUnique? }`
2. Each entity: `entityKey`, `routeSegment`, `navLabel`, `permissionKey`, `addButtonLabel`,
   `searchAriaLabel`, `crudMode` (`full` \| `create-delete` \| `create-only` \| `matrix` \| `skip`),
   `fillCreate` / `fillEdit` (omit for `matrix`).
3. Register it in `UI_PACKS` (either export from the new file and merge in
   `run-ui-pack-uat.mjs`, or re-export via `packs/catalog-setup.mjs` → `UI_PACKS`).
4. Add npm script if useful: `"uat:ui:{pack-id}": "UAT_ALLOW_INSECURE_TLS=1 UAT_UI_PACK={pack-id} node scripts/uat/run-ui-pack-uat.mjs"`.
5. Wire nav expectations per persona; keep PROD_SAFE non-mutating (pack already skipped).
6. Prefer `matrix` over `skip` for custom editors so broken pages fail the gate.

> `uat:endpoints` adopts the FK-resolved CRUD matrix, so run it inside `uat:preflight` (or
> after `uat:api` + the CRUD stage) for matrix-backed coverage. Run standalone it still
> directly probes the gaps (incl. `Association/Create`).

**Deployed-site (prod) variants** — same runner, live URLs, read-only (see the prod/deployed mode):

```bash
npm run uat:preflight:prod       # certify the LIVE site (UAT_TARGET=prod; env mutation disabled)
npm run uat:api:prod
npm run uat:impersonation:prod
```

### Target modes & credentials

`UAT_TARGET` selects the target: `local` (default; `:44301`/`:4200`, dev creds `${SMOKE_TEST_PASSWORD}`) or
`prod` (live Azure API + Azure SWA SPA). In prod mode the runner loads a **gitignored**
`scripts/uat/targets/prod.env.local` (copy from `prod.env.example`) for the live handover
credentials — real passwords are never committed.

The catalog is **descriptor-driven and regenerated every run** (from
`frontend/src/app/descriptors/screens/*.descriptor.json` + the live swagger surface) — it
is never a hand-maintained list. In addition to descriptor convention, the generator
**parses `frontend/src/app/core/services/*.http.service.ts`** to record the *actual* ABP
endpoint each service's create/update/delete/list/get method calls (`uiCrud`), and flags any
op whose endpoint deviates from the `<Service>/<Op>` convention in `customCrud` (e.g.
`association → { create: Tenant/CreateTenant }`). This is what makes the catalog reflect the
endpoint the UI truly calls, so custom-mapped write paths are exercised rather than missed.

**Custom CRUD endpoints are asserted as a strict CREATE → UPDATE → DELETE lifecycle.** For each
surfaced entity whose `customCrud.create` deviates from convention (and whose Create UI is
surfaced), `run-api-uat` runs a full lifecycle on **one throwaway record** so no pre-existing/real
record is ever mutated or deleted:

1. **CREATE** — POST a realistic payload to the *real* create endpoint; require **2xx**; capture the
   new record's id (for `Tenant/CreateTenant`, which returns void, resolve the new tenant by its
   unique `tenancyName` and the association Guid from host `Association/GetAll`).
2. **UPDATE** — PUT a realistic mutation to the entity's real update endpoint (`uiCrud.update` /
   `customCrud.update`, `?Id=<newId>`); require **2xx**.
3. **DELETE** — DELETE the same record via the real delete endpoint (`uiCrud.delete` /
   `customCrud.delete`); require **2xx**, then best-effort verify it's gone (GetAll absent).

Any non-2xx (5xx / 4xx / 401 / 403) on the surfaced create, update, **or** delete is a **hard
NO-GO**. The lifecycle self-cleans: delete is the primary cleanup, and a **guaranteed best-effort
teardown runs in a `finally`** (e.g. `Tenant/DeleteTenant` by `tenancyName`) so the throwaway
record is removed even if update/delete fail — zero residual probe records.

Fixtures live in `CUSTOM_CREATE_FIXTURES` (`run-api-uat.mjs`) keyed by the create endpoint —
they author the create payload, id-resolution, update-mutation payload, verify-gone check, and
teardown; the update/delete **endpoints** come from the source-parsed catalog (`uiCrud`/`customCrud`),
so endpoint discovery stays source-driven (only payloads are authored, mirroring `run-persona-crud`'s
`PAYLOAD_AUGMENT`). A surfaced custom create/update/delete whose endpoint can't be resolved or that
lacks a fixture is reported as a non-blocking **coverage gap** (register a fixture) rather than
blindly probed. `run-persona-crud`'s `NO_RAW_CREATE` skip for `association` is intentional — its real
C/U/D lifecycle is covered here against the endpoints the UI actually calls, not the stock
`Association/Create` (which 500s on `TenantId=0`).

## GO / NO-GO rules

| Verdict | When |
|---|---|
| **GO** | All required stages green (API, CRUD, endpoints, impersonation, browser, human UI pack when local). |
| **GO-WITH-CONDITION** | API (+ browser when run) green but browser/UI pack skipped (no Chromium / `UAT_SKIP_UI_PACK=1`). Not deploy-ready for UI-critical releases. |
| **NO-GO** | Any hard-fail stage: 5xx on surfaced CRUD, 403 on surfaced call, impersonation fail, browser console/network errors, UI pack entity/nav/matrix fail, endpoint-sweep 5xx / coverage gap. |

**Never weaken PROD_SAFE** — prod mode must stay non-mutating (no CRUD matrix, no endpoint write probes, no human UI pack).

## The fix-loop (rebuild → migrate → restart → regenerate → re-test)

`npm run uat:preflight` runs this loop (cap `UAT_MAX_ITERATIONS`, default 3) and **only
emits GO when the full UAT passes**. Each cycle:

```
Task Progress (one cycle):
- [ ] 1. Health: poll backend swagger (:44301). If down → restart backend, wait for health.
- [ ] 2. Regenerate the catalog (uat-catalog.json + endpoint-catalog.json) from descriptors + swagger.
- [ ] 3. API UAT (all 3 personas). On failure → diagnose signature → remediate → re-test.
- [ ] 4. CRUD UAT (strict-2xx per persona) + endpoint sweep (every CRUD endpoint × 3 personas;
        any 5xx incl. generic-message 500s = hard fail; unauthorized must be clean 403; product
        GetAll/Create coverage enforced). On failure → code/descriptor/grant fix (no auto-remediation).
- [ ] 5. Impersonation UAT (host → tenant). On failure → NO-GO (data/linkage/backend bug).
- [ ] 6. Browser UAT (console + network). On failure → remediate / fix FE gating → re-test.
- [ ] 7. Human UI pack (Catalog & Setup interactive + nav + matrix). Local only; on failure → NO-GO.
- [ ] 8. All green → GO. Else next cycle, or NO-GO with the human action when a fix needs input.

> In **prod/deployed mode** the remediations below are hard-disabled; a failure is reported
> as NO-GO with the exact evidence (never a prod mutation).
```

**Remediations by failure signature** (each is opt-in via an env flag for safety; enable
them when running the gate for real):

| Signature | Remediation | Command |
|---|---|---|
| Backend down / widespread 5xx / session 500 → **migration drift or stale binary** | Restart the local backend, then re-test | `pkill -f Prism.Web.Host; cd new-day-api/src/Prism.Web.Host && ASPNETCORE_URLS=http://localhost:44301 dotnet run` (set `UAT_RESTART_BACKEND=1`). macOS has no `timeout` — the runner polls swagger for health. |
| Schema change needed / EF model ahead of DB | Apply migrations to `StudioCommanderDevDb` | `cd new-day-api && dotnet ef database update --project src/Prism.EntityFrameworkCore --startup-project src/Prism.Web.Host` (set `UAT_APPLY_MIGRATIONS=1`). |
| Persona login fails → **missing seeded user** | Reseed via the ABP Migrator | `cd new-day-api && dotnet run --project src/Prism.Migrator` (set `UAT_RESEED=1`). |
| Persistent drift (DB history ≠ development migration set) | **Destructive** dev reset, then migrate + seed | set `UAT_ALLOW_DB_RESET=1` (drops + recreates `StudioCommanderDevDb`, then reseeds). Human-gated. |
| Descriptor / codegen fix applied | Regenerate then rebuild before re-test | `cd new-day/frontend && npm run generate:screens` (the runner does this automatically). |
| 403 on a surfaced call | **FE gating bug** — gate the nav/route/widget via descriptor `permissionKey` / permission registry, regenerate, re-test | edit descriptor + `npm run generate:screens`. |

Enable the loop's automated actions explicitly, e.g.:

```bash
cd new-day
UAT_RESTART_BACKEND=1 UAT_APPLY_MIGRATIONS=1 UAT_RESEED=1 npm run uat:preflight
# add UAT_ALLOW_DB_RESET=1 only when a destructive dev-DB reset is acceptable
```

The loop repeats until the full UAT passes (**GO**) or it determines a fix needs human
input, in which case it prints the exact required action(s) and exits non-zero (**NO-GO**).

## Production migrations (deploy time)

The same migrations apply to prod **`NewDayDb`** (`psql-newday-staging…`, New Day API on
Azure App Service). Apply them at deploy time against the prod connection string before/at
release; the gate's GO does not itself migrate prod. See
`docs/devops/platform-system-map.md` §4d.

## Reference

- Full env flags, catalog schema, persona/auth details, and prod notes: [reference.md](reference.md)
- Deployed-site certification: run the same gate with `UAT_TARGET=prod` (read-only mode).
- Scripts: `scripts/uat/preflight.mjs`, `run-api-uat.mjs`, `run-crud-uat.mjs`,
  `run-endpoint-sweep.mjs`, `run-impersonation-uat.mjs`, `run-browser-uat.mjs`,
  `run-ui-pack-uat.mjs`, `packs/catalog-setup.mjs`, `generate-catalog.mjs`,
  `lib/{config,personas,ops,browser,ui-forms}.mjs`, `targets/prod.env.example`.
- Catalog artifacts: `tests/uat/uat-catalog.json` (descriptor surface),
  `tests/uat/endpoint-catalog.json` (complete swagger endpoint list, source of truth for the sweep).
- API CRUD matrix catalog: `tools/generator/backend/api-test-catalog.json` (regenerate via
  `npm run api:generate-catalog --prefix tools/generator`).
