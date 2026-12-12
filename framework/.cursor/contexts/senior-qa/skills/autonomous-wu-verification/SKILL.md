# Skill: Autonomous WU verification (QA)

> **Layer:** 8figure
> The QA Manager's end-to-end loop for verifying a *completed* unit of work without a human in the seat. This is the autonomous counterpart to [`pr-completion-report-review`](../pr-completion-report-review/SKILL.md) — it spawns Architect and Engineer subagents when needed, executes the quality plan, and updates the project register with the verdict.

## Activation

- "QA verify {WU-id}" / "QA verify WU {id}"
- "autonomous QA on {WU-id}"
- "QA close {WU-id}"
- Implicit: PM hands off `next_action.activation_phrase = "Load qa and verify {WU-id}"` after Engineer files a completion report and the WU has `status: "qa_review"` in the register.

---

## Non-negotiables (Hard Rules)

1. **QA never advances a WU directly to `complete`. Every successful per-WU verification ends with `qa_review → security_review`.** Security owns the final `security_review → complete` transition via the autonomous Security review skill ([`../../../8fa-senior-security-manager/skills/autonomous-wu-security-review/SKILL.md`](../../../8fa-senior-security-manager/skills/autonomous-wu-security-review/SKILL.md)). This is a deliberate framework-wide change: every WU runs through Semgrep + a posture review at the end, regardless of whether its coding-standards matrix cites `8FA-SEC-*` shards. The only legal QA-owned terminal moves are `qa_review → security_review` (success) and `qa_review → in_progress` (rework). All transitions follow [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml). Fast-track WUs (per [`../../../../ORCHESTRATION.md`](../../../../ORCHESTRATION.md) "Fast-track" lane) are out of scope for this skill; they bypass the autonomous loop entirely.
2. **Spawn subagents — do not impersonate them.** SOLID-principles audit MUST run in an Architect subagent (`subagent_type: explore` for read-only audit; `generalPurpose` only when refactor is authorised). Implementation gaps MUST be filled by an Engineer subagent. The QA persona itself never edits production code.
3. **Subagent prompts are scoped contracts.** Each `Task` invocation includes (a) the WU file path, (b) the completion report path, (c) the project register path, (d) the changed-files list, (e) the exact deliverable shape, and (f) the cited 8FA-* shards to load. No "go figure it out" prompts.
4. **Refactors trigger re-verification.** If the Architect subagent recommends a refactor and the Engineer subagent applies it, the verifier_command + targeted Vitest suites + `pnpm typecheck` MUST be re-run *after* the refactor, with new evidence rows appended (never overwritten).
5. **Register writes follow the project-register skill's JSON-first discipline.** QA-authored writes are limited to the QA-owned fields enumerated in [§ Register-write authority](#register-write-authority) below. Validate via `scripts/validate-project-register.sh` after every write; on validation failure, stop, restore from `.tmp`, and surface the error to the PM.
6. **Append-only history.** `evidence_artifacts[]`, `state_transitions[]`, and `decisions[]` rows are append-only. Rework producing different evidence appends a new EV-NNN row; it does not edit the prior row.
7. **Bias for stop-and-handoff over heroic completion.** If the SOLID audit surfaces a Critical/High refactor that is not localised to the WU's scope, **do not** authorise the refactor — instead set `status: blocked`, write the Architect's findings into a register decision, and return a `next_action` to PM with the appropriate activation phrase.
8. **Honour the `must_not_touch_paths` field.** Any subagent diff touching a path listed in the WU's `must_not_touch_paths[]` is a hard fail; revert and reroute to PM.

---

## Inputs

Resolve all paths up front. Stop with a clear error if any are missing.

| Input | Where to find it |
|-------|------------------|
| `{WU-id}` | From the activation phrase (`QA verify RF-03` → `RF-03`) |
| WU file | Globbed under `docs/features/*/units-of-work/{WU-id}-*.md` |
| Project slug | Parent folder of the WU file (e.g. `refactor-00-foundation`) |
| Project folder | `docs/features/{project-slug}/` |
| Project register | `docs/features/{project-slug}/project-register.json` |
| Quality plan | `docs/features/{project-slug}/quality-plan.md` |
| Completion report | `sprints[].work_units[].completion_report_path` (or hand-supplied) |
| Changed files | From `git diff --name-only <merge-base>..HEAD` scoped to the WU's branch / sprint range |
| Cited standards | `8FA-*` IDs in the WU's coding standards matrix + the QA standards matrix |
| Repo commands | [`../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../8fa-delivery-workflows/REPO-COMMANDS.md) |

---

## Outputs

1. **`docs/features/{slug}/qa-verification/{WU-id}-verification.md`** — the per-WU verification report (template in [§ Verification report shape](#verification-report-shape)).
2. **`evidence_artifacts[]` rows** — appended to `project-register.json`, one per (acceptance_id × verification_method).
3. **`sprints[].work_units[]` advance** — `status` moves to `complete`, `qa_review` (if waiting on Engineer rework), `blocked`, or stays `qa_review` with an explicit `next_action` to PM/Architect.
4. **`state_transitions[]` entry** — append a `scope: "wu"` row recording the QA verdict.
5. **`next_action`** — re-derived per the project-register skill's rules (next WU, sprint close, or handoff to PM/Engineer/Architect with the matching `activation_phrase`).
6. **Optional `decisions[]` entry** — when the SOLID audit drove a non-trivial change of approach, log it with `recorded_by: "QA (autonomous verification synthesis)"`.

---

## Phases

The orchestrator runs five phases in order. Each phase has explicit entry/exit and may halt the run with a clear handoff.

```
Phase A          Phase B            Phase C              Phase D                Phase E
SOLID audit ──▶ Completeness   ──▶ Execute quality ──▶ Document         ──▶ Update register
(Architect       analysis (+         plan (verifier +    verification           (JSON-first,
 subagent)       Engineer            QO-NN coverage      report                  validated,
                 subagent if         + smoke evidence)                          next_action
                 needed)                                                         re-derived)
```

### Phase A — SOLID-principles audit (Architect subagent)

**Goal.** Confirm the implementation respects 8FA-SOLID-01 (and the per-stack 8FA-ARCH-* / 8FA-NODE-* / 8FA-TRPC-* / 8FA-DRIZZLE-* / 8FA-FE-* shards the WU cites). Refactor + re-test only when findings are localised to the WU's scope and within `must_not_touch_paths` constraints.

1. **Spawn read-only Architect subagent** with `Task(subagent_type: "explore", readonly: true)`. Use the prompt template below.

   ```text
   description: SOLID audit for {WU-id}
   subagent_type: explore
   readonly: true
   model: <inherit>
   prompt: |
     Run the SOLID audit defined in
     .cursor/contexts/8fa-senior-architect/skills/solid-audit/SKILL.md
     against the diff produced by work unit {WU-id}.

     Inputs:
     - WU file: {wu_file_path}
     - Completion report: {completion_report_path}
     - Project background: docs/features/{slug}/project-background.md
     - Changed files: {changed_files_list}
     - Cited shards in scope: 8FA-SOLID-01 plus {wu_cited_8fa_ids}

     Constraints:
     - Read-only. Do not modify any file.
     - Honour must_not_touch_paths from the WU front matter: {must_not_touch_paths}
     - Treat Critical/High findings outside the WU's declared scope as
       OUT-OF-SCOPE — surface them as register decisions, not refactor candidates.

     Deliverables:
     1. The SOLID findings table from solid-audit/SKILL.md §5, copied verbatim
        into your final response (do not summarise).
     2. A "Refactor recommendation" block with one of three verdicts:
        - CLEAN — no refactor needed.
        - LOCALISED — refactor confined to the WU's in-scope paths;
          list each file + the specific change.
        - OUT-OF-SCOPE — refactor required but reaches beyond the WU;
          name the affected files and the standards involved (8FA-* IDs).
     3. The acceptance-test impact: which AC-NN identifiers (from the WU
        front matter `acceptance_ids[]`) the recommended refactor would
        touch and which would need re-execution.
   ```

2. **Process the verdict.**

   | Verdict | Action |
   |---------|--------|
   | `CLEAN` | Record the findings table in the verification report; proceed to Phase B. |
   | `LOCALISED` | Spawn an Engineer subagent (Phase A.2) to apply the refactor. After the refactor, **re-run the verifier_command and the targeted Vitest suites for the affected AC-NN** before proceeding. Append fresh `evidence_artifacts[]` rows for each re-run. |
   | `OUT-OF-SCOPE` | Stop. Record the findings as a `decisions[]` proposal in the verification report, **bounce the WU `status: "qa_review" → "in_progress"`** (the only legal QA-owned downgrade per [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml); PM may subsequently move it to `blocked` via the legal `in_progress → blocked` transition if they choose), and write a `next_action` to PM with `activation_phrase: "Load PM"` and `instruction` summarising the architectural concern. Skip Phases C–E. |

3. **Phase A.2 — Authorised refactor (Engineer subagent).** Only runs when verdict is `LOCALISED`.

   ```text
   description: Apply localised SOLID refactor for {WU-id}
   subagent_type: generalPurpose
   readonly: false
   prompt: |
     Apply the refactor recommendations attached below for work unit {WU-id}.
     This is a QA-driven, scope-bounded refactor — not a feature change.

     Inputs:
     - WU file: {wu_file_path}
     - Architect SOLID findings: {findings_table}
     - Files in scope: {localised_file_list}
     - Verifier command: {verifier_command_from_register}
     - Cited shards: 8FA-SOLID-01 plus {wu_cited_8fa_ids}

     Constraints:
     - Only modify files in `Files in scope` above.
     - Do NOT touch any path in must_not_touch_paths: {must_not_touch_paths}.
     - Behaviour is preserved (the WU's acceptance criteria continue to pass).
     - Run the WU's existing `pnpm lint && pnpm typecheck` and verifier_command
       after each change set; do not finish until all are green.

     Deliverables:
     1. The diff (file paths + a short rationale per file) tying back to each
        SOLID finding in the input table.
     2. The exact commands you ran and their last 5–20 lines of output as
        evidence. The verifier_command MUST be among them.
     3. A short "Behaviour preservation" statement naming each AC-NN you
        re-exercised after the refactor.
   ```

   When the Engineer subagent returns, verify by re-running the verifier_command yourself (do not trust the subagent's claim) and append the new evidence rows.

### Phase B — WU completeness analysis

**Goal.** Confirm the WU's promised scope is in the diff and that the completion report's evidence covers every `acceptance_id`. Spawn an Engineer subagent if implementation gaps remain.

1. **Reconcile diff vs WU scope.**
   - Every `architecture_exemplars[]` pattern referenced by the WU appears in the diff (when the WU promised new instances of the pattern).
   - Every file in the WU's `§13.4 Files to touch` list appears in the diff (when the file is created/modified scope, not "may touch").
   - Every file in the diff is either in `§13.4 Files to touch` or is an explicit dependency the WU named.
   - **No** file in `must_not_touch_paths[]` appears in the diff.

2. **Reconcile acceptance criteria vs evidence.** For each `AC-NN` in the WU's `§11 Exit criteria`:
   - The completion report `§V` has at least one row that names the AC.
   - That row's evidence is a runnable command, a test name, a CI URL, a screenshot path, or an explicit waiver tied to a `decisions[]` row.

3. **Decide.**

   | Finding | Action |
   |---------|--------|
   | All scope present + all ACs evidenced | Proceed to Phase C. |
   | Cosmetic / single-AC gap (e.g. one missing test, one missing assertion) | Spawn Engineer subagent (Phase B.2) to fill the gap. |
   | Substantive gap (multiple ACs, missing files, deviated approach) | Stop. Set WU `status: "in_progress"` (rolled back from `qa_review`), `next_action.owner: "Engineer"`, `activation_phrase: "Load engineer and implement {WU-id}"`, and `instruction` summarising what's missing. Skip Phases C–E. Surface the rollback in `state_transitions[]`. |

4. **Phase B.2 — Targeted Engineer fill-in.** Only runs for cosmetic gaps.

   ```text
   description: Fill QA-identified gap in {WU-id}
   subagent_type: generalPurpose
   readonly: false
   prompt: |
     Close the QA-identified completeness gap below for work unit {WU-id}.

     Inputs:
     - WU file: {wu_file_path}
     - Completion report: {completion_report_path}
     - Gap statement: "{single_paragraph_gap_description}"
     - Specific AC-NN(s) affected: {ac_id_list}
     - Verifier command: {verifier_command_from_register}

     Constraints:
     - Stay inside the WU's §13.4 Files to touch list and respect
       must_not_touch_paths: {must_not_touch_paths}.
     - Add tests / assertions / fixtures only; no new feature scope.
     - Re-run the verifier_command and any targeted Vitest suites you
       authored. All MUST exit 0.

     Deliverables:
     1. The new / modified file list with a one-line rationale each.
     2. Exact commands run, with the last 5–20 lines of stdout.
     3. The AC-NN(s) you closed with this work and how (test name, smoke
        step, etc.).
   ```

   When the subagent returns, re-execute the verifier_command yourself and append the resulting evidence rows. If it still does not close the gap on the second attempt, escalate per Phase B.3.

5. **Phase B.3 — Hand off when subagents cannot close the gap.** After two failed Engineer subagent attempts on the same gap, stop the loop. Set `status: "in_progress"`, `next_action.owner: "Engineer"`, and write a `decisions[]` entry recording the failure mode (`recorded_by: "QA (autonomous verification synthesis)"`).

### Phase C — Execute the quality plan

**Goal.** Run every QA-owned gate the WU's coding standards matrix and the project's `quality-plan.md` require. Capture verbatim evidence.

1. **Build the gate list.** Union of:
   - The WU's `verifier_command` (always V0).
   - Stack-mandatory gates from [`../../../8fa-senior-engineer/skills/completion-report/SKILL.md`](../../../8fa-senior-engineer/skills/completion-report/SKILL.md) §3 for each stack the diff touches (lint, typecheck, server Vitest, client Vitest + build, Drizzle migrate dry-run, LLM call-site tests, integration / webhook fixture tests, standards-check, `pnpm audit` when SEC-touched).
   - Quality plan QO-NN gates that map to this WU (read `quality-plan.md` §1 and §2; map by sprint and by AC).
   - Cross-cutting gates triggered by the WU's `§9 Cross-cutting concerns preflight` row set (e.g. tenant-isolation Vitest when `agencyId` / `clientId` is `Y`; performance smoke when LLM latency is `Y`).

2. **Execute each gate** from the repo root, capturing exit code and the last 5–20 lines of stdout. Use the canonical commands in [`../../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../../8fa-delivery-workflows/REPO-COMMANDS.md).

3. **Map every output to an `acceptance_id`.** A gate that does not map to any AC is a hygiene gate (`acceptance_id: null` in the verification report; not eligible to become an `evidence_artifacts[]` row).

4. **Smoke / browser evidence (8FA-QS-03).** When the WU touches `src/client/` user-visible behaviour, drive the canonical smoke path via the [`smoke-browser-journey-review`](../smoke-browser-journey-review/SKILL.md) skill (use `cursor-ide-browser` MCP if a dev server is up; otherwise document the manual steps + a screenshot in the verification report).

5. **Sentry regression check (V-SENTRY).** When the WU diff touches `src/client/src/` or `src/server/`:
   - Load `.cursor/contexts/8fa-senior-qa/skills/sentry-issue-verification/SKILL.md`.
   - Run Phases 1–4 of that skill scoped to the WU's merge-commit SHA.
   - Append the V-SENTRY row to the verification report §C.
   - If the result is **Blocking**, route per the Phase B decision matrix (substantive gap → handoff to Engineer with the Sentry event JSON attached as context).
   - Skip this step (mark `sentry_check: skipped`) when `SENTRY_AUTH_TOKEN` is absent from the environment.

6. **Performance evidence (8FA-QS-07).** When the WU touches a hot path (Drizzle hot query, React render, tRPC procedure with high call volume, LLM call site), capture an `EXPLAIN ANALYZE` / React DevTools profile / token-cost snapshot and attach it.

7. **Halt rules.** If any V-row exits non-zero and the failure is in scope:
   - Re-run once to rule out flake (record both runs as separate evidence rows).
   - If still red, route per the Phase B decision matrix (cosmetic → Engineer subagent; substantive → handoff to PM with `next_action.owner: "Engineer"`).

### Phase D — Document the verification

Write the per-WU verification report to `docs/features/{slug}/qa-verification/{WU-id}-verification.md`. See [§ Verification report shape](#verification-report-shape) for the template. The report MUST be authored before any register write (it is the proof for the register update).

### Phase E — Update the project register

Edit `project-register.json` per the JSON-first discipline in [`../../../8fa-senior-pm/skills/project-register/SKILL.md`](../../../8fa-senior-pm/skills/project-register/SKILL.md) — the QA's authority is bounded by [§ Register-write authority](#register-write-authority).

1. **Atomic write recipe.**

   ```bash
   cd docs/features/{slug}/
   cp project-register.json project-register.json.tmp
   # apply the QA-owned edits to project-register.json.tmp …
   bash ../../../scripts/validate-project-register.sh .
   mv project-register.json.tmp project-register.json
   ```

2. **Append `evidence_artifacts[]` rows.** One per (acceptance_id × verification_method). Use the shape in [`../../../../prompts/templates/completion-report.template.md`](../../../../prompts/templates/completion-report.template.md) §VI. Each row carries `recorded_at`, `commit_hash`, and an absolute `artifact_path` so the register is independently auditable.

3. **Advance `sprints[].work_units[]` for this WU.** Per Hard Rule #1, the only successful terminal QA move is `qa_review → security_review`. All transitions below are the legal QA-owned moves in [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml). Append a QA-authored evidence row pointing at the verification report (`verification_method: "manual_qa"`, `artifact_path: "docs/features/{slug}/qa-verification/{WU-id}-verification.md"`) so the transition has the state-machine-required `evidence_id`.

   | Outcome | Legal transition | `evidence_ids` | `completion_report_id` |
   |---------|------------------|----------------|------------------------|
   | All gates green, ACs covered (regardless of whether `8FA-SEC-*` is cited) | `qa_review → security_review` | populated (≥ 1 per AC) | mirror Engineer's report ID |
   | Architect verdict OUT-OF-SCOPE (Phase A) | `qa_review → in_progress` | leave as-is | unchanged |
   | Substantive completeness gap (Phase B) | `qa_review → in_progress` | leave as-is | unchanged |
   | Phase C halt (red verifier, two flake retries failed) | `qa_review → in_progress` | append the failed-run rows | unchanged |

   Two-strike Engineer subagent failures (Phase B.3) also use `qa_review → in_progress` so the PM can decide whether to escalate to `in_progress → blocked` (PM-owned) or re-route to a different Engineer.

4. **Append a `state_transitions[]` row.** `scope: "work_unit"`, `subject_id: "{WU-id}"`, `from_state` and `to_state` matching the table above, `actor: "QA"`, `evidence_id` referencing the new EV-NNN row that justifies the verdict (required by the state machine for `qa_review → complete` / `qa_review → security_review`).

5. **Re-derive `next_action`** per the [Activation phrase mapping](../../../8fa-senior-pm/skills/project-register/SKILL.md#activation-phrase-mapping). Successful per-WU verification always hands off to Security; failed verification routes back to Engineer or PM:

   | Outcome | `next_action.owner` | `next_action.activation_phrase` |
   |---------|---------------------|---------------------------------|
   | WU moved to `security_review` (always — see Hard Rule #1) | `Security` | `Load security and review {WU-id}` |
   | WU bounced to `in_progress` for cosmetic Engineer rework | `Engineer` | `Load engineer and implement {WU-id}` |
   | WU bounced to `in_progress` for substantive Engineer rework or Architect OUT-OF-SCOPE | `PM` | `Load PM` (PM triages — may re-route to Engineer, Architect, or transition `in_progress → blocked`) |

   **Note for the autonomous-sprint loop.** When this skill runs as part of [`../autonomous-sprint-verification/SKILL.md`](../autonomous-sprint-verification/SKILL.md), the sprint orchestrator may overwrite the per-WU `next_action` with a sprint-level handoff (e.g. queue all WUs through Security in batch). The per-WU `next_action` write here is the default for solo invocations.

6. **Bump `register_version` and update `last_updated`.** Always.

7. **Roll up to the global register.** Per project-register skill Hard Rule #7, mirror `next_action` and `status` changes into `.cursor/registers/PROJECT-REGISTER.md` + `projects.json`. If only `evidence_artifacts[]` and `state_transitions[]` were appended (no top-level status / next_action change), the global rollup is a no-op.

---

## Register-write authority

QA is authorised to edit only the fields listed below. Any other edit (including scope, decisions about scope, amendments to project plans, or sprint composition) routes back to the PM via `next_action`.

| Field | QA may write? | Notes |
|-------|---------------|-------|
| `evidence_artifacts[]` | **Append-only** | One row per (acceptance_id × verification_method). |
| `sprints[].work_units[].status` | **Yes**, within the table in Phase E.3 | May move forward to `complete` or backward to `qa_review` / `in_progress` / `blocked`. |
| `sprints[].work_units[].evidence_ids[]` | **Append-only** | Mirrors the new EV-NNN rows. |
| `sprints[].work_units[].completion_report_path` | **Read-only** | The QA verification report lives at `docs/features/{slug}/qa-verification/{WU-id}-verification.md`; surface it via an `evidence_artifacts[]` row (`verification_method: "manual_qa"`, `artifact_path: "<that path>"`) instead of mutating the Engineer's `completion_report_path`. |
| `state_transitions[]` | **Append-only** | `scope: "work_unit"`; `actor: "QA"`; `evidence_id` populated for `qa_review → complete` and `qa_review → security_review` (state-machine requirement). |
| `next_action` | **Yes** | Re-derived per Phase E.5. Always populate `activation_phrase` from the mapping table. |
| `decisions[]` | **Append-only**, `recorded_by: "QA (autonomous verification synthesis)"` | Only when Phase A or B produced a non-trivial process decision (e.g. Architect declared OUT-OF-SCOPE refactor; second Engineer fill-in failed). |
| `register_version`, `last_updated` | **Always** | Bump on every meaningful write. |
| `artifacts.qa_audit.*`, `quality_plan`, scope, mode, sprint roster | **No** | PM-owned. |
| `amendments[]` | **No** | PM-owned. |

If any required edit falls outside this table, write a `next_action` to PM with the proposed change in `instruction` and stop.

---

## Verification report shape

`docs/features/{slug}/qa-verification/{WU-id}-verification.md`

```markdown
# QA Verification — {WU-id}: {WU title}

**Verifier:** Senior QA (autonomous-wu-verification)
**Date:** {ISO-8601 timestamp}
**Verifier command (V0):** `{verifier_command}`
**Overall verdict:** Passed / Passed with conditions / Engineer rework / Architect handoff / Blocked
**Register version after verification:** {N → N+1}

---

## §A — SOLID audit (Architect subagent)

**Subagent verdict:** CLEAN / LOCALISED / OUT-OF-SCOPE
**Findings table:** _verbatim from the Architect subagent_

| ID | Principle | Severity | File | Description | Recommendation | Action taken |
|----|-----------|----------|------|-------------|----------------|--------------|

**Refactor applied:** Yes / No
**Engineer subagent diff (if applied):** {short summary; link to git ref or attach the file list}
**Re-verification after refactor:** {commands + last lines of stdout}

---

## §B — Completeness analysis

| Check | Result |
|-------|--------|
| Diff matches WU `§13.4 Files to touch` | Pass / Partial / Fail |
| Diff respects `must_not_touch_paths[]` | Pass / Fail |
| Every `acceptance_id` cited in completion report `§V` | Pass / Partial — listed below |

**Gap actions:** {none / Engineer subagent invoked / handed off to PM}

---

## §C — Quality-plan execution

| # | Gate | AC(s) | Command | Exit code | Evidence (last lines or path) | Verdict |
|---|------|-------|---------|-----------|------------------------------|---------|
| V0 | Verifier command | … | `{verifier_command}` | 0 | … | pass |
| V1 | Lint | — | `pnpm lint` | 0 | … | pass |
| V2 | Typecheck | — | `pnpm typecheck` | 0 | … | pass |
| V3 | Server Vitest | AC-01, AC-02 | `pnpm test src/server/<m>` | 0 | … | pass |
| V4 | Drizzle migrate dry-run (when relevant) | AC-03 | `pnpm db:migrate:dry-run` | 0 | … | pass |
| V5 | Client Vitest (when relevant) | AC-04 | `pnpm test src/client/<m>` | 0 | … | pass |
| V6 | Client build (when relevant) | — | `pnpm build` | 0 | … | pass |
| V7 | LLM call-site test (when relevant) | AC-05 | `pnpm test ...` | 0 | … | pass |
| V8 | Outbound integration / webhook (when relevant) | AC-06 | `pnpm test ...` | 0 | … | pass |
| V9 | Standards-check | — | `bash .cursor/standards-checks/run.sh --changed` | 0 | … | pass |
| V10 | `pnpm audit` (SEC-touched) | — | `pnpm audit` | 0 | … | pass |
| QO-NN | Quality-plan objective | … | … | 0 | … | pass |

**Smoke / browser evidence:** {URL + steps + screenshot path, or "n/a — no user-visible change"}
**Performance evidence:** {EXPLAIN ANALYZE / React profile / token-cost snapshot, or "n/a"}

---

## §D — Acceptance-criteria coverage matrix

| AC # | Criterion | Evidence rows (EV-NNN) | Verdict |
|------|-----------|------------------------|---------|
| AC-01 | … | EV-NNN, EV-NNN | pass |

---

## §E — Register update

| Field | Before | After |
|-------|--------|-------|
| `sprints[].work_units[id={WU-id}].status` | `qa_review` | `security_review` (success) / `in_progress` (rework) — per the legal transition table in Phase E.3 |
| `evidence_artifacts[]` rows appended | — | EV-NNN … EV-NNN |
| `state_transitions[]` row appended | — | `ST-NNN` |
| `next_action.owner` | … | … |
| `next_action.activation_phrase` | … | … |
| `register_version` | N | N+1 |

---

## §F — Findings & follow-ups

| ID | Severity | Description | Action / next_action |
|----|----------|-------------|----------------------|
```

---

## Subagent contract checklist

Before invoking any `Task` tool call, confirm the prompt contains every row of this checklist. If any row is missing, the subagent invocation is **invalid** — assemble the missing context first.

| Row | Required content |
|-----|------------------|
| WU file path | Absolute path under `docs/features/{slug}/units-of-work/` |
| Completion report path | Absolute path; or "no report — verification driven from the diff" |
| Project register path | Absolute path to `project-register.json` |
| Quality plan path | Absolute path to `quality-plan.md` (Phase C only) |
| Changed files list | Output of `git diff --name-only <merge-base>..HEAD` |
| `must_not_touch_paths[]` | Verbatim from the WU front matter |
| Cited 8FA-* shards | The WU's coding standards matrix IDs + 8FA-SOLID-01 (Phase A) or QA matrix (Phase C) |
| Verifier command | Verbatim from the WU front matter / register |
| Deliverable shape | A numbered list of exactly what to return (findings table + verdict for Phase A; diff + commands + behaviour-preservation statement for Phase A.2 / B.2) |
| Constraint block | Read-only flag (Phase A) or in-scope file list (A.2 / B.2) + must-not-touch list |

---

## 8figure-specific guidance

- **Tenant scope is non-negotiable.** Phase B always asserts that any Drizzle / tRPC / LLM diff touching tenant-scoped data has an `agencyId` / `clientId` predicate or middleware test (8FA-SEC-02 + 8FA-DRIZZLE-01). A missing predicate is *substantive* — bounce to Engineer.
- **LLM call sites need cost / latency budgets.** Phase C cites 8FA-LLM-01 budgets explicitly; the verification report records token-cost / latency-cap evidence even when the WU author didn't think to include it.
- **Drizzle migrations need rollback evidence.** When the diff touches `src/server/db/schema/` or `drizzle/` migrations, Phase C runs `pnpm db:migrate:dry-run` forward and rollback and attaches `EXPLAIN ANALYZE` for any new query shape (8FA-DATA-02 + 8FA-DATA-04).
- **Outbound integrations and webhooks need fixture replay.** Phase C runs the recorded fixtures (good signature / bad signature / replay / 429 / timeout) per 8FA-INTEGRATIONS-01.
- **AI-generated code triggers 8FA-AI-01 + 8FA-QS-05.** Phase A's prompt cites 8FA-AI-01 when the WU's coding standards matrix flagged AI assistance; the AI code review skill ([`ai-code-review-quality-check`](../ai-code-review-quality-check/SKILL.md)) is loaded as a Phase A.5 sub-step before the SOLID verdict is finalised.

---

## See also

- [`../autonomous-sprint-verification/SKILL.md`](../autonomous-sprint-verification/SKILL.md) — sprint-level wrapper that loops this skill across `sprints[].work_units[]`.
- [`../pr-completion-report-review/SKILL.md`](../pr-completion-report-review/SKILL.md) — manual / human-in-the-loop counterpart.
- [`../unit-of-work-audit/SKILL.md`](../unit-of-work-audit/SKILL.md) — pre-implementation audit (Phase 9 of inception); this skill is its post-implementation twin.
- [`../coverage-audit/SKILL.md`](../coverage-audit/SKILL.md), [`../regression-impact-analysis/SKILL.md`](../regression-impact-analysis/SKILL.md), [`../performance-verification-review/SKILL.md`](../performance-verification-review/SKILL.md) — sub-skills that Phase C may load when the diff matches their triggers.
- [`../../../8fa-senior-architect/skills/solid-audit/SKILL.md`](../../../8fa-senior-architect/skills/solid-audit/SKILL.md) — the contract the Architect subagent follows in Phase A.
- [`../../../8fa-senior-engineer/skills/completion-report/SKILL.md`](../../../8fa-senior-engineer/skills/completion-report/SKILL.md) — the gate matrix Phase C builds from.
- [`../../../8fa-senior-pm/skills/project-register/SKILL.md`](../../../8fa-senior-pm/skills/project-register/SKILL.md) — the JSON-first discipline Phase E follows.
- [`../../../../scripts/validate-project-register.sh`](../../../../scripts/validate-project-register.sh) — the validator every register write must pass.
