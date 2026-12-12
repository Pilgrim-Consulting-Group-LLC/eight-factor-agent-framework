# project-inception — Improvement audit (2026-04-23)

> **Purpose:** record the rationale for the 2026-04-23 upgrade that added same-persona self-review subagents, explicit user gates, and a separate Implementation Plan artifact between `project-plan.md` and decomposition. Layer: 8figure-specific.

## Source spec

The user supplied a 10-step "prepare a project" workflow that the PM should run for every non-trivial project:

1. Write project background.
2. Spawn one PM subagent (fresh context) to critique the background.
3. Apply that feedback to the background.
4. Write the project plan.
5. Spawn two PM subagents (fresh contexts) to critique the plan.
6. Ask the end user to review the revised plan.
7. Spawn QA + Security subagents to write the quality and security plans.
8. Spawn an Architect subagent to write an implementation plan.
9. Spawn two Architect subagents to critique the implementation plan.
10. Spawn an Architect subagent to decompose into work units.

## Mapping — spec to phases

| Spec step | Pre-2026-04-23 phase | Post-2026-04-23 phase | Notes |
|-----------|----------------------|------------------------|-------|
| 1. Background | Phase 1 | Phase 1 | Unchanged. |
| 2. PM self-review on background | (absent) | **Phase 1.5 (NEW)** | Same-persona feedback was missing. Phase 2 fans out to Architect/Sec/QA/Eng (cross-persona) and is preserved for `complex` / `critical` tiers. |
| 3. Apply feedback | (folded into Phase 2 synthesis) | Phase 1.5 synthesis | Now an explicit "Applied / Modified / Rejected" table per the synthesis discipline. |
| (new) User gate on background | (absent) | **Phase 1.7 (NEW)** | AskQuestion checkpoint; recorded in `project_background.user_review`. |
| 4. Project plan | Phase 3 | Phase 3 | Unchanged. |
| 5. 2x PM self-reviews on plan | (absent) | **Phase 3.5 (NEW)** | Two parallel Task subagents; one with the "skeptic" framing. |
| 6. User reviews plan | (absent — only scope-clarification existed) | **Phase 3.7 (NEW)** | Explicit AskQuestion gate; recorded in `project_plan.user_review`. |
| 7a. Quality plan (QA subagent) | Phase 6 | Phase 6 | Unchanged ordering; subagent invocation now codified. |
| 7b. Security plan (Security subagent) | Phase 5 | Phase 5 | Unchanged ordering; subagent invocation now codified. |
| 8. Implementation plan (Architect subagent) | (absent) | **Phase 4.5 (NEW)** | Inserted between Phase 4 (plan-feedback) and Phase 5 (security) so security/quality/risk are framed against a concrete implementation. |
| 9. 2x Architect self-reviews on impl plan | (absent) | **Phase 4.6 (NEW)** | Mirrors Phase 3.5 pattern. |
| (new) User gate on impl plan | (absent) | **Phase 4.7 (NEW)** | Recorded in `implementation_plan.user_review`. |
| 10. Architect decomposes into work units | Phase 8 | Phase 8 | Unchanged; rolling-wave constraint preserved. |
| (new) User gate on work units | (absent) | **Phase 8.5 (NEW)** | Recorded in `units_of_work_index.user_review`. |

## Why decimal sub-phases (not renumbering)

Phases 5, 6, 7, 8, 9 are referenced by name elsewhere in the framework — most notably by `implementation-readiness-audit`, `rolling-wave-decomposition`, `project-register`, `scope-clarification`, `unit-handoff`, and `general-guidance`. Renumbering would require touching all of them and any pre-commit / CI reference checks. Inserting decimal sub-phases (1.5, 1.7, 3.5, 3.7, 4.5, 4.6, 4.7, 8.5) is a strictly additive change.

## Lifecycle tracking — JSON + MD

The user requirement to "track the lifecycle of the planning process using JSON and markdown artifacts" lands on the existing `project-register.{json,md}` pair, extended with:

- A new artifact: `implementation_plan` at `docs/features/{slug}/implementation-plan.md`.
- A new schema `$def` (`artifact_status_with_reviews`) that augments the standard `artifact_status` with two sub-objects:
  - `self_review` — `{ status, iteration, subagent_feedback_paths[], synthesis_path }`.
  - `user_review` — `{ status, decided_at, comments }`.

Applied to: `project_background`, `project_plan`, `implementation_plan`, `units_of_work_index`. Other artifacts retain the lighter `artifact_status` / `artifact_status_optional` shape.

The MD mirror gains a "Self-reviews & user gates" table so a human skimming `project-register.md` can see at a glance which artifacts have passed self-review and which are still waiting for the user.

## Subagent invocation — formalised

Pre-2026-04-23 the skill said "request feedback from {persona}" without specifying how. The upgrade codifies a single Task-tool invocation pattern (see `SKILL.md` → "Subagent invocation contract"):

- Tool: `Task` with `subagent_type: generalPurpose`.
- Prompt: a four-part template that injects the persona's `CONTEXT.md` verbatim, the project context, the task, and a written-output contract.
- Skeptic variant: a one-line append for the second self-review subagent in Phase 3.5 and Phase 4.6.
- Hard rules: bias-for-simplicity guard, 1-iteration ceiling, failure-mode handling.

## Backward compatibility

| Concern | Resolution |
|---------|------------|
| Existing registers without the new fields | The new sub-objects are optional; `additionalProperties: false` is preserved on the artifact map but each artifact's own object now allows the new keys. Validators tolerate absence. |
| Existing skills referencing Phase 8 / 9 | Numbers preserved. |
| Existing readiness-audit expectations | Untouched. The audit still runs against Phase 1, Phase 5, Phase 6, Phase 7, Phase 8, Phase 9 outputs (artifacts A1–A7 in `implementation-readiness-audit/SKILL.md`). The new Phase 4.5 `implementation-plan.md` is NOT yet a gating artifact for the readiness audit; adding it as an optional A8 row is a candidate follow-up. |

## Known drift — flagged, not fixed here

The `project-register.schema.json` `status` enum is `["inception", "planning", "in_progress", "blocked", "paused", "complete", "cancelled"]` while [`.cursor/state-machine/project-lifecycle.yml`](../../../../state-machine/project-lifecycle.yml) `states` is `["inception", "planning", "in_flight", "on_hold", "shipped", "cancelled"]`. The two diverge on three names (`in_progress` vs `in_flight`, `paused` vs `on_hold`, `complete` vs `shipped`) and on one extra value (`blocked`).

Not addressed by this upgrade — it pre-dates the 2026-04-23 work and a fix needs a coordinated edit to both files plus the validators in [`.cursor/scripts/validate-state-transitions.sh`](../../../../scripts/validate-state-transitions.sh) and [`.cursor/scripts/validate-project-register.sh`](../../../../scripts/validate-project-register.sh). Filed as a follow-up.

## Out of scope (deliberately)

- Renaming the skill from `project-inception` to `prepare-project`. Keeping the name preserves every incoming reference and the framework's mature integration.
- Mechanical-enforcement scaffolding (M1–M4) — no validator, Semgrep ruleset, or framework-eval was touched.
- `register_version` semantics — same monotonic counter, just more fields to write.
- Bumping the schema's `$id` or version. The shape change is additive; the schema's draft-2020-12 conformance is preserved.
