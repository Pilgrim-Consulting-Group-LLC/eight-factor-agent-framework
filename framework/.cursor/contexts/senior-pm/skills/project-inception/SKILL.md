# Skill: Project inception

> **Layer:** 8figure-specific
> **Vocabulary cross-reference:** This skill is 8figure's equivalent of the reference framework's "Sprint Zero" — an analysis sprint that produces foundational artifacts (background, plans, register, handoffs) without yet shipping code. The skill name stays `project-inception`; "Sprint Zero" is the cross-reference, not a rename.

Orchestrate the full lifecycle of planning a non-trivial project — from background document through decomposed, review-ready units of work. Each phase produces a durable artifact on disk; personas are invoked in sequence with explicit handoff points.

**Core principle:** The first draft is always incomplete. Multi-persona feedback on background and plan documents is mandatory for complex projects before any decomposition begins.

## Non-negotiables (Hard Rules)

1. **Phase 1 emits a per-project register.** At the end of Phase 1 (background drafted), the PM creates `docs/features/{slug}/project-register.json` (validated against [`../../templates/project-register.schema.json`](../../templates/project-register.schema.json)) and its MD mirror; a skeleton entry is added to `.cursor/registers/projects.json` and `.cursor/registers/PROJECT-REGISTER.md`.
2. **The register is bumped at the end of every phase.** `register_version` increments; `last_updated` is stamped; `next_action` advances to the next phase owner.
3. **Multi-persona feedback is mandatory for Complex and Critical tiers.** PM judgment may downgrade for Simple / Medium tiers.
4. **Decomposition is rolling-wave.** Phase 8 produces the units-of-work index for the **next sprint only**. Subsequent sprints are decomposed via [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) after [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) closes the prior sprint.
5. **Plan-style artifacts (background, plan, security, quality, risk, implementation) open with the non-technical executive summary** rendered from [`../../templates/non-technical-summary.snippet.md`](../../templates/non-technical-summary.snippet.md).
6. **Clarification batches use** [`../../templates/clarification-batch.template.md`](../../templates/clarification-batch.template.md) and are filed under `docs/features/{slug}/clarification-batches/`.
7. **Process mode is set in Phase 1 alongside the register.** PM evaluates the eligibility checklist in [`MODE-DECISION.md`](../../../../../docs/framework-improvements/MODE-DECISION.md) and writes `mode` (`standard` by default) and `mode_decision` (required when `lightweight`) into `project-register.json`. Lightweight mode is **forbidden** when any L1–L8 condition fails — most importantly when the project will touch auth, session, tenant-isolation, payment, PII, secrets, or AuthZ at any point in scope.
8. **Same-persona self-review subagents are mandatory at Phases 1.5, 3.5, and 4.6.** The PM uses the Task tool with `subagent_type: generalPurpose` and the prompt template in the Subagent invocation contract section below. Each self-review writes its feedback to disk and updates `artifacts.{name}.self_review` in the register. Iteration is capped at 1 round per artifact unless the user explicitly approves another via AskQuestion.
9. **End-user gates (Phases 1.7, 3.7, 4.7, 8.5) are mandatory and use the AskQuestion tool.** The user's decision lands in `artifacts.{name}.user_review` (`status` ∈ {approved, approved_with_comments, revisions_requested, skipped}) with a timestamp and free-text comments. The PM does NOT proceed past a gate until the user has responded.
10. **Feedback synthesis follows the Applied / Modified / Rejected discipline.** After each self-review or multi-persona feedback round, the PM writes a synthesis document with one row per feedback item and an explicit verdict + rationale. The Bias-for-Simplicity guard applies: items that add artifacts or complexity without clear value are rejected with rationale recorded.

---

## Subagent invocation contract

The same-persona self-review steps (Phases 1.5, 3.5, 4.6) and the implementation-plan authoring step (Phase 4.5) all use the Cursor Task tool with `subagent_type: generalPurpose`. The persona's `CONTEXT.md` is injected verbatim so the subagent **acts as** that persona for the duration of the call.

### Prompt template

```text
## Persona context (you ARE this persona for this conversation)
{verbatim contents of .cursor/contexts/{persona-id}/CONTEXT.md}

## Project context (read-only)
- Project slug: {slug}
- Project register: docs/features/{slug}/project-register.json
- Background: docs/features/{slug}/project-background.md
- Plan: docs/features/{slug}/project-plan.md
- Implementation plan: docs/features/{slug}/implementation-plan.md (if present)
- Other artifacts as relevant

## Your task
{specific feedback or authoring instruction — see the per-phase prompts below}

## Output contract
- Write your response as a markdown file at: {target_path}
- Follow the format in {format_template_path}.
- Return only the absolute path of the file you wrote (one line).
- Do NOT modify any other file.
```

### Skeptic variant (used by the second subagent in Phases 3.5 and 4.6)

Append a single line to "Your task":

> Adopt a deliberately skeptical stance — steel-man the strongest counter-argument before agreeing with any aspect of the artifact. Surface unstated assumptions and missing failure modes.

### Bias-for-Simplicity guard

When synthesising feedback the PM rejects any item that:

- Adds a new artifact, document, layer, or service whose value is unclear.
- Solves a hypothetical problem not grounded in the background or plan.
- Inflates work-unit count without a corresponding scope expansion.
- Recommends premature abstraction (interfaces / extension points before the second concrete caller exists).

Each rejection is logged in the synthesis document with one-line rationale.

### Iteration ceiling

Each artifact gets **one** self-review round (`self_review.iteration` capped at 1). Going past 1 requires an explicit user AskQuestion approval; the user's decision is logged as a `decisions[]` row with rationale.

### Failure modes

| Failure | Handling |
|---------|----------|
| Subagent returns empty / off-topic / refuses | Retry once with the same prompt. If the second attempt also fails, mark `self_review.status: skipped`, file a `decisions[]` row noting the failure, and surface to the user via AskQuestion before proceeding. |
| Two subagent feedbacks contradict each other | Log both verdicts in the synthesis; prefer the one most aligned with the user's prior intent (background + answered clarification batches); record the unchosen path in `decisions[]`. |
| Generated artifact > 2000 lines | Re-prompt the subagent to produce a summary + split. Never embed the oversized artifact in the synthesis. |
| Sensitive data leak risk | Same posture as `external-llm-consultation`: 8FA-SEC-04 / 8FA-SEC-08 gate. Subagent prompts may carry repo paths but not secrets / credentials / PII fixtures. |

---

## Feedback synthesis discipline

Used by Phase 1.5, 3.5, and 4.6. The PM writes the synthesis BEFORE applying changes to the artifact.

### Synthesis document path

| Phase | Artifact under review | Synthesis path |
|-------|-----------------------|----------------|
| 1.5 | `project-background.md` | `docs/features/{slug}/background-feedback/synthesis.md` |
| 1.8.5 | `project-classification.md` | `docs/features/{slug}/classification-feedback/synthesis.md` |
| 3.5 | `project-plan.md` | `docs/features/{slug}/plan-feedback/synthesis.md` |
| 4.4.5 | `architectural-patterns.md` | `docs/features/{slug}/pattern-feedback/synthesis.md` |
| 4.6 | `implementation-plan.md` | `docs/features/{slug}/impl-plan-feedback/synthesis.md` |

### Synthesis template

```markdown
# Feedback synthesis — {Artifact}

**Project:** {slug}
**Phase:** {1.5 | 3.5 | 4.6}
**Inputs:**
- {feedback-1.md}
- {feedback-2.md} (if present)

## Verdicts

| # | Source | Item | Verdict | Rationale |
|---|--------|------|---------|-----------|
| 1 | feedback-1 | <one-line item> | Applied | <one line> |
| 2 | feedback-1 | <item> | Modified | Applied as: <how>; reason: <why>. |
| 3 | feedback-2 | <item> | Rejected | Bias-for-Simplicity: <why>. |
| 4 | feedback-2 | <item> | Deferred | Out of scope for this artifact; logged as DEC-NNN / Q-NN. |

## Decisions emitted

- DEC-NNN: <one-line summary> — affects {artifacts}.

## Open questions deferred to clarification batch

- Q1: <one line> (added to `batch-NN-{slug}.md`).
```

After writing the synthesis, the PM applies the `Applied` and `Modified` items to the artifact, bumps `register_version`, and updates `artifacts.{name}.self_review.synthesis_path`.

---

## When to use

- New feature spanning multiple files, layers, or sprints
- Work that touches auth, data models, third-party integrations, or multi-tenant boundaries
- Any project the PM or Architect judges as "complex" (≥ 3 man-days estimated scope)

For single-unit work (≤ 0.5 day, single layer, low risk), use `unit-brief-authoring` instead.

---

## Inputs

- Feature request, ticket, spec document, or user description
- Optionally: existing background docs, decision logs, or prior plans

## Outputs

A project folder under `docs/features/{project-slug}/` containing:

```
docs/features/{project-slug}/
├── README.md                            # Package index (owner, sequencing, critical path)
├── project-register.json                # Phase 1 output (JSON lifecycle source of truth)
├── project-register.md                  # Phase 1 output (MD mirror)
├── project-background.md                # Phase 1 output
├── background-feedback/
│   ├── feedback-pm-self.md              # Phase 1.5 (PM self-review subagent)
│   ├── synthesis.md                     # Phase 1.5 synthesis
│   ├── feedback-{persona-or-model}.md   # Phase 2 (multi-persona, complex/critical)
│   └── ...
├── project-classification.md            # Phase 1.8 output (PM)
├── classification-feedback/
│   ├── feedback-pm-self.md              # Phase 1.8.5 (PM self-review, complex/critical only)
│   └── synthesis.md                     # Phase 1.8.5 synthesis
├── project-plan.md                      # Phase 3 output
├── plan-feedback/
│   ├── feedback-pm-self-1.md            # Phase 3.5 (PM self-review #1)
│   ├── feedback-pm-self-2-skeptic.md    # Phase 3.5 (PM self-review #2 skeptic)
│   ├── synthesis.md                     # Phase 3.5 synthesis
│   ├── feedback-{persona-or-model}.md   # Phase 4 (multi-persona, complex/critical)
│   ├── synthesized-critique.md
│   └── ...
├── architectural-patterns.md            # Phase 4.4 output (Architect subagent)
├── architectural-patterns/
│   └── scan-results.md                  # codebase scanner output (auto-generated)
├── pattern-feedback/
│   ├── feedback-architect-self-1.md     # Phase 4.4.5 (Architect self-review #1)
│   ├── feedback-architect-self-2-skeptic.md  # Phase 4.4.5 (Architect self-review #2 skeptic)
│   └── synthesis.md                     # Phase 4.4.5 synthesis
├── implementation-plan.md               # Phase 4.5 output (Architect subagent)
├── impl-plan-feedback/
│   ├── feedback-architect-self-1.md     # Phase 4.6 (Architect self-review #1)
│   ├── feedback-architect-self-2-skeptic.md  # Phase 4.6 (Architect self-review #2 skeptic)
│   └── synthesis.md                     # Phase 4.6 synthesis
├── security-plan.md                     # Phase 5 output
├── quality-plan.md                      # Phase 6 output
├── risk-management-plan.md              # Phase 7 output
├── coding-standards-applicability.md    # Architect contribution
├── units-of-work/
│   ├── README.md                        # Dependency graph + index
│   ├── {PREFIX}-01-*.md                 # Phase 8 output
│   ├── {PREFIX}-02-*.md
│   ├── ...
│   ├── ARCHITECT-REVIEW-SUMMARY.md      # Phase 9 audit
│   ├── QA-AUDIT-SUMMARY.md              # Phase 9 audit
│   └── SECURITY-AUDIT-SUMMARY.md        # Phase 9 audit
└── adr/                                 # Architecture decision records (one per non-default pattern)
    └── ADR-NNNN-*.md
```

---

## Phase sequence

### Phase 0 — Tech Debt awareness reminder (PM) ← RUNS BEFORE PHASE 1

**Owner:** PM

Before touching any inception artifact, read `docs/tech-debt-registry.md` and emit the Tech Debt callout defined in Hard Rule 21 of `senior-pm.mdc`. Surface the open-items table (ID, Title, Urgency, Severity, Must fix by) and ask:

> *Would you like to review the tech debt registry before we start inception? (yes / skip)*

- **yes** — present the full registry, answer questions, then proceed to Phase 1.
- **skip** — log `"Tech debt review offered and declined at inception start"` in the register's `decisions[]` and continue immediately to Phase 1.

The callout is **never skipped**, even if no items are open; in that case emit: *"No open tech debt items found — proceeding to Phase 1."*

---

### Phase 1 — Project background (PM)

**Owner:** PM  
**Template:** [`../../prompts/templates/project-background.template.md`](../../../prompts/templates/project-background.template.md)

Write the project background document. This is **mandatory** before any other planning artifact.

Contents:
1. Executive summary — what, why, for whom
2. Business context — product area, regulatory/sensitivity, naming, separation from other systems
3. Problem statement — numbered list of the core problems or gaps
4. Goals and non-goals — explicit in/out boundary
5. Stakeholders and RACI (summary)
6. Key references (read order) — links to existing docs, specs, decision logs
7. Success definition — measurable criteria for the program
8. Assumptions and constraints — stack, infra, process constraints
9. Related artifacts pointer — forward references to plan, security, quality docs

Save to: `docs/features/{project-slug}/project-background.md`

#### Phase 1 closeout — emit the project register

At the end of Phase 1 (after background is drafted, before scope clarification or Phase 2):

1. Create `docs/features/{project-slug}/project-register.json` from [`../../templates/project-register.schema.json`](../../templates/project-register.schema.json) shape, with:
   - `project_slug`, `project_name`, `tier`, `status: "inception"`, `register_version: 1`, `last_updated`, `owner: "PM"`.
   - `artifacts.project_background.status = "draft"` (or `complete` if the document is final).
   - All other `artifacts.*` set to `status: "missing"` (or `included: false` for security/security_audit if the project is not security-sensitive — record the rationale).
   - `next_action`: derived from the next planned phase. Typical first value is "Run scope clarification on the background draft" with `owner: "PM"` and `how_to_start: "Activate skill scope-clarification"`.
   - Empty `sprints[]`, `clarification_batches[]`, `decisions[]`, `amendments[]`.
2. Validate the JSON against the schema (per [`../project-register/SKILL.md`](../project-register/SKILL.md) atomic write recipe).
3. Mirror to `docs/features/{project-slug}/project-register.md` from [`../../templates/project-register.template.md`](../../templates/project-register.template.md).
4. Append a skeleton entry to `.cursor/registers/projects.json` `active[]`:
   ```jsonc
   {
     "project_slug": "{project-slug}",
     "project_name": "{Project Name}",
     "status": "inception",
     "tier": "simple|medium|complex|critical",
     "owner": "PM",
     "register_path": "docs/features/{project-slug}/project-register.json",
     "register_version": 1,
     "register_synced_at": "<ISO-8601 now>",
     "next_action": { "id": "NA-001", "owner": "PM", "instruction": "Run scope clarification on the background draft" }
   }
   ```
5. Mirror in `.cursor/registers/PROJECT-REGISTER.md` Active table.
6. Bump `register_version` and `last_updated` in the global aggregator.

---

### Phase 1.5 — PM self-review on background (subagent)

**Owner:** PM (orchestrator)
**Mechanism:** Task tool, `subagent_type: generalPurpose`, persona `8fa-senior-pm`
**Output:** `docs/features/{slug}/background-feedback/feedback-pm-self.md` + `synthesis.md`
**Register fields touched:** `artifacts.project_background.self_review.{status, iteration, subagent_feedback_paths, synthesis_path}`

Spawn a PM self-review subagent using the prompt template in the **Subagent invocation contract** section. The task body for this phase:

> Read `project-background.md` for project `{slug}`. Critique it as a senior PM seeing it for the first time. Use the format in `docs/features/{slug}/background-feedback/feedback-pm-self.md.template` (Observations / Concerns / Suggestions / Missing context). Be specific; cite section numbers. Cap at 800 words.

After the subagent returns:

1. Set `artifacts.project_background.self_review.status = "in_progress"`, `iteration = 1`, append the feedback path.
2. Write the **Feedback synthesis** document at `background-feedback/synthesis.md` using the synthesis template.
3. Apply the `Applied` and `Modified` items to `project-background.md`. Note the version bump in the document control footer of the background.
4. Set `artifacts.project_background.self_review.status = "synthesized"`, fill `synthesis_path`.
5. Bump `register_version`; update `last_updated`; advance `next_action` to "User-gate review of revised background" with `owner: PM`.

**Skip condition:** None. Self-review runs for every tier. If you genuinely have no feedback to offer, the subagent must return a one-line "no concerns" — that itself is a valid (and common) outcome that closes Phase 1.5 with `iteration = 1` and an empty synthesis verdict table.

---

### Phase 1.7 — User gate on background

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `artifacts.project_background.user_review.{status, decided_at, comments}`

Use AskQuestion to surface the revised background and request approval. Recommended question shape:

```text
title: Approve revised project background?
prompt: I've revised `docs/features/{slug}/project-background.md` after PM self-review. Please review and choose:
options:
  - approved
  - approved_with_comments
  - revisions_requested
```

If the user picks `approved_with_comments` or `revisions_requested`, capture their free-text response in `user_review.comments`. For `revisions_requested`, loop back into a fresh Phase 1.5 round (this is the **only** legitimate way to bypass the iteration ceiling — log the user's request as a `decisions[]` row).

On approval the PM:

1. Sets `artifacts.project_background.user_review.status` to the chosen value, stamps `decided_at`, fills `comments`.
2. Sets `artifacts.project_background.status = "complete"`.
3. Bumps `register_version`; advances `next_action` to Phase 2 (if complex/critical) or Phase 3 (otherwise).

Do NOT proceed past this gate without a user response.

---

### Scope clarification checkpoint

Before proceeding to Phase 2 (or Phase 3 if skipping feedback), assess whether the background document has sufficient detail for the project's complexity tier. If any mandatory information category is Missing or the PM judges detail is insufficient:

- Run the [scope clarification](../scope-clarification/SKILL.md) skill
- Incorporate answers into `project-background.md`
- Re-assess before continuing

This step is especially important when the background was drafted from a brief user request rather than an existing spec or ticket.

---

### Phase 1.8 — Project classification (PM)

**Owner:** PM
**Template:** [`../../templates/project-classification.template.md`](../../templates/project-classification.template.md)
**Output:** `docs/features/{slug}/project-classification.md`
**Register fields touched:** `classification.{type, confidence, evidence_paths, decided_at, decided_by, phase_implications, self_review, user_review}`

Assign the project a machine-readable type. The type controls whether Phase 4.4 (pattern analysis) runs and what the default pattern set is.

**Classification taxonomy:**

| Type | Definition | Phase 4.4 impact |
|------|------------|------------------|
| `greenfield` | No production code touches — entirely new module, service, or feature area | **Full pattern shopping required.** ADR per selected pattern. |
| `feature_enhancement` | Adding capability to an existing module with an established pattern set | **Default to incumbent patterns.** ADR only for additions. |
| `refactor` | Restructuring without changing observable behavior | **Default to incumbent** unless refactor goal is pattern adoption (named in background). |
| `bug_fix` | Correcting a defect; minimal scope | **Phase 4.4 skipped.** Architect notes "no architectural change" in impl plan. |
| `migration` | Replacing a technology, library, or pattern | **Strangler-fig + ACL pre-selected as candidates.** Phase 4.4 confirms or revises. |
| `spike` | Time-boxed exploration | **Phase 4.4 skipped.** Output is a decision, not production code. |
| `platform_uplift` | Cross-cutting infra change | **Pattern analysis on consumers** of the changed platform. |
| `integration` | New outbound or inbound third-party boundary | **Adapter + outbox + idempotency-key pre-selected as candidates.** |

For `simple`/`medium` tier: PM authors directly; no self-review subagent. For `complex`/`critical` tier: run Phase 1.8.5.

After classification:
1. Write `project-classification.md` from the template.
2. Update `project-register.json`: set `classification.{type, confidence, evidence_paths, decided_at: now, decided_by: "PM", phase_implications.pattern_analysis_required}`.
3. Bump `register_version`; advance `next_action` to Phase 1.8.5 (complex/critical) or Phase 1.9 (otherwise).

---

### Phase 1.8.5 — PM self-review on classification (complex/critical only)

**Owner:** PM (orchestrator)
**Mechanism:** Task tool, `subagent_type: generalPurpose`, persona `8fa-senior-pm`
**Output:** `docs/features/{slug}/classification-feedback/feedback-pm-self.md` + `synthesis.md`
**Register fields touched:** `classification.self_review.*`

**Skip condition:** `simple` and `medium` tier projects skip this phase. Self-review is mandatory for `complex` and `critical`.

Task body for the subagent:

> Read `project-classification.md` and `project-background.md` for project `{slug}`. Critique the classification as a senior PM seeing it for the first time: (a) is the type defensible from the background and existing code, (b) are the implications in §3 internally consistent, (c) is the confidence level honest, (d) what would change in §3 if the type were the runner-up instead. Cap at 600 words.

After the subagent returns: write synthesis at `classification-feedback/synthesis.md` using the synthesis template. Apply `Applied` / `Modified` items. Set `classification.self_review.status = "synthesized"`. Bump `register_version`.

---

### Phase 1.9 — User gate on classification

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `classification.user_review.*`

```text
title: Approve project classification?
prompt: I've classified this project as `{type}` (confidence: {confidence}). The classification means:
  - Phase 4.4 architectural pattern analysis: {required / skipped}
  - Default pattern set: {list}
  - ADRs expected: {none / one per selected pattern}
  See docs/features/{slug}/project-classification.md for full details. Please review and choose:
options:
  - approved
  - approved_with_comments
  - revisions_requested
```

On `revisions_requested`, loop back into Phase 1.8 (re-author the classification). Log the user's response as a `decisions[]` row before proceeding.

On approval: set `classification.user_review.{status, decided_at, comments}`. Bump `register_version`; advance `next_action` to Phase 2 (if complex/critical) or Phase 3 (otherwise).

Do NOT proceed past this gate without a user response.

---

### Phase 2 — Background feedback (multi-persona, if complex)

**Owner:** PM (orchestrator)  
**Participants:** Architect, Security, QA, Engineer (and optionally external AI models)

**Skip condition:** PM judges the project as straightforward (single-layer, well-understood domain, ≤ 3 units likely). Proceed directly to Phase 3.

For complex projects:

1. **Request feedback** from each relevant persona. Each reviewer reads the background and writes a focused critique:
   - Architect: boundaries, dependency direction, missing technical context, feasibility
   - Security: threat surface visibility, data sensitivity, auth/tenant implications
   - QA: testability of success criteria, verification feasibility, data quality risks
   - Engineer: implementation feasibility, hidden prerequisites, pattern fit

2. **Save each critique** to `docs/features/{project-slug}/background-feedback/feedback-{persona}.md`

3. **Synthesize** all feedback into updates to `project-background.md`. Document what changed and why in a version control note at the bottom of the background document.

Each critique should follow this format:

```markdown
# Background Feedback: {Project Name}

**Reviewer:** {Persona} | **Date:** {date}

## Observations
- [Factual observations about scope, gaps, or ambiguity]

## Concerns
- [HIGH] {concern} — impact: {what breaks or is under-specified}
- [MEDIUM] {concern}

## Suggestions
- {specific improvement}

## Missing context
- {what the background should include but doesn't}
```

---

### Phase 3 — Project plan (PM)

**Owner:** PM  
**Template:** [`../../prompts/templates/project-plan.template.md`](../../../prompts/templates/project-plan.template.md)

Write the project plan. This is the delivery roadmap — phases, milestones, gates, and risk register.

Contents:
1. Phases — numbered sequence with entry/exit criteria and milestone IDs
2. Milestone table — ID, description, gate owner, target
3. Dependencies — external teams, APIs, data, decisions
4. Risk register — risk ID, description, impact, likelihood, mitigation, owner
5. Definition of done — program-level DoD
6. Document control — version, date, notes

Save to: `docs/features/{project-slug}/project-plan.md`

---

### Phase 3.5 — PM self-review on plan (2x subagents)

**Owner:** PM (orchestrator)
**Mechanism:** Two parallel Task calls, both `subagent_type: generalPurpose`, persona `8fa-senior-pm`. The second uses the **skeptic variant**.
**Outputs:**
- `docs/features/{slug}/plan-feedback/feedback-pm-self-1.md`
- `docs/features/{slug}/plan-feedback/feedback-pm-self-2-skeptic.md`
- `docs/features/{slug}/plan-feedback/synthesis.md`

**Register fields touched:** `artifacts.project_plan.self_review.{status, iteration, subagent_feedback_paths, synthesis_path}`

Spawn the two subagents in a **single** message (parallel Task calls) so they can't anchor on each other. Task body for both:

> Read `project-background.md`, `project-plan.md`, and `project-register.json` for project `{slug}`. Critique the project plan as a senior PM seeing it for the first time. Cover phasing realism, milestone gate ownership, dependency coverage, risk register completeness, and definition-of-done sharpness. Cap at 1000 words.

Append the skeptic variant line to subagent #2's task body.

After both return:

1. Append both feedback paths to `artifacts.project_plan.self_review.subagent_feedback_paths`.
2. Write `plan-feedback/synthesis.md` using the synthesis template. Mark divergent verdicts explicitly so the choice is auditable.
3. Apply `Applied` and `Modified` items to `project-plan.md`. Bump the document control footer.
4. Set `self_review.status = "synthesized"`, `iteration = 1`, fill `synthesis_path`.
5. Bump `register_version`; advance `next_action` to "User-gate review of revised project plan".

**Bias-for-Simplicity guard especially active here:** plans tend to attract scope creep from skeptic critiques. The PM rejects any item that adds milestones, gates, or roles not justified by the background.

---

### Phase 3.7 — User gate on project plan

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `artifacts.project_plan.user_review.{status, decided_at, comments}`

Same pattern as Phase 1.7. Surface the revised plan via AskQuestion with options `approved` / `approved_with_comments` / `revisions_requested`. On `revisions_requested`, loop back into a fresh Phase 3.5 round and log the user's request as a `decisions[]` row.

On approval:

1. Set `artifacts.project_plan.user_review.status`, stamp `decided_at`, fill `comments`.
2. Set `artifacts.project_plan.status = "complete"`.
3. Bump `register_version`; advance `next_action` to Phase 4 (if complex/critical) or Phase 4.5 (otherwise).

Do NOT proceed past this gate without a user response.

---

### Phase 4 — Plan feedback (multi-persona, if complex)

**Owner:** PM (orchestrator)

Same multi-persona feedback pattern as Phase 2, applied to the project plan.

1. **Request feedback** from Architect, Security, QA, and Engineer on the plan.
2. **Save critiques** to `docs/features/{project-slug}/plan-feedback/feedback-{persona}.md`
3. **Synthesize** into `docs/features/{project-slug}/plan-feedback/synthesized-critique.md`
4. **Update** `project-plan.md` with resolutions. Note changes in document control.

---

### Phase 4.4 — Architectural pattern analysis (Architect subagent)

**Owner:** PM (orchestrator); **Author:** Architect subagent
**Skill:** [`../../8fa-senior-architect/skills/pattern-selection/SKILL.md`](../../8fa-senior-architect/skills/pattern-selection/SKILL.md)
**Mechanism:** Task tool, `subagent_type: generalPurpose`, persona `8fa-senior-architect`
**Template:** [`../../templates/architectural-patterns.template.md`](../../templates/architectural-patterns.template.md)
**Output:** `docs/features/{slug}/architectural-patterns.md` + zero or more `adr/ADR-NNNN-pattern-*.md`
**Register fields touched:** `architectural_patterns.{incumbent, selected, rejected_with_rationale, standards_gaps_emitted, review_path, self_review, user_review}`

**Skip condition:** Only runs for:
- Classification type ∈ {`greenfield`, `migration`, `integration`} **at any tier**, OR
- `complex` or `critical` tier **regardless of type** (except `bug_fix` and `spike`).

`feature_enhancement` and `refactor` at `simple`/`medium` tier **skip Phase 4.4** — the implementation plan inherits the incumbent pattern set unchanged, and the Architect notes this in the impl plan's §1.3.

**Why this phase precedes the implementation plan:** Today Phase 4.5 collapses two decisions — "what patterns are we using?" and "how do we wire them into concrete contracts?" — into one document. Phase 4.4 makes the first decision a discrete, reviewable choice before the implementation plan fills in 3 000 lines of detail around it. The implementation plan becomes a derivation, not an invention.

Task body for the Architect subagent:

> Read `project-background.md`, `project-plan.md`, `project-classification.md`, and `project-register.json` for project `{slug}`. Run the `pattern-selection` skill at `.cursor/contexts/8fa-senior-architect/skills/pattern-selection/SKILL.md`. Produce `architectural-patterns.md` at `docs/features/{slug}/architectural-patterns.md` using the template at `.cursor/contexts/8fa-senior-pm/templates/architectural-patterns.template.md`. Also produce any ADRs for non-default patterns at `docs/features/{slug}/adr/ADR-NNNN-pattern-{name}.md`. If the codebase scan script is available, run `bash .cursor/scripts/scan-architectural-patterns.sh --scope {affected_paths} --slug {slug}` first and pass the results to the pattern selection process. Cap the document at 1500 words. Return only the absolute paths of all files you wrote (one per line). Do NOT modify any other file.

After the subagent returns:
1. Set `architectural_patterns.review_path = "docs/features/{slug}/architectural-patterns.md"`.
2. Set `architectural_patterns.{incumbent, selected, rejected_with_rationale}` from the document contents.
3. Bump `register_version`; advance `next_action` to Phase 4.4.5 (complex/critical) or Phase 4.4.7 (otherwise).

---

### Phase 4.4.5 — Architect self-review on patterns (2x subagents, complex/critical only)

**Owner:** PM (orchestrator)
**Mechanism:** Two parallel Task calls, both `subagent_type: generalPurpose`, persona `8fa-senior-architect`. Second uses the **skeptic variant**.
**Outputs:**
- `docs/features/{slug}/pattern-feedback/feedback-architect-self-1.md`
- `docs/features/{slug}/pattern-feedback/feedback-architect-self-2-skeptic.md`
- `docs/features/{slug}/pattern-feedback/synthesis.md`

**Register fields touched:** `architectural_patterns.self_review.*`

**Skip condition:** `simple` and `medium` tier projects skip to Phase 4.4.7.

Task body for both:

> Read `project-classification.md`, `project-plan.md`, `architectural-patterns.md`, and the relevant 8FA-ARCH-* and PATTERN-* shards for project `{slug}`. Critique the pattern selection: (a) is every selected pattern justified by a concrete problem in the background, (b) is every rejected pattern in §5 actually rejectable on the merits or being dismissed too quickly, (c) is the composition with 8FA-* shards in §6 sound, (d) does the proposed approach earn an 8FA-SA-01 simplicity audit pass. Cap at 1000 words.

Append the skeptic variant line to subagent #2's task body. After both return: write synthesis at `pattern-feedback/synthesis.md`. Bias-for-Simplicity guard especially active. Apply `Applied` / `Modified` items. Set `self_review.status = "synthesized"`. Bump `register_version`.

---

### Phase 4.4.7 — User gate on architectural patterns

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `architectural_patterns.user_review.*`

```text
title: Approve architectural pattern selection for {Project Name}?
prompt: The Architect has selected these patterns for this project:
  {list each selected pattern ID + name + one-sentence rationale}
  Rejected patterns: {list rejected IDs}
  {N} new ADR(s): {list paths}
  See docs/features/{slug}/architectural-patterns.md for full analysis.
  This is your chance to challenge the architectural shape before the implementation plan is drafted.
  Please review and choose:
options:
  - approved
  - approved_with_comments
  - revisions_requested
```

On `revisions_requested`: loop back into Phase 4.4 with a fresh Architect subagent call passing user comments as additional context. Log the user's response as a `decisions[]` row.

On approval:
1. Set `architectural_patterns.user_review.{status, decided_at, comments}`.
2. Bump `register_version`; advance `next_action` to Phase 4.5 (implementation plan).

Do NOT proceed past this gate without a user response.

---

### Phase 4.5 — Implementation plan (Architect subagent)

**Owner:** PM (orchestrator); **Author:** Architect subagent
**Mechanism:** Task tool, `subagent_type: generalPurpose`, persona `8fa-senior-architect`
**Template:** [`../../../prompts/templates/implementation-plan.template.md`](../../../prompts/templates/implementation-plan.template.md)
**Output:** `docs/features/{slug}/implementation-plan.md`
**Register fields touched:** `artifacts.implementation_plan.{status, path, last_updated}`

The implementation plan describes **HOW** the system will be built — the architectural shape, concrete contracts (data model, repos, services, tRPC procedures, client surface), integration points, error handling, observability hooks, and rollback. It sits between the project plan (WHAT + WHEN) and the work-unit decomposition (discrete pieces). It frames the security/quality/risk plans that follow.

Task body for the Architect subagent:

> Read `project-background.md`, `project-plan.md`, `project-register.json`, and — **if it exists** — `architectural-patterns.md` for project `{slug}`. The `architectural-patterns.md` document is a **hard input**: you MUST realize every pattern in §4 of that document in concrete contracts and you MUST NOT introduce a pattern not listed there. If no `architectural-patterns.md` exists (Phase 4.4 was skipped), inherit the incumbent pattern set from the codebase. Author the implementation plan at `docs/features/{slug}/implementation-plan.md` using the template at `.cursor/prompts/templates/implementation-plan.template.md`. Honour the boundaries: `src/server/` ↔ `src/client/` separation, `agencyId`/`clientId` tenant isolation, Drizzle-only DB access, centralised LLM gateway. Cite 8FA-* standards and PATTERN-* IDs in §1.3. Sequence so each intermediate state is shippable. Surface unanswered architectural questions in §8.

After the subagent returns:

1. Set `artifacts.implementation_plan = { status: "draft", path: "docs/features/{slug}/implementation-plan.md", last_updated: <now>, self_review: { status: "pending", iteration: 0, subagent_feedback_paths: [], synthesis_path: null }, user_review: { status: "pending", decided_at: null, comments: null } }`.
2. Bump `register_version`; advance `next_action` to Phase 4.6.

---

### Phase 4.6 — Architect self-review on implementation plan (2x subagents)

**Owner:** PM (orchestrator)
**Mechanism:** Two parallel Task calls, both `subagent_type: generalPurpose`, persona `8fa-senior-architect`. The second uses the **skeptic variant**.
**Outputs:**
- `docs/features/{slug}/impl-plan-feedback/feedback-architect-self-1.md`
- `docs/features/{slug}/impl-plan-feedback/feedback-architect-self-2-skeptic.md`
- `docs/features/{slug}/impl-plan-feedback/synthesis.md`

**Register fields touched:** `artifacts.implementation_plan.self_review.*`

Same pattern as Phase 3.5. Spawn both in a single message. Task body for both:

> Read `project-background.md`, `project-plan.md`, `implementation-plan.md`, and `project-register.json` for project `{slug}`. Critique the implementation plan as a senior Architect seeing it for the first time. Cover boundary integrity, contract completeness, sequencing reversibility, observability coverage, rollback realism, and 8FA-* standard fit. Flag any premature abstraction. Cap at 1200 words.

Append the skeptic variant line to subagent #2's task body.

After both return:

1. Append both feedback paths to `artifacts.implementation_plan.self_review.subagent_feedback_paths`.
2. Write `impl-plan-feedback/synthesis.md`. The Bias-for-Simplicity guard is **especially active**: reject any "let's add a layer / interface / event bus / abstraction" item that doesn't have a concrete second caller in scope.
3. Apply `Applied` and `Modified` items to `implementation-plan.md`. Bump §9 Document control.
4. Set `self_review.status = "synthesized"`, `iteration = 1`, fill `synthesis_path`.
5. Bump `register_version`; advance `next_action` to Phase 4.7.

---

### Phase 4.7 — User gate on implementation plan

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `artifacts.implementation_plan.user_review.*`

Same pattern as Phase 1.7 / 3.7. Surface the revised implementation plan via AskQuestion. On `revisions_requested`, loop back into a fresh Phase 4.6 round.

On approval:

1. Set `artifacts.implementation_plan.user_review.status`, stamp `decided_at`, fill `comments`.
2. Set `artifacts.implementation_plan.status = "complete"`.
3. Bump `register_version`; advance `next_action` to Phase 5 (Security plan).

Do NOT proceed past this gate without a user response.

---

### Phase 5 — Security plan (Security persona)

**Owner:** Security Manager  
**Input:** project-background.md + project-plan.md  
**Standards:** cite **8FA-SEC-*** IDs from the standards registry

Contents:
1. Data classification — what sensitivity level (PII, financial, tenant-scoped, public)
2. Threat model — numbered threats (T1, T2, …) with description, likelihood, impact
3. Controls — per-threat mitigations mapped to 8FA-SEC-* standards
4. OWASP/compliance alignment — which OWASP categories apply
5. Unit-of-work → threat mapping table (filled after Phase 8, updated in Phase 9)
6. Approval — conditions, residual risk, sign-off status

Save to: `docs/features/{project-slug}/security-plan.md`

---

### Phase 6 — Quality plan (QA persona)

**Owner:** Senior QA  
**Input:** project-background.md + project-plan.md + security-plan.md  
**Standards:** cite **8FA-QS-*** IDs from the standards registry

Contents:
1. Quality objectives — numbered (QO-01, QO-02, …) with measurable thresholds
2. Test layers — unit, integration, API/smoke, manual/HITL per objective
3. Test data and fixtures strategy
4. QA gates per project phase — when QA must sign off, what evidence is required
5. Unit-of-work → quality objective mapping (filled after Phase 8, updated in Phase 9)
6. Regression policy — when re-verification is triggered
7. Approval with conditions

Save to: `docs/features/{project-slug}/quality-plan.md`

---

### Phase 7 — Risk management plan (PM)

**Owner:** PM  
**Input:** all prior artifacts (background, plan, security plan, quality plan)

Contents:
1. Risk taxonomy — categories (technical, schedule, dependency, data, security, quality)
2. Consolidated risk register — pull together risks from plan + security + quality into one view; deduplicate; assign owners
3. Mitigation strategies and contingencies — per risk
4. Monitoring and escalation — how risks are tracked, trigger thresholds, escalation path
5. Rollback and feature-flag policy — default posture for the project
6. Decision log pointer — link to ADRs and decision records as they accumulate

Save to: `docs/features/{project-slug}/risk-management-plan.md`

---

### Phase 8 — Decompose into units of work (PM + Architect) — rolling wave

**Owner:** Architect (technical decomposition) with PM (scope and sequencing)
**Skill:** Architect uses [`project-decomposition`](../../8fa-senior-architect/skills/project-decomposition/SKILL.md). PM uses [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) to plan the **next sprint only**.

Decompose the project plan into discrete units of work. Each unit should be **0.5 to 2 man-days** of engineering effort.

**Rolling-wave constraint:** Phase 8 produces:

- A **units-of-work index** (`units-of-work/README.md`) listing all units that the project is currently expected to produce, **with full detail only for the next sprint**.
- A **first sprint plan** (`sprints/sprint-01-{slug}.md`) per [`../../templates/sprint-plan.template.md`](../../templates/sprint-plan.template.md) that names the sprint goal, in/out scope, WU manifest, dependency graph, capacity, gates, demo, and Sprint DoD.
- Future sprints stay one-line goals in the sprint roster until [`../sprint-reflection/SKILL.md`](../sprint-reflection/SKILL.md) closes Sprint S-NN and [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) decomposes Sprint S-(NN+1).

Outputs:
- `docs/features/{project-slug}/units-of-work/README.md` — dependency graph (Mermaid + ASCII), index table, sequencing rationale
- One file per unit: `{PREFIX}-NN-{slug}.md` using [`unit-of-work.template.md`](../../../prompts/templates/unit-of-work.template.md). See [`unit-of-work.example.md`](../../../prompts/templates/unit-of-work.example.md) for a fully worked example of the expected depth and style.

The Architect determines:
- Unit boundaries (clean seams along layer, domain, or data boundaries)
- Dependency ordering (which units block which, which can run in parallel)
- Sizing (each unit 0.5–2 man-days; split or merge to fit)

The PM validates:
- Business value sequencing (can we ship incremental value?)
- Acceptance criteria are testable per unit
- Risk items from the risk register are mapped to specific units

---

### Phase 8.5 — User gate on units-of-work index

**Owner:** PM (asks); **Decider:** end user
**Mechanism:** AskQuestion tool
**Register fields touched:** `artifacts.units_of_work_index.user_review.{status, decided_at, comments}`

Same pattern as Phases 1.7 / 3.7 / 4.7, applied to `units-of-work/README.md` and the next-sprint manifest. Surface the unit list (titles + sequencing) via AskQuestion. On `revisions_requested`, loop the architect decomposition (a fresh Phase 8 round, capped — log the request as a `decisions[]` row).

On approval:

1. Set `artifacts.units_of_work_index.user_review.status`, stamp `decided_at`, fill `comments`.
2. Bump `register_version`; advance `next_action` to Phase 9 (persona review of units).

This gate gives the user an early veto on scope/sequencing before Architect/QA/Security spend cycles in Phase 9. Do NOT proceed past this gate without a user response.

---

### Phase 9 — Persona review of units (Architect + QA + Security)

**Owner:** Each persona reviews all units and produces an audit summary.

Each unit-of-work file is updated to include **three standards matrices**:

1. **Quality standards matrix** — maps quality objectives and 8FA-QS-* standards to the unit
2. **Security standards matrix** — maps threats, controls, and 8FA-SEC-* standards to the unit
3. **Coding standards matrix** — maps applicable 8FA-NODE-*, 8FA-ARCH-*, 8FA-TRPC-*, 8FA-DRIZZLE-*, 8FA-FE-*, 8FA-LLM-*, 8FA-INTEGRATIONS-*, or other coding standards

Architect uses [`unit-of-work-review`](../../8fa-senior-architect/skills/unit-of-work-review/SKILL.md) to add the coding standards matrix and validate boundaries.

After all units are updated:
- `ARCHITECT-REVIEW-SUMMARY.md` — findings per unit (ARCH-NN IDs), overall verdict
- `QA-AUDIT-SUMMARY.md` — coverage assessment per unit (AUD-NN IDs), gaps, verdict
- `SECURITY-AUDIT-SUMMARY.md` — threat mapping per unit (SEC-NN IDs), residual risk, verdict

---

### Phase 9 closeout — Tech Debt awareness reminder (PM)

**Owner:** PM

Inception is now complete. Before declaring the package ready, re-read `docs/tech-debt-registry.md` and emit the closing Tech Debt callout (same format as Hard Rule 21):

> ⚠️ **Tech Debt reminder — {N} open item(s) still outstanding**
> | ID | Title | Urgency | Severity | Must fix by |
> |---|---|---|---|---|
> | … | … | … | … | … |
>
> *Inception package is ready. Would you like to review the tech debt registry before handing off to Engineering? (yes / skip)*

- **yes** — present the full registry.
- **skip** — log `"Tech debt review offered and declined at inception close"` in `decisions[]`.

Also check whether any newly scoped WUs in this inception intersect with open TD items. If so, surface the intersection:

> *Note: WU-NNN overlaps with TD-001-B (extension hooks). Consider scheduling the tech debt resolution as a companion WU in Sprint 2.*

---

## Package README template

Save to `docs/features/{project-slug}/README.md`:

```markdown
# {Project Name} — Project Package

**Status:** Active
**Last updated:** {date}

## Documents

| File | Owner persona | Purpose |
|------|---------------|---------|
| [`project-background.md`](project-background.md) | PM | Context, goals, stakeholders, success definition |
| [`project-plan.md`](project-plan.md) | PM | Phases, milestones, gates, risks, DoD |
| [`implementation-plan.md`](implementation-plan.md) | Architect | Architecture, contracts, sequencing, observability, rollback |
| [`security-plan.md`](security-plan.md) | Security | Threat model, controls, 8FA-SEC-* mapping |
| [`quality-plan.md`](quality-plan.md) | QA | Objectives, test layers, gates |
| [`risk-management-plan.md`](risk-management-plan.md) | PM | Consolidated risk register, rollback policy |
| [`units-of-work/README.md`](units-of-work/README.md) | Architect | Unit index, dependency graph, sequencing |

## Sequencing (how this was built)

1. **PM** checked Tech Debt registry and offered review (Phase 0)
2. **PM** prepared `project-background.md` (Phase 1)
2. **PM self-review subagent** on background (Phase 1.5); **user gate** approved (Phase 1.7)
3. **Multi-persona** feedback on background (Phase 2 — complex/critical only)
4. **PM** prepared `project-plan.md` (Phase 3)
5. **2x PM self-review subagents** on plan (Phase 3.5); **user gate** approved (Phase 3.7)
6. **Multi-persona** feedback on plan (Phase 4 — complex/critical only)
7. **Architect subagent** authored `implementation-plan.md` (Phase 4.5); **2x Architect self-reviews** (Phase 4.6); **user gate** approved (Phase 4.7)
8. **Security** produced `security-plan.md` (Phase 5)
9. **QA** produced `quality-plan.md` (Phase 6)
10. **PM** produced `risk-management-plan.md` (Phase 7)
11. **Architect + PM** decomposed into units of work (Phase 8); **user gate** approved (Phase 8.5)
12. **Architect + QA + Security** reviewed units and added standards matrices (Phase 9)

## Critical path

{Describe the critical path through the units of work}
```

---

## Complexity assessment

At the start of inception, classify the project:

| Tier | Criteria | Background feedback (Phase 2) | Plan feedback (Phase 4) | Min personas |
|------|----------|-------------------------------|--------------------------|--------------|
| **Simple** | Single layer, ≤ 3 units, no auth/data/tenant changes | Skip | Skip | PM + Architect |
| **Medium** | 2 layers or new routes or DB changes | Recommended | Recommended | PM + Architect + QA |
| **Complex** | Auth, multi-tenant, data model, external integrations, ≥ 6 units | Required | Required | All (PM + Architect + QA + Security + Engineer) |
| **Critical** | Payment data, PII, schema migration, security-sensitive, multi-system | Required + external AI | Required + external AI | All + external review |

**Mandatory regardless of tier** (per Hard Rules 8 + 9 + 21):

- Phase 0 (Tech Debt registry check and user offer — opening)
- Phase 1.5 (PM self-review on background)
- Phase 1.7 (user gate on background)
- Phase 1.8 (project classification — stub for `bug_fix`/`spike`, full for others)
- Phase 1.9 (user gate on classification)
- Phase 3.5 (2x PM self-reviews on plan)
- Phase 3.7 (user gate on plan)
- Phase 4.4 (architectural pattern analysis — conditional on classification type and tier; see Phase 4.4 skip condition)
- Phase 4.4.7 (user gate on patterns — runs when Phase 4.4 runs)
- Phase 4.5 (Architect implementation plan)
- Phase 4.6 (2x Architect self-reviews on impl plan)
- Phase 4.7 (user gate on impl plan)
- Phase 8.5 (user gate on units-of-work index)
- Phase 9 closeout (Tech Debt registry check and user offer — closing)

The cross-persona Phases 2 and 4 follow the tier rules above; the same-persona self-review and user-gate phases run for every project. For `simple` tier projects the self-review subagent will frequently return "no concerns" — that is a valid synthesis outcome and closes the phase cheaply.

---

## 8figure-specific guidance

- `src/server/` work: reference **8FA-NODE-***, **8FA-ARCH-***, **8FA-TRPC-***, **8FA-DRIZZLE-*** standards in coding standards matrix
- `src/client/` work: reference **8FA-FE-*** standards in coding standards matrix
- LLM call sites: always pull in **8FA-LLM-01** in addition to the baseline
- External integrations / OAuth / webhooks: always pull in **8FA-INTEGRATIONS-01** in addition to the baseline
- Auth / tenant changes (`agencyId` / `clientId`): always pull in **8FA-SEC-*** companions beyond baseline (especially **8FA-SEC-02**)
- Data model changes: reference **8FA-DATA-*** standards (especially **8FA-DATA-02** for schema/migrations and **8FA-DATA-04** for query optimization)
- Cross-stack: both server (NODE / ARCH / TRPC / DRIZZLE) and client (FE) matrices needed per unit
- Standards registry: [`../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md`](../../8fa-senior-architect/standards/STANDARDS-REGISTRY.md)
