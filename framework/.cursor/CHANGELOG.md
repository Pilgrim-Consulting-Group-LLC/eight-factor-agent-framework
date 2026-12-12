# `.cursor/` Changelog

> Layer: Agnostic. Append-only history of meaningful changes to the framework. Each entry is dated, names the driver (deep-research critique, persona request, etc.), and links the artefacts touched. Most-recent first.

---

## 2026-06-04 — sc-contracts-01 MVP closed (SP-00..SP-10 complete; SP-11 deferred)

**Driver.** All 11 in-scope subprojects shipped. PM closeout run: MVP-CLOSEOUT doc, MVP readiness re-audit (GO), end-user QA checklist, all registers updated to `mvp_complete`.

**Artifacts created/updated.**

- [`docs/initiatives/sc-contracts-01/MVP-CLOSEOUT-2026-06-04.md`](../docs/initiatives/sc-contracts-01/MVP-CLOSEOUT-2026-06-04.md) — executive summary, shipped scope, deferred items, known gaps, verification summary
- [`docs/initiatives/sc-contracts-01/readiness-audit-2026-06-04-mvp.md`](../docs/initiatives/sc-contracts-01/readiness-audit-2026-06-04-mvp.md) — post-implementation re-audit; verdict **GO — MVP COMPLETE**
- [`docs/initiatives/sc-contracts-01/qa/end-user-qa-checklist.md`](../docs/initiatives/sc-contracts-01/qa/end-user-qa-checklist.md) — 10-section manual validation checklist (templates, instances, signing, supersession, upload, assignment, permissions)
- `master-register.json` — status → `mvp_complete`; NA-016; all SP statuses backfilled
- `project-register.json` — status → `mvp_complete`; register v14
- SP-04/SP-07/SP-08 registers — artifacts inherited; verification evidence backfilled
- `projects.json` + `PROJECT-REGISTER.md` — sc-contracts-01 row updated (v115)
- Loop sleeper `/tmp/sc-contracts-loop-sleeper.pid` — stopped and PID file removed

---

## 2026-06-04 — sc-contracts-01 initiative created

**Driver.** User approved proceeding with SC-CONTRACTS-01 (contract templates, versioning, signing). Initiative Manager + Senior PM produced the full inception scaffold in one run.

**Artifacts created.**

- [`docs/initiatives/sc-contracts-01/master-register.json`](../docs/initiatives/sc-contracts-01/master-register.json) — 12 subprojects, dependency waves, locked decisions (DEC-001..003), HITL mode
- [`docs/initiatives/sc-contracts-01/README.md`](../docs/initiatives/sc-contracts-01/README.md) — human overview, Mermaid dependency graph, how to start
- [`docs/initiatives/sc-contracts-01/source.md`](../docs/initiatives/sc-contracts-01/source.md) — copy of authoritative spec from Downloads
- [`docs/initiatives/sc-contracts-01/project-background.md`](../docs/initiatives/sc-contracts-01/project-background.md) — Phase 1 background (draft)
- [`docs/initiatives/sc-contracts-01/project-plan.md`](../docs/initiatives/sc-contracts-01/project-plan.md) — Phase 3 plan, milestones, risk register
- [`docs/initiatives/sc-contracts-01/project-register.json`](../docs/initiatives/sc-contracts-01/project-register.json) + `.md` — initiative-level register (v1)
- [`docs/initiatives/sc-contracts-01/risk-management-plan.md`](../docs/initiatives/sc-contracts-01/risk-management-plan.md) — consolidated risk register (15 risks)
- [`docs/initiatives/sc-contracts-01/clarification-batches/batch-01-sc-contracts-01.md`](../docs/initiatives/sc-contracts-01/clarification-batches/batch-01-sc-contracts-01.md) — 5 high-impact questions
- [`docs/initiatives/sc-contracts-01/units-of-work/README.md`](../docs/initiatives/sc-contracts-01/units-of-work/README.md) — Sprint 1 WU stubs (SP-00 + SP-01)
- [`docs/initiatives/sc-contracts-01/readiness-audit-2026-06-04.md`](../docs/initiatives/sc-contracts-01/readiness-audit-2026-06-04.md) — **GO WITH CONDITIONS**
- 12 subproject folders `SP-00` through `SP-11` each with `source.md`, `project-register.json`, `project-register.md`
- [`.cursor/registers/projects.json`](registers/projects.json) + [`PROJECT-REGISTER.md`](registers/PROJECT-REGISTER.md) — `sc-contracts-01` added as active critical initiative

---

## 2026-05-02 — Context hygiene: selective standards loading (all personas)

**Driver.** Persona activation should not preload full standard registries or corpora; align rule paths with actual `contexts/` folder names (`senior-*`).

**Artifacts touched.**

- [`.cursor/contexts/CONTEXT-HYGIENE.md`](contexts/CONTEXT-HYGIENE.md) — new shared guardrails + per-persona load rules.
- [`.cursorrules`](../.cursorrules) — read-order step for `CONTEXT-HYGIENE.md`.
- Persona `CONTEXT.md` files under [`.cursor/contexts/`](contexts/) — **Context hygiene** pointer + architect de-bloat (no mandatory full `STANDARDS-REGISTRY` on every activation).
- [`.cursor/rules/*.mdc`](rules/) — activation sequences + corrected `.cursor/contexts/senior-*` paths (replacing erroneous `8fa-senior-*` prefixes where folders are `senior-*`); [`.cursor/rules/8fa-senior-uiux.mdc`](rules/8fa-senior-uiux.mdc) boot sequence trimmed (REVIEW-CHECKLIST optional by default).
- [`.cursor/rules/complex-project-gate.mdc`](rules/complex-project-gate.mdc) — PM skill paths → `senior-pm`.

---

## 2026-05-06 — PM: `sc-feature-screens` Sprint S-02 closure + S-03 planning

**Driver.** Register continuation after Sprint S-02 (Members benchmark complete): sprint reflection filed, Sprint **S-03** decomposed for Dashboard (`/dashboard`) and Prospects (`/prospects`), Engineer handoff.

**Artifacts touched.**

- [`docs/features/sc-feature-screens/project-register.json`](../docs/features/sc-feature-screens/project-register.json) — `register_version` 10, `status` → `in_progress`, **NA-010**, **AMD-001**, **S-03** roster, **ST-003**.
- [`docs/features/sc-feature-screens/project-register.md`](../docs/features/sc-feature-screens/project-register.md) — mirror refresh.
- [`docs/features/sc-feature-screens/sprints/sprint-03-sc-feature-screens.md`](../docs/features/sc-feature-screens/sprints/sprint-03-sc-feature-screens.md) — sprint plan.
- [`docs/features/sc-feature-screens/units-of-work/WU-009-dashboard-routes-shell.md`](../docs/features/sc-feature-screens/units-of-work/WU-009-dashboard-routes-shell.md), [`WU-010-dashboard-morning-briefing.md`](../docs/features/sc-feature-screens/units-of-work/WU-010-dashboard-morning-briefing.md), [`WU-011-prospects-split-pane.md`](../docs/features/sc-feature-screens/units-of-work/WU-011-prospects-split-pane.md).
- [`docs/features/sc-feature-screens/units-of-work/README.md`](../docs/features/sc-feature-screens/units-of-work/README.md) — Sprint 3 table + dependency graph.
- [`.cursor/registers/projects.json`](registers/projects.json), [`PROJECT-REGISTER.md`](registers/PROJECT-REGISTER.md) — global rollup sync.

---

## 2026-04-27 — Project classification and architectural pattern analysis

**Driver.** `docs/framework/architectural-patterns.md` — a proposal authored to close three latent framework gaps: (1) project type is never named as a machine-readable label; (2) architectural patterns are tracked at the rule level (8FA-* shards) but not at the pattern level (no shopping list); (3) pattern selection happens silently inside the implementation plan with no discrete user-visible gate.

**Design principles applied.** Reuse before invention; default to status quo (incumbent patterns); full analysis only for greenfield/migration/integration; tier-gated cost (~5 min for simple, ~60–90 min for complex); one register, two new artifacts; mechanical where possible (scanner script).

**Open questions resolved per proposal defaults.** (1) `classification.user_review` mandatory at all tiers. (2) `PATTERNS-REGISTRY.md` kept separate from `STANDARDS-REGISTRY.md`. (3) Phase 4.4 runs after multi-persona plan feedback in Phase 4. (4) Migration strangler-fig + ACL set is pre-selected (candidate), not forced.

### What changed — PR 1 (schema and templates)

- **`project-register.schema.json`** — two new top-level optional properties:
  - `classification` — type enum (8 values), confidence, evidence_paths, decided_at, phase_implications, self_review, user_review.
  - `architectural_patterns` — incumbent[], selected[], rejected_with_rationale[], standards_gaps_emitted[], review_path, self_review, user_review.
  - Two new `$defs` (`artifact_self_review`, `artifact_user_review`) to DRY up the sub-object shapes shared across the new fields and future use.
- **`project-register.template.md`** — new "Project classification" and "Architectural patterns" sections (with Selected / Rejected / Standards gaps tables) inserted before "Phase snapshot".
- **New templates:**
  - `project-classification.template.md` — 5-section template (type/confidence, evidence, phase implications, open questions, doc control).
  - `architectural-patterns.template.md` — 8-section template (inputs, incumbent inventory, selection process, selected, rejected, 8FA-* composition, impl plan inputs, doc control).

### What changed — PR 2 (PM-side phase wiring)

- **`project-inception/SKILL.md`** — 6 new phases inserted:
  - Phase 1.8 (classification — PM authors) with taxonomy table and classification-driven skip rules.
  - Phase 1.8.5 (PM self-review on classification — complex/critical only).
  - Phase 1.9 (user gate on classification — all tiers).
  - Phase 4.4 (architectural pattern analysis — Architect subagent, conditional on classification).
  - Phase 4.4.5 (2x Architect self-reviews on patterns — complex/critical only).
  - Phase 4.4.7 (user gate on patterns — runs when Phase 4.4 runs).
  - Phase 4.5 task body updated to receive `architectural-patterns.md` as a hard input.
  - Outputs folder tree updated with new directories/files.
  - Synthesis table updated with new phases 1.8.5 and 4.4.5.
  - Complexity assessment "Mandatory regardless of tier" list updated.
- **`BRIEF-TEMPLATE.md`** — new "Proposed PATTERN-* IDs" table below the 8FA-* IDs table.
- **New files:**
  - `.cursor/contexts/8fa-senior-architect/patterns/PATTERNS-REGISTRY.md` — index of 10 stack-specific cross-links and 14 general pattern rows (all `proposed`; authored on demand per project need).
  - `.cursor/contexts/8fa-senior-architect/patterns/PATTERN-LOOKUP.md` — 16-row situation → recommended starting set table.

### What changed — PR 3 (Architect-side wiring)

- **New skill:** `.cursor/contexts/8fa-senior-architect/skills/pattern-selection/SKILL.md` — 10-step skill: read classification → inventory incumbents → compose candidate pool → score → select ≤ 6 → reject remainder (min 3 rows) → compose against 8FA-* → author ADRs → write document → return paths.
- **New script:** `.cursor/scripts/scan-architectural-patterns.sh` — heuristic scanner detecting 8 patterns (8FA-ARCH-01/02/04, 8FA-TRPC-01, 8FA-DRIZZLE-01, PATTERN-OUTBOX, PATTERN-ACL, 8FA-LLM-01) from suffix grammar, directory presence, and grep. Outputs `architectural-patterns/scan-results.md`. Results are hints; Architect confirms.
- **`8fa-senior-architect/CONTEXT.md`** — Validate checklist gains item #4 (pattern conformance); Deep links gains three new rows (PATTERNS-REGISTRY, PATTERN-LOOKUP, pattern-selection skill).
- **`8fa-senior-architect/SKILLS.md`** — Pattern selection skill added to Planning skills table and Skill selection situation table (two rows).
- **`ARCHITECT-PROJECT-PLAN.md`** — I7 (architectural-patterns.md) added to Inputs table; "Architectural patterns honoured" checkbox added to Definition of Done.
- **`standards-selection/SKILL.md`** — Step 2a inserted: if `architectural-patterns.md` exists, the selected patterns determine the base shard set; standards selection augments rather than replaces.
- **`standards-gap-queue.md`** — filing rule #3 added (Architect Phase 4.4 pattern adoption) and rule #4 added (sprint-close architect review gaps).
- **`unit-of-work.template.md`** — "Patterns realized" row added to the Coding standards matrix.

---

## 2026-04-27 — Sprint-close architect review skill

**Driver.** User-authored prompt identified a gap in the sprint-close lifecycle: `sprint-reflection` covers 6-artifact review competently, but no persona was explicitly asked to check whether the architectural shape of the project still matched foundational artifacts after a sprint shipped, or to detect bottom-up gaps from completion reports that are not yet on paper anywhere.

**Design notes.** Three load-bearing decisions:
1. **Extends, does not replace `sprint-reflection`.** The 6-artifact review (A1–A6) and `reassess-after-sprint-{NN}.md` remain preconditions. This skill runs AFTER them.
2. **Two asymmetric perspectives forced explicitly.** Perspective A (top-down drift: "is this artifact still true?") and Perspective B (bottom-up gaps: "what shipped that's not documented anywhere?") use separate tables with separate evidence requirements, preventing the Architect from defaulting to whichever is easier.
3. **`sprint_architect_reviews[NN]` as the mechanical contract into `rolling-wave-decomposition`.** By persisting `risk_mitigation_wus_proposed[]` as a structured array in the register, Step 2 of `rolling-wave-decomposition` can read it deterministically as a fifth candidate-unit source — no new skill required to consume it.

### What changed

- **New skill:** [`contexts/8fa-senior-pm/skills/sprint-close-architect-review/SKILL.md`](contexts/8fa-senior-pm/skills/sprint-close-architect-review/SKILL.md) — 7-step PM-orchestrated skill. PM runs sprint-reflection first (hard precondition), then spawns a single Architect subagent for §1 (drift) + §2 (gaps) + §3 (risk reconciliation) + §4 (risk-mitigation WU stubs), applies Bias-for-Simplicity guard in PM synthesis, gates on AskQuestion before any writes, then applies amendments and persists `sprint_architect_reviews[NN]` to the register.
- **Schema extension:** `project-register.schema.json` gains:
  - Top-level `sprint_architect_reviews` object (keys = sprint numbers; each entry carries `review_path`, `synthesis_path`, `user_review`, `drift_findings_count`, `gap_findings_count`, `risk_register_changes_count`, `risk_mitigation_wus_proposed[]`, `standards_gap_queue_rows[]`).
  - `amendments[].source_architect_review` string field (back-pointer to the architect-review file that drove an amendment; parallel to the existing `source_reflection` and `source_consultation` fields).
- **`rolling-wave-decomposition` Step 2 updated:** explicitly reads `sprint_architect_reviews["{NN}"].risk_mitigation_wus_proposed[]` as a fifth candidate-unit source when the sprint-close-architect-review skill was run for the closing sprint.
- **`sprint-reflection` updated:** Step 6 Confirm surfaces an optional extension suggestion; new "Optional extension" section after the confirm block explains when to suggest vs. skip the architect review.
- **`SKILLS.md` updated:** new row in the skills registry table; new row in the skill-selection situation table.
- **`.cursorrules` updated:** new trigger-phrase row in the quick reference table.

---

## 2026-04-22 — Mechanical-enforcement pass (deep-research critique #2)

**Driver.** Deep-research critique #2 (full text: [`docs/framework-improvements/deep-research-2-2026-04-22.md`](../docs/framework-improvements/deep-research-2-2026-04-22.md)) flagged that the post-2026-04-21 framework documented the *right* expectations but enforced too few of them mechanically. Engineers and PMs could still ship a "complete" WU with no evidence row, mutate `status` without recording a transition, or skip the cross-cutting touchpoints block in a clarification batch — all without anything failing.

**Design doc.** [`docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md`](../docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md) — the full applied / documented / declined classification per critique recommendation, plus the 10-workstream rollout plan (W1–W10).

### What changed

**W1 — Schema traceability extension.** `project-register.schema.json` gains:
- Top-level `evidence_artifacts[]` (id pattern `^EV-[0-9]{3,}$`, with `wu_id`, `acceptance_id`, `verification_method`, `command`, `expected_condition`, `actual_result`, `verdict`, `recorded_at`, `commit_hash`).
- Top-level `state_transitions[]` (id pattern `^ST-[0-9]{3,}$`, with `scope`, `subject_id`, `from_state`, `to_state`, `at`, `actor`, `evidence_id`, `decision_id`, `note`).
- WU-level fields: `acceptance_ids[]`, `evidence_ids[]`, `completion_report_id`, `completion_report_path`, `verifier_command`, `forbidden_dependencies[]`, `architecture_exemplars[]`, `must_not_touch_paths[]`, `fitness_tests_required[]`, `extension_surface`, `core_contract_touched`.
- JSON Schema 2020-12 `if/then`: when `WU.status == "complete"`, both `evidence_ids` (≥ 1 item) and `completion_report_id` are required.

**W2 — State machine + validators.** New scaffolding:
- [`.cursor/state-machine/wu-lifecycle.{yml,json}`](state-machine/wu-lifecycle.yml), [`sprint-lifecycle.{yml,json}`](state-machine/sprint-lifecycle.yml), [`project-lifecycle.{yml,json}`](state-machine/project-lifecycle.yml). YAML is the human-edited source; JSON siblings are kept in lock-step (drift-checked when PyYAML is installed).
- [`.cursor/scripts/validate-state-transitions.sh`](scripts/validate-state-transitions.sh) — `--branch | --staged | --file PATH` modes; replays `state_transitions[]` and asserts every WU/sprint/project status change has a matching, legal row attributed to the right owner with required evidence.
- [`.cursor/scripts/validate-project-register.sh --check-evidence`](scripts/validate-project-register.sh) — extends register validation to refuse the file when a `complete` WU has any AC-NN with no matching `evidence_artifacts[]` row.
- [`.cursor/scripts/pre-commit/run-checks.sh`](scripts/pre-commit/run-checks.sh) — composable pre-commit hook wrapping all three validators.

**W3 — Evidence manifest enrichment.** [`prompts/templates/completion-report.template.md`](prompts/templates/completion-report.template.md) now ships:
- An extended Acceptance criteria coverage matrix (`Verification method`, `Expected condition`, `Actual result` columns).
- A machine-readable `evidence_artifacts:` YAML block at the end of the report — the engineer's authoritative manifest the PM ports verbatim into the register's `evidence_artifacts[]` before flipping the WU to `complete`. Required by [`completion-report` skill](contexts/8fa-senior-engineer/skills/completion-report/SKILL.md) Hard Rule #10.

**W4 — Cross-cutting touchpoints in every clarification batch.** [`templates/clarification-batch.template.md`](contexts/8fa-senior-pm/templates/clarification-batch.template.md) gains a mandatory 6-row `## Cross-cutting touchpoints` table (auth/session, `idsite` tenancy, data migration/backfill, observability/SLOs, performance/cost, rollback/feature flag) — the structural complement of the sprint-open Cross-Cutting Preflight (R3). Required by [`scope-clarification` skill](contexts/8fa-senior-pm/skills/scope-clarification/SKILL.md) Hard Rule #8 and `8fa-senior-pm.mdc` Hard Rule #20.

**W5 — Architecture-constraint front matter on every WU.** Both WU templates ([`unit-of-work.template.md`](prompts/templates/unit-of-work.template.md), [`work-unit-lightweight.template.md`](prompts/templates/work-unit-lightweight.template.md)) gain `forbidden_dependencies[]`, `must_not_touch_paths[]`, `fitness_tests_required[]` (lightweight stops here), and the standard template adds `architecture_exemplars[]`, `extension_surface`, `core_contract_touched`. The standard template also grows §13.4a "Architecture constraints" prose-rendering. The [`unit-handoff` skill](contexts/8fa-senior-pm/skills/unit-handoff/SKILL.md) Hard Rule #9 requires inlining these verbatim into the Mode B prompt; `8fa-senior-pm.mdc` Hard Rule #19 forces the lightweight-mode disqualification when `core_contract_touched` or `extension_surface` is true.

**W6 — Eight real Semgrep rules + fixtures.** Replaces the previous placeholders. All rules ship with at least one `pass/` and one `fail/` fixture and an `ERROR` severity:
- `8fa-be/8fa-be-tenant-no-bare-find.yml` — blocks `findAll/find/first/get` on tenant-scoped models without an `idsite` filter.
- `8fa-be/8fa-be-no-static-service-locator.yml` — bans `\Config\Services::*` inside Controller/Service/Model bodies.
- `8fa-fe/8fa-fe-no-inline-imports.yml` — bans `await import()` inside function bodies.
- `8fa-fe/8fa-fe-exhaustive-switch.yml` — requires a `default` arm with an exhaustiveness check on string-literal switches.
- `8fa-sec/8fa-sec-04-no-pii-in-logs.yml` — blocks logging of PII-suggestive variables / strings without `Pii::redact()`.
- `8fa-sec/8fa-sec-08-no-hardcoded-secrets.yml` — blocks long string literals assigned to secret-named variables / keys (PHP + TS).
- `8fa-data/8fa-data-no-cross-db-mixing.yml` — blocks mixing `$this->db` and `$this->clickhouse` in the same method outside a Repository.
- `8fa-qs/8fa-qs-test-naming.yml` — blocks `test1` / `testIt` / `testFoo` style PHPUnit test names.

**W7 — Framework eval harness.** [`.cursor/framework-evals/run-evals.sh`](framework-evals/run-evals.sh) runs:
- Traceability fixtures: `good-register.json` passes the validators; `bad-register-missing-evidence.json` is rejected by `--check-evidence`.
- State-machine fixtures: legal `pending → in_progress` passes; `pending → complete` (skips QA) and `complete → in_progress` (illegal reopen) are rejected.
- Clarification fixtures: `good-batch.md` contains the `## Cross-cutting touchpoints` section; `bad-batch-missing-touchpoints.md` does not.
- Sample WU front-matter check.
- Semgrep rule fixture replay (skipped locally if `semgrep` isn't installed; CI image installs it).

**W8 — CI integration.** [`bitbucket-pipelines.yml`](../bitbucket-pipelines.yml) PR pipeline gains 4 mechanical-enforcement steps:
1. `Project register validation` (`validate-project-register.sh --all --check-evidence`).
2. `State transition validator` (`validate-state-transitions.sh --branch`).
3. `Standards-checks (Semgrep)` (`.cursor/standards-checks/run.sh --changed`).
4. `Framework evals (when .cursor/ touched)` — conditional on `.cursor/` changes, full `run-evals.sh`.

**W9 — Walkthroughs + persona docs.** This file plus:
- [`HOW-THE-FRAMEWORK-WORKS.md`](../HOW-THE-FRAMEWORK-WORKS.md) (root walkthrough): added 7th lifecycle promise (mechanical CI enforcement) + new cheatsheet rows for state transitions, evidence completeness, cross-cutting touchpoints, architecture constraints, Semgrep rules, eval harness, CI gates.
- [`HOW-THE-FRAMEWORK-WORKS.md`](HOW-THE-FRAMEWORK-WORKS.md) (in-context cheat sheet): added §6 PM Hard Rules #14–#17 and Engineer Hard Rule #7; extended §1 artifact map with the mechanical-enforcement scaffolding tree.
- [`.cursorrules`](../.cursorrules): "Top 12" → "Top 15" non-negotiables — adds state transitions, mechanical standards-checks, and framework-meta CI gating.
- [`8fa-senior-pm.mdc`](rules/8fa-senior-pm.mdc): Hard Rules #17–#20 (state-transition recording, evidence completeness on complete WUs, WU architecture constraints, mandatory cross-cutting touchpoints in clarification batches).
- [`contexts/8fa-senior-pm/CONTEXT.md`](contexts/8fa-senior-pm/CONTEXT.md): new "Mechanical-enforcement conventions (M1–M4 — applied 2026-04-22)" section + Links table additions.
- [`contexts/8fa-senior-pm/INDEX.md`](contexts/8fa-senior-pm/INDEX.md): new §6.6 "Mechanical-enforcement conventions" quick reference.

**W10 — Source critique + design doc.** Critique copied to [`docs/framework-improvements/deep-research-2-2026-04-22.md`](../docs/framework-improvements/deep-research-2-2026-04-22.md); design doc with applied / documented / declined classification at [`docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md`](../docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md).

### Migration notes

- **PyYAML is now soft-required for the validators.** Without it, `validate-state-transitions.sh` falls back to the `.json` siblings of the state-machine YAMLs. The CI image installs PyYAML; the JSON siblings exist for developer machines that don't.
- **`ajv-cli` is now soft-required for full JSON Schema 2020-12 validation.** Without it, register validation falls back to `jq`-based shape checks and a warning is printed. The CI image installs `ajv-cli` + `ajv-formats`.
- **No project-register format break.** All new fields are additive. Existing registers continue to validate; the `if/then` evidence requirement only fires once a WU's `status` flips to `complete`.

### Verification

```bash
bash .cursor/framework-evals/run-evals.sh
# expected: passed: 9, failed: 0  (semgrep replay skipped if not installed locally)
```

---
