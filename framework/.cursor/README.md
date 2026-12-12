# 8figure — Cursor personas & standards

This folder follows **rules → contexts → standards → skills**: thin **Cursor rules** (`.cursor/rules/*.mdc`) point at **persona bundles** under `contexts/8fa-senior-*/`.

## Personas

| Persona | Rule file | Context |
|---------|-----------|---------|
| Architect (Node 24 + TS / tRPC / Drizzle / MySQL + React 19 / Vite) | `rules/8fa-senior-architect.mdc` | `contexts/8fa-senior-architect/` |
| Engineer | `rules/8fa-senior-engineer.mdc` | `contexts/8fa-senior-engineer/` |
| QA | `rules/8fa-senior-qa.mdc` | `contexts/8fa-senior-qa/` |
| PM | `rules/8fa-senior-pm.mdc` | `contexts/8fa-senior-pm/` |
| Security | `rules/8fa-senior-security-manager.mdc` | `contexts/8fa-senior-security-manager/` |
| Standards process | `rules/8fa-senior-standards-process-engineer.mdc` | `contexts/8fa-senior-standards-process-engineer/` |

Use the **Architect** for cross-stack or API contract work; use **Engineer** for bounded implementation; use **QA** and **Security** for first-class Verify and Review lanes.

Optional TypeScript delivery rules:

- `rules/team-delivery-no-inline-imports-ts.mdc`
- `rules/team-delivery-typescript-exhaustive-switch.mdc`

## Orchestration

[`ORCHESTRATION.md`](ORCHESTRATION.md) — phases: Brief (PM) → Validate (Architect) → Implement (Engineer) → Verify → Review, plus **fast-track** rules for trivial changes.

## Standards registry

Single index: [`contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md`](contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md)

- **8FA-ARCH-*** — Architecture: vertical-slice modules, ports & adapters, file-size ceilings, composition root / `AppContext`
- **8FA-NODE-*** — Node.js 24 + TypeScript (ESM): project structure, quality gates, error handling, config/env, testing, async/concurrency, deps
- **8FA-TRPC-*** — tRPC v11 procedures, routers, Zod input/output contracts
- **8FA-DRIZZLE-*** — Drizzle ORM 0.44 schema, repos, tenant predicates
- **8FA-FE-*** — React 19 + Vite 7 + Wouter + TanStack Query + Radix + Tailwind v4 (`src/client/`)
- **8FA-DATA-*** — MySQL 8 (single store): schema, migrations, query optimization, retention, connection management, backup/restore
- **8FA-LLM-*** — LLM integrations and prompt safety (the `LLMProvider` port, agents, narrative generation)
- **8FA-INTEGRATIONS-*** — Outbound HTTP, OAuth, webhooks, idempotency, retries, background jobs
- **8FA-OBS-*** — Observability and correlation (correlation IDs, structured logs, dashboards)
- **8FA-SEC-*** — Security triggers, auth/session, tenant boundaries, transport/cookies, logging/PII, input/outbound trust, dependencies, browser/API protections, secrets, OWASP API review, CSRF, rate limiting
- **8FA-QS-*** — QA strategy, integration, smoke, CI, performance, test data
- **8FA-TEST-*** — Contract and integration testing
- **8FA-DEPLOY-*** — Rollout and feature flags
- **8FA-AI-*** — AI-generated code review patterns
- **8FA-SA-*** — Simplicity / anti-overengineering checks
- **8FA-SOLID-*** — SOLID principles applied across the stack

## Delivery workflows (CI, PR, ship)

Repo-local delivery bundle: [`contexts/8fa-delivery-workflows/README.md`](contexts/8fa-delivery-workflows/README.md) with skills registry, upstream note, CI watcher, and repo commands.

## Product skills

- [`skills/pagespeed-report-generator/SKILL.md`](skills/pagespeed-report-generator/SKILL.md) — PageSpeed / Lighthouse layered reports.

## Templates & PR hygiene

- **Brief:** [`contexts/8fa-senior-pm/BRIEF-TEMPLATE.md`](contexts/8fa-senior-pm/BRIEF-TEMPLATE.md)
- **Verify evidence:** [`contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md)
- **Implementation unit:** [`prompts/templates/implementation-unit.template.md`](prompts/templates/implementation-unit.template.md)
- **Completion report:** [`prompts/templates/completion-report.template.md`](prompts/templates/completion-report.template.md)
- **PR checklist (Bitbucket):** [`docs/framework/PR-CHECKLIST.md`](../docs/framework/PR-CHECKLIST.md)
- **Architecture boundaries:** [`docs/framework/ARCHITECTURE-BOUNDARIES.md`](../docs/framework/ARCHITECTURE-BOUNDARIES.md)
- **Release / rollback:** [`docs/framework/RELEASE-ROLLBACK.md`](../docs/framework/RELEASE-ROLLBACK.md)
- **Work unit (optional):** [`contexts/8fa-senior-engineer/WORK-UNIT.md`](contexts/8fa-senior-engineer/WORK-UNIT.md)
- **Full-stack fast path:** [`docs/framework/FAST-PATH-full-stack.md`](../docs/framework/FAST-PATH-full-stack.md)

Security-sensitive work should cite the exact `8FA-SEC-*` shards used and record the risk surface, trust boundary, mitigations, and residual risk in the completion/verification artifacts.

## Subagent / incremental work

Use [`incremental/README.md`](incremental/README.md) for `.cursor` meta work units and read-manifest discipline.

## Porting note

Framework structure was originally ported from **TechHalo 360** patterns; 8figure-specific IDs use the **8FA-** prefix and have been adapted to 8figure's actual stack (Node 24 + TypeScript / tRPC / Drizzle / MySQL / React 19, plus active LLM and external-integration code paths). See [`docs/framework/MIGRATION.md`](../docs/framework/MIGRATION.md).
