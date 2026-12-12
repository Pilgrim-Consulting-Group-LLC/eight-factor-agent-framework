# Studio Commander — QA runbook: repo-root Playwright (`tests/`)

**Use this when** verifying `playwright-descriptor-e2e`, `tests/screens/**/*.spec.ts`, catalog drift, or Angular smoke/visual baselines. Canonical user doc: [`tests/README.md`](../../../tests/README.md) (repo root).

## Stack & standards

- **Location:** repo root `tests/` (not `frontend/` Karma). **Config:** `tests/playwright.config.ts`.
- **Authoring:** descriptor-shaped specs use **`createScPort(page)`** only — no `page.*` in governed specs (**ADR-0003** / **DEC-007**). **`expect`** from `@playwright/test` is allowed (e.g. screenshots).
- **Catalog:** `tests/test-catalog.json` — every `tests/screens/**/*.spec.ts` must appear exactly once (**DEC-008**).
- **Stub anchors:** `tests/fixtures/stub-anchor-ids.ts` (IDs + list row match strings) align with `frontend/src/app/core/services/*.stub.service.ts`.

---

## Prerequisites (functional + visual execution)

From **repository root**:

```bash
npm ci
npm run e2e:install          # Chromium + OS deps once per agent
```

**Application URL:** defaults to `http://127.0.0.1:4200`.

**Artifact registry:** optional **`SC_E2E_ARTIFACTS_ROOT`** in repo **`.env`** (see **`/.env.example`**). When set, **`npm run e2e:test`** / **`npm run e2e:run-catalog`** allocate **`{artifactRoot}/{run-folder}/`** (**timestamp** unless **`SC_E2E_RUN_NAME`** or **`--run-name`**), emitting **`screenshots/`**, HTML report(s), per-job **`jobs/*.json`**, merged **`results.json`**, **`run-meta.json`**, and **`run-registry.jsonl`** append index. Omit for **`\*-snapshots/`** commits next to specs.

1. Run the Angular SPA with **stub-backed** services (usual local dev serve for `frontend/`).
2. Optional auth: regenerate `tests/fixtures/auth/studio-owner.json` per `tests/fixtures/auth/README.md` if routes require session; **`playwright.config.ts`** merges **`storageState`** when that file exists.

```bash
export SC_E2E_BASE_URL=http://127.0.0.1:4200    # optional override
```

---

## Static QA gates (no running app)

Run before any live Playwright session or attach output to verification evidence:

| Command | Purpose |
|--------|---------|
| `npm run e2e:lint-and-catalog` | ESLint governed specs (**PW-07**) → catalog schema + drift (**PW-02**) |
| `npm run pw:fixtures:doctor` | TS check `tests/` tree + PW-06 fixture/auth hygiene |

```bash
npm run e2e:lint-and-catalog && npm run pw:fixtures:doctor
```

Discover tests:

```bash
npm run e2e:list                                      # all listed tests
npx playwright test --grep @smoke --list --config tests/playwright.config.ts
npx playwright test --grep @visual --list --config tests/playwright.config.ts
```

---

## Functional regression (stub baseline entities)

**Tag:** `@smoke` (**18** tests: deep-link detail + list→detail for **nine** stub anchors under **People** + **Locations**).

| Layer | Spec | What it proves |
|-------|------|----------------|
| **Deep-link detail** | `baseline-entity-detail.smoke.spec.ts` | URL default tab + **`sc-detail-shell`** display name via **`loadScreen('*-detail', { entityId })`** |
| **List → detail** | `baseline-entity-list-nav.smoke.spec.ts` | List load, row visible, **`selectListRow`**, then same tab + hero assertions (**`baseline-stub-list-open.ts`**) |

**Run all functional smokes:**

```bash
npx playwright test --grep @smoke --config tests/playwright.config.ts
```

**Catalog runner (validate + dispatch by tag):**

```bash
node tests/runner/index.mjs --dry-run --tag smoke    # plan: detail + list-nav specs
SC_E2E_BASE_URL=... node tests/runner/index.mjs --tag smoke   # execute (needs live app)
```

**Evidence (8FA-QS-03 / completion reports):** paste **exit code 0**, **`--list`** line counts (expect **18** `@smoke` tests), and confirm **`e2e:lint-and-catalog`** + **`pw:fixtures:doctor`** passed the same session.

---

## Visual regression (pixel baselines)

**Tag:** `@visual`. **Spec:** `baseline-entity-visual.spec.ts`.

- **Two screenshots per entity** (**nine** entities → **18** PNGs): `*-list-loaded` and `*-detail-from-list` (full viewport, animations disabled in test options).
- **Opt-in:** tests **`test.skip`** unless **`SC_E2E_VISUAL_MATCH=1`** so clones without committed PNGs stay green.

**Compare against committed baselines (fails on diff):**

```bash
SC_E2E_VISUAL_MATCH=1 npx playwright test --grep @visual --config tests/playwright.config.ts
```

**Create or refresh baselines** (after intentional UI change — **prefer Linux/Ubuntu** to match GitHub Actions font/AA; macOS baselines often drift vs CI):

```bash
SC_E2E_VISUAL_MATCH=1 npx playwright test --grep @visual --config tests/playwright.config.ts --update-snapshots
```

**Commit:** `tests/screens/baseline-entity-visual.spec.ts-snapshots/*.png`

**Catalog dispatch:**

```bash
node tests/runner/index.mjs --dry-run --tag visual
```

**Tolerance:** `tests/playwright.config.ts` → `expect.toHaveScreenshot` (`maxDiffPixels`, `threshold`); tighten per surface when layout is stable.

**Evidence:** attach diff output or “no diff” log, note OS used for `--update-snapshots`, and list changed PNG paths in the PR.

---

## Quick reference — environment variables

| Variable | Effect |
|----------|--------|
| `SC_E2E_BASE_URL` | Playwright `baseURL` (default `http://127.0.0.1:4200`) |
| `SC_E2E_VISUAL_MATCH` | Set to `1` to run **`@visual`** screenshot assertions (not skipped) |
| `SC_E2E_RUNNER_WORKERS` | Catalog runner parallelism (**DEC-009**) |

---

## Project register / WUs

Feature package: `docs/features/playwright-descriptor-e2e/`. Verifier strings on completed WUs may cite `npm run pw:fixtures:doctor`, `npx playwright test --grep @smoke --config tests/playwright.config.ts`, etc.
