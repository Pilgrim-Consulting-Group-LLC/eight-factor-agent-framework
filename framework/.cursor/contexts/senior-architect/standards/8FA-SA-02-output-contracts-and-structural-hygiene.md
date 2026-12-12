# 8FA-SA-02 — Output contracts and structural hygiene

**Applies to:** all persona outputs (completion reports, verification evidence, unit-of-work files), framework path references, and standards-gap tracking across the `.cursor` process.

## Intent

This standard addresses three structural weaknesses identified through SOLID analysis of the framework:

1. **Output contract drift (LSP)** — persona outputs are prose templates without enforced field contracts, so downstream consumers cannot reliably depend on the shape of what they receive.
2. **Hardcoded path coupling (DIP)** — context files use long relative path strings as coupling points; a directory move breaks many files silently.
3. **Feedback queue fragmentation** — pre-flight gaps and post-delivery gaps flow into separate informal channels with no shared resolution queue.

---

## Concern A — Output contract integrity (LSP)

A filled template is a "subtype" of the template contract. If mandatory fields are absent or silently skipped, downstream personas cannot do their job. This is an LSP violation: the subtype does not honour the base type's guarantees.

### Mandatory fields — Completion report

Every completion report must include meaningful content (not just the heading) for each of these fields:

| # | Field | What it must contain |
|---|-------|---------------------|
| 1 | **What changed** | Paths/modules touched and user-facing or API-facing behavior change |
| 2 | **Verification — commands run** | Exact commands executed (lint, test, build) with abbreviated output or "clean" confirmation |
| 3 | **Standards applied — IDs** | List of 8FA-* IDs actually applied during implementation |
| 4 | **Risks / follow-ups** | Known risks, deferred work, or tech debt introduced; "none" is acceptable if justified |
| 5 | **Handoff — next owner** | The persona or role that owns the next action (QA, Security, PM, none) |

### Mandatory fields — Verification evidence block

Every verification evidence block must include meaningful content for each of these fields:

| # | Field | What it must contain |
|---|-------|---------------------|
| 1 | **Per-AC evidence row** | One row per acceptance criterion with evidence (command output, URL, screenshot reference) |
| 2 | **Commands listed** | Exact commands run, not just "tests passed" |
| 3 | **CI vs local distinguished** | Whether evidence comes from CI pipeline or local execution; both are valid but must be labeled |
| 4 | **Gaps declared** | Any acceptance criteria not yet verified, with reason and follow-up plan |

### Reviewer action on missing fields

When a reviewer (QA, Architect, Security, PM) receives a completion report or verification evidence block with missing mandatory fields:

1. **Do not silently skip** the missing information
2. **Return to sender** with a specific finding: cite this standard (8FA-SA-02 §A), name the missing field(s), and request completion
3. **Do not approve** the artifact until all mandatory fields are present or explicitly marked N/A with justification

### LSP compliance check

At review time, use this table to verify contract compliance:

| # | Field | Present? (Y / N / N/A) | Notes |
|---|-------|------------------------|-------|
| 1 | What changed | | |
| 2 | Commands run | | |
| 3 | 8FA-* IDs applied | | |
| 4 | Risks / follow-ups | | |
| 5 | Next owner | | |
| 6 | Per-AC evidence rows | | |
| 7 | CI vs local labeled | | |
| 8 | Gaps declared | | |

**Pass criteria:** All fields Y or N/A with justification. Any bare N is a return-to-sender finding.

### 8figure example — Filled completion report

```markdown
## Completion report — Add agency-scoped cache invalidation to ReportSummaryService

### What changed
- `src/server/reports/services/report-summary.service.ts` — added `invalidateCache(agencyId)` method
- `src/server/reports/router.ts` — `updateReport` mutation now calls `invalidateCache` after the Drizzle write

### Verification — commands run
- `pnpm test src/server/reports` — 18 tests, 18 passed (Vitest)
- `pnpm typecheck` — 0 errors
- `pnpm lint src/server/reports src/client/reports` — clean

### Standards applied — IDs
8FA-TRPC-01 (mutation shape + Zod input/output), 8FA-DRIZZLE-01 (repo write), 8FA-SEC-02 (agency-scoped key purge), 8FA-NODE-03 (error handling in cache helper), 8FA-OBS-01 (correlation ID on cache log)

### Risks / follow-ups
- Cache warming after bulk invalidation is not yet implemented — tracked as tech debt for next sprint.

### Handoff — next owner
QA — verify cache invalidation behavior in staging with representative data.
```

### 8figure example — Verification evidence block

```markdown
## Verification evidence — Add agency-scoped cache invalidation

| AC | Evidence | Pass? |
|----|----------|-------|
| Cache is invalidated when a report is updated | `vitest reports/services/report-summary.service.test.ts > invalidates on update` — asserts cache miss after write | Yes |
| Cache invalidation is scoped to the affected agency | `vitest > does not invalidate other agency` — asserts cache hit for unrelated agencyId | Yes |
| No cross-tenant cache leakage | Manual test: updated agency `acme`, verified agency `globex` cache untouched via Redis CLI | Yes |

### Commands listed
- `pnpm test src/server/reports` — 18 tests, 18 passed

### CI vs local
Local execution. CI pipeline does not yet run Redis-dependent integration tests (gap noted below).

### Gaps declared
- CI does not run Redis-dependent tests. Tracked in standards gap queue for 8FA-QS-02 expansion.
```

---

## Concern B — Path coupling (DIP)

Context files that reference templates, standards, or other framework artifacts via counted relative paths (e.g. `../../../../prompts/templates/...`) create a concrete dependency on directory structure. This is a DIP violation: the consuming file depends on the physical path, not an abstraction.

### Canonical path alias table

The following symbolic names map to real paths relative to the `.cursor/` root. This table is the single source of truth.

| Alias | Resolves to | Example use |
|-------|-------------|-------------|
| `{TEMPLATE_ROOT}` | `prompts/templates/` | `{TEMPLATE_ROOT}/completion-report.template.md` |
| `{STANDARDS_ROOT}` | `contexts/8fa-senior-architect/standards/` | `{STANDARDS_ROOT}/8FA-TRPC-01-trpc-procedures-and-routers.md` |
| `{CONTEXTS_ROOT}` | `contexts/` | `{CONTEXTS_ROOT}/8fa-senior-pm/CONTEXT.md` |
| `{DOCS_ROOT}` | `../docs/` (repo-relative) | `{DOCS_ROOT}/framework/PR-CHECKLIST.md` |

### Rules

1. **New files:** Context files and skills created after this standard is active MUST reference templates and standards via their symbolic name in prose (e.g. "see `{TEMPLATE_ROOT}/completion-report.template.md`"), not a relative path counted from their own location.
2. **Working links:** Where a tool requires a functioning relative link (e.g. Markdown link targets that an IDE resolves), the symbolic name may appear in prose alongside the working link. The symbolic name serves as the stable reference; the relative link serves the tooling.
3. **Existing files:** Relative paths in files written before this standard are grandfathered. They should be updated to use symbolic references when the file is next materially edited.
4. **Registry anchor:** The path alias table above is authoritative. If a directory is renamed or moved, update this table and the aliases resolve correctly for all consumers.

### Alias usage example — Before and after

**Before** (relative path from a skill file deep in the tree):

```markdown
Use the completion report template at `../../../../prompts/templates/completion-report.template.md`
to structure your output. Refer to the standards registry at
`../../standards/STANDARDS-REGISTRY.md` for applicable 8FA-* IDs.
```

**After** (symbolic reference):

```markdown
Use the completion report template at `{TEMPLATE_ROOT}/completion-report.template.md`
to structure your output. Refer to the standards registry at
`{STANDARDS_ROOT}/STANDARDS-REGISTRY.md` for applicable 8FA-* IDs.
```

The symbolic version survives directory restructuring. If the skill file moves, no update is needed. If the templates directory moves, only the alias table in this standard needs updating.

---

## Concern C — Feedback queue hygiene

Pre-flight standards gaps (flagged by Architect at Validate) and post-delivery gaps (recorded in completion reports under `## Standards feedback`) currently flow into two separate informal channels with no shared resolution queue. Gaps can be acknowledged but never actioned.

### Canonical standards gap queue

A single queue file lives at:
`{CONTEXTS_ROOT}/8fa-senior-standards-process-engineer/standards-gap-queue.md`

### Queue entry schema

Each entry in the gap queue must record:

| Field | Description |
|-------|-------------|
| **Date** | When the gap was identified (ISO date) |
| **Source** | `pre-flight` (Architect Validate phase) or `completion-report` (post-delivery) |
| **Unit / PR** | Originating unit-of-work ID, PR number, or brief reference |
| **Gap description** | What standard is missing, unclear, or insufficient |
| **Proposed action** | Suggested resolution (new shard, expand existing shard, clarify rule, defer) |
| **Status** | `open` / `in-progress` / `resolved` / `deferred` |

### Filing rules

1. **Architect (pre-flight):** When the Validate checklist surfaces a standards gap, the Architect must append an entry to the gap queue in addition to noting it in the brief's `## Pre-flight standards gaps` section.
2. **Any persona (completion report):** When filing a completion report with content under `## Standards feedback`, the author must also append a corresponding entry to the gap queue.
3. **Standards Process Engineer:** Works from this queue as their primary input. Reviews open entries, proposes standard changes or clarifications, and updates status.

### Queue lifecycle

- New entries start as `open`
- The Standards Process Engineer moves entries to `in-progress` when actively working on a resolution
- Resolved entries are marked `resolved` with a note citing the resulting standard change or decision
- Entries that are valid but not actionable now are marked `deferred` with a rationale

### Gap queue worked example

A pre-flight gap flows through the queue:

1. **Architect runs Validate** on a unit that adds Redis-dependent cache tests. The Validate checklist identifies that 8FA-QS-02 does not cover Redis-dependent test infrastructure in CI.

2. **Architect appends to gap queue:**

```markdown
| 2026-03-24 | pre-flight | unit-cache-invalidation | 8FA-QS-02 does not address Redis-dependent integration tests in CI — no guidance on when to require Redis in the test environment vs mock | Expand 8FA-QS-02 with a Redis test infrastructure section | open |
```

3. **Standards Process Engineer picks up the entry**, moves status to `in-progress`, drafts the 8FA-QS-02 expansion, and after review moves status to `resolved` with a note: "Resolved in 8FA-QS-02 v1.1 — added Redis test infrastructure guidance."

---

## Companions

- **8FA-SA-01** — Simplicity audit; guards against over-architecture that creates unnecessary output contracts or process artifacts
- **8FA-SOLID-01** — SOLID principles; this standard operationalizes LSP (Concern A) and DIP (Concern B) for framework artifacts
- **Completion report template** — `{TEMPLATE_ROOT}/completion-report.template.md`; the base contract for Concern A
- **ORCHESTRATION.md** — defines the phase sequence where these contracts and queues are exercised
