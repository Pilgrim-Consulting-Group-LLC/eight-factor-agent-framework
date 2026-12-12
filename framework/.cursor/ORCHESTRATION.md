# 8figure — Multi-agent orchestration

Two orchestration levels: **project inception** (multi-unit projects) and **unit delivery** (per-unit implementation). Individual `CONTEXT.md` files define *how* each persona operates.

---

## Project inception (multi-unit projects)

For projects that span multiple layers, sprints, or risk domains, run the **project inception** pipeline before the unit delivery pipeline. This produces a full project package with decomposed, review-ready units of work.

**Skill:** [`contexts/8fa-senior-pm/skills/project-inception/SKILL.md`](contexts/8fa-senior-pm/skills/project-inception/SKILL.md)

```
Background ──▶ Background    ──▶ Plan ──▶ Plan      ──▶ Security ──▶ Quality ──▶ Risk  ──▶ Decompose ──▶ Review
  (PM)         Feedback          (PM)     Feedback       Plan         Plan        Plan       (Arch+PM)     (Arch+QA+Sec)
               (multi-persona)            (multi-persona) (Security)  (QA)        (PM)
```

| Phase | Owner | Output | Skip if simple? |
|-------|-------|--------|-----------------|
| **1. Background** | PM | `project-background.md` | No — always required |
| **2. Background feedback** | PM (orchestrator) + Architect, Security, QA, Engineer | `background-feedback/*.md` → updated background | Yes |
| **3. Plan** | PM | `project-plan.md` | No — always required |
| **4. Plan feedback** | PM (orchestrator) + all personas | `plan-feedback/*.md` + `synthesized-critique.md` → updated plan | Yes |
| **5. Security plan** | Security | `security-plan.md` | No |
| **6. Quality plan** | QA | `quality-plan.md` | No |
| **7. Risk management plan** | PM | `risk-management-plan.md` | No |
| **8. Decomposition** | Architect + PM | `units-of-work/README.md` + `{PREFIX}-NN-*.md` (0.5–2 man-days each) | No |
| **9. Persona review** | Architect + QA + Security | Standards matrices in each unit + audit summaries | No |

**Output:** `docs/features/{project-slug}/` — full project package. Each unit of work then enters the **unit delivery pipeline** below.

**When to use inception vs unit brief:** If the work is ≥ 3 man-days, spans multiple layers, or touches auth/data/tenant boundaries, use inception. For single-unit work (≤ 0.5 day, single layer, low risk), skip to unit delivery with a brief.

---

## Unit delivery pipeline

Personas sequence for a **single unit of work**. Each phase has an **owner**, **entry**, and **exit**.

```
                          ┌─ flags ──▶ Security ──┐
Brief ──▶ Validate ──▶───┤            triage       ├──▶ Implement ──▶ Verify ──▶ Review ──▶ Done
 (PM)    (Architect)      └─ clear ───────────────┘     (Engineer)    (QA)      (Security)
```

### Phase 1 — Brief (PM)

| | |
|---|---|
| **Owner** | PM (`8fa-senior-pm.mdc`) |
| **Entry** | Ticket, feature request, bug, **or a unit-of-work file from project inception** |
| **Activities** | Scope, acceptance criteria, paths in/out of scope; cite applicable **8FA-*** standard IDs when known; use [`contexts/8fa-senior-pm/BRIEF-TEMPLATE.md`](contexts/8fa-senior-pm/BRIEF-TEMPLATE.md) or [`prompts/templates/implementation-unit.template.md`](prompts/templates/implementation-unit.template.md) for fuller units. When a unit-of-work file exists from inception, it **serves as the brief** — no separate brief is needed. |
| **Exit** | Brief agreed: scope + acceptance criteria |

### Phase 2 — Validate (Architect)

| | |
|---|---|
| **Owner** | Architect (`8fa-senior-architect.mdc`) |
| **Entry** | Brief with proposed **8FA-ARCH-*** / **8FA-NODE-*** / **8FA-TRPC-*** / **8FA-DRIZZLE-*** / **8FA-FE-*** / **8FA-SEC-*** list (and **8FA-LLM-***, **8FA-INTEGRATIONS-*** when relevant) |
| **Activities** | Confirm IDs; `src/server/` vs `src/client/` boundaries; add companion **8FA-QS-*** / **8FA-TEST-*** / **8FA-SEC-*** / **8FA-LLM-*** / **8FA-INTEGRATIONS-*** shards when Verify/Review depth is required. Run the [security triage checklist](contexts/8fa-senior-architect/skills/security-triage/SKILL.md) — if **any flag fires**, route to Security Manager for review before Phase 3; if **no flags**, proceed to Phase 3 and Security reviews at Phase 5 only. |
| **Exit** | Standards list confirmed or revised; security triage result recorded (clear / flagged) |

### Phase 3 — Implement (Engineer)

| | |
|---|---|
| **Owner** | Engineer (`8fa-senior-engineer.mdc`) |
| **Entry** | Validated brief + registry shards to load |
| **Activities** | Bounded changes; match existing patterns; run lint/static checks per [`REPO-COMMANDS.md`](contexts/8fa-delivery-workflows/REPO-COMMANDS.md); write a completion report when the work is non-trivial |
| **Exit** | Code complete; local checks pass where applicable; completion report or equivalent handoff written |

### Phase 4 — Verify (QA)

| | |
|---|---|
| **Owner** | QA (`8fa-senior-qa.mdc`) or Engineer in small-team fallback |
| **Entry** | Completion report from Phase 3 plus brief / implementation unit; WU `status: "qa_review"` in the register |
| **Activities** | **Autonomous track (default for register-tracked WUs)** — run [`skills/autonomous-wu-verification`](contexts/8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md) (per-WU) or [`skills/autonomous-sprint-verification`](contexts/8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md) (per-sprint). The skill spawns an Architect subagent for the SOLID audit (refactors via Engineer subagent if localised), spawns an Engineer subagent to fill cosmetic gaps, executes the quality plan, writes a verification report under `docs/features/{slug}/qa-verification/`, and updates the register within QA's bounded authority. **Manual / HITL track** — generate or refine the test plan; verify commands, smoke paths, and acceptance criteria per **8FA-QS-***; record evidence with [`contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md); PRs use [`docs/framework/PR-CHECKLIST.md`](../docs/framework/PR-CHECKLIST.md) |
| **Exit** | Acceptance criteria met; evidence noted; register `next_action` re-derived. **Successful per-WU verification always hands off to Security** (the autonomous loop sets `qa_review → security_review` regardless of whether `8FA-SEC-*` shards are cited — every WU runs through Phase 5). Failed verification routes to Engineer (cosmetic / substantive rework) or PM (Architect OUT-OF-SCOPE). Sprint-level success queues the sprint for sprint-level Security review. |

### Phase 5 — Review (Security)

| | |
|---|---|
| **Owner** | Security (`8fa-senior-security-manager.mdc`) |
| **Entry** | Default — every WU enters Phase 5 from QA's autonomous Phase 4 loop (`status: "security_review"`). Manual entry — completion report shows security-relevant work, or QA/Architect flags auth/input/dependency/public-surface risk |
| **Activities** | **Autonomous track (default)** — run [`skills/autonomous-wu-security-review`](contexts/8fa-senior-security-manager/skills/autonomous-wu-security-review/SKILL.md) (per-WU) or [`skills/autonomous-sprint-security-review`](contexts/8fa-senior-security-manager/skills/autonomous-sprint-security-review/SKILL.md) (per-sprint). The skill runs Semgrep via [`standards-checks/run.sh`](standards-checks/run.sh), classifies findings (Critical / High / Medium / Low / Info), **spawns an Engineer subagent to auto-fix Critical findings** (with re-verification), **asks the user via `AskQuestion` what to do about Medium and Low findings** (`fix_now` / `defer_to_backlog` / `accept_residual` / `false_positive`), files a security review report under `docs/features/{slug}/security-review/`, and writes the legal `security_review → complete` (or `security_review → in_progress`) transition into the project register within Security's bounded authority. The sprint-level skill additionally runs cross-WU posture checks on the union diff and updates `artifacts.security_audit.*`. **Manual / HITL track** — review against cited **8FA-SEC-*** shards; name risk surface, trust boundary, mitigations, and residual risk; use [`contexts/8fa-senior-architect/standards/REVIEW-CHECKLIST.md`](contexts/8fa-senior-architect/standards/REVIEW-CHECKLIST.md) for per-shard Y/N when applicable |
| **Exit** | WU advanced `security_review → complete` (clean) or `security_review → in_progress` (Critical unresolved → Engineer; `must_not_touch_paths[]` conflict → PM). At sprint scope, `artifacts.security_audit.verdict` written and `next_action.owner: "PM"` for `sprint-reflection` once every WU is `complete` and the sprint-level scan is clean |

---

## Default artifacts

Use the lightest artifact set that still preserves traceability:

| Work type | Minimum artifacts |
|-----------|-------------------|
| Normal feature / bugfix | Brief or implementation unit + cited 8FA-* IDs + PR description block + validation evidence |
| Risky change (auth, data, new route, dependency, browser/API trust, proxy) | Brief / implementation unit + Architect validation + completion report + Verify evidence + security notes with exact `8FA-SEC-*` IDs |
| Fast-track | PR description block with 8FA-* IDs, skipped phases, and validation/security note |

The PR description block lives in [`../docs/framework/PR-CHECKLIST.md`](../docs/framework/PR-CHECKLIST.md). Use [`contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](contexts/8fa-senior-engineer/VERIFICATION-TEMPLATE.md) and [`prompts/templates/completion-report.template.md`](prompts/templates/completion-report.template.md) when a comment-level summary is too thin.

---

## Parallel execution

- Architect and PM can iterate on the brief while Engineer spikes (time-boxed).
- **QA** test-plan work can start while Engineer implements.
- **Security** review can start once the completion report is available.

---

## Fast-track (skip phases)

**Eligibility:** Use the lane-assignment matrix in [`contexts/8fa-senior-pm/BRIEF-TEMPLATE.md`](contexts/8fa-senior-pm/BRIEF-TEMPLATE.md). Only work that scores **Fast-track eligible** (single-layer + no trust surface) may skip phases. Common examples:

| Scenario | Skip | Rationale |
|----------|------|-----------|
| Single-file typo / copy fix | PM + Architect | No contract or layer change |
| Format-only / eslint auto-fix | PM + Architect + Security | No behavior change |
| `.cursor` / `docs/framework` meta only | QA + Security (often) | No runtime behavior |
| Hotfix for prod incident | PM brief → Engineer + Security | Document retroactively |

When skipping, record **which 8FA-*** standards still apply in the PR or completion report (see [`docs/framework/PR-CHECKLIST.md`](../docs/framework/PR-CHECKLIST.md)).

Fast-track is for genuinely small, low-risk work. If scope expands beyond the original assumption, fall back to the Standard lane rather than carrying a larger change under a fast-track label.

---

## Feedback loop

Standards gaps can be discovered at two points. Both trigger the **Standards Process Engineer** (`8fa-senior-standards-process-engineer.mdc`):

1. **Pre-flight (at Validate)** — the Architect identifies a domain not covered by any existing 8FA-* shard. Record it in `## Pre-flight standards gaps` in the brief. This is the preferred trigger because it catches gaps before implementation.
2. **Post-completion** — any phase finds a recurring gap, overlap, or contradiction after the work is done. Record it under `## Standards feedback` in the completion report.

---

## References

| Resource | Path |
|----------|------|
| Standards registry | `contexts/8fa-senior-architect/standards/STANDARDS-REGISTRY.md` |
| Review checklist | `contexts/8fa-senior-architect/standards/REVIEW-CHECKLIST.md` |
| Repo commands | `contexts/8fa-delivery-workflows/REPO-COMMANDS.md` |
| Delivery workflows | `contexts/8fa-delivery-workflows/README.md` |
| Engineer context | `contexts/8fa-senior-engineer/CONTEXT.md` |
| Architect context | `contexts/8fa-senior-architect/CONTEXT.md` |
| QA context | `contexts/8fa-senior-qa/CONTEXT.md` |
| Security context | `contexts/8fa-senior-security-manager/CONTEXT.md` |
| Standards process context | `contexts/8fa-senior-standards-process-engineer/CONTEXT.md` |
| Project inception skill | `contexts/8fa-senior-pm/skills/project-inception/SKILL.md` |
| Project decomposition skill | `contexts/8fa-senior-architect/skills/project-decomposition/SKILL.md` |
| Unit-of-work review skill | `contexts/8fa-senior-architect/skills/unit-of-work-review/SKILL.md` |
| Project background template | `prompts/templates/project-background.template.md` |
| Project plan template | `prompts/templates/project-plan.template.md` |
| Risk management plan template | `prompts/templates/risk-management-plan.template.md` |
| Unit of work template | `prompts/templates/unit-of-work.template.md` |
| Implementation unit template | `prompts/templates/implementation-unit.template.md` |
| Completion report template | `prompts/templates/completion-report.template.md` |
