# Review-time conformance checklist (8figure)

Use at **Verify** / **Review** to confirm implementation matches **cited 8FA-*** shards. Answer Y/N; "N/A" only when the shard does not apply to this PR.

---

## Architecture (8FA-ARCH-*)

### 8FA-ARCH-01 (vertical-slice modular monolith)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New server code lives under `src/server/_core/`, `src/server/modules/<slice>/`, or another approved top-level (no new "miscellaneous" buckets) | |
| 2 | Cross-module imports go through `<slice>/index.ts` only (no `from '../otherModule/repository'` etc.) | |
| 3 | New router files do not contain SQL, integration calls, or business rules; they parse input → call service → shape output | |
| 4 | Services have no awareness of HTTP / tRPC / Express; they take typed inputs and return typed outputs | |
| 5 | Repositories own SQL for their tables only and return domain entities (not raw Drizzle rows) | |
| 6 | Frontend slice (`src/client/features/<slice>/`) mirrors the server slice 1:1 where applicable | |

### 8FA-ARCH-02 (ports & adapters catalog)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | If a second implementation of an existing concept was added, the port + registry exists (not an `if/else` branch in glue code) | |
| 2 | New port file is ≤ 50 LOC and contains only the interface (no SDK imports) | |
| 3 | New adapter follows the canonical skeleton (header → imports → meta → class → export) | |
| 4 | New adapter ≤ 300 LOC | |
| 5 | New port ships with a `*.mock.ts` used by ≥ 1 test | |
| 6 | Adapters do not import each other; cross-adapter behavior lives in the service / orchestrator | |

### 8FA-ARCH-03 (file-size ceilings + suffix naming)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No file in this PR exceeds 500 LOC (Architect waiver attached if it does) | |
| 2 | New files use canonical suffixes (`*.port.ts`, `*.adapter.ts`, `*.repo.ts`, `*.service.ts`, `*.router.ts`, `*.signal.ts`, `*.agent.ts`, `*.channel.ts`, `*.registry.ts`, `*.catalog.ts`, `*.types.ts`, `*.test.ts`, `*.mock.ts`) | |
| 3 | Each file holds one concept (no "service.ts" that also defines a Drizzle query or a Slack channel) | |
| 4 | New module ships a `README.md` ≤ 80 lines (purpose + public API + ports + adapters + how-to-extend) | |
| 5 | Comments explain *why* (intent, constraint), not *what* (no narrating obvious code) | |

### 8FA-ARCH-04 (composition root + AppContext DI)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No new `import { db } from ...` / `process.env.X` / module-level singleton in business code | |
| 2 | New service / agent / signal takes its collaborators via constructor (or function arg), not from a global | |
| 3 | New adapter is registered in `src/server/_core/composition.ts`; nothing else knows about the concrete class | |
| 4 | Tests construct an `AppContext` (or per-module narrow context) with mocks instead of patching globals | |

---

## API surface — tRPC

### 8FA-TRPC-01 (procedure / router patterns)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Router file ≤ 200 LOC | |
| 2 | Every procedure has `.input(<ZodSchema>)`; every non-trivial procedure has `.output(<ZodSchema>)` | |
| 3 | Procedure body is a single line delegating to `ctx.services.<module>.<method>(input)` | |
| 4 | No `db.select(...)` / `drizzle(...)` / `throw new TRPCError` in router files | |
| 5 | New procedure base classes registered in `_core/trpc.ts` (no ad-hoc auth checks inside procedure bodies) | |
| 6 | Domain errors thrown by services map to TRPCError codes via the central error formatter | |

---

## Integrations and outbound reliability

### 8FA-INTEGRATIONS-01 (idempotency, outbound HTTP, webhooks, jobs)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Mutating tRPC procedures that allocate external state accept (or document the absence of) an `idempotencyKey` | |
| 2 | DB-write + outbound side effect uses the outbox pattern, not "DB then HTTP" inline | |
| 3 | All outbound HTTP goes through `_core/httpClient.ts` (or a `*.provider.ts` that calls into it) — no raw `fetch()` to external hosts elsewhere | |
| 4 | Every outbound call has an explicit timeout and a documented retry policy (or `attempts: 1` with reason) | |
| 5 | Outbound URLs constructed from data go through host allowlist verification (8FA-SEC-05 SSRF rules) | |
| 6 | Adapters resolve credentials via `CredentialStore` — no `process.env` reads in adapter code | |
| 7 | Webhook routes use `express.raw(...)` and verify HMAC signature on the raw body before parse | |
| 8 | Webhook handlers reject replays (timestamp window) and dedupe on `(partnerSlug, eventId)` | |
| 9 | Webhook handlers ack within partner's documented timeout; long work is enqueued, not awaited inline | |
| 10 | Cron / agent runs upsert on a canonical key (re-run safe) and take an advisory lock when long-running | |
| 11 | Job failures land in `jobFailures` (or equivalent), not just `console.error` | |
| 12 | Per-partner concurrency caps declared in adapter `meta` (8FA-ARCH-02) | |

---

## LLM and agentic flows

### 8FA-LLM-01 (LLM integrations and prompt safety)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Every LLM call site that consumes output structurally passes a Zod schema parse on the result | |
| 2 | Free-text completions are reserved for human-read surfaces; machine consumers use JSON-mode + schema | |
| 3 | No raw user / third-party text concatenated directly into a system instruction; all such text is delimited via the shared assembler | |
| 4 | No SDK import (`openai`, `@anthropic-ai/sdk`, etc.) outside `*.provider.ts`; agents/services depend only on `LLMProvider` (8FA-ARCH-02) | |
| 5 | Tool / function-calling sets are explicitly enumerated per call; new tools added by editing the registry, not discovered by the model | |
| 6 | High-impact tool actions (send, mutate, bill) have a deterministic post-condition check or human-in-the-loop | |
| 7 | Logs around the LLM call show `provider`, `model`, token counts, latency, cost, correlation ID — NOT the prompt or completion body | |
| 8 | `maxTokens` and request timeout set; agentic loops have a max-step budget (default ≤ 8 turns) | |
| 9 | Tests use `MockLLMProvider` (or equivalent); no live model calls in CI (live calls behind opt-in env var) | |
| 10 | Prompt strings > ~10 lines live in a dedicated `*.prompt.ts` file under the owning module | |
| 11 | Tenant scoping (`agencyId` / `clientId`) is enforced **before** data is passed to the model — the model is not a tenancy boundary | |
| 12 | LLM HTTP follows 8FA-INTEGRATIONS-01 (timeouts, retries, allowlist, credential store) — no "LLM is special" exemption | |

---

## Persistence — Drizzle ORM

### 8FA-DRIZZLE-01 (schema, repos, migrations)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | All SQL lives in a `*.repo.ts` file (no `db.select(...)` in services / routers / agents) | |
| 2 | Schema change has a generated migration in `drizzle/migrations/` (not hand-edited) | |
| 3 | Repository returns domain entities, not raw Drizzle row shapes | |
| 4 | Repository constructed with `db` injected — no module-level singleton import | |
| 5 | Multi-statement writes use a transaction (`repo.withTransaction(...)`); repos accept optional `tx` on writes | |
| 6 | Foreign keys explicit (`references(...)` with intentional `onDelete` behavior) | |
| 7 | Composite indexes named for searchability in slow-query logs / EXPLAIN | |

---

## Server — Node.js / TypeScript

### 8FA-NODE-01 / 8FA-NODE-02 (structure, quality gates)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | TypeScript strict mode honored; no new `any` without justification | |
| 2 | `pnpm check` (lint + typecheck) and `pnpm test` pass before merge | |
| 3 | `pnpm-lock.yaml` committed and consistent with `package.json` | |
| 4 | No circular dependencies introduced | |

### 8FA-NODE-03 (error handling, logging)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Domain error classes (`NotFoundError`, `ValidationError`, …) used for distinct failure modes | |
| 2 | Top-level error boundary present at every entry point (server start, cron worker, script) | |
| 3 | Log output is structured JSON with consistent fields | |
| 4 | No PII or secrets in log statements | |
| 5 | No empty catch blocks in new or modified code | |
| 6 | Correlation ID propagated in request-driven code paths (8FA-OBS-01) | |

### 8FA-NODE-04 (configuration, secrets)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | All `process.env` reads happen in the typed `env` loader (`src/server/config/env.ts` or `_core/env.ts`) | |
| 2 | New env keys documented in `.env.example` with safe placeholder values | |
| 3 | Adapters take config as constructor args; the composition root reads `env.X` once and passes it in | |

### 8FA-NODE-05 (testing)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New business logic has a co-located `*.test.ts` | |
| 2 | No tests make real network calls to external services | |
| 3 | Tests use `buildTestContext()` (or a narrow per-module context) to wire collaborators | |

### 8FA-NODE-06 (async, concurrency)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No unhandled promise rejections | |
| 2 | Bulk operations use bounded concurrency (`p-limit`, queue, or explicit batching) | |
| 3 | External calls have explicit timeouts (preferably `AbortSignal.timeout(...)`) | |
| 4 | No fire-and-forget async calls inside request handlers | |
| 5 | Streams used for data > ~10MB instead of loading into memory | |

### 8FA-NODE-07 (dependencies)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New dependency justified in PR description (alternatives considered) | |
| 2 | `pnpm-lock.yaml` updated alongside `package.json` | |
| 3 | `.nvmrc` / `engines.node` consistent with the deployed Node 24 baseline | |
| 4 | No phantom dependencies (every import resolves to a declared package) | |

---

## Client — React 19 + Vite 7

### 8FA-FE-01 (project structure)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New components live inside the slice that owns the URL/feature (`src/client/features/<slice>/`) | |
| 2 | No deep cross-slice imports (`from '@/features/orders/components/...'` from outside `orders/`); slice surface is `index.ts` | |
| 3 | Path alias `@/` used; no `../../../` chains beyond two levels | |
| 4 | Suffix-driven naming (`*.queries.ts`, `*.hooks.ts`, `*.types.ts`, `*.test.tsx`) followed | |
| 5 | Routes registered in `app/routes.tsx`; route components live in the slice's `routes/` folder | |

### 8FA-FE-02 (quality gates)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | `pnpm check` (lint + typecheck) passes | |
| 2 | Prettier consistent; no unrelated reformatting | |
| 3 | `pnpm test` passes; no flaky tests silently skipped | |
| 4 | No `console.log`, `debugger`, or `// @ts-ignore` without justification | |

### 8FA-FE-03 (component design — Radix + Tailwind)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Reusable primitives in `components/ui/` use Radix as the accessibility base | |
| 2 | Variant styling via `class-variance-authority`, not branching prop chains | |
| 3 | No component exceeds the 8FA-ARCH-03 file ceiling (300 LOC soft / 500 LOC hard) | |
| 4 | Props and emits are typed; no `any` for component contracts | |

### 8FA-FE-04 (API integration — tRPC + TanStack Query)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No raw `fetch()` calls in component files; data access goes through tRPC + TanStack Query | |
| 2 | Loading and error states handled in every data-fetching component | |
| 3 | Mutations invalidate the affected query keys (no stale data after writes) | |
| 4 | Slice owns its query-key factory and hook wrappers in `features/<slice>/queries/` | |

### 8FA-FE-05 (performance, bundle)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New routes lazy-loaded via `React.lazy` when they bring large dependencies | |
| 2 | Page-level JS budget honored; bundle regressions justified | |
| 3 | Images use explicit dimensions; third-party scripts are deferred or async | |
| 4 | Core Web Vitals / INP checked on affected pages; regressions justified | |

### 8FA-FE-06 (accessibility)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Interactive elements use semantic HTML / Radix primitives | |
| 2 | All form inputs have associated labels | |
| 3 | Images have appropriate `alt` attributes | |
| 4 | Modal / dialog focus management correct (focus in on open, restore on close) | |
| 5 | Keyboard reachable and operable | |
| 6 | SPA route changes update document title; no critical axe-core violations | |

### 8FA-FE-07 (testing)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New components / hooks ship with at least one Vitest + RTL test | |
| 2 | Tests query by accessibility (`getByRole`, `getByLabelText`), not test IDs (without justification) | |
| 3 | Tests mock at the slice's hook boundary (not at `fetch`, not at `trpc.*.useQuery`) | |
| 4 | No raw `setTimeout` waits; timers controlled with `vi.useFakeTimers()` when needed | |

---

## Persistence — MySQL (raw schema concerns)

### 8FA-DATA-01 / 8FA-DATA-02

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Schema changes use appropriate data types and constraints | |
| 2 | New indexes support documented query patterns | |
| 3 | Large-table migrations have a documented strategy (online DDL, expand-contract) | |
| 4 | Migrations are backward-compatible with deployed code | |
| 5 | `created_at` / `updated_at` present on new entity tables | |
| 6 | Foreign key constraints present for entity relationships (or justified omission) | |
| 7 | `utf8mb4` / `utf8mb4_unicode_ci` used for text columns | |
| 8 | No destructive column removal without expand-contract plan documented in PR | |

### 8FA-DATA-04 (query optimization)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Slow queries analyzed with EXPLAIN | |
| 2 | No `SELECT *` in production code (Drizzle column projections used) | |
| 3 | List endpoints use pagination with explicit LIMIT (cursor or offset documented) | |
| 4 | Parameterized queries only (Drizzle query builder; no string-concat SQL) | |

### 8FA-DATA-05 / 8FA-DATA-08 (lifecycle, DR)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New tables have documented retention class and period | |
| 2 | PII columns identified for any new table containing user/visitor data | |
| 3 | Backup / restore impact considered for tables holding business-critical state | |

### 8FA-DATA-07 (connection management)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Connection pool `max` configured and within the service's budgeted allocation | |
| 2 | Query-level timeouts set | |
| 3 | Read-replica routing (if used) is explicit, not implicit | |

---

## Security (8FA-SEC-*)

### 8FA-SEC-01 (security baseline)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | See **mandatory review** table in 8FA-SEC-01 — if any row applies, security sign-off path followed | |
| 2 | Correct companion 8FA-SEC-* shards cited for actual risk surface | |
| 3 | New user inputs validated server-side via Zod | |
| 4 | New dependencies justified (supply chain) | |
| 5 | CSRF protection verified for all state-changing endpoints (8FA-SEC-10) | |
| 6 | Session lifecycle behavior documented if login/logout/timeout changed | |

### 8FA-SEC-02 (authorization, tenant isolation)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Tenant scoping enforced at query level (in the repository, not just the route) | |
| 2 | At least one negative authorization test case documented | |
| 3 | No shortcut endpoints bypass existing permission checks | |
| 4 | Vertical privilege escalation considered (not just horizontal tenant isolation) | |

### 8FA-SEC-03 (transport, TLS, cookies)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Cookie attributes (`Secure`, `HttpOnly`, `SameSite`) match expected posture per 8FA-SEC-03 | |
| 2 | No trusted-proxy configuration changes without explicit review | |
| 3 | Webhook/callback authenticity verification documented | |

### 8FA-SEC-04 (logging, PII, secrets)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No PII, secrets, or credentials in log output | |
| 2 | New config values classified (safe-to-commit / environment-specific / secret) | |
| 3 | Sensitive payloads explicitly redacted, omitted, or transformed | |

### 8FA-SEC-05 (input validation, injection)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Server-side validation present for all new user inputs (via Zod schemas) | |
| 2 | No raw SQL with string concatenation (Drizzle query builder only) | |
| 3 | No unescaped user content rendered via `dangerouslySetInnerHTML` | |
| 4 | Proxy/fetch endpoints have URL allowlisting or SSRF mitigations documented | |
| 5 | File upload paths enforce type, size, and content validation | |

### 8FA-SEC-06 (dependencies, supply chain)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Dependency additions reviewed for supply-chain risk | |
| 2 | `pnpm-lock.yaml` changes reviewed alongside `package.json` | |
| 3 | High-risk packages (auth, crypto, network, browser execution) explicitly justified | |

### 8FA-SEC-07 (browser/API surface, CORS, CSP)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | CORS origins explicitly configured (no wildcard `*` for authenticated endpoints) | |
| 2 | Security headers present (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`) | |
| 3 | CSP policy reviewed if third-party scripts or embeds are affected | |

### 8FA-SEC-08 (secrets management)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | No secrets committed to git (including in example files or test fixtures) | |
| 2 | New config values classified (safe-to-commit / environment-specific / secret) | |
| 3 | Secret rotation/revocation path documented for new credentials | |

### 8FA-SEC-09 (OWASP API alignment)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | OWASP mapping table scanned; relevant 8FA-SEC-* shards actually cited for the changed API surface | |
| 2 | Any intentionally out-of-scope abuse class noted | |

### 8FA-SEC-10 (CSRF protection)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | State-changing endpoints verify CSRF token or use SameSite=Strict cookies | |
| 2 | No GET routes perform state-changing operations | |
| 3 | Token-authenticated endpoints exempt from CSRF only when cookie auth is not involved | |

### 8FA-SEC-11 / 8FA-SEC-12 (rate limiting, abuse prevention)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Public and authentication endpoints have rate limiting configured | |
| 2 | Rate limit strategy documented (middleware, infrastructure, or both) | |
| 3 | Abuse-amplification paths (export, bulk operations, proxy) have resource caps | |

---

## QA (8FA-QS-*)

### 8FA-QS-01 / 8FA-QS-03 / 8FA-QS-04

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Each acceptance criterion has named evidence: test name, command output, API response, or documented manual flow per 8FA-QS-01 validation matrix | |
| 2 | Smoke/browser/manual journey coverage explicit when 8FA-QS-03 applies | |
| 3 | PR explicitly lists which checks ran in CI vs locally; any CI-unavailable gate noted per 8FA-QS-04 | |
| 4 | If change is High/Critical tier per 8FA-QS-01, evidence includes at least one user journey AND one risky data path | |
| 5 | Flaky tests quarantined with ticket reference, not silently retried (8FA-QS-04 rule 3) | |

### 8FA-QS-02 / 8FA-QS-06 (integration, boundaries, test data)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Boundaries between UI, API, and persistence exercised or documented | |
| 2 | Data setup / tenant / isolation expectations stated per 8FA-QS-06 | |
| 3 | Test data source named (fixture, seed, in-memory, mock) and cleanup documented | |

### 8FA-QS-05 (AI-assisted, framework-heavy)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | At least one claimed command was executed and output included in PR notes (or reviewer spot-checked) | |
| 2 | New templates / shards / workflows justified; 8FA-SA-01 considered | |

### 8FA-QS-07 (performance regression)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Performance-sensitive endpoints have a documented baseline | |
| 2 | Regressions captured in PR notes with measurement and threshold | |

---

## Cross-cutting

### 8FA-SA-01 (simplicity audit)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | New framework / design artifacts justified against present requirements | |
| 2 | No ceremony-only shard, persona, or handoff added | |

### 8FA-SOLID-01 (SOLID principles)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Single Responsibility — each new class/module has one focused purpose | |
| 2 | Open/Closed — new behavior added through new modules, strategy patterns, or composition; no growing if/else chains, mode flags, or type-switching in existing methods | |
| 3 | Liskov Substitution — adapters and mock implementations honor the port's behavioral contract (return shape, error shape, side-effect promises) | |
| 4 | Interface Segregation — modules export only consumed symbols; per-module narrow contexts preferred over passing the whole `AppContext` | |
| 5 | Dependency Inversion — collaborators are injected, not instantiated inline | |
| 6 | No over-abstraction (interfaces only when polymorphism is real) | |

### 8FA-OBS-01 (observability)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | Correlation ID propagated end-to-end on request-driven paths | |
| 2 | New domain events emit a structured log entry with consistent fields | |

### 8FA-DEPLOY-01 (rollout, feature flags)

| # | Check | Y/N/NA |
|---|--------|--------|
| 1 | High-risk / auth-touching changes ship behind a feature flag | |
| 2 | Rollback plan documented in PR notes | |

---

## Record

Reviewer initials / date:  
PR link:  
8FA-* IDs cited:
