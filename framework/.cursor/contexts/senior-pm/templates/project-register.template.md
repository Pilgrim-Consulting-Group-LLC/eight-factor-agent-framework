<!--
Layer: Agnostic
Purpose: Human-readable mirror of `project-register.json`. Both files are bumped in the same
edit. The JSON is the schema-validated source of truth; this file is what humans read.

HARD RULES (non-negotiable):
1. Every meaningful change bumps `register_version` and stamps `last_updated` in BOTH files.
2. The PM never invents `next_action` — derive it from sprint state, batch state, or audit findings.
3. When defaults are applied for unanswered must-answer questions, log them in the
   Decisions table AND in `decisions[]` of the JSON.
4. The MD and JSON must agree. If they disagree, the JSON wins and the MD is rebuilt.
-->

# Project Register — {Project Name}

**Slug:** `{project-slug}`
**Status:** Inception | Planning | In progress | Blocked | Paused | Complete | Cancelled
**Tier:** Simple | Medium | Complex | Critical
**Mode:** standard | lightweight (decision recorded below — see [`MODE-DECISION.md`](../../../../docs/framework-improvements/MODE-DECISION.md) for the eligibility matrix)
**Owner:** PM
**Register version:** 1
**Last updated:** {YYYY-MM-DD HH:MM}
**Companion:** [`project-register.json`](project-register.json)

> Single source of truth for "what's next?" on this project. Read this first when resuming work.

---

## Next action

| Field | Value |
|-------|-------|
| **ID** | NA-001 |
| **Owner** | PM / Architect / Engineer / QA / Security / Standards / Stakeholder / Customer |
| **Instruction** | <plain-language imperative — one sentence, no jargon> |
| **Activation phrase** | <verbatim phrase the user pastes in a fresh chat to activate the owner persona — e.g. `Load architect`, `Load qa`, `Load engineer and implement WU-03`. MANDATORY when owner is PM / Architect / Engineer / QA / Security / Standards. Use "—" only when owner is Stakeholder / Customer.> |
| **Why now** | <one sentence on why this is the critical next step> |
| **How to start** | <skill name, file path, or command — concrete first step> |
| **Blocking** | <list of open dependencies; "none" means unblocked> |
| **Due** | <YYYY-MM-DD or "—"> |

---

## Project classification

Produced during Phase 1.8 of project-inception. Mirrors `classification` in the JSON.

| Field | Value |
|-------|-------|
| **Type** | greenfield / feature_enhancement / refactor / bug_fix / migration / spike / platform_uplift / integration |
| **Secondary types** | — |
| **Confidence** | high / medium / low |
| **Decided at** | YYYY-MM-DDTHH:MM:SSZ |
| **Pattern analysis required?** | yes / no |
| **Classification artifact** | `project-classification.md` |
| **Self-review status** | pending / synthesized / skipped |
| **User-review status** | pending / approved / approved_with_comments / revisions_requested / skipped |

---

## Architectural patterns

Produced during Phase 4.4 of project-inception by the Architect subagent. Mirrors `architectural_patterns` in the JSON. Consumed as a hard input to Phase 4.5 (implementation plan).

| Field | Value |
|-------|-------|
| **Artifact** | `architectural-patterns.md` |
| **Self-review status** | pending / synthesized / skipped |
| **User-review status** | pending / approved / approved_with_comments / revisions_requested / skipped |

### Selected patterns

| Pattern ID | Name | Rationale | ADR? |
|-----------|------|-----------|------|
| 8FA-ARCH-01 | Vertical-slice modular monolith | Incumbent. | no |

### Rejected patterns

| Pattern ID | Rationale |
|-----------|-----------|
| PATTERN-EVENT-SOURCING | Bias-for-Simplicity: no second consumer of event log. |

### Standards gaps emitted

| SGQ ID | Summary |
|--------|---------|
| — | — |

---

## Phase snapshot

| Phase | Status | Notes |
|-------|--------|-------|
| Inception | complete / in_progress / pending | <one line> |
| Planning  | … | … |
| Sprint 01 | … | <name + goal in plain language> |
| Sprint 02 | planned / not started | … |

---

## Artifact status

Mirrors the foundational artifacts in `docs/features/{project-slug}/`. Each row also exists in `artifacts.{name}` of the JSON register.

| # | Artifact | Status | Path | Last updated |
|---|----------|--------|------|--------------|
| A1 | Package index | complete / draft / missing | `README.md` | … |
| A2 | Project background | … | `project-background.md` | … |
| A3 | Project plan | … | `project-plan.md` | … |
| A4 | Implementation plan | … | `implementation-plan.md` | … |
| A5 | Security plan | included? Y/N — status | `security-plan.md` | … |
| A6 | Quality plan | … | `quality-plan.md` | … |
| A7 | Risk management plan | … | `risk-management-plan.md` | … |
| A8 | Units-of-work index | … | `units-of-work/README.md` | … |
| A9 | Architect review | … | `units-of-work/ARCHITECT-REVIEW-SUMMARY.md` | … |
| A10 | QA audit | … | `units-of-work/QA-AUDIT-SUMMARY.md` | … |
| A11 | Security audit | included? Y/N — status | `units-of-work/SECURITY-AUDIT-SUMMARY.md` | … |
| A12 | Readiness audit | included? Y/N — status | `readiness-audit-YYYY-MM-DD.md` | … |

---

## Self-reviews & user gates

Tracks the same-persona feedback loops and end-user approval gates introduced by `project-inception` Phases 1.5 / 1.7 / 3.5 / 3.7 / 4.5–4.7 / 8.5. Mirrors `artifacts.{name}.self_review` and `artifacts.{name}.user_review` in the JSON. One row per gated artifact; `—` where the gate has not been reached yet.

| Artifact | Self-review status | Iteration | Synthesis path | User-review status | User decided at | User comments |
|----------|--------------------|-----------|----------------|--------------------|-----------------|---------------|
| Project background | pending / in_progress / synthesized / skipped | 0 / 1 | `background-feedback/synthesis.md` | pending / approved / approved_with_comments / revisions_requested / skipped | YYYY-MM-DDTHH:MM:SSZ | <one line> |
| Project plan | … | 0 / 1 | `plan-feedback/synthesis.md` | … | … | … |
| Implementation plan | … | 0 / 1 | `impl-plan-feedback/synthesis.md` | … | … | … |
| Units-of-work index | n/a (review by Architect/QA/Security in Phase 9) | — | — | … | … | … |

---

## Sprint roster (rolling wave)

Only the **next sprint** carries full WU detail. Future sprints stay as one-line goals until the prior sprint closes and reflection is filed.

| Sprint | Status | Goal (plain language) | Milestone | Reflection file |
|--------|--------|-----------------------|-----------|-----------------|
| S-01 | in_progress | <goal> | M1.1 | — |
| S-02 | planned | <goal> | M1.2 | — |

### S-01 work units (current sprint only)

| WU | Title | Status | Owner | Depends on |
|----|-------|--------|-------|------------|
| {PREFIX}-01 | <title> | in_progress | Engineer | — |
| {PREFIX}-02 | <title> | pending | Engineer | {PREFIX}-01 |

---

## Open clarification batches

| Batch | Status | Linked artifact | Must-answer open |
|-------|--------|-----------------|------------------|
| `batch-01-{slug}.md` | open / awaiting_answers / resolved / defaults_applied | <artifact under construction> | 0 / 1 / 2 / … |

---

## Decisions

Institutional memory. Every defaults-applied entry from a clarification batch lives here, plus any other named decision.

| ID | Date | Summary | Affected artifacts | Recorded by | Source batch | Source consultation |
|----|------|---------|--------------------|-------------|--------------|---------------------|
| DEC-001 | YYYY-MM-DD | <one line> | `project-background.md`, `project-plan.md` | PM | `batch-01-…` or "—" | `EC-NNN` or "—" |

---

## Amendments

Material changes to foundational artifacts. Filed after each sprint reflection or sprint-close architect review. Each row mirrors `amendments[]` in the JSON.

| ID | Date | Artifact | Summary | Source reflection | Source architect review | Source consultation |
|----|------|----------|---------|-------------------|------------------------|---------------------|
| AMD-001 | YYYY-MM-DD | `project-plan.md` | <one line> | `reassess-after-sprint-01.md` | `architect-review-after-sprint-01.md` or "—" | `EC-NNN` or "—" |

---

## Sprint architect reviews

Optional post-sprint architectural drift and gap analysis produced by the [`sprint-close-architect-review`](../skills/sprint-close-architect-review/SKILL.md) skill. One row per sprint where the review was run. Mirrors `sprint_architect_reviews[NN]` in the JSON. Consumed by `rolling-wave-decomposition` Step 2 to include risk-mitigation WU stubs as candidate units.

| Sprint | Review file | Synthesis file | User approval | Drift findings | Gap findings | Risk changes | WUs proposed |
|--------|-------------|----------------|---------------|----------------|--------------|--------------|--------------|
| S-01 | `sprints/architect-review-after-sprint-01.md` | `sprints/architect-review-after-sprint-01-synthesis.md` | approved / approved_with_comments / skipped | N | N | N | N |

---

## External Consultations

External LLM (e.g. Claude via Anthropic API) consultations conducted by the PM. Each row mirrors `external_consultations[]` in the JSON. Bundle and response artifacts live OUTSIDE the repo (under `~/Documents/portable-contexts/` and `~/Documents/anthropic-responses/`); only paths and metadata land here.

| ID | Date | Trigger | Model | Question | Outcome | Linked artifacts |
|----|------|---------|-------|----------|---------|------------------|
| EC-001 | YYYY-MM-DD | user_requested / pm_proactive / plan_critique / stalled_wu / sprint_reflection / architect_tiebreaker / security_review | sonnet-4-6 / opus-4-7 / haiku-4-5 | <one-line question summary> | verified_findings / rejected_findings / no_concerns / needs_more_context / partial | `BE-07`, `DEC-014` |

---

## Glossary (optional)

For non-technical stakeholders. Cap at 30 entries.

| Term | Definition |
|------|------------|
| <term> | <plain-language definition> |

---

## Update protocol (every change)

1. Edit `project-register.json` first; validate against `.cursor/contexts/8fa-senior-pm/templates/project-register.schema.json`.
2. Mirror the changes in this file.
3. Bump `register_version` and `last_updated` in both files in the same commit.
4. Update the global aggregator at `.cursor/registers/PROJECT-REGISTER.md` + `projects.json` if `next_action` or `status` changed.
