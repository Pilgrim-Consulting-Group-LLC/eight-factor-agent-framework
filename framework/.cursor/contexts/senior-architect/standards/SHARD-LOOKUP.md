# Shard recommendation lookup (by change category)

**Purpose:** Mechanical first pass for shard selection at Validate. Start here, then adjust for specifics. This table does not replace Architect judgment — it provides the minimum recommended starting set.

See [`STANDARDS-REGISTRY.md`](./STANDARDS-REGISTRY.md) for full shard descriptions and the Stack filter for path-based selection.

## Lookup table

| Change category | Minimum recommended shards |
|-----------------|---------------------------|
| New tRPC procedure / endpoint | 8FA-TRPC-01, 8FA-ARCH-01, 8FA-ARCH-03, 8FA-NODE-03, 8FA-SEC-01, 8FA-SEC-05, 8FA-SEC-09, 8FA-QS-01, 8FA-TEST-01 |
| New tRPC mutation that calls an external API or allocates external state | 8FA-TRPC-01, 8FA-INTEGRATIONS-01, 8FA-NODE-03, 8FA-NODE-06, 8FA-SEC-05, 8FA-SEC-09, 8FA-QS-01, 8FA-TEST-01 |
| New integration / provider / OAuth / credential change | 8FA-INTEGRATIONS-01, 8FA-ARCH-02, 8FA-NODE-06, 8FA-SEC-04, 8FA-SEC-05, 8FA-SEC-08, 8FA-OBS-01, 8FA-QS-01 |
| New webhook handler (inbound from partner) | 8FA-INTEGRATIONS-01, 8FA-ARCH-02, 8FA-SEC-05, 8FA-SEC-09, 8FA-SEC-10, 8FA-NODE-03, 8FA-OBS-01, 8FA-QS-01 |
| New / modified LLM call site, prompt edit, agent, or signal that uses a model | 8FA-LLM-01, 8FA-AI-01, 8FA-ARCH-02, 8FA-NODE-03, 8FA-NODE-06, 8FA-SEC-02, 8FA-SEC-04, 8FA-INTEGRATIONS-01, 8FA-QS-01 |
| New service / use case | 8FA-ARCH-01, 8FA-ARCH-04, 8FA-SOLID-01, 8FA-NODE-03, 8FA-NODE-05, 8FA-SEC-02, 8FA-QS-01 |
| New repository (Drizzle) | 8FA-DRIZZLE-01, 8FA-ARCH-01, 8FA-DATA-02, 8FA-DATA-04, 8FA-DATA-07, 8FA-SEC-02, 8FA-SEC-04, 8FA-QS-02 |
| New port / new "thing of a kind" | 8FA-ARCH-02, 8FA-ARCH-03, 8FA-ARCH-04, 8FA-SOLID-01 |
| New adapter against existing port | 8FA-ARCH-02, 8FA-ARCH-03, 8FA-NODE-06, 8FA-SEC-05, 8FA-SEC-06, 8FA-NODE-05 |
| New module / vertical slice | 8FA-ARCH-01, 8FA-ARCH-02, 8FA-ARCH-03, 8FA-ARCH-04, 8FA-NODE-01, 8FA-DRIZZLE-01, 8FA-TRPC-01, 8FA-SOLID-01 |
| Schema migration (MySQL via Drizzle) | 8FA-DRIZZLE-01, 8FA-DATA-01, 8FA-DATA-02, 8FA-DATA-04, 8FA-DATA-07, 8FA-SEC-02, 8FA-SEC-04, 8FA-QS-02 |
| Auth / session change | 8FA-SEC-01, 8FA-SEC-02, 8FA-SEC-03, 8FA-SEC-07, 8FA-SEC-08, 8FA-TRPC-01, 8FA-QS-01 |
| New React component / page | 8FA-FE-01, 8FA-FE-02, 8FA-FE-03, 8FA-FE-06, 8FA-FE-07, 8FA-SEC-07, 8FA-QS-01 |
| Frontend API integration (tRPC + TanStack Query) | 8FA-FE-04, 8FA-FE-01, 8FA-FE-07, 8FA-TRPC-01, 8FA-TEST-01, 8FA-QS-01 |
| Frontend performance work | 8FA-FE-05, 8FA-FE-03, 8FA-FE-01, 8FA-QS-07 |
| Background job / agent / signal | 8FA-ARCH-02, 8FA-INTEGRATIONS-01, 8FA-NODE-06, 8FA-NODE-03, 8FA-SEC-02, 8FA-OBS-01, 8FA-QS-01 |
| New dependency | 8FA-SEC-06, 8FA-NODE-07, 8FA-SEC-01, 8FA-QS-01 |
| Refactor-only (no new behavior) | 8FA-ARCH-01, 8FA-ARCH-03, 8FA-SOLID-01, 8FA-SA-01, 8FA-QS-01 |
| Cross-stack (FE + BE) | 8FA-ARCH-01, 8FA-FE-01, 8FA-NODE-01, 8FA-TRPC-01, 8FA-FE-04, 8FA-QS-01, 8FA-QS-02, 8FA-SEC-01, 8FA-SEC-10, 8FA-SOLID-01, 8FA-TEST-01 |
| Data query / performance change | 8FA-DATA-04, 8FA-DRIZZLE-01, 8FA-DATA-01, 8FA-QS-07 |
| Configuration / env change | 8FA-NODE-04, 8FA-ARCH-04, 8FA-SEC-04, 8FA-SEC-08, 8FA-DEPLOY-01 |
| Framework / `.cursor` / process change | 8FA-SA-01, 8FA-SA-02, 8FA-QS-05, 8FA-AI-01 |

## ASP.NET Zero classic (`aspnet-core/`) change categories

| Change category | Minimum recommended shards |
|-----------------|---------------------------|
| New ASP.NET Zero feature (entity + AppService + migration + Angular slice) | 8FA-CS-01, 8FA-CS-03, 8FA-CS-04, 8FA-CS-06, 8FA-CS-07, 8FA-CS-12, 8FA-CS-13, 8FA-NG-01, 8FA-NG-04, 8FA-QS-01 |
| New AppService method | 8FA-CS-04, 8FA-CS-07, 8FA-CS-08, 8FA-CS-12, 8FA-CS-13 |
| New domain entity or aggregate | 8FA-CS-03, 8FA-CS-06, 8FA-CS-07, 8FA-CS-12, 8FA-SOLID-01 |
| New EF Core migration | 8FA-CS-06, 8FA-CS-03, 8FA-CS-02 |
| Auth / permission / tenant change | 8FA-CS-07, 8FA-SEC-01, 8FA-SEC-02, 8FA-CS-04, 8FA-CS-13 |
| New explicit controller (file upload, webhook, custom URL) | 8FA-CS-05, 8FA-CS-07, 8FA-CS-08, 8FA-SEC-05, 8FA-SEC-09 |
| Background job / Hangfire | 8FA-CS-09, 8FA-CS-08, 8FA-INTEGRATIONS-01, 8FA-OBS-01 |
| Cross-cutting change (UoW, caching, logging) | 8FA-CS-08, 8FA-CS-02, 8FA-OBS-01 |
| Localization / settings / feature flags | 8FA-CS-10, 8FA-CS-04, 8FA-CS-07 |
| AppService tests / domain tests | 8FA-CS-11, 8FA-CS-02, 8FA-QS-01, 8FA-QS-02 |
| Naming / conventions / refactor | 8FA-CS-12, 8FA-CS-13, 8FA-CS-02, 8FA-SA-01 |
| AI-generated .NET code review | 8FA-CS-13, 8FA-AI-01, 8FA-QS-05 |

## Usage

1. Identify the change category (or categories) that best match the unit.
2. Union the recommended shard sets if multiple categories apply.
3. Review the result — drop shards that clearly do not apply, add companions flagged by the [Known overlaps](./STANDARDS-REGISTRY.md#known-overlaps) table.
4. Record the final shard list in the brief or unit-of-work file.
