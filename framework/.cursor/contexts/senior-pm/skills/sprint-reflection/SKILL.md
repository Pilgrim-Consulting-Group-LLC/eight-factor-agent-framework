# Skill: Sprint reflection

> **Layer:** Agnostic
> **Purpose:** Mandatory 6-artifact review filed at sprint close. Precondition for [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md). Emits `reassess-after-sprint-NN.md` and any `amendments[]` entries that follow.

Reflection is the deliberate counterweight to the rolling-wave: before we plan the next sprint, we re-read the foundational artifacts in light of what we learned and decide whether any of them need to change.

## Activation

- "close out sprint" / "sprint reflection" / "reassess sprint"
- "wrap up S-NN"
- Implicitly required by `rolling-wave-decomposition` before S-{N+1} can be planned.

## Inputs (the six artifacts to re-read)

The reflection MUST review all six of these — none may be skipped:

| # | Artifact | Path |
|---|----------|------|
| A1 | Project background | `docs/features/{slug}/project-background.md` |
| A2 | Project plan | `docs/features/{slug}/project-plan.md` |
| A3 | Risk management plan | `docs/features/{slug}/risk-management-plan.md` |
| A4 | Quality plan | `docs/features/{slug}/quality-plan.md` |
| A5 | Security plan (or its `included: false` rationale) | `docs/features/{slug}/security-plan.md` |
| A6 | Closing sprint plan + WU completion reports | `docs/features/{slug}/sprints/sprint-{NN}-{slug}.md` and unit completion reports |

Plus the per-project register and the most recent prior reflection (if any).

## Outputs

| # | Artifact | Path |
|---|----------|------|
| O1 | Reflection file | `docs/features/{slug}/sprints/reassess-after-sprint-{NN}.md` |
| O2 | Sprint plan closeout note | §10 of `sprint-{NN}-{slug}.md` |
| O3 | Amendments to foundational artifacts (each material change is a separate `AMD-NNN`) | In the affected file + `amendments[]` of the register |
| O4 | Updated register: sprint `status: complete`, `reflection_file` set, `amendments[]` appended, `next_action` advanced to "Plan sprint S-{N+1}" with `owner: PM` | `project-register.{md,json}` |
| O5 | Global aggregator updated if `next_action` changed | `.cursor/registers/projects.{md,json}` |

---

## Non-negotiables (Hard Rules)

1. **All six artifacts are re-read.** No partial reflection. If an artifact does not exist, that itself is a finding (an amendment may be required to add it).
2. **One reflection file per sprint.** File name `reassess-after-sprint-{NN}.md` (zero-padded). Filed under `docs/features/{slug}/sprints/`.
3. **Reflection is the precondition** for `rolling-wave-decomposition` to plan the next sprint. The register's `sprints[NN].reflection_file` must be populated before `sprints[NN+1]` can be added.
4. **Material changes to foundational artifacts → `amendments[]` entries.** Each change gets its own `AMD-NNN`, with the affected artifact named, summary, and back-pointer to this reflection file.
5. **No invented findings.** Every finding cites concrete evidence: a WU completion report, a QA / Security audit, an open risk that materialized, or a slip from the sprint plan.
6. **No silent skipping of demo / DoD failures.** If the Sprint DoD was not met, that is a finding and the sprint is `closed_with_carryover`, not `complete`.
7. **Bump the register** in lockstep: sprint status, reflection_file, amendments, next_action.
8. **Every finding cites a URI / path / commit / line range as proof.** Per Claude's April 2026 framework critique, every reflection finding (including "all goals met" and "no DoD slip") must point to the artifact that supports it: a completion report path, a CI run URL, a register version, an amendment ID, or a specific line in a sprint plan. Findings without a proof column are invalid and the reflection cannot be filed until they are remediated. This rule applies to every row of every section of `reassess-after-sprint-{NN}.md`, including the demo summary and DoD checklist.
9. **Mode re-evaluation is mandatory at sprint close.** Re-run the [`MODE-DECISION.md`](../../../../../docs/framework-improvements/MODE-DECISION.md) eligibility checklist. If any L1–L8 condition is now false (e.g. a SEC surface was added by a customer change request mid-sprint), file an amendment changing `mode` to `standard` for the next sprint.
10. **TypeScript must be zero-errors AND zero-warnings before the sprint is closed.** Run the project's TypeScript compiler (`npx tsc --noEmit` or the stack-equivalent `pnpm typecheck` / `npm run typecheck`) against the full source tree at sprint close. Any TS error or warning blocks the sprint from moving to `complete`. Carry-over WUs inherit this gate: the carry-over is not eligible for the next sprint plan until TypeScript is clean. Evidence (compiler output or CI run URL) must appear in §8 References of the reflection file. **We never enter a new sprint with leftover TypeScript errors or warnings.**
11. **Unresolved risk reminder is mandatory at every sprint close.** After the §8 TypeScript gate, emit `§8.5 Unresolved risk review`. Read `risk-management-plan.md` (already artifact A3) and surface every risk that is **not** fully mitigated or closed — specifically any row where `Likelihood ≥ Medium` or `Impact ≥ High` and no mitigation is marked complete. Format as a table (Risk ID, Title, Likelihood, Impact, Mitigation status) followed by:
    > *Would you like to discuss any open risks before planning the next sprint? (yes / skip)*
    - **yes** — discuss each risk, update the risk register if the status has changed, log an `AMD-NNN` if the risk-management-plan.md is edited.
    - **skip** — log `"Open risk review offered and declined at S-{NN} close"` in `decisions[]` and advance to next_action.
    The callout is **never omitted** — even if all risks are mitigated, emit: *"No unmitigated risks above threshold — risk register is clean."*

---

## Steps

### 1 — Verify sprint state

Read the project register. Identify the highest `sprints[]` entry that is `in_progress` (or `qa_review` / `security_review`). Confirm the user wants to close that sprint.

### 2 — Re-read the six artifacts

Read A1–A6 in full. Note any of:

- **Drift:** what changed during the sprint that is not yet reflected in the artifact (e.g. plan said X, sprint shipped Y).
- **Risk realization:** which risks from the risk plan actually fired? Which mitigations worked?
- **Quality reality:** did the QO-NN thresholds hold? Were any test layers skipped?
- **Security reality:** did the threat model still match? Any new attack surface from this sprint's work?
- **Scope reality:** did we ship the goal, partially, or not at all? Where did time go?
- **Carry-over:** which WUs deferred or partially completed roll into S-{N+1}?

When reading **A3 (risk-management-plan.md)**, additionally flag every risk that is not fully mitigated or closed and where `Likelihood ≥ Medium` or `Impact ≥ High`. These feed directly into the mandatory `§8.5 Unresolved risk review` section (Hard Rule #11).

### 3 — Author the reflection file

Save `docs/features/{slug}/sprints/reassess-after-sprint-{NN}.md`:

```markdown
# Sprint reflection — S-{NN}

| Field | Value |
|-------|-------|
| **Sprint** | S-{NN} |
| **Project** | {Project Name} |
| **Goal** | <one sentence from the sprint plan> |
| **Goal achieved?** | yes / partial / no |
| **Closed** | {YYYY-MM-DD} |
| **Filed by** | PM |

## §1 Sprint outcome

<2–4 sentences in plain language: what shipped, what didn't, what the demo showed.>

## §2 Six-artifact review

| # | Artifact | Still accurate? | Findings |
|---|----------|-----------------|----------|
| A1 | project-background.md | yes / partial / no | <one line each finding, ID format F-NN> |
| A2 | project-plan.md | … | … |
| A3 | risk-management-plan.md | … | … |
| A4 | quality-plan.md | … | … |
| A5 | security-plan.md (or rationale) | … | … |
| A6 | sprint-{NN}-{slug}.md + completion reports | … | … |

## §3 Amendments proposed

| ID | Artifact | Summary | Severity | Owner | Status |
|----|----------|---------|----------|-------|--------|
| AMD-NNN | project-plan.md §4 risk register | <one line> | low / medium / high | PM | proposed / applied |

## §4 Carry-over to S-{NN+1}

| WU ID | Title | Reason | Re-sized? |
|-------|-------|--------|-----------|
| {PREFIX}-NN | <title> | <reason> | yes / no |

## §5 Capacity notes (for next sprint planning)

- Capacity in this sprint: <X eng-days>
- Actual delivered: <Y eng-days>
- Gap (% under): <Z%>
- Adjustment for next sprint: <recommended capacity / reason>

## §6 What worked / what didn't

**What worked:**
- …

**What didn't:**
- …

## §7 Recommended next_action for the register

- Owner: PM
- Instruction: Plan sprint S-{NN+1}
- Why now: Reflection complete; amendments {applied | logged}; ready for rolling-wave decomposition
- How to start: Activate skill `rolling-wave-decomposition`
- Blocking: <list or none>

## §8 TypeScript gate

| Check | Command | Result | Evidence |
|-------|---------|--------|---------|
| TS zero errors | `npx tsc --noEmit` (or `pnpm typecheck`) | 0 errors / 0 warnings | {paste last line of output or CI URL} |

> **Blocked:** if this row is red, the sprint status is `closed_with_carryover`, not `complete`. Resolve all TypeScript errors and warnings and re-run before advancing `next_action`.

## §8.5 Unresolved risk review

<!-- Hard Rule #11 — this section is mandatory; never omit it -->

| Risk ID | Title | Likelihood | Impact | Mitigation status |
|---------|-------|------------|--------|-------------------|
| R-NN | … | … | … | unmitigated / partial / complete |

> ⚠️ **{N} open risk(s) above threshold** *(or "No unmitigated risks above threshold — risk register is clean.")*
>
> *Would you like to discuss any open risks before planning the next sprint? (yes / skip)*

<!-- PM: if user says yes — discuss each, amend risk-management-plan.md if status changed, log AMD-NNN.
     If user says skip — log "Open risk review offered and declined at S-{NN} close" in decisions[]. -->

## §9 References

- Sprint plan: `./sprint-{NN}-{slug}.md`
- Prior reflection: `./reassess-after-sprint-{NN-1}.md` (if any)
- Project register: `../project-register.json`
- Foundational artifacts reviewed: see §2
```

### 4 — Apply amendments

For each amendment in §3 of the reflection:

1. Edit the affected foundational artifact directly (PM-owned files only — Architect / QA / Security amendments are routed back via the appropriate handoff protocol).
2. Append an entry to `amendments[]` in `project-register.json`:
   ```jsonc
   {
     "id": "AMD-NNN",
     "date": "YYYY-MM-DD",
     "artifact": "project-plan.md",
     "summary": "Add R-07 (vendor SLA risk) to risk register",
     "source_reflection": "sprints/reassess-after-sprint-02.md"
   }
   ```
3. Bump `register_version` once at the end of the batch of amendments (not once per amendment).

### 5 — Close the sprint in the register

Update `sprints[]` for the closing sprint:

- `status: "complete"` (or `"deferred"` / `"blocked"` if the goal was not met and the team decided to retire the sprint without closing).
- `reflection_file: "sprints/reassess-after-sprint-{NN}.md"`.
- `work_units[].status` synced to actual outcome.

Advance `next_action` to "Plan sprint S-{NN+1}" per §7 of the reflection.

Bump `register_version` and `last_updated`. Mirror to the MD register and the global aggregator.

### 6 — Confirm

Tell the user:

- Reflection filed at `…/sprints/reassess-after-sprint-{NN}.md`.
- {N} amendments logged.
- Sprint S-{NN} closed in register; register version bumped to {N+1}.
- **Unresolved risk callout** surfaced in §8.5 — {N} open risk(s) above threshold (or "risk register clean"). *Per Hard Rule #11.*
- Next action is "Plan sprint S-{NN+1}"; ready to invoke `rolling-wave-decomposition` whenever.
- **Optional extension available:** if the sprint involved significant architectural work, pattern introduction, or unresolved risk, suggest: "Say `sprint-close architect review` to run the architectural drift and gap analysis before planning the next sprint."

---

## Optional extension: sprint-close architect review

This skill covers the 6-artifact review (A1–A6) and emits `reassess-after-sprint-{NN}.md`. For deeper architectural coverage — drift analysis of every foundational artifact against what was actually shipped, bottom-up gap detection from completion reports, and risk-register reconciliation — invoke the separate skill at [`../sprint-close-architect-review/SKILL.md`](../sprint-close-architect-review/SKILL.md).

**When to suggest it:**
- The sprint introduced a new architectural pattern or port/adapter seam.
- One or more WUs shipped with `core_contract_touched: true` or `extension_surface: true`.
- QA or Security audits surfaced findings that may indicate foundational artifact drift.
- The risk register has unresolved rows that may have changed state this sprint.
- The user asks "is our architecture still on track?" or "any drift?"

**When to skip it:**
- Purely mechanical sprint (no new seams, no architectural decisions, no audit findings).
- First sprint of a project (no prior architectural baseline to drift from).

The extension runs after this skill's Step 6 confirm. Its output (`sprint_architect_reviews["{NN}"]` in the register) is read mechanically by `rolling-wave-decomposition` Step 2 as a fifth candidate-unit source.

---

## When NOT to use

- **Mid-sprint:** mid-sprint corrections amend the current sprint plan in place and log a single `amendments[]` entry. Use this skill only at sprint *close*.
- **Single-unit work outside a project package:** there is no sprint to close. Use [`../unit-brief-authoring/SKILL.md`](../unit-brief-authoring/SKILL.md) and the brief's own retrospective notes.
