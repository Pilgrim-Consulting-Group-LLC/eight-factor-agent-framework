# SA-02 — Output contracts and structural hygiene

**Applies to:** all persona outputs (completion reports, verification evidence, work-unit files), framework path references, and standards-gap tracking across the framework.
**Enforcement:** `peer-review` (Architect, QA, PM at handoff) + `automated:schema-lint` for the agnostic core's [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md) JSON front matter (when wired) + `automated:linkcheck` for path references.
**Tier alignment:** required across all tiers; the formal feedback-queue (Concern C) is `tier: standard` and above.

## Intent

This shard addresses three structural weaknesses identified through SOLID analysis of multi-persona AI engineering frameworks:

1. **Output contract drift (LSP)** — persona outputs are prose templates without enforced field contracts, so downstream consumers cannot reliably depend on the shape of what they receive.
2. **Hardcoded path coupling (DIP)** — context files use long relative path strings as coupling points; a directory move silently breaks many files.
3. **Feedback queue fragmentation** — pre-flight gaps (Architect Validate phase) and post-delivery gaps (Engineer Completion Report) flow into separate informal channels with no shared resolution queue.

---

## Concern A — Output contract integrity (LSP)

A filled template is a "subtype" of the template contract. If mandatory fields are absent or silently skipped, downstream personas cannot do their job. This is an **LSP violation**: the subtype does not honour the base type's guarantees.

### Mandatory fields — Completion Report

The agnostic core's [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md) defines the canonical shape. Every Completion Report MUST include meaningful content (not just the heading) for each of:

| # | Field | What it must contain |
|---|-------|----------------------|
| 1 | **Front matter** (`wu_id`, `engineer_id`, `verifier_command`, `acceptance_ids[]` evidence) | Machine-readable; matches the originating WU §0 |
| 2 | **What changed** | Paths / modules touched and user-facing or API-facing behavior change |
| 3 | **Verification — commands run** | Exact commands executed (lint, type, test, build, `verifier_command`) with output or "clean" confirmation |
| 4 | **Standards applied — IDs** | List of standard IDs actually applied during implementation (per the WU's `standards_ids[]`) |
| 5 | **Risks / follow-ups** | Known risks, deferred work, or tech debt; "none" is acceptable if justified |
| 6 | **Handoff — next owner** | The persona or role that owns the next action (QA, Security, PM, none) |

### Mandatory fields — Verification evidence rows

Every per-AC evidence row MUST include:

| # | Field | What it must contain |
|---|-------|----------------------|
| 1 | **Acceptance ID** (e.g. `AC-1`) | Matches the WU §8 / front matter `acceptance_ids[]` |
| 2 | **Evidence reference** | Command output path / test name / browser flow note / URL (per [`qa-baseline/QS-01`](../../qa-baseline/standards/QS-01-verification-evidence-and-acceptance-coverage.md)) |
| 3 | **Pass / Fail / Partial** | Explicit verdict |
| 4 | **CI vs local distinguished** | Whether evidence comes from CI or local run; both are valid but must be labeled |
| 5 | **Gap declared** (if not pass) | Reason and follow-up plan |

### Reviewer action on missing fields

When a reviewer (QA, Architect, Security, PM) receives a Completion Report or verification evidence block with missing mandatory fields:

1. **Do not silently skip** the missing information.
2. **Return to sender** with a specific finding: cite this standard (**SA-02 §A**), name the missing field(s), and request completion.
3. **Do not approve** the artifact until all mandatory fields are present OR explicitly marked `N/A` with justification.

### LSP compliance check

At review time, use this checklist to verify contract compliance:

| # | Field | Present? (Y / N / N/A) | Notes |
|---|-------|------------------------|-------|
| 1 | Front matter matches WU §0 | | |
| 2 | What changed | | |
| 3 | Commands run | | |
| 4 | Standards IDs applied | | |
| 5 | Risks / follow-ups | | |
| 6 | Next owner | | |
| 7 | Per-AC evidence rows | | |
| 8 | CI vs local labeled | | |
| 9 | Gaps declared | | |

**Pass criteria:** all fields `Y` or `N/A` with justification. Any bare `N` is a return-to-sender finding.

---

## Concern B — Path coupling (DIP)

Context files that reference templates, standards, or other framework artifacts via counted relative paths (e.g. `../../../../prompts/templates/...`) create a concrete dependency on directory structure. **DIP violation**: the consuming file depends on the physical path, not on an abstraction.

### Canonical path alias table

The following symbolic names map to real paths relative to the project's `.cursor/` root. The project layer maintains this table as the single source of truth.

| Alias | Resolves to | Example use |
|-------|-------------|-------------|
| `{TEMPLATES_ROOT}` | `contexts/pm-framework-core/templates/` (agnostic core) **or** project layer's templates root | `{TEMPLATES_ROOT}/completion-report.md` |
| `{STANDARDS_ROOT}` | `contexts/{persona}/standards/` (or per project's chosen standards location) | `{STANDARDS_ROOT}/<STD-ID>-*.md` |
| `{CONTEXTS_ROOT}` | `contexts/` | `{CONTEXTS_ROOT}/{persona}/CONTEXT.md` |
| `{HANDOFFS_ROOT}` | `contexts/pm-framework-core/handoff-protocols/` | `{HANDOFFS_ROOT}/ENGINEER-IMPLEMENTATION-PROMPT.md` |
| `{STACK_PACKS_ROOT}` | `stack-packs/` | `{STACK_PACKS_ROOT}/{pack-id}/STANDARDS-REGISTRY.md` |
| `{DOCS_ROOT}` | `../docs/` (repo-relative) | `{DOCS_ROOT}/projects/{slug}/project-register.json` |

### Rules

1. **New files:** Context files and skills created after this standard is active MUST reference templates and standards via their **symbolic name in prose** (e.g. "see `{TEMPLATES_ROOT}/completion-report.md`"), not a relative path counted from their own location.
2. **Working links:** Where a tool requires a functioning relative link (e.g. Markdown link targets that an IDE resolves), the symbolic name may appear in prose **alongside** the working link. The symbolic name serves as the stable reference; the relative link serves the tooling.
3. **Existing files:** Relative paths in files written before this standard are **grandfathered**. They should be updated to use symbolic references when the file is next materially edited.
4. **Registry anchor:** the path alias table above is authoritative. If a directory is renamed or moved, update this table and all symbolic references resolve correctly for consumers.

### Alias usage example — Before and after

**Before** (relative path from a skill file deep in the tree):

```markdown
Use the completion report template at `../../../../prompts/templates/completion-report.template.md`
to structure your output. Refer to the standards registry at
`../../standards/STANDARDS-REGISTRY.md` for applicable IDs.
```

**After** (symbolic reference):

```markdown
Use the completion report template at `{TEMPLATES_ROOT}/completion-report.md`
to structure your output. Refer to the standards registry at
`{STANDARDS_ROOT}/STANDARDS-REGISTRY.md` for applicable IDs.
```

The symbolic version survives directory restructuring. If the skill file moves, no update is needed. If the templates directory moves, only the alias table needs updating.

---

## Concern C — Feedback queue hygiene

Pre-flight standards gaps (flagged by Architect at Validate) and post-delivery gaps (recorded in Completion Reports under `## Standards feedback`) flow into separate informal channels by default, with no shared resolution queue. Gaps get acknowledged but never actioned.

### Canonical standards gap queue

A single queue file lives in the project layer at:

```
{CONTEXTS_ROOT}/{standards-persona}/standards-gap-queue.md
```

(For projects that don't yet have a dedicated standards persona, the agnostic [`standards-core`](../../../contexts/standards-core/CONTEXT.md) defines where this queue belongs in the standards-process owner's context.)

### Queue entry schema

Each entry in the gap queue must record:

| Field | Description |
|-------|-------------|
| **Date** | When the gap was identified (ISO date) |
| **Source** | `pre-flight` (Architect Validate phase) or `completion-report` (post-delivery) |
| **Unit / PR** | Originating WU ID, PR number, or brief reference |
| **Gap description** | What standard is missing, unclear, or insufficient |
| **Proposed action** | Suggested resolution (new shard, expand existing shard, clarify rule, defer) |
| **Status** | `open` / `in-progress` / `resolved` / `deferred` |

### Filing rules

1. **Architect (pre-flight):** when the Validate checklist surfaces a standards gap, the Architect MUST append an entry to the gap queue in addition to noting it in the brief's `## Pre-flight standards gaps` section.
2. **Any persona (Completion Report):** when filing a Completion Report with content under `## Standards feedback`, the author MUST also append a corresponding entry to the gap queue.
3. **Standards Process Engineer:** works from this queue as their **primary input**. Reviews open entries, proposes standard changes or clarifications, updates status.

### Queue lifecycle

- New entries start as `open`.
- The Standards Process Engineer moves entries to `in-progress` when actively working on a resolution.
- Resolved entries are marked `resolved` with a note citing the resulting standard change or decision.
- Entries that are valid but not actionable now are marked `deferred` with a rationale.

### Worked example

A pre-flight gap flows through the queue:

1. **Architect runs Validate** on a WU that adds Redis-dependent integration tests. The Validate checklist identifies that `qa-baseline/QS-02` does not address Redis-dependent test infrastructure in CI.
2. **Architect appends to gap queue:**

```markdown
| 2026-04-22 | pre-flight | wu-cache-invalidation | QS-02 does not address Redis-dependent integration tests in CI — no guidance on when to require Redis in the test environment vs mock | Expand QS-02 with a Redis test infrastructure section | open |
```

3. **Standards Process Engineer picks up the entry**, moves status to `in-progress`, drafts the QS-02 expansion, and after review moves status to `resolved` with a note: `"Resolved in qa-baseline v1.1 — added Redis test infrastructure guidance."`

---

## Companions

- **[SA-01](SA-01-simplicity-audit.md)** — Simplicity audit; guards against over-architecture that creates unnecessary output contracts or process artifacts in the first place.
- **`solid-cross-stack/SOLID-01`** — this standard operationalizes LSP (Concern A) and DIP (Concern B) for framework artifacts.
- Agnostic [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md) — the base contract for Concern A.
- Agnostic [`work-unit.md`](../../../contexts/pm-framework-core/templates/work-unit.md) §0 / §13.1 — the front-matter schema that the Completion Report mirrors.
