# 8FA-NODE-04 — Configuration, environment, and secrets management

**Stack:** Node.js 24 + TypeScript — Express + tRPC server, scripts, agent / cron runners  
**Evidence:** `.env` files, `process.env` usage, the typed env loader on `AppContext`, secrets-manager integration

## Intent

Ensure all Node.js code loads configuration safely, separates secrets from code, and fails fast when required values are missing.

## Rules

1. **Environment variables are the interface.** All deployment-specific values (database URLs, API keys, feature flags, external service endpoints) come from environment variables. Never hard-code these in source files.
2. **Validation at startup.** Use a Zod schema (or equivalent) to validate required environment variables at process start. Fail immediately with a clear error message listing missing/invalid keys.
3. **Typed env loader.** A single typed env loader module (e.g. `src/server/_core/env.ts`) reads and validates `process.env`. All other modules consume it via `AppContext` (8FA-ARCH-04) — they MUST NOT read `process.env` directly.
4. **Secrets via the platform's secrets manager in production.** Prefer the deployment platform's secrets manager (AWS Secrets Manager, GCP Secret Manager, Vault, Doppler, etc.) over plain `.env` files in production. The env loader is allowed to resolve secret references at boot; downstream code still consumes the typed object.
5. **`.env` for local development only.** Use `dotenv` for local development. Commit `.env.example` with all required keys (no values) as documentation. Never commit `.env`.
6. **No secrets in logs, errors, or client responses.** Config values marked as secrets must not appear in error messages, stack traces, or log output.
7. **Feature flags.** Toggle features via the typed env / `FeatureFlagService` per 8FA-DEPLOY-01. Do not use code comments or build-time constants for feature gating in production.
8. **Per-tenant config isolation.** Per-tenant configuration (LLM cost caps, integration credentials, plan-tier flags) belongs in the database (and is loaded into `AppContext` per request), not in `process.env`. Env vars hold the global / per-environment defaults only.

## Design guardrails

1. **Single Responsibility (S):** One config module owns environment loading and validation. No other module reads `process.env`.
2. **Dependency Inversion (D):** Application code depends on the typed config interface, not on raw environment variable names.
3. **Open/Closed (O):** Adding a new config value requires adding it to the schema and `.env.example`, not modifying consumers.

## Verification

- A single typed env loader module validates and exports typed configuration; it is consumed via `AppContext` everywhere else.
- No `process.env` reads outside that module (enforceable as a Semgrep rule).
- `.env.example` is committed and documents all required keys.
- `.env` is in `.gitignore`.
- Startup fails with clear errors when required config is missing.
- Per-tenant config lives in the database, not in env vars.

## Companions

- **8FA-ARCH-04** — composition root (where `AppContext` is built and the env loader is consumed).
- **8FA-NODE-01** — module structure (where the env loader lives).
- **8FA-SEC-08** — secrets management and environment handling.
- **8FA-SEC-04** — PII and secrets in logs.
- **8FA-DEPLOY-01** — feature flags (env-based vs DB-backed).
- **8FA-INTEGRATIONS-01** — per-tenant integration credential storage.
