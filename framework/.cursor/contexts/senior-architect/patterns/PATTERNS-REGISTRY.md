# Patterns registry (8figure)

> **Owner:** Architect · **Governed by:** `8fa-senior-architect/skills/pattern-selection/SKILL.md`
> **Related:** `PATTERN-LOOKUP.md` (situation → shortlist), `../standards/STANDARDS-REGISTRY.md` (8FA-* rules)
>
> This registry indexes all recognized architectural patterns. **Stack-specific patterns that are already encoded as `8FA-*` shards are cross-linked here — they are NOT duplicated as separate PATTERN-* IDs.** New general patterns become `PATTERN-*` IDs here and feed into a new shard via the Standards Process Engineer's `author-rule` skill when the Architect decides to mechanize them.

---

## How to read this registry

| Column | Meaning |
|--------|---------|
| **ID** | Stable identifier. `8FA-ARCH-NN` for patterns already encoded as shards; `PATTERN-{NAME}` for patterns not yet a shard. |
| **Layer** | `general` (stack-agnostic) or `stack-specific` (8figure stack). |
| **Shard path** | Path to the shard or pattern file. |
| **Maps to 8FA-*** | Cross-link if this pattern is already encoded as an 8FA-* shard. |
| **Status** | `active` — usable now; `aspirational` — pattern file exists but no mechanical enforcement yet; `proposed` — added to queue, not yet authored. |

---

## Stack-specific patterns (cross-links to existing 8FA-* shards)

These patterns ARE the framework's current architecture. They are listed here so the Architect can reference them by pattern ID during Phase 4.4.

| ID | Name | Layer | Shard path | Status |
|----|------|-------|-----------|--------|
| 8FA-ARCH-01 | Vertical-slice modular monolith | stack-specific | `standards/8FA-ARCH-01-*.md` | active |
| 8FA-ARCH-02 | Ports & adapters | stack-specific | `standards/8FA-ARCH-02-*.md` | active |
| 8FA-ARCH-03 | File-size ceilings + suffix grammar | stack-specific | `standards/8FA-ARCH-03-*.md` | active |
| 8FA-ARCH-04 | Composition root wiring | stack-specific | `standards/8FA-ARCH-04-*.md` | active |
| 8FA-TRPC-01 | tRPC contract-first API | stack-specific | `standards/8FA-TRPC-01-*.md` | active |
| 8FA-DRIZZLE-01 | Drizzle repo-per-aggregate | stack-specific | `standards/8FA-DRIZZLE-01-*.md` | active |
| 8FA-FE-04 | TanStack Query data layer | stack-specific | `standards/8FA-FE-04-*.md` | active |
| 8FA-DEPLOY-01 | Feature-flags + expand-contract | stack-specific | `standards/8FA-DEPLOY-01-*.md` | active |
| 8FA-LLM-01 | LLM gateway (single entry point) | stack-specific | `standards/8FA-LLM-01-*.md` | active |
| 8FA-INTEGRATIONS-01 | Adapter + idempotency-key + retry | stack-specific | `standards/8FA-INTEGRATIONS-01-*.md` | active |

---

## General patterns (stack-agnostic)

Authored on demand by the Standards Process Engineer when a project first requires them. **Only patterns referenced by at least one completed Phase 4.4 analysis must exist in full; the rest are `proposed`.**

| ID | Name | Layer | Shard path | Maps to 8FA-* | Status |
|----|------|-------|-----------|---------------|--------|
| PATTERN-OUTBOX | Transactional outbox | general | `patterns/general/PATTERN-OUTBOX.md` | 8FA-INTEGRATIONS-01 (companion) | proposed |
| PATTERN-IDEMPOTENCY-KEY | Idempotency key | general | `patterns/general/PATTERN-IDEMPOTENCY-KEY.md` | 8FA-INTEGRATIONS-01 (companion) | proposed |
| PATTERN-STRANGLER-FIG | Strangler fig | general | `patterns/general/PATTERN-STRANGLER-FIG.md` | 8FA-DEPLOY-01 (companion) | proposed |
| PATTERN-ANTI-CORRUPTION-LAYER | Anti-corruption layer | general | `patterns/general/PATTERN-ACL.md` | 8FA-ARCH-02 (companion) | proposed |
| PATTERN-BFF | Backend for frontend | general | `patterns/general/PATTERN-BFF.md` | 8FA-ARCH-02 (companion) | proposed |
| PATTERN-CIRCUIT-BREAKER | Circuit breaker | general | `patterns/general/PATTERN-CIRCUIT-BREAKER.md` | 8FA-INTEGRATIONS-01 (companion) | proposed |
| PATTERN-CQRS | CQRS (read model only) | general | `patterns/general/PATTERN-CQRS.md` | 8FA-DATA-04 (companion) | proposed |
| PATTERN-EVENT-SOURCING | Event sourcing | general | `patterns/general/PATTERN-EVENT-SOURCING.md` | — | proposed |
| PATTERN-SAGA | Saga (orchestration/choreography) | general | `patterns/general/PATTERN-SAGA.md` | 8FA-INTEGRATIONS-01 (companion) | proposed |
| PATTERN-PUB-SUB | Publish-subscribe | general | `patterns/general/PATTERN-PUB-SUB.md` | — | proposed |
| PATTERN-PIPES-AND-FILTERS | Pipes and filters (batch/pipeline) | general | `patterns/general/PATTERN-PIPES-AND-FILTERS.md` | 8FA-NODE-06 (companion) | proposed |
| PATTERN-CACHE-ASIDE | Cache aside | general | `patterns/general/PATTERN-CACHE-ASIDE.md` | 8FA-DATA-04 (companion) | proposed |
| PATTERN-RETRY-WITH-BACKOFF | Retry with exponential backoff | general | `patterns/general/PATTERN-RETRY-WITH-BACKOFF.md` | 8FA-INTEGRATIONS-01 (companion) | proposed |
| PATTERN-CELL-BASED | Cell-based architecture | general | `patterns/general/PATTERN-CELL-BASED.md` | — | proposed |

---

## How new patterns are added

1. Architect identifies a gap during Phase 4.4 or a sprint-close architect review.
2. Architect adds a row here with `status: proposed` and notes the project slug that triggered it.
3. Architect adds a row to `../8fa-senior-standards-process-engineer/standards-gap-queue.md` with source `pattern adoption from Phase 4.4`.
4. Standards Process Engineer runs `author-rule` to create the shard. Sets `status: aspirational` when the file is written without mechanical enforcement yet; `active` when Semgrep/grep rules are live.
5. The pattern shard format mirrors the existing `8FA-ARCH-*` shards: motivating problem, structure, contract, anti-patterns, when NOT to use, composition rules, enforcement rules.
