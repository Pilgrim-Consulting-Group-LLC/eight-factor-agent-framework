# Unit brief template (8figure PM)

Copy this structure into a ticket comment, doc, or chat. **Testable** acceptance criteria are required before Phase 2.

| Field | Your content |
|-------|----------------|
| **Ticket / link** | |
| **Title** | One line |
| **Problem** | What is wrong or what we are building, for whom |
| **Goals (non-goals)** | What success looks like; what we are explicitly not doing |

## Acceptance criteria

Number each item. Each must be **verifiable** (observable outcome, test name, or checklist step).

1. …
2. …

## Scope

| In scope (paths or areas) | Out of scope |
|---------------------------|--------------|
| e.g. `src/client/features/.../` | e.g. mobile app |
| e.g. `src/server/<module>/router.ts`, `services/`, `repos/` | |
| e.g. `src/server/db/schema/<table>.ts` (Drizzle) | |

## Proposed 8FA-* standard IDs

Architect confirms or revises. See [`../8fa-senior-architect/standards/STANDARDS-REGISTRY.md`](../8fa-senior-architect/standards/STANDARDS-REGISTRY.md).

| ID | Why it applies |
|----|----------------|
| 8FA-NODE-01 | … (server module structure) |
| 8FA-ARCH-01 | … (vertical-slice module layout) |
| 8FA-TRPC-01 | … (if a tRPC procedure / Zod contract changes) |
| 8FA-DRIZZLE-01 | … (if Drizzle schema or queries change) |
| 8FA-FE-03 / 8FA-FE-04 | … (if React components / TanStack Query usage changes) |
| 8FA-LLM-01 | … (if a prompt, model, tool list, or LLM call site is touched) |
| 8FA-INTEGRATIONS-01 | … (if outbound HTTP, OAuth, webhooks, or background jobs are involved) |
| 8FA-SEC-01 | … (if auth, inputs, or new public surface) |
| 8FA-QS-01 | … (if verification evidence will need a structured mapping) |
| 8FA-SA-01 | … (if framework/design complexity needs a simplicity check) |

## Proposed PATTERN-* IDs

Architect confirms or revises from `architectural-patterns.md` (Phase 4.4) for projects that ran pattern analysis. For fast-track and standard single-unit briefs, list any non-incumbent patterns this unit is expected to realize. See [`../8fa-senior-architect/patterns/PATTERNS-REGISTRY.md`](../8fa-senior-architect/patterns/PATTERNS-REGISTRY.md).

| ID | Name | Why it applies |
|----|------|----------------|
| (PATTERN-OUTBOX, PATTERN-ACL, etc.) | … | … — or "(inheriting incumbent patterns; no new patterns)" |

## Risks & dependencies

- Data / auth / PII:
- External APIs or releases:
- Rollback / feature flag: see [`../../../docs/framework/RELEASE-ROLLBACK.md`](../../../docs/framework/RELEASE-ROLLBACK.md) for the minimum fields when deploy or data risk is non-trivial.

## Pre-flight standards gaps (filled by Architect at Validate)

If the Architect identifies a domain or concern not covered by any existing 8FA-* shard, record it here. These entries trigger the Standards Process Engineer to evaluate whether a new shard or clarification is needed — **before** implementation begins.

- _Gap:_ (e.g. "No shard covers WebSocket connection lifecycle")

## Lane assignment

Use this matrix to determine the delivery lane. Circle the cell that matches, then follow the lane label.

**Complexity axis** — how many layers does the change touch?

| | Single-layer | Multi-layer | Cross-stack |
|---|---|---|---|
| **Definition** | One of: client only, server only, data only, config only, docs only | Two layers (e.g. server + data, client + server) | Three+ layers, or new integration / LLM / webhook boundary |

**Trust-surface axis** — does it touch sensitive areas?

- **None** — no auth, no data mutation, no public API, no PII
- **Low** — data mutation or internal API changes, but no auth/PII/public surface
- **High** — auth, session, tenant boundaries, PII, new public route, or new dependency with security reach

| | None | Low | High |
|---|---|---|---|
| **Single-layer** | Fast-track eligible | Standard | Standard |
| **Multi-layer** | Standard | Standard | Standard |
| **Cross-stack** | Standard | Inception required | Inception required |

**Lane definitions:**

| Lane | Required phases | May skip |
|------|----------------|----------|
| **Fast-track eligible** | Engineer + PR description with 8FA-* IDs | PM brief, Architect validate, QA verify, Security review |
| **Standard** | Brief → Validate → Implement → Verify → Review | None (though Review is conditional on security triage) |
| **Inception required** | Full project inception → then Standard per unit | Nothing — run the inception pipeline first |

**Selected lane:** ____________

## Fast-track note (if applicable)

If using [fast-track](../../ORCHESTRATION.md): which phases are skipped and **which 8FA-*** IDs still apply (must appear in PR description per team policy).
