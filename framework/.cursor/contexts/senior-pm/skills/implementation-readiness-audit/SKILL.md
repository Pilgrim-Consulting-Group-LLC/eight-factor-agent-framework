# Skill: Implementation readiness audit

Audit a project's implementation plan to determine whether it is ready for engineering to begin. Verify that all required process artifacts exist, are internally consistent, and that units of work have been reviewed by the appropriate personas. Issue a **GO / NO-GO** verdict.

## Activation

- "audit the implementation plan"
- "is this project ready for implementation?"
- "readiness check"
- "approve the implementation plan"
- "can we start building?"

## Non-negotiables (Hard Rules)

1. **No verdict without all five steps.** Steps 1–5 are mandatory; partial audits are not allowed. If a step cannot be completed (e.g. project folder unreadable), report a NO-GO with reason "audit blocked".
2. **Verdict is one of three values, exactly:** `GO`, `GO WITH CONDITIONS`, or `NO-GO`. No "mostly ready", "almost there", or "should be fine".
3. **Critical findings always block GO.** Any unit missing U1, U3, U4, or U5 forces NO-GO regardless of other findings. Any missing R1, R2 (or R3 if security-relevant) forces NO-GO.
4. **Conditions must be specific and actionable.** "Improve the plan" is not a condition. Conditions reference a specific artifact / unit / line and a measurable outcome.
5. **Audit is logged to the register.** Verdict, date, findings count, and conditions go to `decisions[]` in `project-register.json`; `next_action` advances to either "begin sprint S-01" (GO/GO-WITH-CONDITIONS) or "resolve {N} blocking items before re-audit" (NO-GO).
6. **Re-audit is required after NO-GO resolution.** A NO-GO project that fixes its blockers must be re-audited; do not silently transition to GO.
7. **Every checklist row in the readiness report has a URI / path proof.** A bare `[PRESENT]` is not enough — the report cites the file path and (where useful) a line range or section heading that the auditor inspected. A `[PRESENT]` row with no proof is treated as `[INCOMPLETE]` and downgrades the verdict. This is the framework's rule against tick-box theatre: per Claude's April 2026 critique, "every evidence checklist item must be paired with a URI or artifact reference." Apply this rule to Steps 1–5 and to every individual condition emitted in the verdict.

## Inputs

- Path to the project folder (e.g. `docs/features/{project-slug}/`)

## Output

A **readiness report** printed to the conversation with:
1. Artifact checklist — present / missing / incomplete for each required artifact
2. Unit-of-work checklist — per-unit structural checks
3. Cross-reference validation — consistency between plans and units
4. Findings — numbered issues with severity
5. **Verdict** — GO, GO WITH CONDITIONS, or NO-GO

---

## Step 1 — Verify project-level artifacts exist

Scan the project folder for each required artifact. Report present / missing / incomplete.

| # | Artifact | Expected path | Required? | What to check |
|---|----------|---------------|-----------|---------------|
| A1 | **README** (package index) | `README.md` | Yes | Documents table lists all artifacts; sequencing section describes build order |
| A2 | **Project background** | `project-background.md` | Yes | Has executive summary, problem statement, goals/non-goals, stakeholders, success definition, assumptions |
| A3 | **Project plan** | `project-plan.md` | Yes | Has phases with entry/exit, milestone table, dependencies, risk register, definition of done |
| A4 | **Security plan** | `security-plan.md` | Yes | Has data classification, threat model (numbered T-NN), controls mapped to 8FA-SEC-*, approval section |
| A5 | **Quality plan** | `quality-plan.md` | Yes | Has quality objectives (numbered QO-NN or equivalent), test layers, QA gates per phase, approval section |
| A6 | **Risk management plan** | `risk-management-plan.md` | Yes | Has consolidated risk register, mitigation strategies, rollback/feature-flag policy |
| A7 | **Units-of-work index** | `units-of-work/README.md` | Yes | Has dependency graph (Mermaid or ASCII), index table mapping unit IDs to files and plan phases |
| A8 | **Background feedback** | `background-feedback/` | Complex projects | At least 2 feedback files from different personas; background updated to reflect feedback |
| A9 | **Plan feedback** | `plan-feedback/` | Complex projects | At least 2 feedback files; synthesized critique; plan updated to reflect feedback |
| A10 | **Coding standards applicability** | `coding-standards-applicability.md` | Recommended | Maps 8FA-* standards to the project's stack and paths |

For each artifact, report:

```
[PRESENT]    A1 README.md — package index with 7 artifacts listed
[PRESENT]    A2 project-background.md — all required sections found
[MISSING]    A3 project-plan.md — FILE DOES NOT EXIST
[INCOMPLETE] A4 security-plan.md — missing threat model (no T-NN threats found)
```

---

## Step 2 — Verify units of work exist and are structurally complete

For each `{PREFIX}-NN-*.md` file in `units-of-work/`:

| # | Check | What to look for | Severity if missing |
|---|-------|------------------|---------------------|
| U1 | **Metadata table** | Work unit ID, type, program, milestones, depends-on, status | Critical |
| U2 | **At a glance** | Plain-language explanation with numbered deliverables | High |
| U3 | **Quality standards matrix** | Table with at least 1 row; 8FA-QS-* or QO-NN IDs present | Critical |
| U4 | **Security standards matrix** | Table with at least 1 row; 8FA-SEC-* IDs present (or explicit "N/A — no security surface" justification) | Critical |
| U5 | **Coding standards matrix** | Table with at least 1 row; appropriate 8FA-* IDs present (e.g. 8FA-NODE-*, 8FA-ARCH-*, 8FA-TRPC-*, 8FA-DRIZZLE-*, 8FA-FE-*, 8FA-LLM-01, 8FA-INTEGRATIONS-01, 8FA-SEC-*) | Critical |
| U6 | **Description of work** | Numbered implementation steps (not just a summary) | High |
| U7 | **How to test** | Test table with at least unit and integration layers addressed | High |
| U8 | **Entry criteria** | At least 1 measurable entry criterion | High |
| U9 | **Exit criteria** | At least 1 measurable exit criterion | High |
| U10 | **Rollback** | Describes how to revert (not just "revert if needed") | Medium |
| U11 | **References** | Links to project background, plan, and relevant plans | Medium |

Report per unit:

```
GQL-01: 11/11 checks passed
GQL-02: 10/11 checks passed
  [MISSING] U4 Security standards matrix — no 8FA-SEC-* rows found
GQL-03: 8/11 checks passed
  [MISSING] U3 Quality standards matrix — table exists but has 0 data rows
  [MISSING] U5 Coding standards matrix — section heading exists but no table
  [INCOMPLETE] U7 How to test — only "Unit" layer addressed; no integration
```

---

## Step 3 — Verify persona audit summaries exist

| # | Artifact | Expected path | Required? |
|---|----------|---------------|-----------|
| R1 | **Architect review summary** | `units-of-work/ARCHITECT-REVIEW-SUMMARY.md` | Yes |
| R2 | **QA audit summary** | `units-of-work/QA-AUDIT-SUMMARY.md` | Yes |
| R3 | **Security audit summary** | `units-of-work/SECURITY-AUDIT-SUMMARY.md` | Yes |

For each, verify:
- File exists
- Contains a **verdict** (Ready / Ready with conditions / Needs revision / Approved / Approved with conditions)
- Contains **numbered findings** (ARCH-NN, AUD-NN, SEC-NN)
- If verdict is "with conditions," check that conditions are enumerated

Report:

```
[PRESENT] R1 ARCHITECT-REVIEW-SUMMARY.md — verdict: READY WITH CONDITIONS (5 conditions)
[PRESENT] R2 QA-AUDIT-SUMMARY.md — verdict: READY WITH CONDITIONS (5 conditions)
[MISSING] R3 SECURITY-AUDIT-SUMMARY.md — FILE DOES NOT EXIST
```

---

## Step 4 — Cross-reference validation

Check consistency between artifacts:

| # | Cross-check | How to verify |
|---|-------------|---------------|
| X1 | **Every plan phase has ≥ 1 unit** | Each phase in `project-plan.md` is referenced by at least one unit's "Parent milestones" field |
| X2 | **Every unit references the plan** | Each unit's "Parent milestones" field points to a valid phase/milestone in `project-plan.md` |
| X3 | **Dependency graph matches unit declarations** | Each "Depends on" in a unit file matches an edge in the `README.md` dependency graph |
| X4 | **Quality plan objectives are covered** | Each QO-NN (or equivalent) from `quality-plan.md` appears in at least one unit's quality matrix |
| X5 | **Security threats are covered** | Each T-NN from `security-plan.md` is addressed in at least one unit's security matrix |
| X6 | **Risk register items are traceable** | High/critical risks from `risk-management-plan.md` are traceable to specific units or mitigations |
| X7 | **No orphan units** | Every unit in the `units-of-work/` folder appears in the `README.md` index |
| X8 | **Audit conditions are actionable** | Each "condition" in the review summaries references a specific unit or artifact |

Report:

```
[PASS] X1 All 5 plan phases have at least 1 unit
[FAIL] X4 QO-03 (rate limiting) not referenced in any unit's quality matrix
[PASS] X5 All 8 threats (T1–T8) covered by at least one unit
[WARN] X6 Risk R-03 (dependency delay) not traceable to any unit or mitigation
```

---

## Step 5 — Issue verdict

### Verdict criteria

| Verdict | When to issue |
|---------|---------------|
| **GO** | All A1–A7 present and complete; all units pass U1–U9; all R1–R3 present with verdicts; no critical cross-reference failures |
| **GO WITH CONDITIONS** | All A1–A7 present; most units pass U1–U9 with minor gaps; R1–R3 present but may have "with conditions" verdicts; ≤ 3 high-priority findings; no critical findings unresolved |
| **NO-GO** | Any A1–A7 missing; any unit missing critical checks (U1, U3, U4, U5); any R1–R3 missing; critical cross-reference failures; or > 3 unresolved high-priority findings |

### Report format

```markdown
# Implementation Readiness Audit — {Project Name}

**Auditor:** PM
**Date:** {date}
**Project folder:** `{path}`

---

## Verdict: {GO / GO WITH CONDITIONS / NO-GO}

{1–2 sentence summary of the verdict rationale.}

---

## Artifact checklist

| # | Artifact | Status | Notes |
|---|----------|--------|-------|
| A1 | README.md | PRESENT / MISSING / INCOMPLETE | {notes} |
| A2 | project-background.md | … | … |
| … | … | … | … |

---

## Unit-of-work checklist

| Unit | Checks passed | Missing / incomplete |
|------|--------------|---------------------|
| {PREFIX}-01 | 11/11 | — |
| {PREFIX}-02 | 10/11 | U4: no security matrix |
| … | … | … |

---

## Persona review summaries

| # | Summary | Status | Verdict | Conditions |
|---|---------|--------|---------|------------|
| R1 | ARCHITECT-REVIEW-SUMMARY.md | PRESENT | Ready with conditions | 5 conditions |
| R2 | QA-AUDIT-SUMMARY.md | PRESENT | Ready with conditions | 5 conditions |
| R3 | SECURITY-AUDIT-SUMMARY.md | MISSING | — | — |

---

## Cross-reference validation

| # | Check | Result | Notes |
|---|-------|--------|-------|
| X1 | Plan phases → units | PASS / FAIL | {details} |
| … | … | … | … |

---

## Findings

### {SEVERITY}: {finding title}

**ID:** F-{NN}
**Artifact / unit:** {which artifact or unit}
**Description:** {what is wrong}
**Resolution required:** {what must happen before GO}

---

## Conditions for GO (if GO WITH CONDITIONS)

1. {condition — specific and actionable}
2. {condition}

---

## Blocking items (if NO-GO)

1. {what must be created or fixed}
2. {what must be created or fixed}
```

---

## Reference: what a mature project looks like

The two projects in `docs/features/SIP/` (scope-alignment and Phase-2-calculator) in the `apl-new` repo are good examples of projects that would pass this audit. Each has:

- `README.md` with a documents table and build sequencing
- `project-background.md` with all required sections
- `project-plan.md` with phased milestones and risk register
- `security-plan.md` with numbered threats and per-unit mapping
- `quality-plan.md` with numbered objectives and test layers
- `units-of-work/README.md` with Mermaid + ASCII dependency graphs
- 8–10 unit files, each with all three standards matrices filled
- `ARCHITECT-REVIEW-SUMMARY.md`, `QA-AUDIT-SUMMARY.md`, and `SECURITY-AUDIT-SUMMARY.md` — each with numbered findings and a verdict
- Background and plan feedback folders with multi-persona critiques and synthesized resolutions

For the 8figure repo, the example unit of work at [`../../prompts/templates/unit-of-work.example.md`](../../../prompts/templates/unit-of-work.example.md) demonstrates the expected depth per unit.
