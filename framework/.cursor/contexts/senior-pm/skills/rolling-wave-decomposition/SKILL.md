# Skill: Rolling-wave decomposition

> **Layer:** Agnostic
> **Purpose:** Decompose ONLY the next sprint into 0.5–2 man-day work units. Future sprints stay one-line goals in the project register until the prior sprint reflection has been filed.

This skill is the deliberate antidote to "decompose the entire program upfront and then drift away from it." Agents are great at producing detailed plans that go stale within a sprint. By restricting decomposition to the next sprint and gating that work on a mandatory reflection, the framework keeps the plan honest.

## Activation

- "decompose the next sprint"
- "plan the next sprint"
- "build out S-NN"
- "what work units go in the next sprint?"

## Inputs

- The project register (`docs/features/{slug}/project-register.{md,json}`).
- The project plan (`docs/features/{slug}/project-plan.md`) — milestones and risks.
- The most recent sprint reflection (`docs/features/{slug}/sprints/reassess-after-sprint-{NN-1}.md`) IF a prior sprint exists.
- The units-of-work index (`docs/features/{slug}/units-of-work/README.md`) — high-level unit roster carried over from project inception or previous reflections.

## Outputs

| # | Artifact | Path |
|---|----------|------|
| O1 | Sprint plan for S-{NN} | `docs/features/{slug}/sprints/sprint-{NN}-{slug}.md` (per [`../../templates/sprint-plan.template.md`](../../templates/sprint-plan.template.md)) |
| O2 | New / updated WU files (only the ones in S-{NN}) with §13 AI Implementation Notes populated | `docs/features/{slug}/units-of-work/{PREFIX}-NN-*.md` |
| O3 | Updated `sprints[]` and `next_action` in the project register | `docs/features/{slug}/project-register.{md,json}` |
| O4 | Updated rollup in the global aggregator if `next_action` changed | `.cursor/registers/projects.{md,json}` |

---

## Non-negotiables (Hard Rules)

1. **Reflection precondition.** If S-{NN-1} exists and its `reflection_file` is empty in the register, **stop**. Run [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) first and return when the reflection is filed.
2. **Next sprint only.** Decompose exactly one sprint per invocation: S-{NN} where N = (highest existing sprint id) + 1, or 01 for the first sprint.
3. **WU sizing 0.5–2 man-days.** If a unit is bigger than 2 man-days, split it. If it is smaller than 0.5 man-days, merge with another unit or fold into the brief of the larger unit.
4. **§13 AI Implementation Notes are populated for every WU** in this sprint (entry points, files to create / modify, files NOT to touch, commands to run, decision rules for ambiguity). For WUs authored with the lightweight template (mode-aware, see rule #10), §2 (Files) and §4 (Test plan + commands) play the equivalent role and are equally mandatory.
5. **The sprint plan opens with the rendered non-technical executive summary** from [`../../templates/non-technical-summary.snippet.md`](../../templates/non-technical-summary.snippet.md). In `mode: lightweight`, this is dropped (per [`MODE-DECISION.md`](../../../../../docs/framework-improvements/MODE-DECISION.md)).
6. **Future sprints stay one-line goals in `sprints[]`.** Do NOT decompose S-{NN+1} or later.
7. **Total committed effort ≤ capacity.** If the user does not provide a capacity, ask once via clarification batch (must_answer with default = 5 eng-days; default = 4 eng-days in `mode: lightweight`). Never commit beyond capacity.
8. **Architect is consulted on decomposition seams.** PM authors the sprint plan; Architect validates 8FA-* selection and seams. Use the [`ARCHITECT-PROJECT-PLAN.md`](../../handoff-protocols/ARCHITECT-PROJECT-PLAN.md) handoff protocol when triggering Architect review.
9. **Bump the register.** Updating `sprints[]` MUST bump `register_version` and `last_updated`; if `next_action` changes, the global aggregator is bumped too.
10. **Mode-aware template selection.** Read `project-register.json.mode`:
   - `mode: standard` (default) → use [`../../templates/sprint-plan.template.md`](../../templates/sprint-plan.template.md) for the sprint plan and [`../../../../prompts/templates/unit-of-work.template.md`](../../../../prompts/templates/unit-of-work.template.md) for every WU.
   - `mode: lightweight` → use [`../../templates/sprint-plan-lightweight.template.md`](../../templates/sprint-plan-lightweight.template.md). For each candidate WU, decide template per [`MODE-DECISION.md`](../../../../../docs/framework-improvements/MODE-DECISION.md) "Eligibility checklist": ≤ 4h AND no SEC surface ⇒ lightweight WU template; otherwise standard WU template (mixed sprints are allowed).
   - **If any WU in this sprint touches SEC surface and the project is in `mode: lightweight`, STOP.** Force-upgrade the project to `mode: standard` first (log an amendment with rationale), then resume decomposition.

---

## Steps

### 1 — Verify the precondition

Read the project register. If the most recent sprint has `status` of `complete` AND `reflection_file` populated, proceed. Otherwise route to `sprint-reflection`.

If no sprints exist yet, this is S-01 — proceed. (S-01 may also be planned during Phase 8 of `project-inception`; this skill is the canonical path for S-02 onward.)

### 1.5 — Cross-cutting concerns preflight (R3 — deep-research feedback) — 8figure-tuned

Rolling-wave keeps the plan honest, but it can also hide cross-cutting risk until late. **Before** picking candidate units, walk this 8-row table once at sprint open. Each row is either *addressed in this sprint* (becomes part of WU acceptance criteria + standards), *deferred with a sprint deadline* (becomes a `decisions[]` row in the register pointing at a future sprint), or *N/A with a one-line reason*.

| # | Concern | 8figure detail | Probable 8FA-* shards | This sprint? |
|---|---------|----------------|----------------------|-------------|
| 1 | Observability (logs / metrics / Sentry / structured errors / correlation ID) | New tRPC procedures? Background agents/cron? Webhook handlers? Client uncaught exceptions? | 8FA-NODE-03, 8FA-OBS-01, 8FA-FE-03 | Y / Defer S-NN / N-A |
| 2 | Auth / session | New session reads / writes; cookie / CSRF surface; admin routes; OAuth callbacks | 8FA-SEC-01, 8FA-SEC-03, 8FA-SEC-10 | Y / Defer S-NN / N-A |
| 3 | **Tenant isolation `agencyId` / `clientId` filtering** *(8figure-specific)* | Every Drizzle query that touches tenant-scoped data must filter by `agencyId` (and `clientId` where applicable). New tRPC procedures, dashboards, exports, agents/cron, LLM context | 8FA-SEC-02, 8FA-DRIZZLE-01, 8FA-LLM-01 | Y / Defer S-NN / N-A — never silently N-A if any new query touches tenant-scoped tables |
| 4 | Data migration / backfill | Drizzle DDL? data move? backfill? expand-contract? | 8FA-DATA-02, 8FA-DATA-04, 8FA-DRIZZLE-01, 8FA-DEPLOY-01 | Y / Defer S-NN / N-A |
| 5 | **LLM call sites** *(8figure-specific)* | New prompt? Model swap? New tool? New agent? | 8FA-LLM-01 | Y / Defer S-NN / N-A — model/prompt/tool changes also force a flag-gated rollout per 8FA-DEPLOY-01 |
| 6 | Performance risk | Bundle bloat, expensive Drizzle queries, N+1, missing index, LLM latency / token cost, pool saturation | 8FA-FE-05, 8FA-DATA-04, 8FA-DATA-07, 8FA-NODE-06, 8FA-LLM-01, 8FA-QS-07 | Y / Defer S-NN / N-A |
| 7 | Rollback | Feature flag? Drizzle migration revert? deployment rollback? data recovery? | 8FA-DEPLOY-01, 8FA-DATA-08, RELEASE-ROLLBACK.md | Y / Defer S-NN / N-A |
| 8 | External integrations (third-party APIs, webhooks, OAuth) | Auto-forces `mode: standard` per [`MODE-DECISION.md`](../../../../../docs/framework-improvements/MODE-DECISION.md) | 8FA-INTEGRATIONS-01, 8FA-SEC family | Y / Defer S-NN / N-A |
| 9 | Documentation fallout | PR-CHECKLIST, RELEASE-ROLLBACK, WALKTHROUGH, README updates | — | Y / Defer S-NN / N-A |

> Output: paste the filled table into the sprint plan's "Cross-cutting preflight" block (per [`../../templates/sprint-plan.template.md`](../../templates/sprint-plan.template.md) and [`../../templates/sprint-plan-lightweight.template.md`](../../templates/sprint-plan-lightweight.template.md)). Items judged "Defer S-NN" become `decisions[]` rows in the register with `tags: ["cross-cutting"]` and a sprint-bound deadline. ~5 minutes per sprint open.

> **SEC-surface forced upgrade.** If any row this sprint becomes `Y` for a SEC-touching concern (auth, tenant isolation by `agencyId` / `clientId`, external integration / webhook, LLM call site, OAuth) AND the project is in `mode: lightweight`, **stop and force-upgrade to `mode: standard` first** (per Hard Rule #10), then resume with this preflight.

### 2 — Determine candidate units

Pull the candidate work units from:

- The units-of-work index (`units-of-work/README.md`) — the rolling roster.
- The most recent reflection's `amendments[]` and "carry-over" notes.
- The risk register (`risk-management-plan.md`) — high-impact risks should be tackled early.
- The project plan milestone for the upcoming sprint — what does this sprint's milestone need shipped?
- **`sprint_architect_reviews["{NN}"].risk_mitigation_wus_proposed[]`** in `project-register.json` — if the sprint-close-architect-review skill was run for the closing sprint, every item in this array with `target_sprint == S-{this sprint}` is a first-class candidate. Read the `wu_id`, `title`, `risk_id`, and `estimated_days` from that array; the corresponding stub in `units-of-work/README.md` (added by Step 5d of that skill) is the starting point for the full WU file.

### 3 — Author the sprint plan

Use [`../../templates/sprint-plan.template.md`](../../templates/sprint-plan.template.md). Fill:

- Sprint goal (one sentence, plain language).
- §0 executive summary, §1 plain-language brief, §2 sprint goal.
- §3 in/out of scope.
- §4 WU manifest with sizing and dependencies.
- §5 dependency graph (Mermaid + ASCII).
- §6 capacity and assignment.
- §7 gates and reviews.
- §8 demo script.
- §9 Sprint DoD.

### 4 — Author / update WU files

For each WU in §4:

- Author or update `docs/features/{slug}/units-of-work/{PREFIX}-NN-{slug}.md` per [`../../../prompts/templates/unit-of-work.template.md`](../../../prompts/templates/unit-of-work.template.md).
- §13 AI Implementation Notes MUST be populated.
- Standards matrices (quality / security / coding) get at least one row each (or explicit N/A justification).

### 5 — Trigger Architect review

Use the handoff protocol at [`../../handoff-protocols/ARCHITECT-PROJECT-PLAN.md`](../../handoff-protocols/ARCHITECT-PROJECT-PLAN.md). Architect confirms 8FA-* IDs, seams, security triage, and over-architecture verdict.

### 6 — Update the register

Append the new sprint to `sprints[]` in `project-register.json`:

```jsonc
{
  "id": "S-02",
  "status": "planned",
  "goal": "Customers can save and reload custom dashboard layouts.",
  "milestone": "M2.1",
  "starts": "YYYY-MM-DD",
  "ends": "YYYY-MM-DD",
  "work_units": [
    { "id": "{PREFIX}-04", "title": "…", "status": "pending", "owner": "Engineer", "depends_on": [] }
  ],
  "reflection_file": null
}
```

Advance `next_action`:

```jsonc
{
  "id": "NA-NNN",
  "owner": "Architect",
  "instruction": "Validate sprint S-02 plan and confirm 8FA-* IDs",
  "why_now": "Sprint plan drafted; needs Architect review per handoff protocol",
  "how_to_start": "Read docs/features/{slug}/sprints/sprint-02-{slug}.md and reply per ARCHITECT-PROJECT-PLAN.md",
  "blocking": []
}
```

Bump `register_version` and `last_updated`. Mirror to the MD register and the global aggregator.

### 7 — Confirm

Tell the user:

- Sprint plan filed at `…/sprints/sprint-NN-{slug}.md`.
- {N} WUs decomposed at sizes between {min} and {max} eng-days; total committed {sum}.
- Architect handoff queued; register updated to version {N+1}; next action is "{instruction}".

---

## When NOT to use

- **Mid-sprint correction:** if the *current* sprint needs adjustment, run [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) at sprint end, not this skill mid-sprint. Mid-sprint changes are handled by amending the current sprint plan in place and logging an `amendments[]` entry.
- **Single-unit work:** for a one-off brief outside a project package, use [`../unit-brief-authoring/SKILL.md`](../unit-brief-authoring/SKILL.md).
- **Project inception Phase 8:** for the very first sprint of a new project, the inception skill ([`../project-inception/SKILL.md`](../project-inception/SKILL.md) Phase 8) is the canonical path. This skill kicks in for S-02 onward.
