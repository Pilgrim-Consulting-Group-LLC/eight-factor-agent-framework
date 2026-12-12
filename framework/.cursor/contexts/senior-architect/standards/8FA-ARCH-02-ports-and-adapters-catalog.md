# 8FA-ARCH-02 — Ports & adapters: the catalog of "things of a kind"

**Stack:** Node.js 24 + TypeScript 5.9 (`src/server/`)
**Source of truth:** `docs/plans/refactor/code-review.md` Part 3.2 — "The 'things of a kind' — port catalog to introduce" + Part 4 — "AI-Friendliness Checklist"
**Reference implementation:** `src/server/integrations/{types,registry,ingest}.ts` + `src/server/integrations/providers/fireflies.ts`

## Intent

Codify the canonical port + registry + adapter shape every "thing of a kind" in 8figure follows, and enumerate the ports the platform commits to building over the refactor. Once a port exists, **adding a new adapter is a one-file change** and the rest of the system never needs to know which adapter is in play. This is how the codebase becomes Cursor/Codex-friendly: the AI learns one pattern and applies it everywhere.

## Rules

1. **Canonical port shape.** A port lives in `<module>/ports.ts` (when consumed by a single module) or `<module>/<thing>.port.ts` (when consumed across modules). It is a TypeScript `interface` with crisp method docstrings, no implementation, no SDK imports. Target: ≤ 50 LOC per port file.
2. **Canonical registry shape.** Every port that has > 1 implementation gets a `<thing>.registry.ts` exporting:
   ```ts
   export class <Thing>Registry {
     static from(adapters: <Thing>[]): <Thing>Registry;
     register(adapter: <Thing>): void;
     get(slug: string): <Thing> | undefined;
     require(slug: string): <Thing>;        // throws if missing
     list(): <Thing>[];
   }
   ```
   Naming is uniform across registries — engineers and AI learn the API once.
3. **Canonical adapter shape.** A `<thing>.adapter.ts` (or `<thing>.provider.ts`, `<thing>.signal.ts`, `<thing>.channel.ts`, `<thing>.agent.ts` per the suffix family) follows:
   - Header doc (1–3 lines: what this adapter is, what port it implements).
   - Imports.
   - `meta` constants (`slug`, `displayName`, capability flags).
   - Class implementing the port interface.
   - Default export OR named export — pick one convention per port and document in the port's README.
   - Target: ≤ 300 LOC per adapter file (8FA-ARCH-03 ceiling applies).
4. **Catalog companion.** Every registry has a `*.catalog.ts` companion that enumerates all registered items with one-line descriptions (`slug`, `displayName`, what it does). The composition root populates the registry from the catalog. The catalog is what the AI reads to answer "what does this system support?"
5. **Ports the platform commits to.** The first refactor wave introduces these ports (one per row). Each is a separate phase in `docs/plans/refactor/code-review.md` Part 5.

   | Port | Adapters (initial) | Today's mess it replaces |
   |---|---|---|
   | `LLMProvider` | `ForgeProvider`, `AnthropicProvider`, `OpenAIProvider`, `MockProvider` | hardcoded body of `_core/llm.ts` |
   | `MetricProvider` | `Ga4Provider`, `GscProvider`, `ShopifyProvider`, `KlaviyoProvider`, `GoogleAdsProvider`, `MetaAdsProvider`, `CallRailProvider`, `AhrefsProvider` | `integrations.ts` (1,025 LOC) + per-platform fetches in `cronRefresh.ts` |
   | `OAuthProvider` | `GoogleOAuth`, `MetaOAuth`, `KlaviyoOAuth`, `ShopifyOAuth`, `SlackOAuth` | `*OAuth.ts` files with no shared interface |
   | `CredentialStore` *(chain)* | `VaultStore`, `LegacyClientIntegrationsStore`, `EnvStore`, `AgencyTokenStore` | `credentialResolver.ts`'s hand-coded `\|\|` cascade |
   | `NotificationChannel` | `SlackChannel`, `TeamsChannel`, `EmailChannel`, `InAppChannel` | scattered `postSlackMessage` / `sendEmail` / `createNotification` calls |
   | `Signal` | one file per signal in `modules/watchdog/signals/` | inline definitions in `churnScoring.ts` (1,812 LOC) |
   | `Agent` | one file per agent + `agents/registry.ts` | `agents/*.ts` + duplicated wiring in `crons.ts` |
   | `ScheduledJob` | each agent + each refresh job declares its own schedule via meta | hardcoded `cron.schedule(...)` calls in `crons.ts` |
   | `WebhookHandler` | one per inbound webhook (Shopify, Monday, call-recording providers, Slack interactive) | webhook routes scattered through `routers.ts` |
   | `Repository` *(per aggregate)* | `ClientRepo`, `AgencyRepo`, `WatchdogRepo`, `CampaignRepo`, `CallRecordingRepo`, … | the 95+ functions in `db.ts` |
   | `ReportPipeline` | `Ga4Pipeline`, `GscPipeline`, `KlaviyoPipeline`, `AdsPipeline`, `ShopifyPipeline` | already exists in `server/reports/pipeline-*.ts`; needs a formal interface |

6. **No new "thing of a kind" without a port.** If a PR introduces a second implementation of any concept (e.g. a second LLM client, a second analytics vendor, a second notification target), the PR MUST also introduce the port + registry — not another `if/else` branch in glue code. Architect waiver required to defer.
7. **Adapters never reference each other.** A `KlaviyoProvider` does not import a `Ga4Provider`. Cross-adapter behavior lives in the orchestrator (e.g. `MetricService.refreshAll(...)` iterates `metricRegistry.list()`).
8. **LSP discipline.** Every adapter MUST satisfy the port's behavioral contract — including timing, error shape, and side-effect promises documented in the port file (e.g. "every `MetricProvider.fetch` MUST return within 30s or throw `ProviderTimeoutError`"). Violations are caught in adapter contract tests.

## Design guardrails

1. **Adapters are thin wrappers around SDK calls.** Authorization, retry, caching, and observability live one layer up (in the service or in a generic decorator adapter). Keeping adapters thin keeps them swappable.
2. **Mock adapters are first-class.** Every port ships a `<port>.mock.ts` (under the module's `__tests__/` or alongside the port) so service / agent tests have a deterministic substitute. The mock is part of the port's API surface.
3. **Avoid two registries for the same kind.** If you find yourself building a parallel registry (e.g. a "v2" version), promote the port to support both shapes — don't fork.

## Verification

- New PRs that add an `if (slug === 'foo')` branch on an existing concept get questioned: "where's the port?"
- Every port file is ≤ 50 LOC.
- Every adapter file follows the same skeleton (header → imports → meta → class → export).
- Every registry has a paired `*.catalog.ts`.
- Every port has a paired mock used by ≥ 1 test.

## Owner persona

Senior Architect (port shape + new port introduction) + Senior Engineer (adapter implementation against the existing port).

## Companions

8FA-ARCH-01 (vertical-slice modular monolith), 8FA-ARCH-03 (file-size ceilings), 8FA-ARCH-04 (composition root), 8FA-SOLID-01 (OCP / DIP), 8FA-TRPC-01 (router → service).
