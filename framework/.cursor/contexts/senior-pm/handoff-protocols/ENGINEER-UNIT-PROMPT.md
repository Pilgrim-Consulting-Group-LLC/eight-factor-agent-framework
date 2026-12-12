# Handoff Protocol — PM → Engineer (Unit-of-Work / Brief)

> **Layer:** Agnostic
> **Producing persona:** PM (`8fa-senior-pm`)
> **Receiving persona:** Engineer (`8fa-senior-engineer`)
> **Receiving Authoring Constraint:** [`../../8fa-senior-engineer/CONTEXT.md`](../../8fa-senior-engineer/CONTEXT.md) — section "Authoring Constraint — Unit-of-Work / Brief (PM)"
> **Artifacts in scope:** unit-of-work files, briefs, implementation prompts (Mode B from `unit-handoff` skill)

This protocol governs every PM → Engineer handoff for unit implementation. It applies whether the engineer is human or AI, whether the unit comes from project inception or from a single brief.

---

## Hard Constraints (non-negotiable)

1. **The PM (and Architect) own scope and 8FA-* selection.** Engineer implements within those boundaries.
2. **The unit MUST have §13 AI Implementation Notes** populated when the engineer is an AI agent (entry points, files to create / modify, files NOT to touch, commands to run, decision rules for ambiguity). For human engineers §13 is recommended.
3. **The acceptance criteria are testable** and live inside the unit. If they are vague, the PM revises before handoff — the engineer does not.
4. **In-scope paths are explicit.** Anything outside is out of scope; if the engineer needs to touch out-of-scope code, raise a clarification batch first.
5. **The engineer files a completion report** ([`../../../prompts/templates/completion-report.template.md`](../../../prompts/templates/completion-report.template.md)) with §V evidence (paste / URL / commit hash) for every mandatory gate, 8FA-* IDs cited, and the unit ID + outcome.
6. **The PM updates the project register** when the unit lands; engineer surfaces the unit ID and outcome in the completion report so the PM can advance `sprints[].work_units[].status` cleanly.
7. **Prompt verification pass — inlined rule text.** The PM extracts the verbatim text of the top 1–3 rules from each cited 8FA-* shard and inlines them into the prompt under the `### Inlined rule excerpts` block (per [`../skills/unit-handoff/SKILL.md`](../skills/unit-handoff/SKILL.md) Hard Rule #7). The Engineer must not start work if that block is empty; route back to the PM.
8. **Engineer comprehension confirmation.** The Engineer's first reply to the prompt confirms: read §13, read inlined rules, will run the WU `verifier_command` (per [`../../8fa-senior-engineer/skills/completion-report/SKILL.md`](../../8fa-senior-engineer/skills/completion-report/SKILL.md) rule #2 / §V row V0) plus the stack-mandatory gates (rule #3), will raise a clarification batch instead of guessing on ambiguity.

---

## Inputs (what the PM hands over)

| # | Artifact | Required? | Path |
|---|----------|-----------|------|
| I1 | Unit of work file (with §13 AI Implementation Notes if AI engineer) | Yes (or brief in I2) | `docs/features/{slug}/units-of-work/{PREFIX}-NN-*.md` |
| I2 | Brief (alternative for single-unit work outside a project package) | Yes (or unit in I1) | Inline (uses [`../BRIEF-TEMPLATE.md`](../BRIEF-TEMPLATE.md)) |
| I3 | 8FA-* shards to load | Yes | Listed in unit's coding standards matrix |
| I4 | Verification template + repo commands | Yes | [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md), [`../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../8fa-delivery-workflows/REPO-COMMANDS.md) |
| I5 | Project register (current) | Yes | `docs/features/{slug}/project-register.{md,json}` |

---

## Expected outputs (what the Engineer returns)

| # | Artifact | Path |
|---|----------|------|
| O1 | Code changes inside in-scope paths only | (in repo) |
| O2 | Tests per unit's "How to test" table | (in repo per stack — `backend/tests/`, `frontend/test/`, etc.) |
| O3 | Verification evidence | Per [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) |
| O4 | Completion report with unit ID, 8FA-* IDs, evidence, post-impl notes, AND acceptance criteria coverage matrix mapping every WU `acceptance_ids[]` value to ≥ 1 §V row (R6) | Per [`../../../prompts/templates/completion-report.template.md`](../../../prompts/templates/completion-report.template.md) |
| O5 | Status update for the PM register | Inside O4 (state new `sprints[].work_units[].status`, blockers if any) |

---

## Definition of Done

- [ ] Code changes only inside in-scope paths.
- [ ] Tests in the named layers from the unit's "How to test" table.
- [ ] Verification evidence captured.
- [ ] Completion report filed citing 8FA-* IDs.
- [ ] Engineer's status update for the register is included.
- [ ] PR description follows [`../../../../docs/framework/PR-CHECKLIST.md`](../../../../docs/framework/PR-CHECKLIST.md).
- [ ] PM has updated `sprints[].work_units[].status` in the per-project register.

---

## Prompt Template (PM uses this when handing off — Mode B / AI-engineer-friendly)

This template is what [`../skills/unit-handoff/SKILL.md`](../skills/unit-handoff/SKILL.md) Mode B emits. Copy-paste into a fresh Engineer activation.

```markdown
@engineer — handoff: Unit of Work {PREFIX}-{NN} — {Title}

Layer: 8figure-specific
Project: {Project Name} (`docs/features/{slug}/`)
Sprint: S-{NN} (`docs/features/{slug}/sprints/sprint-{NN}-{slug}.md`)
Unit file: `docs/features/{slug}/units-of-work/{PREFIX}-{NN}-{slug}.md`
Register: `docs/features/{slug}/project-register.json` (version {N})

What to build: see §1 (At a glance) and §6 (Description of work to be performed) in the unit file.

In scope (paths): see §6 of the unit.
Out of scope: see §6 of the unit. Do NOT touch anything outside the in-scope list.

8FA-* shards to load (only these — do not load others unless they are companions cited inside): see the unit's coding standards matrix.

Acceptance criteria: §11 (Exit criteria) of the unit.

How to verify: §8 (How to test the work) of the unit. Use repo commands from `.cursor/contexts/8fa-delivery-workflows/REPO-COMMANDS.md`.

AI Implementation Notes: §13 of the unit — entry points, files to create/modify, files NOT to touch, commands, decision rules for ambiguity.

Per the Authoring Constraint in your CONTEXT.md:
- Implement bounded changes inside the in-scope paths.
- File a completion report per `.cursor/prompts/templates/completion-report.template.md`.
- Surface the unit ID + outcome + new status (complete | blocked | deferred) so the PM can advance the project register.
- If the unit is missing §13 or you find acceptance criteria are not testable, do NOT improvise — raise a clarification batch to me using `.cursor/contexts/8fa-senior-pm/templates/clarification-batch.template.md`.

Reply with O1–O5 when complete.
```

---

## After receipt (PM checklist)

- [ ] Read O4 (completion report).
- [ ] Update `sprints[].work_units[].status` for this WU in the per-project register.
- [ ] If the WU was the last one in the sprint, queue [`../skills/sprint-reflection/SKILL.md`](../skills/sprint-reflection/SKILL.md) before the next sprint can be decomposed.
- [ ] If the engineer raised a clarification batch, log defaults applied (if any) to `decisions[]`.
- [ ] If the engineer flagged a standards gap (per `## Pre-flight standards gaps` or `## Standards feedback`), notify the Standards Process Engineer.
- [ ] Bump `register_version`, `last_updated`, and `next_action`.
- [ ] Mirror to `.cursor/registers/projects.json` + `PROJECT-REGISTER.md`.
