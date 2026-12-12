# Handoff Protocol — PM → Architect (Project Plan / Decomposition / Over-architecture)

> **Layer:** Agnostic
> **Producing persona:** PM (`8fa-senior-pm`)
> **Receiving persona:** Architect (`8fa-senior-architect`)
> **Receiving Authoring Constraint:** [`../../8fa-senior-architect/CONTEXT.md`](../../8fa-senior-architect/CONTEXT.md) — section "Authoring Constraint — Project Plan / Risk Plan (PM)"
> **Artifacts in scope:** `project-plan.md`, `risk-management-plan.md`, `units-of-work/README.md`, `units-of-work/{PREFIX}-NN-*.md`

This protocol governs every PM → Architect handoff for project plan validation, decomposition, security-triage routing, over-architecture check, and the Architect review summary.

---

## Hard Constraints (non-negotiable)

1. **The PM owns the plan and risk register.** Architect proposes changes; PM applies them.
2. **The Architect owns 8FA-* selection, decomposition seams, and the Architect review summary.** PM cannot override these without escalation back to the Architect.
3. **The plan must open with the rendered non-technical executive summary** from [`../templates/non-technical-summary.snippet.md`](../templates/non-technical-summary.snippet.md).
4. **No work units in the project plan.** The plan describes phases and milestones; work units live under `units-of-work/`. The first sprint of work units is decomposed during Phase 8 of inception, **rolling-wave**.
5. **The Architect MUST run** the security-triage checklist and the over-architecture check before the plan is considered validated. Both verdicts are recorded in the Architect review summary.
6. **Disagreement is routed via clarification batch** ([`../templates/clarification-batch.template.md`](../templates/clarification-batch.template.md)) back to the PM. Defaults applied for unanswered must-answer questions are logged to the project register `decisions[]`.
7. **The PM updates the project register** when the Architect review lands; Architect tells the PM what `next_action` should become and the PM writes it.

---

## Inputs (what the PM hands over)

| # | Artifact | Required? | Path |
|---|----------|-----------|------|
| I1 | Project background (with non-tech exec summary) | Yes | `docs/features/{slug}/project-background.md` |
| I2 | Project plan (draft, with non-tech exec summary) | Yes | `docs/features/{slug}/project-plan.md` |
| I3 | Risk management plan (draft) | Yes | `docs/features/{slug}/risk-management-plan.md` |
| I4 | Quality plan | Recommended | `docs/features/{slug}/quality-plan.md` |
| I5 | Security plan | If included | `docs/features/{slug}/security-plan.md` |
| I6 | Project register (current) | Yes | `docs/features/{slug}/project-register.{md,json}` |
| I7 | Architectural patterns document | If Phase 4.4 ran | `docs/features/{slug}/architectural-patterns.md` |

---

## Expected outputs (what the Architect returns)

| # | Artifact | Path |
|---|----------|------|
| O1 | Architect review summary with verdict (Ready / Ready with conditions / Needs revision) and ARCH-NN findings | `docs/features/{slug}/units-of-work/ARCHITECT-REVIEW-SUMMARY.md` |
| O2 | Units-of-work index (rolling-wave: full detail for next sprint only) | `docs/features/{slug}/units-of-work/README.md` |
| O3 | Per-unit files for the next sprint | `docs/features/{slug}/units-of-work/{PREFIX}-NN-*.md` (one per unit, 0.5–2 man-days each) |
| O4 | Security triage verdict (clear / flagged) and over-architecture verdict (SA-01 flag count + SA-02 contract hygiene check) | Inside O1 |
| O5 | Recommended `next_action` for the PM register | Inside O1, summary block |

---

## Definition of Done

- [ ] Architect review summary exists with verdict and numbered findings (ARCH-NN).
- [ ] Units-of-work index exists with dependency graph (Mermaid + ASCII).
- [ ] First-sprint unit files exist with all three standards matrices stubbed **and a "Patterns realized" row in each unit's coding standards matrix**.
- [ ] Security triage verdict recorded (clear / flagged).
- [ ] Over-architecture verdict recorded (8FA-SA-01 + 8FA-SA-02 outcome).
- [ ] **Architectural patterns honoured** — if `architectural-patterns.md` exists (I7), every unit that touches the affected area cites the selected pattern IDs in its coding standards matrix. No new pattern ID appears without a corresponding ADR.
- [ ] Architect's recommended next_action is written down for the PM.
- [ ] PM has updated `project-register.{md,json}` and the global aggregator.

---

## Prompt Template (PM uses this when handing off)

Copy-paste into the Architect activation:

```markdown
@architect — handoff: Project Plan + Decomposition

Layer: 8figure-specific
Project: {Project Name} (`docs/features/{slug}/`)
Tier: simple | medium | complex | critical
Register: `docs/features/{slug}/project-register.json` (version {N})

I am handing you these artifacts for review and Phase 8 decomposition (rolling-wave: next sprint only):

- Background: `docs/features/{slug}/project-background.md`
- Plan: `docs/features/{slug}/project-plan.md`
- Risk plan: `docs/features/{slug}/risk-management-plan.md`
- Quality plan: `docs/features/{slug}/quality-plan.md` (if included)
- Security plan: `docs/features/{slug}/security-plan.md` (if included)

Per the Authoring Constraint in your CONTEXT.md, you MUST:

1. Run the security triage checklist; record verdict.
2. Run the over-architecture check (8FA-SA-01 + 8FA-SA-02); record verdict.
3. Confirm or revise 8FA-* IDs in each upcoming unit's coding standards matrix.
4. Decompose ONLY the first sprint into units (0.5–2 man-days each); leave future sprints as one-line goals in the units-of-work index.
5. File `units-of-work/ARCHITECT-REVIEW-SUMMARY.md` with verdict, ARCH-NN findings, and a recommended next_action for the PM register.

If you find the plan is missing required information, do NOT improvise — raise a clarification batch to me using `.cursor/contexts/8fa-senior-pm/templates/clarification-batch.template.md` (3–5 questions, must-answer carries default_assumption).

Reply when O1–O5 are complete.
```

---

## After receipt (PM checklist)

- [ ] Read O1 (Architect review summary).
- [ ] Apply Architect-proposed plan / risk changes (PM owns the edit).
- [ ] If verdict is **Ready with conditions**, log conditions as `decisions[]` and assign owners.
- [ ] If verdict is **Needs revision**, advance `next_action` to the revision owner and re-handoff after revision.
- [ ] Bump `register_version`, `last_updated`, and `next_action` in `project-register.{md,json}`.
- [ ] Mirror to `.cursor/registers/projects.json` + `PROJECT-REGISTER.md`.
- [ ] If decomposition complete, plan the first sprint via [`../skills/rolling-wave-decomposition/SKILL.md`](../skills/rolling-wave-decomposition/SKILL.md).
