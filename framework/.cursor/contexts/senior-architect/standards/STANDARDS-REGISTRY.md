# 8figure — Standards registry

Single index for **citable** **8FA-*** standard IDs. Each ID maps to **one** markdown shard. Load only the shards listed for the current task or work unit.

**Stack assumed by every shard:** Node.js 24 + TypeScript 5.9 (ESM) · Express + tRPC v11 + Drizzle ORM 0.44 + MySQL 8 (mysql2) on the server · React 19 + Vite 7 + Wouter + TanStack Query 5 + Radix + Tailwind v4 on the client · Vitest 2 + Prettier · pnpm.

---

## Architecture (8FA-ARCH-*) — refactor target

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-ARCH-01 | Vertical-slice modular monolith | Architect | [8FA-ARCH-01-vertical-slice-modular-monolith.md](./8FA-ARCH-01-vertical-slice-modular-monolith.md) |
| 8FA-ARCH-02 | Ports & adapters: the catalog of "things of a kind" | Architect + Engineer | [8FA-ARCH-02-ports-and-adapters-catalog.md](./8FA-ARCH-02-ports-and-adapters-catalog.md) |
| 8FA-ARCH-03 | File-size ceilings (300 LOC soft / 500 LOC hard) and suffix-driven naming | Architect + Standards Process Engineer | [8FA-ARCH-03-file-size-ceilings-and-suffix-naming.md](./8FA-ARCH-03-file-size-ceilings-and-suffix-naming.md) |
| 8FA-ARCH-04 | Composition root and `AppContext` dependency injection | Architect + Engineer | [8FA-ARCH-04-composition-root-and-appcontext-di.md](./8FA-ARCH-04-composition-root-and-appcontext-di.md) |

## Server — Node.js / TypeScript (`src/server/`)

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-NODE-01 | Project structure, module patterns, and TypeScript | Architect | [8FA-NODE-01-project-structure-and-module-patterns.md](./8FA-NODE-01-project-structure-and-module-patterns.md) |
| 8FA-NODE-02 | Quality gates (lint, type-check, tests) | Architect + QA | [8FA-NODE-02-quality-gates.md](./8FA-NODE-02-quality-gates.md) |
| 8FA-NODE-03 | Error handling, observability, and structured logging | Architect | [8FA-NODE-03-error-handling-observability-logging.md](./8FA-NODE-03-error-handling-observability-logging.md) |
| 8FA-NODE-04 | Configuration, environment, and secrets management | Architect | [8FA-NODE-04-configuration-environment-secrets.md](./8FA-NODE-04-configuration-environment-secrets.md) |
| 8FA-NODE-05 | Testing strategy (Vitest, mocks, isolation) | Architect + QA | [8FA-NODE-05-testing-strategy.md](./8FA-NODE-05-testing-strategy.md) |
| 8FA-NODE-06 | Async patterns, streams, and concurrency safety | Architect | [8FA-NODE-06-async-patterns-and-concurrency.md](./8FA-NODE-06-async-patterns-and-concurrency.md) |
| 8FA-NODE-07 | Dependency management, versioning, pnpm workspace integration | Architect | [8FA-NODE-07-dependency-management-and-monorepo.md](./8FA-NODE-07-dependency-management-and-monorepo.md) |

## API surface — tRPC v11

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-TRPC-01 | tRPC procedure and router patterns (thin routers, typed contracts, error mapping) | Architect + Engineer | [8FA-TRPC-01-trpc-procedure-router-patterns.md](./8FA-TRPC-01-trpc-procedure-router-patterns.md) |

## Integrations and outbound reliability

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-INTEGRATIONS-01 | API reliability, idempotency, webhooks, and outbound integrations | Architect + Security + Engineer | [8FA-INTEGRATIONS-01-reliability-idempotency-and-outbound.md](./8FA-INTEGRATIONS-01-reliability-idempotency-and-outbound.md) |

## LLM and agentic flows

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-LLM-01 | LLM integrations and prompt safety | Architect + Security + Engineer | [8FA-LLM-01-llm-integrations-and-prompt-safety.md](./8FA-LLM-01-llm-integrations-and-prompt-safety.md) |

## Client — React 19 + Vite 7 (`src/client/`)

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-FE-01 | React 19 + Vite 7 project structure (vertical-slice `features/<slice>/`) | Architect | [8FA-FE-01-react-vite-project-structure.md](./8FA-FE-01-react-vite-project-structure.md) |
| 8FA-FE-02 | Frontend quality gates (`tsc`, ESLint, Prettier, Vitest) | Architect + QA | [8FA-FE-02-quality-gates.md](./8FA-FE-02-quality-gates.md) |
| 8FA-FE-03 | Component design with Radix + Tailwind v4 (CVA, accessible primitives) | Architect | [8FA-FE-03-component-design-radix-tailwind.md](./8FA-FE-03-component-design-radix-tailwind.md) |
| 8FA-FE-04 | API integration with tRPC + TanStack Query 5 | Architect | [8FA-FE-04-api-integration-trpc-tanstack-query.md](./8FA-FE-04-api-integration-trpc-tanstack-query.md) |
| 8FA-FE-05 | Performance, code splitting, bundle optimization | Architect | [8FA-FE-05-performance-bundle-optimization.md](./8FA-FE-05-performance-bundle-optimization.md) |
| 8FA-FE-06 | Accessibility baseline (WCAG 2.1 AA via Radix + RTL queries) | Architect | [8FA-FE-06-accessibility-baseline.md](./8FA-FE-06-accessibility-baseline.md) |
| 8FA-FE-07 | Frontend testing strategy (Vitest + React Testing Library) | Architect + QA | [8FA-FE-07-frontend-testing-strategy.md](./8FA-FE-07-frontend-testing-strategy.md) |
| 8FA-FE-08 | Routing and navigation (Wouter): route table, guards, URL state | Architect | [8FA-FE-08-routing-and-navigation-wouter.md](./8FA-FE-08-routing-and-navigation-wouter.md) |
| 8FA-FE-09 | Client-side state management (context, URL state, localStorage) | Architect | [8FA-FE-09-client-side-state-management.md](./8FA-FE-09-client-side-state-management.md) |
| 8FA-FE-10 | Authentication and authorization UI (useAuth, guards, role gating) | Architect + Security | [8FA-FE-10-auth-and-authorization-ui.md](./8FA-FE-10-auth-and-authorization-ui.md) |
| 8FA-FE-11 | Error handling, loading states, and user feedback (ErrorBoundary, sonner, discriminated state) | Architect + QA | [8FA-FE-11-error-handling-loading-feedback.md](./8FA-FE-11-error-handling-loading-feedback.md) |

## Persistence — Drizzle ORM + MySQL

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-DRIZZLE-01 | Drizzle ORM schema and queries (one repo per aggregate, generated migrations) | Architect + Engineer | [8FA-DRIZZLE-01-drizzle-orm-schema-and-queries.md](./8FA-DRIZZLE-01-drizzle-orm-schema-and-queries.md) |
| 8FA-DATA-01 | Data stores overview (MySQL ownership; migration entry rules) | Architect | [8FA-DATA-01-data-and-migrations.md](./8FA-DATA-01-data-and-migrations.md) |
| 8FA-DATA-02 | MySQL schema design, indexing, and migration best practices | Architect | [8FA-DATA-02-mysql-schema-design-indexing-migrations.md](./8FA-DATA-02-mysql-schema-design-indexing-migrations.md) |
| 8FA-DATA-04 | Query optimization and performance patterns | Architect | [8FA-DATA-04-query-optimization-and-performance.md](./8FA-DATA-04-query-optimization-and-performance.md) |
| 8FA-DATA-05 | Data lifecycle, retention, and archival | Architect + Security | [8FA-DATA-05-data-lifecycle-retention-archival.md](./8FA-DATA-05-data-lifecycle-retention-archival.md) |
| 8FA-DATA-07 | Connection management, pooling, and timeouts | Architect | [8FA-DATA-07-connection-management-and-multi-service-access.md](./8FA-DATA-07-connection-management-and-multi-service-access.md) |
| 8FA-DATA-08 | Backup, restore, and disaster recovery | Architect + Security | [8FA-DATA-08-backup-restore-disaster-recovery.md](./8FA-DATA-08-backup-restore-disaster-recovery.md) |

## QA standards (8FA-QS-*)

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-QS-01 | Verification evidence and acceptance coverage | QA | [8FA-QS-01-qa-ci-expectations.md](./8FA-QS-01-qa-ci-expectations.md) |
| 8FA-QS-02 | Integration testing and data isolation | QA | [8FA-QS-02-integration-testing-and-data-isolation.md](./8FA-QS-02-integration-testing-and-data-isolation.md) |
| 8FA-QS-03 | Smoke, browser, and manual journey verification | QA | [8FA-QS-03-smoke-browser-and-manual-journey-verification.md](./8FA-QS-03-smoke-browser-and-manual-journey-verification.md) |
| 8FA-QS-04 | CI gates and flake discipline | QA | [8FA-QS-04-ci-gates-and-flake-discipline.md](./8FA-QS-04-ci-gates-and-flake-discipline.md) |
| 8FA-QS-05 | AI-assisted code review expectations | QA + Architect | [8FA-QS-05-ai-assisted-code-review-expectations.md](./8FA-QS-05-ai-assisted-code-review-expectations.md) |
| 8FA-QS-06 | Test data management and environment strategy | QA | [8FA-QS-06-test-data-management-and-environment-strategy.md](./8FA-QS-06-test-data-management-and-environment-strategy.md) |
| 8FA-QS-07 | Performance and regression testing expectations | QA + Architect | [8FA-QS-07-performance-regression-testing.md](./8FA-QS-07-performance-regression-testing.md) |

## Contract and integration testing

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-TEST-01 | Contract and integration testing (tRPC contract guarantees) | Architect + QA | [8FA-TEST-01-contract-and-integration-testing.md](./8FA-TEST-01-contract-and-integration-testing.md) |

## Security standards (8FA-SEC-*)

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-SEC-01 | Authentication, sessions, and mandatory security review triggers | Security + Architect | [8FA-SEC-01-security-baseline.md](./8FA-SEC-01-security-baseline.md) |
| 8FA-SEC-02 | Authorization, tenant isolation, and trust boundaries | Security + Architect | [8FA-SEC-02-authorization-tenant-isolation-and-trust-boundaries.md](./8FA-SEC-02-authorization-tenant-isolation-and-trust-boundaries.md) |
| 8FA-SEC-03 | Transport, TLS, cookies, and trusted-proxy assumptions | Security + Architect | [8FA-SEC-03-transport-tls-cookies-and-trusted-proxy-assumptions.md](./8FA-SEC-03-transport-tls-cookies-and-trusted-proxy-assumptions.md) |
| 8FA-SEC-04 | Logging, PII, secrets, and config hygiene | Security | [8FA-SEC-04-logging-pii-secrets-and-config-hygiene.md](./8FA-SEC-04-logging-pii-secrets-and-config-hygiene.md) |
| 8FA-SEC-05 | Input validation, uploads, injection, and outbound trust | Security | [8FA-SEC-05-input-validation-uploads-injection-and-outbound-trust.md](./8FA-SEC-05-input-validation-uploads-injection-and-outbound-trust.md) |
| 8FA-SEC-06 | Dependencies and supply-chain review | Security | [8FA-SEC-06-dependencies-and-supply-chain-review.md](./8FA-SEC-06-dependencies-and-supply-chain-review.md) |
| 8FA-SEC-07 | Browser/API surface protections, CORS, headers, and CSP | Security + Architect | [8FA-SEC-07-browser-api-surface-cors-headers-and-csp.md](./8FA-SEC-07-browser-api-surface-cors-headers-and-csp.md) |
| 8FA-SEC-08 | Secrets management and environment handling | Security | [8FA-SEC-08-secrets-management-and-environment-handling.md](./8FA-SEC-08-secrets-management-and-environment-handling.md) |
| 8FA-SEC-09 | OWASP API security alignment | Security + Architect | [8FA-SEC-09-owasp-api-security-alignment.md](./8FA-SEC-09-owasp-api-security-alignment.md) |
| 8FA-SEC-10 | CSRF protection and state-changing request safety | Security + Architect | [8FA-SEC-10-csrf-protection.md](./8FA-SEC-10-csrf-protection.md) |
| 8FA-SEC-11 | Rate limiting, throttling, and abuse prevention | Security + Architect | [8FA-SEC-11-rate-limiting-and-abuse-prevention.md](./8FA-SEC-11-rate-limiting-and-abuse-prevention.md) |
| 8FA-SEC-12 | Rate limiting implementation patterns | Security + Architect | [8FA-SEC-12-rate-limiting-implementation.md](./8FA-SEC-12-rate-limiting-implementation.md) |

## Cross-cutting standards

| ID | Title | Primary owner | Path |
|----|-------|---------------|------|
| 8FA-OBS-01 | Observability and correlation (request IDs, structured events) | Architect | [8FA-OBS-01-observability-and-correlation.md](./8FA-OBS-01-observability-and-correlation.md) |
| 8FA-DEPLOY-01 | Rollout and feature flags | Architect | [8FA-DEPLOY-01-rollout-and-feature-flags.md](./8FA-DEPLOY-01-rollout-and-feature-flags.md) |
| 8FA-AI-01 | AI output validation patterns | Architect + QA | [8FA-AI-01-ai-output-validation-patterns.md](./8FA-AI-01-ai-output-validation-patterns.md) |
| 8FA-SA-01 | Simplicity audit — over-architecture and artifact check | Architect + PM | [8FA-SA-01-simplicity-audit.md](./8FA-SA-01-simplicity-audit.md) |
| 8FA-SA-02 | Output contracts and structural hygiene | Architect | [8FA-SA-02-output-contracts-and-structural-hygiene.md](./8FA-SA-02-output-contracts-and-structural-hygiene.md) |
| 8FA-SOLID-01 | SOLID principles applied across the 8figure stack | Architect | [8FA-SOLID-01-solid-principles-across-stacks.md](./8FA-SOLID-01-solid-principles-across-stacks.md) |

## Client — Angular 17+ (`src/app/` in Angular projects)

| ID | Title | Maps to FE-* | Primary owner | Path |
|----|-------|-------------|---------------|------|
| 8FA-NG-01 | Project structure and standalone-first composition | FE-01 | Architect + Engineer | [8FA-NG-01-project-structure-and-standalone-composition.md](./8FA-NG-01-project-structure-and-standalone-composition.md) |
| 8FA-NG-02 | Quality gates (TypeScript strict, lint, format, exhaustive switches) | FE-02, FE-12 | Engineer + Standards Process Engineer | [8FA-NG-02-quality-gates.md](./8FA-NG-02-quality-gates.md) |
| 8FA-NG-03 | Component design (presentational vs container, OnPush, signal inputs) | FE-03 | Engineer + Architect | [8FA-NG-03-component-design.md](./8FA-NG-03-component-design.md) |
| 8FA-NG-04 | API integration (HttpClient, typed clients, query/mutation patterns) | FE-04 | Engineer + Architect | [8FA-NG-04-api-integration.md](./8FA-NG-04-api-integration.md) |
| 8FA-NG-05 | State management (signals, RxJS boundaries, store choice) | FE-09 | Architect + Engineer | [8FA-NG-05-state-management.md](./8FA-NG-05-state-management.md) |
| 8FA-NG-06 | Routing, lazy loading, route guards | FE-08 | Architect + Engineer | [8FA-NG-06-routing-lazy-loading-guards.md](./8FA-NG-06-routing-lazy-loading-guards.md) |
| 8FA-NG-07 | Forms (typed reactive forms, validation, error surfacing) | FE-16 | Engineer + Architect | [8FA-NG-07-forms.md](./8FA-NG-07-forms.md) |
| 8FA-NG-08 | Error handling, loading states, empty states, toasts | FE-11 | Engineer + Architect | [8FA-NG-08-error-handling-loading-states.md](./8FA-NG-08-error-handling-loading-states.md) |
| 8FA-NG-09 | Testing strategy (unit, component, integration, e2e) | FE-07 | Engineer + QA | [8FA-NG-09-testing-strategy.md](./8FA-NG-09-testing-strategy.md) |
| 8FA-NG-10 | Accessibility, performance, change-detection budgets | FE-05, FE-06, FE-15 | Engineer + Architect | [8FA-NG-10-accessibility-performance-change-detection.md](./8FA-NG-10-accessibility-performance-change-detection.md) |
| 8FA-NG-11 | Naming, file organization, documentation | FE-13, FE-14 | Engineer + Standards Process Engineer | [8FA-NG-11-naming-and-documentation.md](./8FA-NG-11-naming-and-documentation.md) |
| 8FA-NG-12 | AI-friendliness invariants (file-size ceilings, anti-magic rules) | FE-18, AI-01 | Architect + Standards Process Engineer | [8FA-NG-12-ai-friendliness-invariants.md](./8FA-NG-12-ai-friendliness-invariants.md) |

## Server — ASP.NET Zero classic (`aspnet-core/src/` + `angular/`)

> **Stack note:** These shards cover the ASP.NET Zero classic variant — ASP.NET Core + ABP (ABP v6 / ASP.NET Boilerplate) + EF Core + Angular SPA. The Angular SPA pairing is governed by 8FA-NG-01..12. Load CS-* shards when the work unit touches the `aspnet-core/` tree.

| ID | Title | Maps to companion | Primary owner | Path |
|----|-------|-------------------|---------------|------|
| 8FA-CS-01 | Solution structure and project layout (n-layer, ABP) | 8FA-NG-01, 8FA-ARCH-01 | Architect + Engineer | [8FA-CS-01-solution-structure-and-project-layout.md](./8FA-CS-01-solution-structure-and-project-layout.md) |
| 8FA-CS-02 | Quality gates (analyzers, nullable refs, warnings-as-errors) | 8FA-NG-02, 8FA-NODE-02 | Engineer + Standards Process Engineer | [8FA-CS-02-quality-gates.md](./8FA-CS-02-quality-gates.md) |
| 8FA-CS-03 | Domain layer — entities, aggregates, domain services, value objects | 8FA-ARCH-01, 8FA-SOLID-01 | Architect + Engineer | [8FA-CS-03-domain-layer.md](./8FA-CS-03-domain-layer.md) |
| 8FA-CS-04 | Application services — DTOs, validation, AutoMapper | 8FA-NG-04 | Engineer + Architect | [8FA-CS-04-application-services.md](./8FA-CS-04-application-services.md) |
| 8FA-CS-05 | Web/API surface — controllers, dynamic Web API, OpenAPI, versioning | 8FA-NG-04, 8FA-NG-06 | Architect + Engineer | [8FA-CS-05-web-api-surface.md](./8FA-CS-05-web-api-surface.md) |
| 8FA-CS-06 | EF Core data access — DbContext, repositories, migrations, query hygiene | 8FA-DRIZZLE-01, 8FA-DATA-02 | Architect + Engineer | [8FA-CS-06-ef-core-data-access.md](./8FA-CS-06-ef-core-data-access.md) |
| 8FA-CS-07 | Multi-tenancy, permissions, authorization (ABP Module Zero) | 8FA-SEC-01, 8FA-SEC-02 | Security + Architect + Engineer | [8FA-CS-07-multi-tenancy-permissions-authorization.md](./8FA-CS-07-multi-tenancy-permissions-authorization.md) |
| 8FA-CS-08 | Cross-cutting concerns — UoW, exceptions, validation, audit log, caching | 8FA-NG-08 | Architect + Engineer | [8FA-CS-08-cross-cutting-concerns.md](./8FA-CS-08-cross-cutting-concerns.md) |
| 8FA-CS-09 | Background jobs, queues, schedules (Hangfire / ABP) | 8FA-INTEGRATIONS-01 | Architect + Engineer | [8FA-CS-09-background-jobs.md](./8FA-CS-09-background-jobs.md) |
| 8FA-CS-10 | Localization, settings, feature management, customization points | — | Architect + Engineer | [8FA-CS-10-localization-settings-features.md](./8FA-CS-10-localization-settings-features.md) |
| 8FA-CS-11 | Testing strategy — unit, integration, end-to-end | 8FA-NG-09, 8FA-QS-01 | Engineer + QA | [8FA-CS-11-testing-strategy.md](./8FA-CS-11-testing-strategy.md) |
| 8FA-CS-12 | Naming, conventions, file organization, documentation | 8FA-NG-11 | Engineer + Standards Process Engineer | [8FA-CS-12-naming-conventions-documentation.md](./8FA-CS-12-naming-conventions-documentation.md) |
| 8FA-CS-13 | AI-friendliness invariants for ABP code | 8FA-NG-12, 8FA-AI-01 | Architect + Standards Process Engineer | [8FA-CS-13-ai-friendliness-invariants.md](./8FA-CS-13-ai-friendliness-invariants.md) |

## Process artifacts (not additional 8FA-* IDs)

| Doc | Purpose |
|-----|---------|
| [REVIEW-CHECKLIST.md](./REVIEW-CHECKLIST.md) | Per-shard Y/N checks at Verify / Review |
| [SHARD-LOOKUP.md](./SHARD-LOOKUP.md) | Mechanical first-pass shard selection by change category |

## Stack filter

| Work in | Start with |
|---------|------------|
| `src/server/modules/` (any new module) | 8FA-ARCH-01, 8FA-ARCH-02, 8FA-ARCH-03, 8FA-ARCH-04, 8FA-NODE-01, 8FA-SOLID-01 |
| `src/server/modules/<slice>/router.ts` (tRPC routers) | 8FA-TRPC-01, 8FA-ARCH-03, 8FA-NODE-03, 8FA-SEC-05, 8FA-SEC-09 |
| `src/server/modules/<slice>/service.ts` (use cases) | 8FA-ARCH-01, 8FA-ARCH-04, 8FA-SOLID-01, 8FA-NODE-03, 8FA-NODE-06 |
| `src/server/modules/<slice>/repository.ts` (Drizzle queries) | 8FA-DRIZZLE-01, 8FA-DATA-02, 8FA-DATA-04, 8FA-DATA-07, 8FA-SEC-02, 8FA-SEC-04 |
| `src/server/modules/<slice>/<thing>.adapter.ts` (port impl) | 8FA-ARCH-02, 8FA-ARCH-03, 8FA-SOLID-01, 8FA-SEC-05, 8FA-SEC-06 |
| `src/server/_core/` (kernel: trpc, env, llm, composition) | 8FA-ARCH-04, 8FA-NODE-04, 8FA-NODE-03, 8FA-OBS-01 |
| `src/server/_core/llm.ts` + any `*.agent.ts` / prompt edit / LLM call site | 8FA-LLM-01, 8FA-ARCH-02, 8FA-AI-01, 8FA-NODE-03, 8FA-NODE-06, 8FA-SEC-02, 8FA-SEC-04, 8FA-INTEGRATIONS-01 |
| `src/server/integrations/` (any provider/adapter, OAuth, credential resolver) | 8FA-INTEGRATIONS-01, 8FA-ARCH-02, 8FA-NODE-06, 8FA-SEC-04, 8FA-SEC-05, 8FA-SEC-08 |
| `src/server/` webhooks (`*Webhook.ts`, `emailInbound.ts`, Slack interactive) | 8FA-INTEGRATIONS-01, 8FA-SEC-05, 8FA-SEC-09, 8FA-SEC-10, 8FA-OBS-01 |
| `src/server/` background jobs / agents / signals / `cronRefresh.ts` | 8FA-INTEGRATIONS-01, 8FA-ARCH-02, 8FA-NODE-06, 8FA-NODE-03, 8FA-SEC-02, 8FA-OBS-01 |
| `src/server/` config / env | 8FA-NODE-04, 8FA-SEC-08, 8FA-SEC-04, 8FA-DEPLOY-01 |
| Node.js services / scripts | 8FA-NODE-01, 8FA-NODE-02, 8FA-NODE-03, 8FA-NODE-04, 8FA-NODE-07, 8FA-SEC-01, 8FA-SOLID-01 |
| Node.js async / streaming | 8FA-NODE-06, 8FA-NODE-03, 8FA-NODE-05 |
| `src/client/` (React 19 + Vite SPA) | 8FA-FE-01, 8FA-FE-02, 8FA-FE-03, 8FA-FE-07, 8FA-FE-08, 8FA-FE-09, 8FA-FE-11, 8FA-SEC-01, 8FA-SEC-07 |
| `src/client/features/<slice>/queries/` (tRPC + TanStack Query) | 8FA-FE-04, 8FA-FE-01, 8FA-FE-07, 8FA-TRPC-01, 8FA-SEC-01, 8FA-TEST-01 |
| `src/client/` performance | 8FA-FE-05, 8FA-FE-03, 8FA-FE-01 |
| `src/client/` accessibility | 8FA-FE-06, 8FA-FE-03, 8FA-QS-03 |
| `src/client/` routing + guards | 8FA-FE-08, 8FA-FE-10, 8FA-FE-01, 8FA-SEC-01, 8FA-SEC-02 |
| `src/client/` state (context, URL, localStorage) | 8FA-FE-09, 8FA-FE-08, 8FA-FE-04, 8FA-SEC-08 |
| `src/client/` auth UI (`useAuth`, guards) | 8FA-FE-10, 8FA-FE-08, 8FA-SEC-01, 8FA-SEC-02, 8FA-SEC-04 |
| `src/client/` error + loading + feedback | 8FA-FE-11, 8FA-FE-04, 8FA-FE-06, 8FA-FE-09 |
| `aspnet-core/src/` (any new feature) | 8FA-CS-01, 8FA-CS-02, 8FA-CS-03, 8FA-CS-04, 8FA-CS-06, 8FA-CS-07, 8FA-CS-12, 8FA-CS-13, 8FA-SOLID-01 |
| `aspnet-core/src/*.Application/` (AppService) | 8FA-CS-04, 8FA-CS-07, 8FA-CS-08, 8FA-CS-12 |
| `aspnet-core/src/*.Core/` (domain entities / managers) | 8FA-CS-03, 8FA-CS-07, 8FA-CS-08, 8FA-CS-12, 8FA-SOLID-01 |
| `aspnet-core/src/*.EntityFrameworkCore/` (migrations, repos) | 8FA-CS-06, 8FA-CS-01, 8FA-CS-02 |
| `aspnet-core/src/*.Web.Host/` (controllers, Startup) | 8FA-CS-05, 8FA-CS-07, 8FA-CS-08 |
| `aspnet-core/` auth / permissions change | 8FA-CS-07, 8FA-SEC-01, 8FA-SEC-02, 8FA-CS-04, 8FA-CS-13 |
| `aspnet-core/` background jobs (Hangfire) | 8FA-CS-09, 8FA-CS-08, 8FA-INTEGRATIONS-01, 8FA-OBS-01 |
| `aspnet-core/` schema migration (EF Core) | 8FA-CS-06, 8FA-CS-03, 8FA-CS-02 |
| `aspnet-core/` cross-cutting (UoW, logging, caching) | 8FA-CS-08, 8FA-CS-02, 8FA-OBS-01 |
| ASP.NET Zero + Angular (full-stack feature) | 8FA-CS-01, 8FA-CS-04, 8FA-CS-05, 8FA-CS-07, 8FA-NG-01, 8FA-NG-04, 8FA-NG-06, 8FA-QS-01, 8FA-SEC-01 |
| Angular `src/app/` (any new slice) | 8FA-NG-01, 8FA-NG-02, 8FA-NG-03, 8FA-NG-12, 8FA-ARCH-01, 8FA-SOLID-01 |
| Angular API services (`*-api.service.ts`) | 8FA-NG-04, 8FA-NG-08, 8FA-OBS-01, 8FA-INTEGRATIONS-01 |
| Angular state (signals, stores, `*.store.ts`) | 8FA-NG-05, 8FA-NG-03, 8FA-NG-08 |
| Angular routing (`*.routes.ts`, guards) | 8FA-NG-06, 8FA-NG-01, 8FA-SEC-01, 8FA-SEC-02 |
| Angular forms (`*-form.component.ts`) | 8FA-NG-07, 8FA-NG-03, 8FA-NG-10, 8FA-NG-02 |
| Angular testing (`*.spec.ts`) | 8FA-NG-09, 8FA-NG-02, 8FA-QS-01, 8FA-QS-03 |
| Angular performance + a11y | 8FA-NG-10, 8FA-NG-03, 8FA-QS-03, 8FA-QS-07 |
| `drizzle/schema*.ts` + migrations | 8FA-DRIZZLE-01, 8FA-DATA-01, 8FA-DATA-02, 8FA-DATA-04, 8FA-DATA-07, 8FA-SEC-02, 8FA-SEC-04 |
| MySQL schema / indexing | 8FA-DATA-02, 8FA-DATA-01, 8FA-DATA-04, 8FA-DATA-07, 8FA-SEC-02 |
| Data lifecycle / retention / DR | 8FA-DATA-05, 8FA-DATA-08, 8FA-SEC-04, 8FA-SEC-08 |
| Database connections / pooling | 8FA-DATA-07, 8FA-DATA-01, 8FA-NODE-06 |
| Public routes / webhooks | 8FA-SEC-01, 8FA-SEC-05, 8FA-SEC-07, 8FA-SEC-09, 8FA-SEC-10, 8FA-SEC-11, 8FA-SEC-12, 8FA-TRPC-01 |
| Secrets / env / third-party integrations | 8FA-SEC-04, 8FA-SEC-06, 8FA-SEC-08, 8FA-NODE-04, 8FA-NODE-07 |
| Both frontend + backend | 8FA-ARCH-01, 8FA-FE-01, 8FA-NODE-01, 8FA-QS-01, 8FA-QS-02, 8FA-QS-06, 8FA-SEC-01, 8FA-SEC-02, 8FA-SEC-10, 8FA-TEST-01, 8FA-OBS-01, 8FA-SOLID-01 |
| Cross-stack architecture review | 8FA-ARCH-01, 8FA-ARCH-02, 8FA-ARCH-03, 8FA-ARCH-04, 8FA-SOLID-01, 8FA-SA-01, 8FA-SEC-01, 8FA-QS-01, 8FA-QS-07, 8FA-OBS-01, 8FA-DEPLOY-01 |
| Framework / `.cursor` meta work | 8FA-SA-01, 8FA-SA-02, 8FA-QS-05, 8FA-AI-01 |

## Known overlaps

| Topic | Primary shard | Companion notes |
|-------|---------------|-----------------|
| Modular monolith vs SOLID generalities | 8FA-ARCH-01 | 8FA-SOLID-01 generalizes the principles; ARCH-01 is the 8figure-specific shape |
| Port/adapter shape vs SOLID OCP/DIP | 8FA-ARCH-02 | Pair with 8FA-SOLID-01 when reviewing extensibility; ARCH-02 owns the canonical registry contract |
| File-size ceiling vs simplicity audit | 8FA-ARCH-03 | 8FA-SA-01 guards against artifact inflation; ARCH-03 enforces the 300/500 LOC mechanical gate |
| Composition root vs config / env | 8FA-ARCH-04 | Pair with 8FA-NODE-04 when env access is centralized; ARCH-04 owns the wiring graph |
| Router shape vs service responsibility | 8FA-TRPC-01 | ARCH-01 forbids logic in routers; TRPC-01 codifies the procedure skeleton |
| Repository shape vs SQL location | 8FA-DRIZZLE-01 | ARCH-01 owns the boundary; DRIZZLE-01 owns the Drizzle-specific repo idioms |
| React slicing vs server slicing | 8FA-FE-01 | ARCH-01 sets the principle; FE-01 mirrors it on the client |
| Auth vs authz | 8FA-SEC-01 | Load 8FA-SEC-02 when permissions or tenant scope are in play |
| Transport vs browser protection | 8FA-SEC-03 | Load 8FA-SEC-07 when the change touches public routes, headers, or browser trust behavior |
| Manual smoke vs CI gates | 8FA-QS-03 | 8FA-QS-04 owns retries/flake discipline and CI truthfulness |
| Logging vs secrets/config | 8FA-SEC-04 | Pair with 8FA-SEC-08 when config storage and secret lifecycle matter |
| Outbound trust vs dependency risk | 8FA-SEC-05 | Pair with 8FA-SEC-06 when third-party packages widen the blast radius |
| API abuse review | 8FA-SEC-09 | Use as a mapping aid; do not duplicate mitigation text from 8FA-SEC-01..11 |
| CSRF vs SameSite cookies | 8FA-SEC-10 | Load 8FA-SEC-03 for cookie posture |
| Rate limiting vs input validation | 8FA-SEC-11 | Load 8FA-SEC-05 for input validation; 8FA-SEC-12 for implementation patterns |
| AI-generated framework changes | 8FA-QS-05 | Pair with 8FA-SA-01 to avoid artifact inflation |
| Test data isolation vs integration testing | 8FA-QS-06 | Consolidates data concerns from 8FA-QS-02; pair when data setup is non-trivial |
| Performance regression vs query optimization | 8FA-QS-07 | Extends 8FA-DATA-04 stress tests into repeatable QA process; pair with 8FA-FE-05 for frontend budgets |
| MySQL schema vs Drizzle repo idioms | 8FA-DATA-02 | DATA-02 covers raw schema concerns; DRIZZLE-01 covers ORM-specific patterns |
| Connection management vs async patterns | 8FA-DATA-07 | Pair with 8FA-NODE-06 when pool tuning interacts with concurrency limits |
| SOLID vs simplicity | 8FA-SOLID-01 | 8FA-SA-01 guards against over-applying SOLID abstractions |
| Output contracts vs simplicity | 8FA-SA-02 | Pair with 8FA-SA-01; SA-02 enforces contract shape while SA-01 guards against unnecessary contracts |
| Observability vs per-stack logging | 8FA-OBS-01 | Unifies correlation ID and event schema across 8FA-NODE-03, 8FA-SEC-04 |
| Rollout vs release/rollback | 8FA-DEPLOY-01 | Pair with 8FA-SEC-02 for mandatory flag-gated auth changes |
| Contract testing vs integration testing | 8FA-TEST-01 | Extends 8FA-QS-02 with contract-specific patterns; pair with 8FA-TRPC-01 for procedure shape |
| Rate limiting implementation vs policy | 8FA-SEC-12 | Implements 8FA-SEC-11 policy; pair with 8FA-SEC-09 for OWASP alignment |
| DR/backup vs data lifecycle | 8FA-DATA-08 | Extends 8FA-DATA-05 retention policy; pair with 8FA-SEC-08 for credential recovery |
| AI validation vs AI review | 8FA-AI-01 | Engineer-side prevention (pre-commit) vs 8FA-QS-05 reviewer-side detection (post-commit); pair with 8FA-SA-01 for over-architecture |
| LLM safety vs general AI validation | 8FA-LLM-01 | LLM-01 governs prompts/outputs/tooling; AI-01 governs deterministic validation harnesses around any AI-touched contract |
| Auth UI vs server auth | 8FA-FE-10 | FE-10 = client UX guards; 8FA-SEC-01 = server session; 8FA-SEC-02 = authorization enforcement |
| Routing URL state vs context state | 8FA-FE-08 | FE-08 = URL state discipline; FE-09 = layer model including context and localStorage |
| Client-side context vs TanStack Query cache | 8FA-FE-09 | FE-09 = layer model; FE-04 = TanStack Query as server-state canon |
| Error boundaries vs toast notifications | 8FA-FE-11 | FE-11 owns both; ErrorBoundary = render-phase; toast = async/mutation feedback |
| Auth 401/403 handling vs redirect patterns | 8FA-FE-11 | FE-11 = 401/403 response handling; FE-10 = guard redirect lifecycle; FE-08 = redirect mechanics |
| LLM HTTP vs other outbound HTTP | 8FA-LLM-01 | LLM-01 defers timeouts/retries/credentials to 8FA-INTEGRATIONS-01 — there is no "LLM is special" exemption |
| Angular slicing vs server slicing | 8FA-NG-01 | ARCH-01 sets the principle; NG-01 mirrors it for Angular's `src/app/features/<slice>/` layout |
| Angular quality gates vs Node quality gates | 8FA-NG-02 | NG-02 is the Angular equivalent of 8FA-NODE-02 / 8FA-FE-02; adds `@angular-eslint` + `strictTemplates` |
| Angular component design vs React component design | 8FA-NG-03 | Parallel to 8FA-FE-03; NG-03 covers OnPush, signal inputs, new control flow |
| Angular API vs tRPC client | 8FA-NG-04 | NG-04 = HttpClient + typed interceptors; 8FA-FE-04 = tRPC + TanStack Query; load the shard matching the project's stack |
| Angular state vs React state | 8FA-NG-05 | NG-05 = signal ladder; 8FA-FE-09 = TanStack Query / context / URL layer model |
| Angular routing vs Wouter routing | 8FA-NG-06 | NG-06 = Angular Router + functional guards; 8FA-FE-08 = Wouter + guard components |
| Angular forms vs react-hook-form | 8FA-NG-07 | NG-07 = typed reactive forms; 8FA-FE-16 = react-hook-form + Zod |
| Angular error/loading vs React error/loading | 8FA-NG-08 | NG-08 parallel to 8FA-FE-11; both own `AsyncState<T>` + toast contract |
| Angular AI invariants vs React AI invariants | 8FA-NG-12 | NG-12 parallel to 8FA-FE-18; both enforce file-size ceilings and no-magic-string rules for LLM maintainability |
| Webhook signatures vs CSRF | 8FA-INTEGRATIONS-01 | INTEGRATIONS-01 governs partner-signed webhooks (raw body + HMAC + replay window); 8FA-SEC-10 governs browser CSRF |
| Outbound HTTP vs SSRF | 8FA-INTEGRATIONS-01 | INTEGRATIONS-01 enforces the single client + allowlist; 8FA-SEC-05 owns the SSRF policy text |
| Idempotency vs concurrency | 8FA-INTEGRATIONS-01 | INTEGRATIONS-01 owns idempotency keys / outbox / cron re-run safety; 8FA-NODE-06 owns bounded concurrency primitives |

## Registry metadata

| ID | Status | Version | Notes |
|----|--------|---------|-------|
| 8FA-ARCH-01 | Active | 1.0 | Vertical-slice modular monolith — encodes `docs/plans/refactor/code-review.md` Part 3.1 |
| 8FA-ARCH-02 | Active | 1.0 | Port + registry + adapter catalog; lists every "thing of a kind" the platform commits to |
| 8FA-ARCH-03 | Active | 1.0 | 300 LOC soft / 500 LOC hard ceiling + canonical suffix family |
| 8FA-ARCH-04 | Active | 1.0 | `_core/composition.ts` + `AppContext` DI, no IoC container |
| 8FA-TRPC-01 | Active | 1.0 | Router ≤ 200 LOC, body delegates to `ctx.services.<slice>.<method>(input)` |
| 8FA-DRIZZLE-01 | Active | 1.0 | One repo per aggregate, generated migrations, no SQL outside `*.repo.ts` |
| 8FA-FE-01 | Active | 1.0 | React 19 + Vite 7 vertical-slice layout under `src/client/features/<slice>/` |
| 8FA-FE-02 | Active | 1.0 | `tsc --noEmit`, ESLint, Prettier, Vitest as the four-gate quality bar |
| 8FA-FE-03 | Active | 1.0 | Radix-based primitives + Tailwind v4 + class-variance-authority |
| 8FA-FE-04 | Active | 1.0 | tRPC v11 + TanStack Query 5 hook patterns; slice owns its query keys |
| 8FA-FE-05 | Active | 1.0 | Code splitting via React.lazy; bundle budgets and CWV/INP targets |
| 8FA-FE-06 | Active | 1.0 | WCAG 2.1 AA via accessible Radix primitives; RTL accessible queries |
| 8FA-FE-07 | Active | 1.0 | Vitest + RTL pyramid; mock at the slice's hook boundary, not at fetch |
| 8FA-FE-08 | Active | 1.0 | Wouter route table + guard components + URL state sync |
| 8FA-FE-09 | Active | 1.0 | Layer model: TanStack Query → URL → useState → context → localStorage |
| 8FA-FE-10 | Active | 1.0 | useAuth as sole auth interface; guard components; server is the security layer |
| 8FA-FE-11 | Active | 1.0 | ErrorBoundary + sonner toasts + discriminated async state + 401/403 handling |
| 8FA-NODE-01 | Active | 1.0 | TypeScript ESM project layout under `src/server/` |
| 8FA-NODE-02 | Active | 1.0 | `pnpm check` / `pnpm test` as the four-gate quality bar |
| 8FA-NODE-03 | Active | 1.0 | Domain error classes + structured JSON logging |
| 8FA-NODE-04 | Active | 1.0 | Typed `env` loader; only the composition root reads `process.env` |
| 8FA-NODE-05 | Active | 1.0 | Vitest pyramid; mocks via `AppContext` overrides |
| 8FA-NODE-06 | Active | 1.0 | async/await, bounded concurrency, AbortSignal timeouts |
| 8FA-NODE-07 | Active | 1.0 | pnpm + lockfile hygiene + supply chain |
| 8FA-QS-01 | Active | 1.0 | Verification evidence + acceptance coverage |
| 8FA-QS-02 | Active | 1.0 | Integration / data isolation |
| 8FA-QS-03 | Active | 1.0 | Smoke / browser / manual journey verification |
| 8FA-QS-04 | Active | 1.0 | CI gates + flake discipline |
| 8FA-QS-05 | Active | 1.0 | AI-assisted review guardrails |
| 8FA-QS-06 | Active | 1.0 | Test data + environment strategy |
| 8FA-QS-07 | Active | 1.0 | Performance + regression testing |
| 8FA-SEC-01 | Active | 1.0 | Auth/sessions + mandatory review triggers |
| 8FA-SEC-02 | Active | 1.0 | Authorization + tenant isolation |
| 8FA-SEC-03 | Active | 1.0 | Transport, TLS, cookies, trusted proxies |
| 8FA-SEC-04 | Active | 1.0 | Logging, PII, secrets, config hygiene |
| 8FA-SEC-05 | Active | 1.0 | Input validation, uploads, injection, outbound trust |
| 8FA-SEC-06 | Active | 1.0 | Dependency + supply-chain review |
| 8FA-SEC-07 | Active | 1.0 | Browser/API surface, CORS, headers, CSP |
| 8FA-SEC-08 | Active | 1.0 | Secrets management + rotation runbook |
| 8FA-SEC-09 | Active | 1.0 | OWASP API security alignment |
| 8FA-SEC-10 | Active | 1.0 | CSRF + state-changing safety |
| 8FA-SEC-11 | Active | 1.0 | Rate limiting + abuse prevention |
| 8FA-SEC-12 | Active | 1.0 | Rate limiting implementation patterns |
| 8FA-DATA-01 | Active | 1.0 | MySQL ownership; migration entry rules (Drizzle-generated) |
| 8FA-DATA-02 | Active | 1.0 | MySQL schema, indexing, migration patterns |
| 8FA-DATA-04 | Active | 1.0 | Query optimization + EXPLAIN discipline |
| 8FA-DATA-05 | Active | 1.0 | Retention + archival + PII deletion pipeline |
| 8FA-DATA-07 | Active | 1.0 | Connection pooling + timeouts + read replicas |
| 8FA-DATA-08 | Active | 1.0 | Backup / restore / DR test cadence |
| 8FA-OBS-01 | Active | 1.0 | Correlation ID standard + structured event schema |
| 8FA-DEPLOY-01 | Active | 1.0 | Feature flags, canary rollout, mandatory flag gating |
| 8FA-AI-01 | Active | 1.0 | Contract-first AI dev, golden-file checks |
| 8FA-SA-01 | Active | 1.0 | Simplicity / anti-overengineering audit |
| 8FA-SA-02 | Active | 1.0 | Output contracts + structural hygiene |
| 8FA-SOLID-01 | Active | 1.0 | SOLID applied across the 8figure stack |
| 8FA-TEST-01 | Active | 1.0 | Contract testing for tRPC procedures |
| 8FA-INTEGRATIONS-01 | Active | 1.0 | Idempotency keys, single outbound HTTP layer, webhook signature + replay, cron/agent re-run safety |
| 8FA-LLM-01 | Active | 1.0 | Zod-validated outputs, delimited prompts, tool allowlisting, `LLMProvider` port, mock provider in tests |
| 8FA-NG-01 | Active | 1.0 | Standalone-first composition, vertical-slice layout under `src/app/`, no NgModule in new code |
| 8FA-NG-02 | Active | 1.0 | TypeScript strict + `strictTemplates` + `@angular-eslint` + Prettier; exhaustive switches |
| 8FA-NG-03 | Active | 1.0 | Presentational/container split; OnPush default; signal inputs/outputs; new control flow |
| 8FA-NG-04 | Active | 1.0 | HttpClient via functional interceptors; typed DTOs translated at boundary; `AsyncState` query/mutation |
| 8FA-NG-05 | Active | 1.0 | Signal-first state ladder: local → slice-scoped service → cross-slice signal store |
| 8FA-NG-06 | Active | 1.0 | Lazy-loaded slices; functional guards; `canMatch` for auth; `withComponentInputBinding` |
| 8FA-NG-07 | Active | 1.0 | Typed reactive forms; `NonNullableFormBuilder`; centralized error-message lookup; server-error mapping |
| 8FA-NG-08 | Active | 1.0 | Custom `ErrorHandler`; `AsyncState<T>` discriminated union; co-located skeletons; one toast contract |
| 8FA-NG-09 | Active | 1.0 | Unit/component/integration/e2e pyramid; ATL queries; coverage thresholds; no focused tests |
| 8FA-NG-10 | Active | 1.0 | WCAG AA a11y; `angular.json` budget gate; `NgOptimizedImage`; `@defer`; `OnPush`; ≤5 reactive sources |
| 8FA-NG-11 | Active | 1.0 | kebab-case file names; PascalCase classes; JSDoc on public service methods; slice index exports |
| 8FA-NG-12 | Active | 1.0 | 300/400 LOC ceilings; path aliases; no magic strings; discriminated unions; one concept per file |
| 8FA-CS-01 | Active | 1.0 | n-layer project layout; one feature folder per layer; unidirectional dependency direction enforced by NetArchTest |
| 8FA-CS-02 | Active | 1.0 | `dotnet build` zero warnings; nullable enable; `dotnet format`; Roslyn analyzer rules; `VSTHRD` async discipline |
| 8FA-CS-03 | Active | 1.0 | ABP entity base classes; aggregate roots; private setters + named methods; value objects; domain events |
| 8FA-CS-04 | Active | 1.0 | Thin AppServices; single-input-DTO rule; AutoMapper profiles; explicit `[AbpAuthorize]`; no DbContext in Application |
| 8FA-CS-05 | Active | 1.0 | Dynamic Web API default; explicit controllers only for transport quirks; Swagger + XML docs; consistent ABP envelope |
| 8FA-CS-06 | Active | 1.0 | `IEntityTypeConfiguration<T>`; `AsNoTracking` on reads; generated migrations; expand-then-contract schema changes |
| 8FA-CS-07 | Active | 1.0 | `IMustHaveTenant` / `IMayHaveTenant`; `AbpSession.TenantId` as source of truth; explicit `[AbpAuthorize]` on every method |
| 8FA-CS-08 | Active | 1.0 | ABP UoW auto-wraps AppService; `BusinessException` / `UserFriendlyException`; `ICacheManager`; structured logging |
| 8FA-CS-09 | Active | 1.0 | `BackgroundJob<TArgs>`; idempotent jobs; Hangfire dashboard auth-protected; tenant context propagation |
| 8FA-CS-10 | Active | 1.0 | `L("Key")` for all user-facing strings; `AppSettingProvider` + constants; feature gating via `IFeatureChecker` |
| 8FA-CS-11 | Active | 1.0 | AppService integration tier as dominant test layer; ABP `AbpIntegratedTestBase`; coverage thresholds |
| 8FA-CS-12 | Active | 1.0 | PascalCase types; one type per file; DTO naming conventions; XML docs on public methods; file-scoped namespaces |
| 8FA-CS-13 | Active | 1.0 | 400 LOC AppService ceiling; 300 LOC entity ceiling; no `DateTime.Now` / `Guid.NewGuid()`; CS-* IDs in PRs |
