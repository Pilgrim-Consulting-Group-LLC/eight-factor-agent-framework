# Skill: Sprint-close architect review

> **Layer:** Agnostic
> **Purpose:** Post-sprint architectural drift and gap analysis. Runs AFTER [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) as an optional extension; produces a structured review and risk-register reconciliation that [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) reads mechanically at Step 2.

This skill answers the question sprint-reflection does not: *"Is the architectural shape of this project still what we said it was, and what did we discover this sprint that is not yet on paper anywhere?"* It spawns an Architect subagent for two independent perspectives (top-down drift / bottom-up gaps), synthesises findings through the Bias-for-Simplicity guard, gates on user approval, and persists everything in `sprint_architect_reviews[NN]` of the project register.

## Activation

- "sprint-close architect review" / "architect review after sprint"
- "post-sprint architect review" / "review sprint artifacts"
- Invoked explicitly by the user after sprint-reflection has filed `reassess-after-sprint-{NN}.md`
- **NOT triggered automatically by the state-based routing tree.** This skill is opt-in; the user must request it.

## Preconditions (hard gates — stop if not met)

1. `sprint-reflection` MUST have run first and `sprints[].reflection_file` MUST be populated for the closing sprint.
2. The sprint's completion reports, QA audit summary, and (if applicable) Security audit summary MUST exist.

If either precondition fails, surface the gap via plain text and route to `sprint-reflection`.

---

## Non-negotiables (Hard Rules)

1. **Sprint reflection is a precondition, not a sub-step.** Do not inline sprint-reflection. The reflection file must already exist before this skill begins.
2. **The Architect subagent is invoked exactly once per sprint close.** On failure, see the Failure modes table. On `revisions_requested` from the user, re-invoke with comments as additional context; cap at 3 loops.
3. **Bias-for-Simplicity guard applies to every finding.** Reject any recommendation that adds artifacts, abstractions, or layers without grounding in concrete evidence from the closing sprint's completion reports, QA audits, or security audits.
4. **Risk register changes are PM-owned.** Architect proposes; PM applies. Contested changes go to a clarification batch.
5. **JSON-first edit ordering.** Edit `project-register.json` first, validate, then mirror to MD. Never edit the MD register first.
6. **Risk-mitigation WUs are first-class next-sprint candidates.** Any risk recommended for mitigation in S-{NN+1} MUST produce a WU stub in `units-of-work/README.md` before `rolling-wave-decomposition` runs, so Step 2 of that skill picks it up.
7. **Every finding cites evidence.** Path / commit / line range / register version / amendment ID. Findings without proof are invalid and must be removed.
8. **No proceeding past the user gate without a response.** Step 5 uses `AskQuestion`; the skill halts until a response is received.

---

## Inputs

| # | Artifact | Path |
|---|----------|------|
| I1 | Sprint reflection (required precondition) | `docs/features/{slug}/sprints/reassess-after-sprint-{NN}.md` |
| I2 | Sprint plan | `docs/features/{slug}/sprints/sprint-{NN}-{slug}.md` |
| I3 | All WU files and completion reports that closed in S-{NN} | `docs/features/{slug}/units-of-work/{PREFIX}-NN-*.md` |
| I4 | QA audit summary | `docs/features/{slug}/QA-AUDIT-SUMMARY.md` (or `units-of-work/`) |
| I5 | Security audit summary (if it exists) | `docs/features/{slug}/SECURITY-AUDIT-SUMMARY.md` |
| I6 | All foundational artifacts | `project-background.md`, `project-plan.md`, `risk-management-plan.md`, `quality-plan.md`, `security-plan.md` |
| I7 | Implementation plan (if it exists) | `docs/features/{slug}/implementation-plan.md` |
| I8 | Project register | `docs/features/{slug}/project-register.json` |
| I9 | Standards registry | `.cursor/contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md` |

## Outputs

| # | Artifact | Path |
|---|----------|------|
| O1 | Architect review file | `docs/features/{slug}/sprints/architect-review-after-sprint-{NN}.md` |
| O2 | PM synthesis file | `docs/features/{slug}/sprints/architect-review-after-sprint-{NN}-synthesis.md` |
| O3 | Amended foundational artifacts (Applied rows from §1) | In place |
| O4 | Amended risk register | `risk-management-plan.md` |
| O5 | WU stubs for risk-mitigation units | `docs/features/{slug}/units-of-work/README.md` |
| O6 | Standards-gap-queue entries (Applied rows whose action = `standards-gap-queue entry`) | `.cursor/contexts/8fa-senior-standards-process-engineer/standards-gap-queue.md` |
| O7 | Updated register | `docs/features/{slug}/project-register.{json,md}` — `sprint_architect_reviews[NN]` populated, `amendments[]` extended, `register_version` bumped |

---

## Steps

### Step 1 — Verify preconditions

Read `docs/features/{slug}/project-register.json`. Identify the highest `sprints[]` entry whose `status` is `complete` (or `closed_with_carryover`). Confirm with the user that this is the sprint to review.

- If `reflection_file` is null or missing → **stop**. Route to `sprint-reflection` first.
- If `sprint_architect_reviews[{NN}]` already exists in the register → inform the user and ask whether to re-run (fresh subagent with prior review as additional context) or just apply amendments from the existing review.

### Step 2 — Spawn the Architect subagent

Use the Task tool. `subagent_type: generalPurpose`. Inject `.cursor/contexts/8fa-senior-architect/CONTEXT.md` verbatim.

**Task body** (paste verbatim, replace bracketed tokens):

> You are the 8figure Senior Architect. Read the inputs listed in the skill's Inputs table for project `{slug}`, sprint S-{NN}. Apply the Bias-for-Simplicity guard throughout: reject your own findings that add artifacts, layers, or abstractions without a concrete problem grounded in the sprint's actual completion reports or audits.
>
> Produce a markdown file at `docs/features/{slug}/sprints/architect-review-after-sprint-{NN}.md`. Cap at 1500 words. Cite a path / line / commit / register version / amendment ID for every finding. Return only the absolute path of the file you wrote (one line). Do not modify any other file.

**Required structure of the architect review file:**

```markdown
# Architect review after sprint S-{NN} — {Project Name}

| Field | Value |
|-------|-------|
| Sprint closing | S-{NN} |
| Reviewed at | {ISO-8601} |
| Author | Architect subagent |
| Reflection file | `sprints/reassess-after-sprint-{NN}.md` |
| Register version (input) | {N} |

## §1 Perspective A — Foundational artifact drift

For each foundational artifact, walk it section by section against what was actually shipped.

| Artifact | Section | Says | Sprint shipped | Drift verdict | Recommended amendment |
|----------|---------|------|----------------|--------------|----------------------|
| project-background.md | §X | <quote> | <what shipped> | aligned / drifted-minor / drifted-material | AMD-NNN: <one line> or `(none)` |
| … | | | | | |

Only material drift produces a recommended AMD. Minor drift is logged as `drifted-minor` with action `(none)`.

## §2 Perspective B — Implementation gaps

Walk the closing sprint's completion reports, QA audit, and Security audit. Identify gaps not yet reflected in any foundational artifact or risk register row.

Gap categories: architectural seams, pattern violations, cross-cutting concerns realized, standards gaps, test gaps, security gaps, data gaps, operational gaps.

| Gap ID | Category | Description | Evidence | Severity | Recommended action |
|--------|----------|-------------|----------|----------|--------------------|
| GAP-01 | <category> | <one line> | <path/line> | low/med/high/critical | New WU / amendment / risk row / standards-gap-queue / clarification batch |

## §3 Risk register reconciliation

Walk every row of `risk-management-plan.md`. Classify post-sprint state. Add new risks identified by this sprint.

| Risk ID | Title | State at sprint open | State now | Evidence | Recommended action |
|---------|-------|---------------------|-----------|----------|--------------------|
| R-01 | … | open | unchanged / fired / mitigated / closed / escalated | <path> | none / re-rate / close / spawn mitigation WU |

New risks:

| Risk ID | Title | Description | Likelihood | Impact | Mitigation | Owner | Target sprint |
|---------|-------|-------------|------------|--------|-----------|-------|---------------|
| R-NN | … | <one line> | M | H | spawn mitigation WU | PM | S-{NN+1} |

## §4 Risk-mitigation WUs recommended for S-{NN+1}

| WU ID (proposed) | Title | Risk mitigated | Estimated days | Layer(s) | Standards | Notes |
|------------------|-------|----------------|----------------|----------|-----------|-------|
| {PREFIX}-NN | … | R-NN | 1 | server / client / data | 8FA-… | <one line> |

## §5 Synthesis

| Summary | Count |
|---------|-------|
| Material drift findings (§1) | N |
| Gap findings (§2) | N |
| Risk register rows updated (§3) | N |
| New risks identified (§3) | N |
| Risk-mitigation WUs for S-{NN+1} (§4) | N |
| Standards-gap-queue rows recommended | N |

## §6 Recommended next_action

- Owner: PM
- Instruction: Apply architect-review-after-sprint-{NN} findings; then plan S-{NN+1}
- How to start: Activate `rolling-wave-decomposition` after applying findings
- Blocking: <list or none>
```

**Failure handling:**

| Failure | Handling |
|---------|----------|
| Subagent returns empty or off-topic | Retry once with same prompt. If second attempt also fails, file empty review with a `status: "skipped"` note; surface to user before any other changes. |
| Review proposes 10+ amendments | Re-prompt: "Apply the Bias-for-Simplicity guard. Reduce to the minimum sufficient set grounded in concrete sprint evidence." |
| Review proposes 0 findings when QA / Security audits have failures | Hard-fail. Re-prompt: "The QA / Security audit at `<path>` contains `<N>` failures. Re-read those audits and identify the foundational-artifact drift or implementation gap they expose." |
| Risk register has zero rows after > 2 sprints | Surface as a §3 finding: "Empty risk register after N sprints is itself a finding." Do not invent risks; let the user decide. |

### Step 3 — PM synthesis (Bias-for-Simplicity guard)

Read the architect review file. Author `docs/features/{slug}/sprints/architect-review-after-sprint-{NN}-synthesis.md` using the Applied / Modified / Rejected discipline:

| Source | Item | Verdict | Rationale |
|--------|------|---------|-----------|
| §1 row N | <one line> | Applied | <why it earns its keep> |
| §2 row N | <one line> | Modified | Applied as: <how>; reason: <why>. |
| §3 row N | <one line> | Rejected | Bias-for-Simplicity: <why>. |
| §4 row N | <one line> | Deferred | Out of scope for S-{NN+1}; logged as DEC-NNN. |

**Reject any item that:**
- Adds an artifact, document, layer, or service whose value is unclear.
- Solves a hypothetical problem not grounded in this sprint's completion reports or audits.
- Inflates WU count without a corresponding scope expansion.
- Recommends premature abstraction (interfaces / extension points before a second concrete caller exists).

### Step 4 — User gate (AskQuestion)

Surface the synthesis before any writes. Present:

```
title: Approve sprint-close architect review and risk register changes for S-{NN}?
prompt: |
  Synthesis at docs/features/{slug}/sprints/architect-review-after-sprint-{NN}-synthesis.md proposes:
  - {N} amendments to foundational artifacts (§1 drift)
  - {N} gap remediations (§2)
  - {N} risk register changes (§3)
  - {N} risk-mitigation WUs for S-{NN+1} (§4)
  Review and choose:
options:
  - approved
  - approved_with_comments
  - revisions_requested
```

On `revisions_requested`: loop back to Step 2 with user comments as additional Architect context. After 3 consecutive `revisions_requested` responses, stop and surface via AskQuestion: "We've looped 3× on this review. Should we (a) ship as-is, (b) escalate to external LLM consultation, (c) defer this review and re-run after S-{NN+1}?"

Log the user's response as a `decisions[]` row before proceeding.

### Step 5 — Apply (PM-owned writes, in order)

Do all of the following after user approval. Perform them in the listed order so validation does not fail mid-batch.

#### 5a — Apply foundational-artifact amendments (§1 Applied / Modified rows)

Edit the affected file. Append one `amendments[]` row per change:

```jsonc
{
  "id": "AMD-NNN",
  "date": "{ISO date}",
  "artifact": "<filename>",
  "summary": "<one line from synthesis>",
  "source_reflection": "sprints/reassess-after-sprint-{NN}.md",
  "source_architect_review": "sprints/architect-review-after-sprint-{NN}.md"
}
```

#### 5b — Apply risk register changes (§3)

Edit `risk-management-plan.md` directly:
- Update existing risk rows (state, likelihood, impact, closure).
- Append new risk rows.
- Each change emits an `amendments[]` row with `artifact: "risk-management-plan.md"` and a back-pointer to the architect review file.

#### 5c — Persist the architect-review object to the register

Add (or update) the following in `project-register.json` at the top level, parallel to `sprints[]` and `amendments[]`:

```jsonc
"sprint_architect_reviews": {
  "{NN}": {
    "review_path": "docs/features/{slug}/sprints/architect-review-after-sprint-{NN}.md",
    "synthesis_path": "docs/features/{slug}/sprints/architect-review-after-sprint-{NN}-synthesis.md",
    "user_review": {
      "status": "approved | approved_with_comments | revisions_requested",
      "decided_at": "{ISO-8601}",
      "comments": "<free-text or null>"
    },
    "drift_findings_count": 0,
    "gap_findings_count": 0,
    "risk_register_changes_count": 0,
    "risk_mitigation_wus_proposed": [
      {
        "wu_id": "{PREFIX}-NN",
        "title": "<title>",
        "risk_id": "R-NN",
        "estimated_days": 1,
        "target_sprint": "S-{NN+1}"
      }
    ],
    "standards_gap_queue_rows": [
      { "row_id": "SGQ-NN", "summary": "<one line>" }
    ]
  }
}
```

This object is the machine-readable contract that `rolling-wave-decomposition` reads at Step 2 to include risk-mitigation WU stubs as candidate units.

#### 5d — Add WU stubs for Applied §4 rows

For each Applied row in §4, append a one-row entry to `docs/features/{slug}/units-of-work/README.md`:

```markdown
| {PREFIX}-NN | <title> | proposed | Mitigates R-NN per architect-review-after-sprint-{NN}.md |
```

Full WU files are authored in the next `rolling-wave-decomposition` invocation. The stub MUST cite the originating risk ID and the architect-review path.

#### 5e — Update standards-gap-queue

For each Applied row whose `recommended action` is `standards-gap-queue entry`, append a row to `.cursor/contexts/8fa-senior-standards-process-engineer/standards-gap-queue.md`:

```markdown
| SGQ-NN | {project_slug} | S-{NN} | <summary> | architect-review-after-sprint-{NN}.md |
```

#### 5f — Bump the register (ONE bump for the entire batch)

- `register_version` ++
- `last_updated` = now (ISO-8601)
- `next_action` = recommended next_action from §6 of the architect review (typically "Apply findings; plan S-{NN+1} via rolling-wave-decomposition")
- Mirror to `project-register.md`
- Mirror to `.cursor/registers/projects.{md,json}` if `next_action` materially changed

### Step 6 — Confirm

Tell the user in plain language:

- Architect review filed at `…/sprints/architect-review-after-sprint-{NN}.md`
- Synthesis filed at `…/sprints/architect-review-after-sprint-{NN}-synthesis.md`
- {N} amendments applied to foundational artifacts
- {N} risks updated; {N} new risks added to `risk-management-plan.md`
- {N} risk-mitigation WUs proposed for S-{NN+1}; stubs added to units-of-work roster
- {N} standards gaps queued to SPE
- Register version bumped to {N+1}; `next_action` set to "Plan S-{NN+1}"

Next invocation: `@pm activate rolling-wave-decomposition`

---

## What this skill deliberately does NOT do

- **Does not replace sprint-reflection.** It runs after it.
- **Does not plan S-{NN+1}.** That is `rolling-wave-decomposition`'s job.
- **Does not mint new 8FA-* or PATTERN-* shards inline.** Standards gaps are queued to the SPE via `standards-gap-queue.md`.
- **Does not modify code.** The Architect subagent reads code and reports; it does not edit.
- **Does not bypass the user gate.** Step 4 is mandatory.

## When NOT to use

- **Every sprint.** This skill is opt-in. Sprints with no architectural uncertainty do not need it.
- **Before sprint-reflection has filed.** Hard gate — precondition fails.
- **As a replacement for a Security or QA audit.** Those are separate; their findings feed into this skill as inputs.
- **During a sprint.** Mid-sprint corrections amend the current sprint plan in place.
