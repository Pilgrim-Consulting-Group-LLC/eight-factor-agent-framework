# Handoff Protocol — PM → QA (Quality Plan / QA Audit)

> **Layer:** Agnostic
> **Producing persona:** PM (`8fa-senior-pm`)
> **Receiving persona:** QA (`8fa-senior-qa`)
> **Receiving Authoring Constraint:** [`../../8fa-senior-qa/CONTEXT.md`](../../8fa-senior-qa/CONTEXT.md) — section "Authoring Constraint — Quality Plan (PM)"
> **Artifacts in scope:** `quality-plan.md`, `units-of-work/QA-AUDIT-SUMMARY.md`

This protocol governs every PM → QA handoff for quality plan authoring and per-unit QA audit.

---

## Hard Constraints (non-negotiable)

1. **The PM owns scope and acceptance criteria.** QA owns quality objectives (QO-NN), test layers, gates, and 8FA-QS-* mapping.
2. **The plan must open with the rendered non-technical executive summary** from [`../templates/non-technical-summary.snippet.md`](../templates/non-technical-summary.snippet.md).
3. **Quality objectives are numbered (QO-01, QO-02, …)** and must be measurable. "Better quality" is not an objective; "P95 INP < 200ms on the dashboard route" is.
4. **Each QO maps to a test layer** — unit, integration, API/smoke, manual/HITL, regression — and to one or more 8FA-QS-* shards.
5. **The QA audit summary verdict is one of**: Ready / Ready with conditions / Needs revision. Conditions are enumerated and traced to specific units.
6. **Disagreement is routed via clarification batch** ([`../templates/clarification-batch.template.md`](../templates/clarification-batch.template.md)) back to the PM. QA does not silently rewrite acceptance criteria.
7. **The PM updates the project register** when the quality plan and QA audit land.
8. **QA reviews completion reports against the [`completion-report.template.md`](../../../prompts/templates/completion-report.template.md)** (R6 — deep-research feedback). The Engineer's report is checked for: (a) §V row V0 (canonical `verifier_command`) was actually run with real evidence, (b) every `acceptance_ids` value from the WU front matter has at least one supporting evidence row in the §V Acceptance criteria coverage matrix, (c) stack-mandatory rows are not silently `N-A` when the unit touched that stack. QA rejects reports where AC coverage is missing rather than auto-rewriting them.

---

## Inputs (what the PM hands over)

| # | Artifact | Required? | Path |
|---|----------|-----------|------|
| I1 | Project background | Yes | `docs/features/{slug}/project-background.md` |
| I2 | Project plan | Yes | `docs/features/{slug}/project-plan.md` |
| I3 | Security plan | If included | `docs/features/{slug}/security-plan.md` |
| I4 | Units-of-work index + per-unit files | Yes (for audit) | `docs/features/{slug}/units-of-work/` |
| I5 | Project register (current) | Yes | `docs/features/{slug}/project-register.{md,json}` |
| I6 | Engineer completion report (per unit, when reviewing post-implementation) | Yes (post-impl) | `docs/features/{slug}/units-of-work/{PREFIX}-NN-completion-report.md` per [`completion-report.template.md`](../../../prompts/templates/completion-report.template.md) |

---

## Expected outputs (what QA returns)

| # | Artifact | Path |
|---|----------|------|
| O1 | Quality plan (with executive summary, numbered QO-NN, test layers, gates per project phase / sprint, 8FA-QS-* mapping) | `docs/features/{slug}/quality-plan.md` |
| O2 | Per-unit quality matrix populated in each `units-of-work/{PREFIX}-NN-*.md` | (in unit files) |
| O3 | QA audit summary with verdict and AUD-NN findings | `docs/features/{slug}/units-of-work/QA-AUDIT-SUMMARY.md` |
| O4 | Recommended `next_action` for the PM register | Inside O3 summary block |

---

## Definition of Done

- [ ] Quality plan exists with non-tech exec summary and ≥ 3 numbered QO-NN.
- [ ] Each QO has a test layer and 8FA-QS-* mapping.
- [ ] Each unit's quality matrix has ≥ 1 row referencing a QO-NN or 8FA-QS-* shard.
- [ ] QA audit summary exists with verdict and numbered AUD-NN findings.
- [ ] If verdict is "Ready with conditions", conditions are enumerated and traced to specific units.
- [ ] QA's recommended next_action is written down for the PM.
- [ ] PM has updated `project-register.{md,json}` and the global aggregator.

---

## Prompt Template (PM uses this when handing off)

```markdown
@qa — handoff: Quality Plan + QA Audit

Layer: 8figure-specific
Project: {Project Name} (`docs/features/{slug}/`)
Tier: simple | medium | complex | critical
Register: `docs/features/{slug}/project-register.json` (version {N})

I am handing you these artifacts for the quality plan and per-unit QA audit:

- Background: `docs/features/{slug}/project-background.md`
- Plan: `docs/features/{slug}/project-plan.md`
- Security plan: `docs/features/{slug}/security-plan.md` (if included)
- Units of work: `docs/features/{slug}/units-of-work/`

Per the Authoring Constraint in your CONTEXT.md, you MUST:

1. Author `quality-plan.md` opening with the non-technical exec summary; number QOs; map test layers and 8FA-QS-* shards.
2. Populate the quality matrix in each unit file (≥ 1 row each).
3. File `units-of-work/QA-AUDIT-SUMMARY.md` with a verdict (Ready / Ready with conditions / Needs revision), AUD-NN findings, and a recommended next_action for the PM register.

If a unit's acceptance criteria are not testable, raise a clarification batch to me using `.cursor/contexts/8fa-senior-pm/templates/clarification-batch.template.md`. Do not rewrite them yourself.

Reply when O1–O4 are complete.
```

---

## After receipt (PM checklist)

- [ ] Read O3 (QA audit summary).
- [ ] If verdict is "Ready with conditions", log conditions as `decisions[]` and assign owners.
- [ ] If verdict is "Needs revision", advance `next_action` to the revision owner and re-handoff after revision.
- [ ] Bump `register_version`, `last_updated`, and `next_action` in `project-register.{md,json}`.
- [ ] Mirror to `.cursor/registers/projects.json` + `PROJECT-REGISTER.md`.
