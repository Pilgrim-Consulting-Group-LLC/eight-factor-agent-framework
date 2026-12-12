# Skill: Scope clarification

Conduct structured Q&A with the user to fill gaps in a project background or raw feature request until sufficient detail exists for project analysis. Prevents the common failure of starting planning with an under-specified background.

## Non-negotiables (Hard Rules)

1. **Cap is 3–5 questions per batch.** The 6th question is deferred unless the user explicitly asks for it now.
2. **Every batch is one file** under `docs/features/{project-slug}/clarification-batches/batch-NN-{slug}.md` using [`../../templates/clarification-batch.template.md`](../../templates/clarification-batch.template.md). Never present questions only in chat — they leave no audit trail.
3. **Each `must_answer` question carries a `default_assumption`. Default-application is a SAME-EDIT operation** (R4 — deep-research feedback). If a default is applied OR an answer is binding, the PM MUST in the same edit:
   - allocate a `DEC-NNN` and write the JSON `decisions[]` entry in `project-register.json` (with `affected_artifacts`, `recorded_by`, `source_batch`, `source_clarification_id`),
   - fill the `Emitted decision ID` field on the question and the `Emitted DEC-ID` column in the batch's Resolution log,
   - bump `register_version` and stamp `last_updated`.
   Splitting these into separate edits is forbidden — answers that don't have a stable DEC-NNN don't survive reinterpretation by later agents.
4. **Don't repeat questions** that prior batches already answered. Scan `clarification-batches/` before authoring.
5. **Never block on nice-to-have** (`must_answer: false`) questions. Roll them forward; do not gate the milestone.
6. **Plain language only** in question text. No 8FA-* IDs or framework jargon — those belong in the **Update plan** table, not in the question.
7. **High-blast-radius interrupt exception** (R5 — deep-research feedback). If a question discovered mid-batch carries `blast_radius: cross-cutting` or `blast_radius: SEC-surface`, the 3–5-question cap (Hard Rule #1) is **interrupted**, not deferred. Two valid responses:
   1. Append the question as Q-(N+1) in the current batch even if it pushes the batch above five — and surface it to the user immediately rather than rolling it to the next batch, OR
   2. Open a new "interrupt" batch (`batch-NN-{slug}-INTERRUPT.md`) immediately and pause the current batch until the interrupt resolves.
   The PM picks the lighter-weight option (usually #1). Cross-cutting and SEC-surface ambiguities are precisely the ones that get expensive when deferred; batching is a default, not an absolute. The exception is logged in the batch's Resolution log Notes column.
8. **Cross-cutting touchpoints block is mandatory** (mechanical-enforcement, deep-research-2 / M4). Every clarification batch MUST fill the six-row `Cross-cutting touchpoints` block in the batch template — Auth / session / 2FA / OAuth, `agencyId` / `clientId` tenant isolation, Drizzle migration / backfill, Observability / SLOs / correlation, Performance / cost, Rollback / feature flag. Each row is `touched: yes` / `touched: no`. Any `touched: yes` row MUST cite an addressing question (`question_id: Q?`) — and if no such question exists, the PM either adds one to the current batch or opens an interrupt batch (per Hard Rule #7). The block is the structural complement to the WU template's `Cross-cutting concerns preflight`: the batch surfaces the issue at scope time, the WU surfaces the same issue at implementation time, and QA / Architect reviews verify the two views agree. Skipping the block (or filling it with placeholders) is a planning bug that makes the batch ineligible to move out of `Open`.

## When to use

- After Phase 1 of project inception (background drafted) when PM suspects gaps remain
- Before writing a project plan, when the background feels thin
- When a raw feature request arrives and needs structured elicitation before brief or inception
- When a user provides a high-level idea and the PM needs to turn it into actionable requirements
- Activation phrases: "clarify scope" / "scope Q&A" / "is this enough detail?" / "what else do I need to know?" / "scope clarification"

## Inputs

- The current project background document, feature request, or user description
- Optionally: the project inception complexity table (Simple / Medium / Complex / Critical) from [`../project-inception/SKILL.md`](../project-inception/SKILL.md)

## Outputs

1. Updated background document with gaps filled
2. Scope clarification summary (see output format below)

---

## Mandatory information categories

All eight categories must have at least a minimal answer before the PM declares the background ready for analysis. The PM uses judgment to decide whether the depth within each category is sufficient for the project's complexity tier.

| # | Category | Core question | Sufficient when |
|---|----------|---------------|-----------------|
| 1 | **Problem statement** | What specific problem or gap does this solve? | The problem is concrete and distinguishable from the solution |
| 2 | **Stakeholders** | Who is affected, who decides, who builds? | At minimum: end-user impact and decision-maker identified |
| 3 | **Success criteria** | How will we know this worked? | At least one measurable outcome stated |
| 4 | **Scope boundary** | What is explicitly in and out? | In-scope items listed; at least one explicit non-goal |
| 5 | **Technical context** | Which layers, services, or data stores are involved? | Enough to estimate complexity tier and identify affected stacks |
| 6 | **Constraints** | Timeline, budget, regulatory, or technical limitations? | Known constraints stated; "none known" is acceptable if honest |
| 7 | **Dependencies** | What must exist or be true before this can start? | Blocking dependencies identified or explicitly declared absent |
| 8 | **Risk indicators** | Auth/tenant/PII/payment/schema-migration involvement? | Each indicator answered Y/N so complexity tier can be assessed |

### Depth calibration by complexity tier

| Tier | Depth expectation |
|------|-------------------|
| **Simple** | One-sentence answers per category are acceptable |
| **Medium** | Each category should have a paragraph or concrete list |
| **Complex** | Each category needs specific detail — named systems, enumerated risks, measurable thresholds |
| **Critical** | Full detail required — threat surfaces, data classifications, regulatory citations, explicit sign-off criteria |

---

## Q&A loop

### Step 1 — Read

Read the current background or request in full.

### Step 2 — Assess

Score each mandatory category:

| Status | Meaning |
|--------|---------|
| **Complete** | Category is answered at sufficient depth for the estimated complexity tier |
| **Partial** | Category is mentioned but lacks depth or specificity |
| **Missing** | Category has no coverage at all |

### Step 3 — Generate questions

For Partial and Missing categories, draft focused questions. Prioritize:

1. **Blocking gaps** (Missing categories) — these prevent complexity assessment
2. **Depth gaps** (Partial categories) — these may cause rework later

### Step 4 — Present

Author one batch file per round using [`../../templates/clarification-batch.template.md`](../../templates/clarification-batch.template.md):

- Save under `docs/features/{project-slug}/clarification-batches/batch-NN-{slug}.md` (NN zero-padded).
- 3–5 questions, plain language, one decision per question.
- Each `must_answer: true` question MUST carry a `default_assumption` — the safe, reversible value the PM will apply if no answer arrives.
- Present the batch to the user; do not present all gaps at once — a wall of questions discourages engagement.

### Step 5 — Incorporate (and log defaults — SAME EDIT)

When the user answers, update the background document (or draft) with the answers. Place information in the appropriate section of the background template if one exists.

When a `must_answer` question is unanswered after the agreed window, apply the recorded default. **Per Hard Rule #3, the JSON `decisions[]` entry, the `Emitted DEC-ID` columns on the batch, and the register `register_version` / `last_updated` bump are written in the SAME EDIT as the default-application.** The same rule applies when an *answer* (not a default) is binding (e.g. picks an architecture, selects a vendor, sets a tenancy posture):

```jsonc
// project-register.json — decisions[] entry (added in the SAME edit as the default-application)
{
  "id": "DEC-NNN",                          // emitted_decision_id from the question
  "date": "YYYY-MM-DD",
  "summary": "Default applied for {batch-id}/{question-id}: {one line}",
  "affected_artifacts": ["project-background.md", "project-plan.md"],
  "recorded_by": "PM",
  "source_batch": "batch-NN-{slug}.md",
  "source_clarification_id": "batch-NN-{slug}#Q3",
  "rationale": "Default applied per scope-clarification skill Hard Rule #3 after window expired"
}
```

If splitting into separate edits is unavoidable (e.g. tooling limitation), the PM MUST file an amendment to that effect — but the framework default is one atomic edit per default-application.

### Step 6 — Re-assess

Score all categories again. If any mandatory category is still Missing, return to Step 3. If all are at least Partial, proceed to Step 7.

### Step 7 — Declare readiness

When all categories are at least Partial and the PM judges depth is sufficient for the complexity tier, produce the scope clarification summary and declare the background ready for project analysis.

---

## Output format

Append to or produce alongside the background document:

```markdown
## Scope clarification summary

**Date:** {date}
**Rounds of Q&A:** {n}

| Category | Status | Notes |
|----------|--------|-------|
| Problem statement | Complete / Partial | |
| Stakeholders | Complete / Partial | |
| Success criteria | Complete / Partial | |
| Scope boundary | Complete / Partial | |
| Technical context | Complete / Partial | |
| Constraints | Complete / Partial | |
| Dependencies | Complete / Partial | |
| Risk indicators | Complete / Partial | |

**Verdict:** Ready for project analysis / Needs more detail on {categories}
**Complexity signal:** Simple / Medium / Complex / Critical
```

---

## Escalation

- If after **3 rounds** a mandatory category remains Missing, flag it as a blocker and escalate to the stakeholder who can provide the answer. Do not proceed with planning until the blocker is resolved or explicitly accepted as a known gap.
- If the complexity signal is **Complex or Critical** and any category is only Partial, request one more focused round on those categories before proceeding.
- If the user cannot answer a category (e.g. technical context for a non-technical stakeholder), note it as a gap to be filled by the appropriate persona (Architect for technical context, Security for risk indicators) during background feedback (Phase 2 of inception).

## 8figure-specific guidance

- **Auth / tenant / PII** risk indicators are especially important for 8figure — these determine whether Security must review before implementation and whether 8FA-SEC-* standards apply.
- **Technical context** should identify which areas the change touches — `src/server/<module>/` (Express + tRPC + Drizzle), `src/client/` (React 19 + Vite), `src/server/db/schema/` (Drizzle migrations), LLM call sites, integration / webhook handlers, agent / cron runners — so the right 8FA-NODE-* / 8FA-ARCH-* / 8FA-TRPC-* / 8FA-DRIZZLE-* / 8FA-FE-* / 8FA-LLM-* / 8FA-INTEGRATIONS-* standards can be loaded later.
- When scope clarification reveals the project is simpler than initially estimated, the PM may downgrade from full inception to `unit-brief-authoring` instead.
