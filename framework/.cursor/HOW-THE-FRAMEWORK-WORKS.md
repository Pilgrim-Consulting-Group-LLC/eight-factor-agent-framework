# How the 8figure Cursor framework works

> **Audience:** every contributor (human or AI) who touches `.cursor/` in this repo. This document is the single, plain-language walkthrough of how the agentic delivery framework operates from "user has an idea" through "code lands in production."
>
> **Status:** authoritative. If this document and a skill disagree, the skill wins for *its* slice but this document is the canonical map.
>
> **Sister docs:** [`README.md`](./README.md) (entry point), [`ORCHESTRATION.md`](./ORCHESTRATION.md) (pipelines and gates), [`CHANGELOG.md`](./CHANGELOG.md) (what changed and why).

---

## §0 At a glance — the cast

Every project is run by a small team of named personas. Each persona is a Cursor context with rules, skills, and templates. Each persona has one job and tries hard not to do anyone else's job.

| Persona | Rule (`.mdc`) | Context | Owns |
|---------|---------------|---------|------|
| **PM (Project Manager)** | [`rules/8fa-senior-pm.mdc`](./rules/8fa-senior-pm.mdc) | [`contexts/8fa-senior-pm/`](./contexts/8fa-senior-pm/) | Plain-language brief, project plan, sprint plans, work units, register, clarification batches, decisions, amendments. |
| **Architect** | [`rules/8fa-senior-architect.mdc`](./rules/8fa-senior-architect.mdc) | [`contexts/8fa-senior-architect/`](./contexts/8fa-senior-architect/) | Architecture review, 8FA-* shard selection, seam validation, over-architecture check. |
| **QA (Senior QA)** | [`rules/8fa-senior-qa.mdc`](./rules/8fa-senior-qa.mdc) | [`contexts/8fa-senior-qa/`](./contexts/8fa-senior-qa/) | Quality plan, QA audit, test layer policy, evidence. |
| **Security Manager** | [`rules/8fa-senior-security-manager.mdc`](./rules/8fa-senior-security-manager.mdc) | [`contexts/8fa-senior-security-manager/`](./contexts/8fa-senior-security-manager/) | Threat model, security plan (when needed), security audit, 8FA-SEC mapping. |
| **Engineer** | [`rules/8fa-senior-engineer.mdc`](./rules/8fa-senior-engineer.mdc) | [`contexts/8fa-senior-engineer/`](./contexts/8fa-senior-engineer/) | Bounded implementation in the Node 24 + TypeScript Express + tRPC + Drizzle server (`src/server/`) and the React 19 + Vite 7 client (`src/client/`). Cites 8FA-* in PRs. |
| **Standards Process Engineer** | [`rules/8fa-senior-standards-process-engineer.mdc`](./rules/8fa-senior-standards-process-engineer.mdc) | [`contexts/8fa-senior-standards-process-engineer/`](./contexts/8fa-senior-standards-process-engineer/) | 8FA-* registry hygiene, shard lifecycle, conflict resolution. |
| **Delivery Workflows** | — | [`contexts/8fa-delivery-workflows/`](./contexts/8fa-delivery-workflows/) | Cross-persona orchestration patterns; lives alongside [`ORCHESTRATION.md`](./ORCHESTRATION.md). |

**Rule of thumb:** if you don't know who owns a question, the PM does. The PM is the routing layer.

---

## §1 The artifact map

Every project lives at `docs/features/{project-slug}/`. The package is the same shape every time — that consistency is what makes the framework legible to a brand-new agent reading it cold.

```
docs/features/{slug}/
├─ project-background.md         # context, goals, stakeholders, success def
├─ project-plan.md               # phases, milestones, risks
├─ security-plan.md              # threat model, controls, 8FA-SEC map (or rationale-for-skip)
├─ quality-plan.md               # quality objectives, test layers, gates
├─ risk-management-plan.md       # consolidated risks, rollback policy
├─ project-register.md           # human-readable lifecycle + next_action
├─ project-register.json         # machine-readable mirror (source of truth)
├─ ARCHITECT-REVIEW-SUMMARY.md   # architect verdict
├─ QA-AUDIT-SUMMARY.md           # QA verdict
├─ SECURITY-AUDIT-SUMMARY.md     # security verdict (if security plan exists)
├─ units-of-work/
│  ├─ README.md                  # dependency graph + unit index
│  ├─ {PREFIX}-NN-{slug}.md      # one file per WU; §13 AI Implementation Notes
│  └─ {PREFIX}-NN-completion-report.md
├─ sprints/
│  ├─ sprint-NN-{slug}.md
│  └─ reassess-after-sprint-NN.md
└─ clarification-batches/
   └─ batch-NN-{topic}.md
```

The global aggregator lives one level up at `.cursor/registers/`:

```
.cursor/registers/
├─ PROJECT-REGISTER.md           # human-readable rollup of all active projects
├─ projects.json                 # machine-readable rollup (source of truth)
└─ projects.schema.json          # JSON schema for the rollup
```

Mechanical-enforcement scaffolding (deep-research-2 / 2026-04-22):

```
.cursor/
├─ state-machine/
│  ├─ wu-lifecycle.{yml,json}        # legal & forbidden WU state transitions
│  ├─ sprint-lifecycle.{yml,json}
│  └─ project-lifecycle.{yml,json}
├─ scripts/
│  ├─ validate-project-register.sh   # --all --check-evidence (schema + evidence completeness)
│  ├─ validate-state-transitions.sh  # --branch | --staged | --file PATH
│  └─ pre-commit/run-checks.sh       # local gate composing all three validators
├─ standards-checks/
│  └─ semgrep/rulesets/{8fa-be,8fa-fe,8fa-sec,8fa-data,8fa-qs}/  # mechanical 8FA-* rules + fixtures
└─ framework-evals/
   ├─ run-evals.sh                   # traceability + state-machine + clarification + Semgrep replays
   ├─ traceability-tests/            # good + bad register fixtures
   ├─ state-machine-tests/{legal,illegal}/
   ├─ clarification-tests/
   └─ sample-wus/
```

The complementary CI steps (`bitbucket-pipelines.yml` → pull-requests) are: `Project register validation`, `State transition validator`, `Standards-checks (Semgrep)`, and `Framework evals (when .cursor/ touched)`.

---

## §2 Vocabulary (Sprint vs. Milestone vs. Phase)

The framework speaks two interlocking schedules. Both are real. Don't conflate them.

| Term | Owned by | Purpose | Granularity |
|------|----------|---------|-------------|
| **Phase** | Project plan (`project-plan.md`) | Coarse program structure (e.g. "Phase 1: Inception", "Phase 2: Build", "Phase 3: Hardening"). | Multi-week. |
| **Milestone** | Project plan | Observable goalposts within a phase (e.g. "M2.1 — saved layouts API GA"). | 1–3 weeks. |
| **Sprint** | Sprint plan (`sprint-NN-{slug}.md`) | Time-boxed delivery slice. One sprint produces one shippable demo. | 1–2 weeks (typically 5 eng-days). |
| **Sprint Zero** | Project inception ([`contexts/8fa-senior-pm/skills/project-inception/SKILL.md`](./contexts/8fa-senior-pm/skills/project-inception/SKILL.md)) | The analysis-only "sprint" that produces the foundational artifacts before any code is committed. | Variable. |
| **Work Unit (WU)** | Per-WU file under `units-of-work/` | The smallest atomic chunk an Engineer implements: 0.5–2 eng-days. | Sub-day. |

**Mapping:** Sprints contain WUs. Milestones contain Sprints. Phases contain Milestones.

---

## §3 The lifecycle (mermaid)

### High-level: from idea to first commit

```mermaid
sequenceDiagram
    participant U as User
    participant PM
    participant A as Architect
    participant QA
    participant S as Security
    participant E as Engineer

    U->>PM: "I have an idea: X"
    PM->>PM: Run scope-clarification (clarification-batch.md)
    PM-->>U: 3–5 questions (must_answer flagged + default_assumption)
    U-->>PM: Answers (or accept defaults)
    PM->>PM: project-inception → emit foundational artifacts + register
    PM->>A: Handoff: ARCHITECT-PROJECT-PLAN.md
    A-->>PM: ARCHITECT-REVIEW-SUMMARY.md (GO / GO WITH CONDITIONS / NO-GO)
    PM->>QA: Handoff: QA-QUALITY-PLAN.md
    QA-->>PM: QA-AUDIT-SUMMARY.md
    PM->>S: Handoff: SECURITY-PLAN-OPTIONAL.md (if applicable)
    S-->>PM: SECURITY-AUDIT-SUMMARY.md (or rationale-for-skip)
    PM->>PM: implementation-readiness-audit
    PM->>PM: rolling-wave-decomposition for S-01
    PM->>E: Handoff: ENGINEER-UNIT-PROMPT.md (per WU)
    E-->>PM: PR + completion report
    PM->>PM: sprint-reflection at sprint close
    PM->>PM: rolling-wave-decomposition for S-02
```

### Per-sprint loop (rolling wave)

```mermaid
flowchart LR
    A[Sprint S-N planned] --> B[WUs handed to Engineer]
    B --> C[Code, PR, audits, merge]
    C --> D{Sprint goal met?}
    D -->|Yes| E[Sprint complete]
    D -->|Partial| F[Carry over to S-N+1]
    E --> G[sprint-reflection: re-read 6 artifacts]
    F --> G
    G --> H{Amendments?}
    H -->|Yes| I[Apply amendments to foundational artifacts]
    H -->|No| J[Reflection filed]
    I --> J
    J --> K[rolling-wave-decomposition: plan S-N+1]
    K --> A
```

### Per-WU contract

```mermaid
flowchart TD
    P[PM authors WU file<br/>per unit-of-work.template.md] --> Q[§13 AI Implementation Notes populated]
    Q --> R[PM: ENGINEER-UNIT-PROMPT.md handoff]
    R --> E[Engineer reads §13: entry points, allowed files, commands, decision rules]
    E --> S[Engineer codes; runs §13.5 commands]
    S --> T[PR cites 8FA-* per §13.7]
    T --> U[QA / Security audit gates]
    U --> V[Completion report filed]
    V --> W[PM updates register: WU status → complete]
```

---

## §4 Register semantics

The Project Register is the framework's **single source of lifecycle truth**. It exists in two layers:

### 4.1 Per-project register

Lives at `docs/features/{slug}/project-register.{md,json}`. The JSON is canonical; the MD mirrors it.

Structure:

```jsonc
{
  "register_version": 7,                       // bumped on every write
  "last_updated": "2026-04-21T14:32:00Z",
  "project": { "slug": "...", "name": "...", "phase": "build" },
  "next_action": {                             // never empty for active projects
    "id": "NA-014",
    "owner": "Engineer",                       // PM | Architect | QA | Security | Engineer | StandardsEng | User
    "instruction": "Implement BE-04 (saved layouts API)",
    "why_now": "Sprint S-02 plan approved; BE-04 is unblocked",
    "how_to_start": "Read ENGINEER-UNIT-PROMPT.md and BE-04 §13",
    "blocking": []
  },
  "sprints": [ { "id": "S-01", "status": "complete", "reflection_file": "sprints/reassess-after-sprint-01.md", ... } ],
  "decisions": [ { "id": "D-003", "summary": "Adopt JWT over session cookies", "source": "batch-02-auth.md", ... } ],
  "amendments": [ { "id": "AMD-001", "artifact": "project-plan.md", "summary": "Add R-07 vendor SLA risk", ... } ]
}
```

### 4.2 Global aggregator

Lives at `.cursor/registers/projects.{md,json}`. It rolls up each active project's `next_action`, status, and last update.

### 4.3 Hard rules

1. **JSON is the source of truth.** MD is a regenerated mirror. Edit JSON first.
2. **Atomic writes.** Touch JSON and MD together; bump `register_version` once per write.
3. **Never invent `next_action`.** Derive it from the most recent event (PM authored a plan, Architect closed a review, Engineer merged a PR, etc.).
4. **Per-project → global rollup is one-way.** When a per-project register changes, the global aggregator re-derives its row from the per-project file. The global file is never edited by hand.

See [`contexts/8fa-senior-pm/skills/project-register/SKILL.md`](./contexts/8fa-senior-pm/skills/project-register/SKILL.md) for the full event → update matrix.

---

## §5 Trigger → outcome quick reference

If you say this to the PM (or to any persona), this is what happens.

| Trigger phrase (user) | Active persona | Skill / protocol invoked | Output artifact(s) |
|-----------------------|----------------|--------------------------|--------------------|
| "I have an idea: …" | PM | `scope-clarification` | `clarification-batches/batch-NN-{topic}.md` |
| "Plan the project" / "project inception" | PM | `project-inception` | Full project package + initial register |
| "Audit the plan" / "readiness check" | PM | `implementation-readiness-audit` | GO / GO-WITH-CONDITIONS / NO-GO verdict |
| "Plan the next sprint" / "decompose S-NN" | PM | `rolling-wave-decomposition` | `sprints/sprint-NN-{slug}.md` + WU files |
| "Close out sprint" / "sprint reflection" | PM | `sprint-reflection` | `sprints/reassess-after-sprint-NN.md` + amendments |
| "Where are we?" / "what's the next action?" | PM | `project-register` (read) | Reads register, recites `next_action` |
| "Validate plan against 8FA-*" | Architect | Architect review | `ARCHITECT-REVIEW-SUMMARY.md` |
| "Quality audit" | QA | QA audit | `QA-AUDIT-SUMMARY.md` |
| "Security audit" | Security | Security audit | `SECURITY-AUDIT-SUMMARY.md` |
| "Implement {PREFIX}-NN" | Engineer | per WU §13 + ENGINEER-UNIT-PROMPT (R1 front matter, R2 verifier_command, R6 acceptance coverage) | PR + completion report with §V row V0 + Acceptance criteria coverage matrix |
| "What's the verifier for {PREFIX}-NN?" | Engineer (or PM if absent) | WU front matter `verifier_command` field | Single canonical command |
| "Sprint open" / "starting S-NN" | PM | `rolling-wave-decomposition` Step 1.5 (cross-cutting preflight) | Filled 8-row preflight in §2.5 of sprint plan + `decisions[]` rows for "Defer S-NN" items |
| "Add a new 8FA-* shard" | Standards Process Engineer | shard authoring | New shard under `docs/framework/standards/` |
| "Consult Claude" / "ask Claude" / "second opinion" / "external review" / "use Opus / latest model" | PM | `external-llm-consultation` (composes global skills `~/.cursor/skills/create-portable-context/` + `~/.cursor/skills/ask-claude-with-context/`) | Bundle in `~/Documents/portable-contexts/`, response in `~/Documents/anthropic-responses/`, `EC-NNN` row in register `external_consultations[]` |

---

## §6 Non-negotiables cheat sheet

These are enforced by skills and templates — they are *not* style suggestions.

### Framework-wide (all projects)

### PM
1. **Register-first session bootstrap.** PM session opens by reading per-project register and global aggregator before anything else.
2. **Plain-language summary first.** Every plan-style artifact opens with `non-technical-summary.snippet.md` (six headings, plain language, no jargon).
3. **Clarification batches: 3–5 questions.** Never more. `must_answer` items have explicit `default_assumption` if unanswered.
4. **Rolling wave: next sprint only.** Decompose exactly one sprint per invocation; future sprints stay one-line goals.
5. **Reflection precondition.** No new sprint may be planned until the prior sprint's reflection file is filed.
6. **Register bumps in lockstep.** Every event that changes lifecycle state bumps `register_version` + `last_updated` in JSON, mirrors to MD, and rolls up to the global aggregator.
7. **Never invent `next_action`.** Derived from the most recent recorded event.
8. **External LLM consultations are gated.** Confirm bundle + question with the user before calling the API. No 8FA-SEC-04 (PII) / 8FA-SEC-08 (secrets) content in the bundle without explicit approval. Default to Sonnet 4.6; escalate to Opus 4.7 on user request or Opus-grade problems. Log every consultation as `EC-NNN` in `external_consultations[]`. Verify cited findings against the actual code before acting.
9. **WU front matter is mandatory** (R1). Every WU file (standard or lightweight) opens with a YAML block carrying `wu_id`, `sprint`, `mode`, `standards_ids[]`, `decision_ids[]`, `clarification_ids[]`, `external_consultation_ids[]`, `acceptance_ids[]`, `verifier_command`, `depends_on[]`.
10. **`verifier_command` is mandatory per WU** (R2). One canonical command (or one-line composite) the engineer runs to satisfy §V row V0 of the completion report.
11. **Cross-cutting preflight is mandatory at sprint open** (R3). 9 8figure-tuned rows including `agencyId` / `clientId` tenancy, Drizzle migrations, LLM call sites, and external integrations / webhooks. SEC-touching `Y` row → force-upgrade `mode: lightweight` to `mode: standard`.
12. **Clarification batches carry typed fields** (R4): `answer_type`, `blast_radius`, `downstream_artifacts[]`, `emitted_decision_id`. Default-application = SAME-EDIT DEC-NNN allocation + JSON `decisions[]` write + register version bump.
13. **High-blast-radius questions interrupt the 5-Q cap** (R5). `cross-cutting` and `SEC-surface` ambiguities are appended in-batch (or open an INTERRUPT batch immediately), never deferred.
14. **State transitions are recorded** (M1, mechanical-enforcement). Every change to a WU/sprint/project `status` appends a row to the register's `state_transitions[]`; legality and `required_owner` / `required_evidence` are checked against [`.cursor/state-machine/{wu,sprint,project}-lifecycle.yml`](./state-machine/) by [`bash .cursor/scripts/validate-state-transitions.sh`](./scripts/validate-state-transitions.sh) (pre-commit + CI). Forbidden / undefined transitions are rejected outright.
15. **Evidence completeness is mechanical** (M2). Schema if/then on `project-register.schema.json` requires `evidence_ids[]` + `completion_report_id` for any WU with `status: complete`; `bash .cursor/scripts/validate-project-register.sh --check-evidence` further refuses the register when any AC-NN listed in a complete WU's `acceptance_ids[]` lacks a matching `evidence_artifacts[]` row. PM ports the engineer's Completion-Report `evidence_artifacts:` YAML manifest into the register before flipping the WU to `complete`.
16. **Cross-cutting touchpoints in every clarification batch** (M3). The 6-row `## Cross-cutting touchpoints` table (auth/session, `idsite` tenancy, data migration/backfill, observability/SLOs, performance/cost, rollback/feature flag) is mandatory before a batch can leave `Open` (see [`skills/scope-clarification/SKILL.md`](./contexts/8fa-senior-pm/skills/scope-clarification/SKILL.md) Hard Rule #8).
17. **WU architecture constraints are declared up front** (M4). PM populates `forbidden_dependencies[]`, `architecture_exemplars[]`, `must_not_touch_paths[]`, `fitness_tests_required[]`, `extension_surface`, `core_contract_touched` in WU front matter; the `unit-handoff` Mode B prompt inlines them verbatim. WUs with `core_contract_touched: true` or `extension_surface: true` are NOT eligible for `mode: lightweight`.

### Architect
1. **8FA-* IDs are cited in every review.** "Looks fine" is not a review.
2. **Over-architecture verdict is mandatory.** Push back on speculative complexity.
3. **Boundary check is mandatory.** `src/server/` (Express + tRPC + Drizzle) vs. `src/client/` (React + Vite) vs. data layer (Drizzle / MySQL) vs. external (LLM, integrations, webhooks) — call out every crossing.

### QA
1. **Quality objectives are testable.** "High quality" is not a QO.
2. **Test layers are explicit.** Unit / integration / e2e / manual / regression — each named or explicitly N/A.
3. **Evidence is concrete.** Test name, CI report, or manual checklist with date and reviewer.

### Security
1. **Threat model uses an explicit method.** STRIDE or equivalent; no hand-waving.
2. **8FA-SEC mapping is explicit.** Threats → controls → 8FA-SEC IDs.
3. **Skip rationale must be documented** if no security plan is filed (some WUs are genuinely security-trivial — say why).

### Engineer
1. **§13 of the WU is law.** Don't touch §13.4 files. Don't add files outside §13.2. Don't modify outside §13.3.
2. **§13.5 commands run clean.** All steps pass on a fresh checkout before declaring done.
3. **PR cites 8FA-* shards** per §13.7.
4. **Ambiguity → STOP, escalate via clarification batch.** Don't guess.
5. **Step 0 — run the WU `verifier_command` first** (R2). Capture as §V row V0 with real evidence. If V0 is red, drop to §13.5 Steps 1–6 to localize, fix, re-run V0 until green. No completion report ships with V0 red.
6. **Acceptance criteria coverage matrix is mandatory** (R6). Every AC-NN listed in the WU front matter `acceptance_ids[]` MUST appear in the completion report's coverage matrix with at least one supporting §V row and a `met` verdict.
7. **Completion report ships an `evidence_artifacts:` YAML manifest** (M2 mechanical). The manifest mirrors the coverage matrix (one entry per AC-NN, with `verification_method`, `command`, `expected_condition`, `actual_result`, `verdict`, `recorded_at`, `commit_hash`); the PM ports it into the register's top-level `evidence_artifacts[]` before flipping the WU to `complete`. Without it, [`validate-project-register.sh --check-evidence`](./scripts/validate-project-register.sh) refuses the register and the PR fails CI.

### Standards Process Engineer
1. **No conflicting shards.** Conflicts are resolved before a new shard ships.
2. **Shard IDs are immutable** once cited in a project.
3. **Deprecations have a migration note.**

---

## §6a Project-level non-negotiables propagation pattern

Some non-negotiables are **project-specific** — they apply to a particular platform, stack, or codebase section and are too granular for the generic framework rules above. This pattern describes how those rules are authored, stored, and reliably seen by every persona.

### The pattern (three artifacts)

| Artifact | Path | Purpose |
|---|---|---|
| **Standards shard** | `.cursor/contexts/senior-architect/standards/8FA-{STACK}-{NN}-{slug}.md` | Machine-readable rule: intent, verifier commands, owner persona. Loaded by Architect when cited. |
| **Project non-negotiables file** | `docs/{project-or-domain}/non-negotiables.md` | Human-readable SC-NN-* list with plain-English explanation, persona table, and verifier commands. Linked from `.cursorrules`. |
| **`.cursorrules` Non-Negotiables section** | `.cursorrules` § "Non-Negotiables (All Personas)" | Always-on broadcast to every persona every session. New rules added here immediately surface to all agents without waiting for a WU to cite them. |

### How a new non-negotiable is added

1. **Author the shard** — Standards Process Engineer writes `8FA-{STACK}-NN.md` following the existing shard format.
2. **Register it** — Add the ID to the standards table in `.cursorrules` and to `STANDARDS-REGISTRY.md`.
3. **Add an SC-NN-* entry** — Append a row to `docs/{domain}/non-negotiables.md` with plain English, verifier command, and persona table.
4. **Broadcast in `.cursorrules`** — Add a numbered item to the "Non-Negotiables (All Personas)" section with a one-line summary and a pointer to the SC-NN-* ID and the shard.
5. **Notify each persona** — The `.cursorrules` change propagates immediately because `.cursorrules` is read by every agent on every session (it is the always-on workspace rule). No per-CONTEXT.md edit is required for discovery; CONTEXT.md edits are optional for deeper persona-specific guidance.

### How personas consume non-negotiables

| Persona | Consumption point | Action required |
|---|---|---|
| **PM** | `.cursorrules` Non-Negotiables section (always read) | Include affected SC-NN-* IDs in every WU `standards_ids[]` front matter |
| **Architect** | `.cursorrules` + shard file (loaded at review) | Verify each SC-NN is satisfied; cite by ID in ARCHITECT-REVIEW-SUMMARY |
| **Engineer** | `.cursorrules` + WU `standards_ids[]` | Run verifier commands; include evidence in completion report |
| **QA** | `.cursorrules` + quality plan | Execute SC-NN verifier commands as acceptance-evidence steps |
| **Security** | `.cursorrules` + security plan | Include SC-NN security-relevant items (DIP, permission checks) in threat review |
| **Vibe Coder** | `.cursorrules` (always read) | Vibe doc front matter includes active SC-NN-* IDs |
| **UX Designer** | `.cursorrules` (always read) | Flag SC-NN violations in PR design review |

### Studio Commander active non-negotiables

The authoritative list for the `frontend/src/` Angular SPA is:

> **`docs/frontend/non-negotiables.md`**

Each entry is keyed `SC-NN-NN` and maps to an `8FA-NG-*` shard. Any persona working on `frontend/src/` MUST read this file before implementing or reviewing.

---

## §7 FAQ

**Q: I just want to fix a typo. Do I really need a project package?**
No. `ORCHESTRATION.md` defines a fast path for genuinely small low-risk work (single-file fix, format-only, docs-only). The complex-project gate ([`rules/8fa-complex-project-gate.mdc`](./rules/8fa-complex-project-gate.mdc)) lists the criteria that *do* trigger the full process.

**Q: Why two registers (per-project + global)?**
The per-project register is the source of truth for *that* project's state and `next_action`. The global aggregator answers "across everything in flight, what's blocked and on whom?" Both have JSON + MD. JSON is canonical.

**Q: Why is decomposition limited to the next sprint?**
AI-generated decompositions go stale within a sprint. Limiting to next-sprint-only forces the team to re-read the foundational artifacts (sprint reflection) before re-planning. The combination keeps the plan honest.

**Q: When is a security plan required?**
By default, yes — it's part of the standard project package. It can be skipped if the project is provably security-trivial (no auth changes, no PII, no new external surface, no credential handling, no tenant-data crossings). The skip must be documented as `included: false` with a rationale in the project register and approved by the Security Manager.

**Q: How does an AI agent know which persona to act as?**
The `.mdc` rule files declare activation triggers. The PM rule additionally declares register-first bootstrap. If the agent is unsure, it should read [`README.md`](./README.md) and [`ORCHESTRATION.md`](./ORCHESTRATION.md), then ask the user.

**Q: What's the difference between a clarification batch and just asking questions?**
A batch is a structured artifact: 3–5 questions, each with `must_answer` and a `default_assumption`. The batch is filed, the answers are logged to `decisions[]` in the register, and any defaults applied are explicitly recorded. This makes "what did we agree to?" answerable months later.

**Q: An Engineer found a bug in the project plan mid-sprint. What now?**
The Engineer flags it in their PR / WU completion report. The PM logs an `amendments[]` entry against the affected artifact at sprint reflection time. Mid-sprint amendments are allowed for emergencies; they get the same `AMD-NNN` ID and a back-pointer to the WU that surfaced them.

**Q: Where do ADRs live?**
Inside the project package as `decisions[]` entries in the register, with optional long-form ADR files at `docs/features/{slug}/decisions/ADR-NNN.md` for high-impact decisions.

**Q: I'm an AI agent — what's the very first thing I should do in a PM session?**
Read [`rules/8fa-senior-pm.mdc`](./rules/8fa-senior-pm.mdc), then [`contexts/8fa-senior-pm/CONTEXT.md`](./contexts/8fa-senior-pm/CONTEXT.md), then `.cursor/registers/projects.json`, then the per-project register if a project is in scope. The rule file specifies the exact ordered read sequence.

**Q: How does the PM "consult Claude"? Is that an in-Cursor sub-agent or a real API call?**
It's a real API call to Anthropic's Messages API. The PM uses [`contexts/8fa-senior-pm/skills/external-llm-consultation/SKILL.md`](./contexts/8fa-senior-pm/skills/external-llm-consultation/SKILL.md), which composes two **global personal skills** at `~/.cursor/skills/` (user-scoped, not project-scoped): `create-portable-context` builds a focused 5–25 file bundle, and `ask-claude-with-context` posts that bundle plus a question to Claude using `ANTHROPIC_API_KEY` from the user's shell. Defaults to Sonnet 4.6; escalates to Opus 4.7 (with the `--opus` flag, 1M-token context, 32k max_tokens) when the user asks for "Opus" / "the latest model" or when the problem genuinely warrants frontier reasoning. Bundles and responses live OUTSIDE the repo (`~/Documents/portable-contexts/`, `~/Documents/anthropic-responses/`); the project register stores only paths and metadata in `external_consultations[]` as `EC-NNN` rows.

**Q: What stops me from accidentally sending PII or secrets to Claude?**
The skill's hard-rule #2: "no silent dispatch of sensitive data." The PM must show the user the planned bundle file list and the planned question before any API call, and explicitly review for 8FA-SEC-04 (PII / logging) and 8FA-SEC-08 (secrets / credentials) content. Default position is "do not send"; explicit user approval is required to override. The register entry includes a `sensitive_data_review` field with the PM's plain-language note.

**Q: What is `verifier_command` in the WU front matter, and why does the framework care?**
It's the single canonical command the engineer runs to satisfy §V row V0 of the completion report. Engineers used to reassemble the same lint+build+test command list every WU, and reviewers had to re-derive it to verify the report. The `verifier_command` field gives one stable entry point. Concretely it's typically `bash .verify/wu-{ID}.sh`, `pnpm test --filter "<glob>"`, `pnpm lint && pnpm typecheck && pnpm test src/server/modules/<m>`, or for trivial WUs the literal multi-command line. The framework doesn't ship the script — the WU author writes it once alongside the unit, and PM/QA re-run the same command independently.

**Q: What is the cross-cutting preflight, and why does it run at sprint open?**
Rolling-wave decomposition keeps the plan honest, but it can also hide cross-cutting risk until the last sprint. The preflight is a 9-row table the PM walks at sprint open ([`contexts/8fa-senior-pm/skills/rolling-wave-decomposition/SKILL.md`](./contexts/8fa-senior-pm/skills/rolling-wave-decomposition/SKILL.md) Step 1.5) covering observability, auth/session, **`agencyId` / `clientId` tenant isolation**, Drizzle migration / backfill, **LLM call sites**, performance (incl. LLM latency / token cost), rollback, external integrations / webhooks, and documentation fallout. Each row is `Y` (in this sprint), `Defer S-NN` (logged as `decisions[]` with sprint deadline), or `N-A` with a reason. ~5 minutes per sprint open. SEC-touching `Y` rows force the project to upgrade out of `mode: lightweight`.

**Q: Why do clarification questions need `answer_type` and `blast_radius`?**
Without them, the answer logged in the batch's Resolution log was prose only — fine for a human reading later that week, brittle for a downstream agent reading three months later. `answer_type` (free_text / single_choice / multi_choice / numeric / boolean / artifact_reference) and `blast_radius` (single-WU / single-sprint / cross-sprint / cross-cutting / SEC-surface) make the answer machine-readable AND drive two real behaviors: (1) `blast_radius: cross-cutting` or `SEC-surface` interrupts the 3–5-Q batch cap (Hard Rule #7) so high-impact ambiguity surfaces immediately; (2) when a default is applied, the framework allocates a stable `emitted_decision_id` (DEC-NNN) IN THE SAME EDIT, so downstream WUs reference the decision by ID, not by free text.

**Q: When should the PM proactively suggest consulting Claude rather than waiting for me to ask?**
Five situations: (1) one of the 2–3 critique inputs in implementation-readiness audit; (2) Architect surfaces a contested architectural choice and we want a tiebreaker; (3) a WU has stalled after two implementation rounds (cheaper than a third attempt); (4) sprint reflection finds a quality / security / architectural concern in-Cursor personas can't resolve confidently; (5) the user has framed an open-ended "is this right?" question about a non-trivial multi-file code surface.

---

## §8 Where to read next

| If you want to… | Read this |
|-----------------|-----------|
| See the high-level pipelines | [`ORCHESTRATION.md`](./ORCHESTRATION.md) |
| Understand a specific persona | [`contexts/{persona}/CONTEXT.md`](./contexts/) |
| See available skills for a persona | [`contexts/{persona}/SKILLS.md`](./contexts/) |
| Author a new project | [`contexts/8fa-senior-pm/skills/project-inception/SKILL.md`](./contexts/8fa-senior-pm/skills/project-inception/SKILL.md) |
| Author a clarification batch | [`contexts/8fa-senior-pm/templates/clarification-batch.template.md`](./contexts/8fa-senior-pm/templates/clarification-batch.template.md) |
| Author a sprint plan | [`contexts/8fa-senior-pm/templates/sprint-plan.template.md`](./contexts/8fa-senior-pm/templates/sprint-plan.template.md) |
| Author a WU | [`prompts/templates/unit-of-work.template.md`](./prompts/templates/unit-of-work.template.md) |
| Update the register | [`contexts/8fa-senior-pm/skills/project-register/SKILL.md`](./contexts/8fa-senior-pm/skills/project-register/SKILL.md) |
| Reflect at sprint close | [`contexts/8fa-senior-pm/skills/sprint-reflection/SKILL.md`](./contexts/8fa-senior-pm/skills/sprint-reflection/SKILL.md) |
| Plan the next sprint | [`contexts/8fa-senior-pm/skills/rolling-wave-decomposition/SKILL.md`](./contexts/8fa-senior-pm/skills/rolling-wave-decomposition/SKILL.md) |
| Consult Claude (Anthropic API) for a focused second opinion | [`contexts/8fa-senior-pm/skills/external-llm-consultation/SKILL.md`](./contexts/8fa-senior-pm/skills/external-llm-consultation/SKILL.md) (composes `~/.cursor/skills/create-portable-context/` + `~/.cursor/skills/ask-claude-with-context/`) |
| See what changed recently | [`CHANGELOG.md`](./CHANGELOG.md) |

---

## §9 Document control

| Version | Date | Author | Notes |
|---------|------|--------|-------|
| 1.0 | 2026-04-21 | PM (via Learn-From-The-Best cross-pollination) | Initial walkthrough; reflects register-first architecture, rolling-wave decomposition, sprint reflection, and §13 AI Implementation Notes. |
