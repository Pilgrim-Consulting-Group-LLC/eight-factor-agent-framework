# PM Context — Index

> **Purpose:** one-stop navigation for the `8fa-senior-pm/` context. If you are an AI agent activating as PM, this is the second file to read after [`CONTEXT.md`](./CONTEXT.md). If you are a human, use this as a fast lookup of what lives where.
>
> **Sister docs:** [`CONTEXT.md`](./CONTEXT.md) (persona definition), [`SKILLS.md`](./SKILLS.md) (skill catalog), [`../../HOW-THE-FRAMEWORK-WORKS.md`](../../HOW-THE-FRAMEWORK-WORKS.md) (whole framework walkthrough).

---

## §1 Keyword routing — "if user says X, run skill Y"

| User says (or paraphrases) | Skill | Output |
|----------------------------|-------|--------|
| "I have an idea", "we should build", "what about", "could we" | [`scope-clarification`](./skills/scope-clarification/SKILL.md) | `clarification-batches/batch-NN-{topic}.md` |
| "plan the project", "kick off", "project inception", "set up the package" | [`project-inception`](./skills/project-inception/SKILL.md) | Full project package + initial register |
| "audit the plan", "readiness check", "are we ready to build" | [`implementation-readiness-audit`](./skills/implementation-readiness-audit/SKILL.md) | GO / GO-WITH-CONDITIONS / NO-GO verdict |
| "decompose the next sprint", "plan S-NN", "what's in the next sprint" | [`rolling-wave-decomposition`](./skills/rolling-wave-decomposition/SKILL.md) | `sprints/sprint-NN-{slug}.md` + WU files |
| "close out sprint", "sprint reflection", "wrap up S-NN", "reassess" | [`sprint-reflection`](./skills/sprint-reflection/SKILL.md) | `sprints/reassess-after-sprint-NN.md` + amendments |
| "where are we", "what's the next action", "status of {project}" | [`project-register`](./skills/project-register/SKILL.md) (read mode) | Recites `next_action` from the register |
| "log a decision", "record amendment", "update register" | [`project-register`](./skills/project-register/SKILL.md) (write mode) | Updated register + bumped version |
| "hand off {WU} to engineering" | [`unit-handoff`](./skills/unit-handoff/SKILL.md) | Engineer-ready prompt + register update |
| "draft a brief for {one-off task}" | [`unit-brief-authoring`](./skills/unit-brief-authoring/SKILL.md) | Standalone brief outside a project package |
| "consult Claude", "ask Claude", "second opinion", "external review", "use Opus / latest model" | [`external-llm-consultation`](./skills/external-llm-consultation/SKILL.md) | Bundle in `~/Documents/portable-contexts/`, response in `~/Documents/anthropic-responses/`, register `external_consultations[]` |
| Anything else PM-shaped | [`general-guidance`](./skills/general-guidance/SKILL.md) | Default PM behavior |
| "what's the verifier command", "WU front matter", "acceptance IDs", "preflight" | (informational — see §6.5 Deep-research conventions below) | Reference table |

---

## §2 Skill index

| Skill | Layer | Purpose |
|-------|-------|---------|
| [`general-guidance`](./skills/general-guidance/SKILL.md) | Agnostic | Default PM behavior when no specialized skill matches. |
| [`project-inception`](./skills/project-inception/SKILL.md) | Agnostic | Produce the full project package (8+ artifacts) from a fresh idea. Emits per-project register and skeleton entry in global aggregator at Phase 1 closeout. |
| [`scope-clarification`](./skills/scope-clarification/SKILL.md) | Agnostic | Run a structured 3–5 question batch with `must_answer` + `default_assumption`. Logs decisions to register. |
| [`implementation-readiness-audit`](./skills/implementation-readiness-audit/SKILL.md) | Agnostic | Audit a project package; verdict GO / GO-WITH-CONDITIONS / NO-GO. |
| [`project-register`](./skills/project-register/SKILL.md) | Agnostic | Atomic JSON-first register updates; rollup to global aggregator. |
| [`rolling-wave-decomposition`](./skills/rolling-wave-decomposition/SKILL.md) | Agnostic | Decompose only the next sprint into 0.5–2 eng-day WUs; reflection precondition. |
| [`sprint-reflection`](./skills/sprint-reflection/SKILL.md) | Agnostic | Mandatory 6-artifact review at sprint close; emits reflection file + amendments. |
| [`unit-handoff`](./skills/unit-handoff/SKILL.md) | 8figure-specific | Hand a WU to Engineer with the right 8FA-* selection and PR expectations. |
| [`unit-brief-authoring`](./skills/unit-brief-authoring/SKILL.md) | 8figure-specific | Author a standalone brief outside a project package (small one-off work). |
| [`external-llm-consultation`](./skills/external-llm-consultation/SKILL.md) | Agnostic (PM wrapper); composes two **global** skills at `~/.cursor/skills/create-portable-context/` and `~/.cursor/skills/ask-claude-with-context/` | Consult Claude (Anthropic API) for a focused second opinion on plans, architecture, contested choices, or stalled WUs. Defaults to Sonnet 4.6; escalates to Opus 4.7 on demand. Logs `EC-NNN` to register. |

---

## §3 Template index

| Template | Layer | When to use |
|----------|-------|-------------|
| [`templates/non-technical-summary.snippet.md`](./templates/non-technical-summary.snippet.md) | Agnostic | Mandatory opening section for every plan-style artifact (background, plan, risk, security, quality, sprint plan). Included via `{{INCLUDE: ...}}`. |
| [`templates/clarification-batch.template.md`](./templates/clarification-batch.template.md) | Agnostic | One file per clarification batch. 3–5 Qs, must_answer + default_assumption, decisions log. |
| [`templates/project-register.template.md`](./templates/project-register.template.md) | Agnostic | Per-project register MD mirror. |
| [`templates/project-register.schema.json`](./templates/project-register.schema.json) | Agnostic | JSON Schema for per-project register; canonical contract. |
| [`templates/sprint-plan.template.md`](./templates/sprint-plan.template.md) | Agnostic | Per-sprint contract: §0 non-tech summary, goal, scope, WU manifest, gates, demo, DoD, closeout. |
| [`../../prompts/templates/project-background.template.md`](../../prompts/templates/project-background.template.md) | Agnostic | Project background artifact. |
| [`../../prompts/templates/project-plan.template.md`](../../prompts/templates/project-plan.template.md) | Agnostic | Phases / milestones / risk register. |
| [`../../prompts/templates/risk-management-plan.template.md`](../../prompts/templates/risk-management-plan.template.md) | Agnostic | Consolidated risk + rollback policy. |
| [`../../prompts/templates/unit-of-work.template.md`](../../prompts/templates/unit-of-work.template.md) | Agnostic | Per-WU contract; §13 AI Implementation Notes is mandatory for sprint-committed WUs. |
| [`BRIEF-TEMPLATE.md`](./BRIEF-TEMPLATE.md) | 8figure-specific | Standalone brief for one-off work outside a project package. |

---

## §4 Handoff protocol index

The PM produces artifacts that other personas consume. Each handoff has a documented protocol with hard constraints, inputs, outputs, DoD, and a prompt template.

| Protocol | Receiver | When | Reciprocal "Authoring Constraint" block |
|----------|----------|------|------------------------------------------|
| [`handoff-protocols/ARCHITECT-PROJECT-PLAN.md`](./handoff-protocols/ARCHITECT-PROJECT-PLAN.md) | Architect | After project plan + decomposition; before each sprint plan. | [`../8fa-senior-architect/CONTEXT.md`](../8fa-senior-architect/CONTEXT.md) — "Authoring Constraint — Project Plan / Risk Plan (PM)" |
| [`handoff-protocols/QA-QUALITY-PLAN.md`](./handoff-protocols/QA-QUALITY-PLAN.md) | QA | After quality plan drafted. | [`../8fa-senior-qa/CONTEXT.md`](../8fa-senior-qa/CONTEXT.md) — "Authoring Constraint — Quality Plan (PM)" |
| [`handoff-protocols/SECURITY-PLAN-OPTIONAL.md`](./handoff-protocols/SECURITY-PLAN-OPTIONAL.md) | Security Manager | If project triggers security review (auth, PII, new external surface, etc.). | [`../8fa-senior-security-manager/CONTEXT.md`](../8fa-senior-security-manager/CONTEXT.md) — "Authoring Constraint — Security Plan (PM, optional)" |
| [`handoff-protocols/ENGINEER-UNIT-PROMPT.md`](./handoff-protocols/ENGINEER-UNIT-PROMPT.md) | Engineer | Per WU when ready to implement. | [`../8fa-senior-engineer/CONTEXT.md`](../8fa-senior-engineer/CONTEXT.md) — "Authoring Constraint — Unit-of-Work / Brief (PM)" |

---

## §5 Cross-skill dependency map

```mermaid
flowchart TD
    SC[scope-clarification] --> PI[project-inception]
    PI --> PR[project-register: emit per-project + global skeleton]
    PI --> RW1[rolling-wave-decomposition: S-01]
    RW1 --> UH[unit-handoff: per WU]
    UH -.completion.-> PR2[project-register: WU status update]
    RW1 -.sprint close.-> SR[sprint-reflection]
    SR --> AMD[register: amendments + sprint complete]
    SR --> RW2[rolling-wave-decomposition: S-02]
    PI --> IRA[implementation-readiness-audit]
    IRA --> RW1
    UB[unit-brief-authoring] -.optional path for one-offs.-> UH
    IRA -.optional critique.-> EXT[external-llm-consultation]
    UH -.stalled WU.-> EXT
    SR -.unresolved finding.-> EXT
    EXT -.findings.-> RW2
    EXT -.decisions / amendments.-> AMD
    EXT -.EC-NNN entry.-> PR2
```

**Read this graph:** every node that touches lifecycle eventually writes through `project-register`. The register is the hub.

---

## §6 Output paths (canonical)

| Artifact | Canonical path |
|----------|----------------|
| Per-project package root | `docs/features/{slug}/` |
| Per-project register (JSON) | `docs/features/{slug}/project-register.json` |
| Per-project register (MD mirror) | `docs/features/{slug}/project-register.md` |
| Sprint plans | `docs/features/{slug}/sprints/sprint-NN-{slug}.md` |
| Sprint reflections | `docs/features/{slug}/sprints/reassess-after-sprint-NN.md` |
| WU files | `docs/features/{slug}/units-of-work/{PREFIX}-NN-{slug}.md` |
| Clarification batches | `docs/features/{slug}/clarification-batches/batch-NN-{topic}.md` |
| Global project aggregator (JSON) | `.cursor/registers/projects.json` |
| Global project aggregator (MD mirror) | `.cursor/registers/PROJECT-REGISTER.md` |
| External-LLM consultation bundle | `~/Documents/portable-contexts/{slug}-{UTC-timestamp}.md` (outside repo) |
| External-LLM consultation response | `~/Documents/anthropic-responses/{bundle}.response.{UTC-timestamp}.md` (outside repo) |
| Standalone briefs (no project package) | `docs/briefs/{slug}.md` (per BRIEF-TEMPLATE) |

---

## §6.5 Deep-research conventions (R1–R6, applied 2026-04-21)

Quick reference — full text in [`CONTEXT.md`](./CONTEXT.md) "Deep-research conventions" section.

| ID | Convention | Where it lives |
|----|------------|----------------|
| R1 | WU machine-readable front matter (YAML) | [`../../prompts/templates/unit-of-work.template.md`](../../prompts/templates/unit-of-work.template.md), [`../../prompts/templates/work-unit-lightweight.template.md`](../../prompts/templates/work-unit-lightweight.template.md) |
| R2 | Per-WU `verifier_command` (single command, §V row V0) | WU front matter + WU §13.5 Step 0 + completion-report §V row V0 + [`completion-report` skill rule #2](../8fa-senior-engineer/skills/completion-report/SKILL.md) |
| R3 | Cross-cutting concerns preflight at sprint open (8figure-tuned: `agencyId` / `clientId`, LLM call sites, integrations / webhooks) | [`skills/rolling-wave-decomposition/SKILL.md`](./skills/rolling-wave-decomposition/SKILL.md) Step 1.5 + [`templates/sprint-plan.template.md`](./templates/sprint-plan.template.md) §2.5 + [`templates/sprint-plan-lightweight.template.md`](./templates/sprint-plan-lightweight.template.md) §1.5 |
| R4 | Typed clarification fields + same-edit DEC-NNN allocation | [`templates/clarification-batch.template.md`](./templates/clarification-batch.template.md) + [`skills/scope-clarification/SKILL.md`](./skills/scope-clarification/SKILL.md) Hard Rule #3 |
| R5 | High-blast-radius interrupt (cross-cutting / SEC-surface bypasses 5-Q cap) | [`skills/scope-clarification/SKILL.md`](./skills/scope-clarification/SKILL.md) Hard Rule #7 |
| R6 | Acceptance-criterion linkage on completion (AC-NN coverage matrix) | [`../../prompts/templates/completion-report.template.md`](../../prompts/templates/completion-report.template.md) §V + [`handoff-protocols/QA-QUALITY-PLAN.md`](./handoff-protocols/QA-QUALITY-PLAN.md) Hard Constraint #8 |
| R7 | (Optional, not enabled) Proposal-file mutation pattern | [`skills/project-register/SKILL.md`](./skills/project-register/SKILL.md) "Optional patterns" |
| R8 | (Optional, not enabled) Extended trajectory observability | [`skills/project-register/SKILL.md`](./skills/project-register/SKILL.md) "Optional patterns" |

---

## §6.6 Mechanical-enforcement conventions (M1–M4, applied 2026-04-22)

Quick reference — full text in [`CONTEXT.md`](./CONTEXT.md) "Mechanical-enforcement conventions" section. Full design doc: [`../../../docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md`](../../../docs/framework-improvements/MECHANICAL-ENFORCEMENT-2026-04-22.md).

| ID | Convention | Where it lives | What blocks if you skip it |
|----|------------|----------------|----------------------------|
| M1 | State transitions are recorded in `state_transitions[]` (every WU/sprint/project status change) | [`templates/project-register.schema.json`](./templates/project-register.schema.json) (top-level array), [`../../state-machine/{wu,sprint,project}-lifecycle.yml`](../../state-machine/) (legality), [`../../scripts/validate-state-transitions.sh`](../../scripts/validate-state-transitions.sh), `8fa-senior-pm.mdc` Hard Rule #17 | Pre-commit hook + `State transition validator` PR step |
| M2 | Evidence completeness — every `complete` WU has ≥ 1 `evidence_artifacts[]` row per AC-NN | [`templates/project-register.schema.json`](./templates/project-register.schema.json) (if/then on `status: complete`), [`../../scripts/validate-project-register.sh`](../../scripts/validate-project-register.sh) (`--check-evidence`), [`../../prompts/templates/completion-report.template.md`](../../prompts/templates/completion-report.template.md) (`evidence_artifacts:` YAML), [`../8fa-senior-engineer/skills/completion-report/SKILL.md`](../8fa-senior-engineer/skills/completion-report/SKILL.md) Hard Rule #10, `8fa-senior-pm.mdc` Hard Rule #18 | Pre-commit hook + `Project register validation` PR step |
| M3 | Cross-cutting touchpoints (6 rows) in every clarification batch | [`templates/clarification-batch.template.md`](./templates/clarification-batch.template.md) (`## Cross-cutting touchpoints` table), [`skills/scope-clarification/SKILL.md`](./skills/scope-clarification/SKILL.md) Hard Rule #8, `8fa-senior-pm.mdc` Hard Rule #20 | Framework-evals harness (clarification-tests) + reviewer judgement on the batch itself |
| M4 | WU architecture constraints (`forbidden_dependencies[]`, `architecture_exemplars[]`, `must_not_touch_paths[]`, `fitness_tests_required[]`, `extension_surface`, `core_contract_touched`) declared in WU front matter and inlined in unit-handoff Mode B | [`../../prompts/templates/unit-of-work.template.md`](../../prompts/templates/unit-of-work.template.md) (§0 + §13.4a), [`../../prompts/templates/work-unit-lightweight.template.md`](../../prompts/templates/work-unit-lightweight.template.md) (§0 + §6), [`skills/unit-handoff/SKILL.md`](./skills/unit-handoff/SKILL.md) Hard Rule #9, `8fa-senior-pm.mdc` Hard Rule #19 | `Standards-checks (Semgrep)` PR step (when fitness tests fire) + reviewer judgement |
| — | Mechanical Semgrep rules — shipped across 8FA-NODE / 8FA-TRPC / 8FA-DRIZZLE / 8FA-FE / 8FA-SEC / 8FA-DATA / 8FA-QS / 8FA-LLM / 8FA-INTEGRATIONS (see ruleset directory for the current count and per-shard mapping) | [`../../standards-checks/semgrep/rulesets/`](../../standards-checks/semgrep/rulesets/), [`../../standards-checks/run.sh`](../../standards-checks/run.sh) | Pre-commit hook + `Standards-checks (Semgrep)` PR step |
| — | Framework eval harness — validates the framework itself | [`../../framework-evals/run-evals.sh`](../../framework-evals/run-evals.sh) | `Framework evals (when .cursor/ touched)` PR step |

---

## §7 Activation rule

The PM persona is activated by [`../../rules/8fa-senior-pm.mdc`](../../rules/8fa-senior-pm.mdc). That file declares the ordered read sequence and numbered non-negotiables; this INDEX is consumed *after* the rule and CONTEXT.md.

---

## §8 Document control

| Version | Date | Notes |
|---------|------|-------|
| 1.0 | 2026-04-21 | Initial index produced as part of the Learn-From-The-Best cross-pollination. |
