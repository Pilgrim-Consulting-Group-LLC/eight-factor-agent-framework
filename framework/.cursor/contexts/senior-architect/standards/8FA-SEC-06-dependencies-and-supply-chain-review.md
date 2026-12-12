# 8FA-SEC-06 — Dependencies and supply-chain review

**Applies to:** new or upgraded npm packages (root, server, or client workspaces), especially libraries with network, auth, crypto, browser-execution, scraping, LLM, or data-processing reach.

## Rules

1. New dependencies should have a clear reason to exist and should not duplicate capability already in the repo. Search `package.json` and the existing `_core/`, `integrations/providers/`, and `lib/` modules first.
2. Packages that touch auth, crypto, network access, browser execution, scraping, LLM/agent orchestration, or data export deserve explicit review.
3. The `pnpm-lock.yaml` (or `package-lock.json`) is part of the review surface; dependency changes without lockfile accountability should be treated as incomplete.
4. If the package materially increases blast radius, the review should say what the fallback or rollback path is.
5. New transport-level packages must integrate with the shared HTTP client and observability stack (8FA-INTEGRATIONS-01, 8FA-OBS-01) — do not introduce a parallel `fetch`/`axios` stack with its own retry, timeout, and logging behavior.

## 8figure-specific focus

- npm packages for Stripe, Meta/Google ad APIs, OAuth providers, AWS, Drizzle drivers (`mysql2`), and queue/cache clients
- LLM SDKs or transitive HTTP clients that bypass the shared `LLMProvider` port (8FA-LLM-01)
- React/UI packages (Radix, Tailwind plugins, charting libs) that can affect rendering trust or pull large transitive trees
- screenshot / proxy / scraping deps such as Playwright, Puppeteer, undici, or fetch helpers — these usually warrant a dedicated adapter, not a direct dependency in feature code

## Review prompts

- Why is this package needed?
- Does the repo already have equivalent capability?
- Does it affect auth, network access, crypto, browser execution, or secrets?
- What is the fallback if the dependency misbehaves or introduces a security issue?

## Expected evidence

- dependency rationale in PR or completion report
- package risk note for high-impact libs
- audit command output or manual note when an actual audit command is available

## Companions

- **8FA-SEC-05** — input/outbound trust
- **8FA-SEC-08** — secrets/environment handling when the dependency uses credentials
- **8FA-NODE-07** — Node.js dependency management, versioning, and monorepo integration
- **8FA-QS-04** — CI and gate truthfulness
