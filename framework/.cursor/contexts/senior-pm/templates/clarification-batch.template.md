<!--
Layer: Agnostic
Purpose: One file per clarification round. Used by `8fa-senior-pm/skills/scope-clarification`
when the PM needs to fill mandatory information categories before background → plan → decomposition.

HARD RULES (non-negotiable):
1. Maximum 5 questions per batch. Minimum 3. The 6th question is deferred to the next batch unless
   the user explicitly asks for it now.
   EXCEPTION (R5 — deep-research feedback): a question with `blast_radius: cross-cutting` or
   `blast_radius: SEC-surface` discovered mid-batch INTERRUPTS the cap and is appended as
   Q-N+1 in the same batch (or opens a new "interrupt" batch immediately) — see
   `skills/scope-clarification/SKILL.md` Hard Rule #7.
2. Each question is either `must_answer: true` or `must_answer: false` (nice-to-have).
3. Every `must_answer: true` question MUST carry a `default_assumption` — what the PM will
   use if no answer arrives. The default must be safe and reversible.
4. If a `must_answer` default is applied OR an answer creates a binding decision, the PM MUST
   allocate a `DEC-NNN` (`emitted_decision_id` field below) and write the prose row in
   "Resolution log" AND a JSON `decisions[]` entry in `project-register.json` IN THE SAME EDIT
   (R4 — deep-research feedback; enforced by `scope-clarification/SKILL.md` Hard Rule #3).
5. Each question carries the typed fields (R4): `answer_type`, `blast_radius`,
   `downstream_artifacts[]`, and (when emitted) `emitted_decision_id`.
6. One file per batch. File name `batch-NN-{milestone-or-phase-slug}.md` (NN is zero-padded).
7. Save under `docs/features/{project-slug}/clarification-batches/`.
8. Do NOT repeat questions that prior batches already answered. Scan prior batches before authoring.
-->

# Clarification batch — {project-slug} — batch {NN} — {milestone or phase slug}

**Author:** PM
**Created:** {YYYY-MM-DD}
**Triggered by:** {scope-clarification | sprint-reflection | rolling-wave-decomposition | other}
**Linked artifact under construction:** {project-background.md | project-plan.md | sprint-plan-NN.md | …}
**Status:** Open | Awaiting answers | Resolved | Defaults applied

---

## Why these questions

<2–4 sentences naming what is being decided, what is blocked without these answers, and what the deadline is for receiving answers before defaults are applied.>

---

## Questions

### Q1 — {one-line title}

| Field | Value |
|-------|-------|
| **Must answer?** | true / false |
| **Category** | Problem statement / Stakeholders / Success criteria / Scope boundary / Technical context / Constraints / Dependencies / Risk indicators |
| **Answer type** *(R4)* | `free_text` / `single_choice` / `multi_choice` / `numeric` / `boolean` / `artifact_reference` |
| **Blast radius** *(R4)* | `single-WU` / `single-sprint` / `cross-sprint` / `cross-cutting` / `SEC-surface` |
| **Downstream artifacts** *(R4)* | `[project-background.md, project-plan.md, units-of-work/{PREFIX}-NN-*.md, …]` |
| **Default assumption (if not answered)** | <safe, reversible default — required when must_answer is true> |
| **Emitted decision ID** *(R4)* | `DEC-NNN` (filled when default applied OR answer is binding; otherwise blank) |
| **Why this matters** | <one sentence: what changes in the artifact based on the answer> |

**Question:** <plain language; no jargon; one decision per question>

**Answer:** <left blank for the user>

---

### Q2 — {title}

| Field | Value |
|-------|-------|
| **Must answer?** | true / false |
| **Category** | … |
| **Answer type** *(R4)* | `free_text` / `single_choice` / `multi_choice` / `numeric` / `boolean` / `artifact_reference` |
| **Blast radius** *(R4)* | `single-WU` / `single-sprint` / `cross-sprint` / `cross-cutting` / `SEC-surface` |
| **Downstream artifacts** *(R4)* | `[…]` |
| **Default assumption (if not answered)** | <required if must_answer> |
| **Emitted decision ID** *(R4)* | `DEC-NNN` |
| **Why this matters** | … |

**Question:** …

**Answer:**

---

### Q3 — {title}

| Field | Value |
|-------|-------|
| **Must answer?** | true / false |
| **Category** | … |
| **Answer type** *(R4)* | … |
| **Blast radius** *(R4)* | … |
| **Downstream artifacts** *(R4)* | `[…]` |
| **Default assumption (if not answered)** | <required if must_answer> |
| **Emitted decision ID** *(R4)* | `DEC-NNN` |
| **Why this matters** | … |

**Question:** …

**Answer:**

---

<!--
Q4 and Q5 are optional. Delete them if the batch only needs three questions.
Never exceed five.
-->

### Q4 — {title} (optional)

| Field | Value |
|-------|-------|
| **Must answer?** | true / false |
| **Category** | … |
| **Answer type** *(R4)* | … |
| **Blast radius** *(R4)* | … |
| **Downstream artifacts** *(R4)* | `[…]` |
| **Default assumption (if not answered)** | <required if must_answer> |
| **Emitted decision ID** *(R4)* | `DEC-NNN` |
| **Why this matters** | … |

**Question:** …

**Answer:**

---

### Q5 — {title} (optional)

| Field | Value |
|-------|-------|
| **Must answer?** | true / false |
| **Category** | … |
| **Answer type** *(R4)* | … |
| **Blast radius** *(R4)* | … |
| **Downstream artifacts** *(R4)* | `[…]` |
| **Default assumption (if not answered)** | <required if must_answer> |
| **Emitted decision ID** *(R4)* | `DEC-NNN` |
| **Why this matters** | … |

**Question:** …

**Answer:**

---

## Deferred questions

Questions raised during this batch that did not fit the 3–5 cap. Roll into the next batch.

| ID | One-line | Category | Why deferred |
|----|----------|----------|--------------|
| Q6 | … | … | Cap reached |
| Q7 | … | … | Lower priority for current artifact |

---

## Cross-cutting touchpoints (mechanical-enforcement, deep-research-2 / M4)

> **Hard rule** *(scope-clarification/SKILL.md #8)***:** every clarification batch MUST fill all six rows below, even when the answer is "not touched in this batch." A row marked `touched: yes` MUST cite either an existing question (`question_id: Q1`) that addresses it OR add a new question to this batch (or open an interrupt batch — see Hard Rule #7) before the batch can move out of `Open`. This block is the structural complement to the WU-template `Cross-cutting concerns preflight` and is the place where high-blast-radius issues get surfaced **before** decomposition, not during code review.

| # | Touchpoint | Touched by this batch? | Question ID(s) addressing it | Default-if-not-touched | Owner if touched |
|---|------------|------------------------|------------------------------|------------------------|------------------|
| 1 | **Auth / session / 2FA / OAuth** (any change to login, session lifetime, role check, 2FA flow, or third-party OAuth callback) | yes / no | `Q?` or `—` | "Treat as out of scope; existing controls apply." | Security |
| 2 | **`agencyId` / `clientId` tenant isolation** (any new tRPC procedure, Drizzle query, React data hook, agent / cron job, LLM context, or webhook handler that reads tenant-scoped data) | yes / no | `Q?` or `—` | "Inherit existing `agencyId` / `clientId` predicate pattern from the nearest exemplar (8FA-SEC-02 + 8FA-DRIZZLE-01); no new query path crosses tenants." | Engineer (server) + QA |
| 3 | **Data migration / backfill** (any Drizzle schema change in MySQL or backfill script) | yes / no | `Q?` or `—` | "No migration; if discovered later, scope is paused for a migration WU." | Engineer (server) + QA |
| 4 | **Observability / SLOs / correlation IDs** (new metrics, dashboards, alerts, log volume changes, or correlation propagation through new code paths) | yes / no | `Q?` or `—` | "No new dashboards; rely on existing global SLOs and 8FA-OBS-01 logging defaults." | Engineer + PM |
| 5 | **Performance / cost** (CPU / RAM / IO / $ envelope changes, especially Drizzle query plans, missing indexes, LLM token cost, or client bundle size) | yes / no | `Q?` or `—` | "Stay within the WU's stated performance budget; if budget unstated, escalate to interrupt batch." | Engineer + PM |
| 6 | **Rollback / feature flag / kill switch** (production rollout strategy; LLM model / prompt swaps require flag-gated rollout per 8FA-DEPLOY-01 + 8FA-LLM-01) | yes / no | `Q?` or `—` | "Ship behind feature flag default off; rollback by flipping flag." | Engineer + PM |

> **Cross-link to WU template:** rows marked `touched: yes` should drive the corresponding WU's §13 Cross-cutting concerns preflight table. If a touchpoint is `touched: yes` here but the downstream WU's preflight does not cite it, that is a planning bug the QA / Architect review will reject.

---

## Resolution log

Filled when the user answers, when defaults are applied, or when the batch is closed.
**R4:** if `Default applied` or the answer is binding, `Emitted DEC-ID` MUST be populated and the matching JSON entry MUST exist in `project-register.json` `decisions[]` BEFORE this row is filled (same-edit policy — enforced by `scope-clarification/SKILL.md` Hard Rule #3).

| Q | Status | Resolved by | Default applied? | Emitted DEC-ID | Decision recorded in register? | Notes |
|---|--------|-------------|------------------|----------------|--------------------------------|-------|
| Q1 | Answered / Default applied / Deferred / Withdrawn | <user / PM> | yes / no / n/a | `DEC-NNN` or — | yes / no | <link to register decision id if logged> |
| Q2 | … | … | … | … | … | … |
| Q3 | … | … | … | … | … | … |

---

## Update plan

What this batch's resolutions change in downstream artifacts.

| Artifact | Section | Change to apply | Status |
|----------|---------|-----------------|--------|
| `project-background.md` | §3 Problem statement | <how to update> | Pending / Applied |
| `project-plan.md` | §4 Risk register | <how to update> | Pending / Applied |
| `units-of-work/{PREFIX}-NN-*.md` | <section> | <how to update> | Pending / Applied |

---

## How to use this batch

1. PM authors the batch and presents it to the user. Each question's `answer_type`, `blast_radius`, and `downstream_artifacts[]` (R4) are filled at authoring time, not retroactively.
2. User answers in-line (the **Answer** field of each question).
3. If a `must_answer` question is unanswered after the agreed window, PM applies the recorded default AND in the **same edit** allocates a `DEC-NNN`, writes the JSON `decisions[]` entry in `project-register.json`, and fills the `Emitted DEC-ID` column in the Resolution log. Splitting these into separate edits is forbidden (R4 — answers must survive reinterpretation by later agents).
4. PM updates downstream artifacts per the **Update plan** table — using the question's `downstream_artifacts[]` as the authoritative list.
5. PM bumps `register_version` and stamps `last_updated` in the project register.
6. Batch status moves to **Resolved** (or **Defaults applied**). Deferred items roll into batch {NN+1}.
7. **R5 interrupt:** if a question discovered mid-batch carries `blast_radius: cross-cutting` or `SEC-surface`, the PM does NOT defer it. The question is appended to the current batch (Q-N+1, even if it exceeds the cap of 5) or a new "interrupt" batch is opened immediately — see `scope-clarification/SKILL.md` Hard Rule #7.
