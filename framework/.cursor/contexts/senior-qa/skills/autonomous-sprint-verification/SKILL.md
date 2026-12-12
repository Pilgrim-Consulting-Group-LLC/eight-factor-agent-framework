# Skill: Autonomous sprint verification (QA)

> **Layer:** 8figure
> Sprint-level wrapper around [`autonomous-wu-verification`](../autonomous-wu-verification/SKILL.md). Loops the per-WU skill across every `sprints[].work_units[]` entry that has reached `qa_review`, rolls up the results into a sprint verification report, and advances the sprint state in the project register.

## Activation

- "QA verify sprint {S-NN}" / "QA close sprint {S-NN}"
- "autonomous QA on sprint {S-NN}"
- Implicit: PM hands off `next_action.activation_phrase = "Load qa and verify {S-NN}"` once every WU in the sprint has Engineer completion reports filed and `status: "qa_review"`.

---

## Non-negotiables (Hard Rules)

1. **Per-WU rules apply.** Every Hard Rule from [`autonomous-wu-verification/SKILL.md`](../autonomous-wu-verification/SKILL.md) holds; this skill only adds sprint-roll-up and ordering rules on top.
2. **Order WUs by dependency, not by ID.** Process WUs in the order implied by `sprints[].work_units[].depends_on[]` (topological sort). A WU whose dependency failed verification cannot be verified until the dependency is closed.
3. **Stop on first blocking failure unless `--mode continue`.** Default behaviour: a WU verdict of `blocked` or `in_progress` halts the sprint loop, surfaces the failing WU's `next_action`, and exits cleanly. The user can re-invoke with the explicit `mode: continue` argument to verify the remaining WUs anyway (useful when WUs are independent).
4. **Sprint cannot move to reflection until every WU is `complete` AND a sprint-level security review has run.** Per the WU lifecycle, every WU reaches `complete` via `qa_review → security_review → complete` (the autonomous QA loop always routes through Security — see [`../autonomous-wu-verification/SKILL.md`](../autonomous-wu-verification/SKILL.md) Hard Rule #1). Once every WU has reached `complete`, this sprint loop adds one final handoff: a **sprint-level security review** via [`../../../8fa-senior-security-manager/skills/autonomous-sprint-security-review/SKILL.md`](../../../8fa-senior-security-manager/skills/autonomous-sprint-security-review/SKILL.md). The sprint-level review catches cross-WU posture issues (e.g. two WUs each safe in isolation that combine into an SSRF surface). Only after the sprint-level review returns a clean verdict does this loop set `next_action.owner: "PM"` for `sprint-reflection`.
5. **The sprint reflection is PM-owned.** This skill prepares the data for [`../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md`](../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md) but does not run it; sprint close transitions ownership back to the PM.

---

## Inputs

| Input | Where to find it |
|-------|------------------|
| `{S-NN}` | From the activation phrase (`QA verify sprint S-01` → `S-01`) |
| Project slug | From the working directory or recently mentioned project |
| Project register | `docs/features/{slug}/project-register.json` |
| Sprint plan | `sprints[].plan_path` for `{S-NN}` |
| Quality plan | `docs/features/{slug}/quality-plan.md` |
| `mode` (optional) | `default` (stop on first failure) or `continue` (verify all independent WUs anyway) |

---

## Outputs

1. **Per-WU verification reports** — one `docs/features/{slug}/qa-verification/{WU-id}-verification.md` per WU touched by the loop (delegated to the per-WU skill).
2. **`docs/features/{slug}/qa-verification/{S-NN}-sprint-verification.md`** — the sprint roll-up (template in [§ Sprint report shape](#sprint-report-shape)).
3. **Register updates** — every per-WU register update from the per-WU skill, plus a `next_action` advance to PM (so PM can transition the sprint `active → reflection` via [`sprint-reflection`](../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md)) — or to Security if any WU has SEC-* triggers waiting on review, or to Engineer if rework remains. **No sprint-scope `state_transitions[]` rows are written by QA** — sprint-roster status (`planning` / `active` / `reflection` / `closed` / `cancelled` per [`../../../../state-machine/sprint-lifecycle.yml`](../../../../state-machine/sprint-lifecycle.yml)) is PM-owned end-to-end. The QA's role is to make every WU verifiable and signal "ready for reflection" via `next_action`.

---

## Phases

```
Phase 1            Phase 2                      Phase 3                Phase 4
Plan the     ──▶  Loop autonomous-wu-      ──▶ Roll-up + sprint   ──▶ Sprint-level
loop              verification per WU          verification             register
                  (topological order)           report                   update
```

### Phase 1 — Plan the loop

1. **Read the register.** Confirm `sprints[]` contains `{S-NN}` and that its `status` is `in_progress` (or `planned` rolling into QA). Stop with an error if `status` is `complete` or `cancelled`.
2. **Build the WU list.** Filter `sprints[].work_units[]` to those with `status: "qa_review"` (Engineer-finished, awaiting QA). WUs already `complete` are skipped silently. WUs `in_progress` / `pending` halt the loop with `next_action.owner: "Engineer"`.
3. **Topological sort by `depends_on`.** Use Kahn's algorithm; emit a clear error if a cycle exists (this is a register / WU-authoring bug — surface it to PM immediately).
4. **Print the plan.** Before invoking the per-WU loop, render a short plan to the assistant transcript:

   ```text
   Sprint {S-NN} verification plan:
     1. {WU-id} — {title} — verifier: `{verifier_command}`
     2. {WU-id} — {title} — verifier: `{verifier_command}`
        (depends on: {WU-id-list})
     ...
   Mode: {default | continue}
   ```

### Phase 2 — Loop autonomous-wu-verification

For each WU in the topological order:

1. **Invoke the per-WU skill.** Use the activation phrase verbatim (`QA verify {WU-id}`). The skill returns one of: `complete`, `qa_review` (red verifier — Engineer rework), `in_progress` (substantive completeness gap), `blocked` (architectural / OUT-OF-SCOPE).
2. **Aggregate the result** into the sprint roll-up data structure (Phase 3 input).
3. **Apply the halt rule** per Hard Rule #3:
   - **Default mode** — any non-`complete` verdict halts the loop. Emit the per-WU `next_action` as the sprint's `next_action`. Skip Phase 3's roll-up advancement (only Phase 4's register update for the WU that just ran has been applied). Write the sprint report with the partial results and exit cleanly.
   - **`mode: continue`** — record the failure in the roll-up and proceed to the next WU whose `depends_on[]` does not reference any failed WU. Skip WUs whose dependency failed.

### Phase 3 — Roll-up + sprint verification report

Once the loop terminates (success or halt), write `docs/features/{slug}/qa-verification/{S-NN}-sprint-verification.md` per [§ Sprint report shape](#sprint-report-shape).

The roll-up cites:
- The sprint's quality-plan QO-NN coverage matrix (which QOs were exercised by which WUs).
- Cross-cutting concerns that should have been verified at sprint scope (e.g. p99 latency budget across all new tRPC procedures, not just one).
- Any cross-WU regressions surfaced by the per-WU loop (e.g. WU-A's tests pass in isolation but break when WU-B is also applied — captured by re-running the union verifier in Phase 3.5 below).

#### Phase 3.5 — Sprint-level integration re-run

Before declaring the sprint QA-complete, run the union of all WU `verifier_command`s plus the sprint's overall stack-mandatory gates (`pnpm lint && pnpm typecheck && pnpm test && pnpm build`) once **against the sprint tip** (after every WU has merged). This catches integration regressions a per-WU loop misses. Capture the run as `EV-NNN` rows tagged with `wu_id: null` and `sprint_id: "{S-NN}"`.

If the integration re-run fails: identify the offending WU(s), revert their `status` to `qa_review`, append a `decisions[]` row explaining the cross-WU regression, and route to Engineer with `next_action.activation_phrase: "Load engineer and implement {WU-id}"`. The sprint stays `in_progress`.

### Phase 4 — Sprint-level register update

Per the [Register-write authority](../autonomous-wu-verification/SKILL.md#register-write-authority) of the per-WU skill. The sprint loop adds **no** new field-level authority — its job is to (a) re-run the per-WU writes through the loop and (b) re-derive a single sprint-level `next_action` once the loop ends.

1. **Per-WU writes** are already applied by the per-WU skill — no double-write.
2. **Sprint-scoped writes** (QA-authorised):

   | Field | QA may write? | Notes |
   |-------|---------------|-------|
   | `next_action` | **Yes** | Re-derived per [Phase 4.1 mapping](#phase-41-next-action-mapping). The sprint loop's `next_action` supersedes the last per-WU `next_action`. |
   | `register_version`, `last_updated` | **Always** | |
   | Sprint-scope `state_transitions[]` rows (e.g. `active → reflection`) | **No** — PM-owned per [`../../../../state-machine/sprint-lifecycle.yml`](../../../../state-machine/sprint-lifecycle.yml) | This skill recommends "ready for reflection" via `next_action` to PM; the PM writes the sprint-scope transition through `sprint-reflection`. |
   | `sprints[].status` (sprint roster) | **No** — PM owns sprint open/close via `sprint-reflection` | This skill recommends the next action; PM applies the sprint-level status change. |
   | Optional: `decisions[]` for cross-WU regressions surfaced by Phase 3.5 | **Append-only**, `recorded_by: "QA (autonomous sprint verification synthesis)"` | Only when Phase 3.5 surfaced a regression that the per-WU loop did not. |
   | Anything else (scope, decisions about scope, amendments) | **No** | PM-owned. |

#### Phase 4.1 next-action mapping

| Sprint outcome | `next_action.owner` | `next_action.activation_phrase` |
|----------------|---------------------|---------------------------------|
| Every WU is `security_review` (the per-WU loop's terminal success state) | `Security` | `Load security and review sprint {S-NN}` — runs the sprint-level review which then walks each WU through `security_review → complete` |
| One or more WUs still in `in_progress` after the loop (Engineer rework) | `Engineer` | `Load engineer and implement {WU-id}` (use the first failed WU) |
| One or more WUs in `blocked` (PM-owned escalation surfaced earlier) | `PM` | `Load PM` (PM triages — may spawn Architect or transition `blocked → cancelled / deferred`) |
| Phase 3.5 sprint-level integration re-run failed | `Engineer` | `Load engineer and implement {WU-id}` (use the WU pinpointed by the regression) |
| **After** the sprint-level Security review returns clean and every WU is `complete` (Security writes this transition; this loop does not) | `PM` | `Load PM` (PM runs `sprint-reflection` to move the sprint `active → reflection → closed`) |

**Note.** This loop never directly hands off to PM for sprint-reflection — the Security autonomous sprint skill does, after it has walked every WU through `security_review → complete`. This loop ends one step earlier (at "queue all WUs for sprint-level Security review").

3. **Roll up to the global register** per project-register skill Hard Rule #7 if `next_action` or top-level `status` changed.

---

## Sprint report shape

`docs/features/{slug}/qa-verification/{S-NN}-sprint-verification.md`

```markdown
# QA Sprint Verification — {S-NN}: {sprint title}

**Verifier:** Senior QA (autonomous-sprint-verification)
**Date:** {ISO-8601 timestamp}
**Mode:** default / continue
**Sprint outcome:** All WUs verified / Partial — N of M verified / Blocked at WU-NN
**Register version after verification:** {N → N+M}

---

## §1 — Per-WU verdicts

| Order | WU | Title | Verdict (post per-WU loop) | Verification report |
|-------|----|----|----------------------------|---------------------|
| 1 | {WU-id} | {title} | security_review (success) / qa_review (still red) / in_progress (rework) / blocked | `qa-verification/{WU-id}-verification.md` |

---

## §2 — Quality-plan coverage roll-up

| QO-NN | Objective | Verified by WU(s) | Evidence rows | Status |
|-------|-----------|-------------------|---------------|--------|
| QO-01 | … | {WU-id list} | EV-NNN, EV-NNN | met / partial / unmet |

**Unmet QOs:** {list with the reason each is unmet, or "none"}

---

## §3 — Sprint-level integration re-run (Phase 3.5)

| Command | Exit code | Evidence (last lines or path) | Verdict |
|---------|-----------|------------------------------|---------|
| `pnpm lint && pnpm typecheck && pnpm test && pnpm build` | 0 | … | pass |
| Union of WU `verifier_command`s | 0 | … | pass |

**Cross-WU regressions surfaced:** {none / list}

---

## §4 — Cross-cutting concerns roll-up

| Concern | Sprint coverage | Notes |
|---------|-----------------|-------|
| Tenant isolation (`agencyId` / `clientId`) — 8FA-SEC-02 + 8FA-DRIZZLE-01 | covered / partial / n/a | … |
| Drizzle migrations — 8FA-DATA-02 + 8FA-DATA-04 | covered / partial / n/a | … |
| LLM call sites (cost / latency / Zod) — 8FA-LLM-01 | covered / partial / n/a | … |
| Outbound integrations / webhooks — 8FA-INTEGRATIONS-01 | covered / partial / n/a | … |
| Performance budgets — 8FA-QS-07 | covered / partial / n/a | … |
| AI-generated code — 8FA-AI-01 + 8FA-QS-05 | covered / partial / n/a | … |

---

## §5 — Findings & follow-ups

| ID | Severity | Description | Owning WU | Action / next_action |
|----|----------|-------------|-----------|----------------------|

---

## §6 — Register update

| Field | Before | After |
|-------|--------|-------|
| Per-WU `state_transitions[]` rows appended (by per-WU skill) | — | `ST-NNN` … `ST-NNN` (`scope: "work_unit"`) |
| Optional `decisions[]` (Phase 3.5 cross-WU regression) | — | `DEC-NNN` (`recorded_by: "QA (autonomous sprint verification synthesis)"`) |
| `next_action.owner` | … | … |
| `next_action.activation_phrase` | … | … |
| `register_version` | N | N+M |
```

---

## 8figure-specific guidance

- **Foundation-style sprints (no behaviour change).** When the sprint's quality plan claims "zero behaviour change" (e.g. `refactor-00-foundation`), Phase 3.5's integration re-run MUST also include the project's behaviour-preservation suite (e.g. `procedure-inventory.ts` diff = zero changes) — failure here is a Critical finding even when every per-WU verdict is `complete`.
- **Cross-cutting LLM cost roll-up.** When ≥ 1 WU in the sprint touches an LLM call site, Phase 3 reports the *aggregate* token-cost delta versus baseline, not just per-call. A regression > 25 % is a Critical finding even when individual WUs stayed inside their per-call budgets.
- **Read-only sprint mode.** Some sprints (e.g. discovery / spike sprints) deliver no production code. The skill detects an empty diff and short-circuits Phases 2–3.5; only the documentation review (8FA-QS-01 §1) and the register update run.
- **Autonomy budget.** This skill is allowed to spawn ≤ 1 Architect subagent and ≤ 2 Engineer subagents *per WU*. If the per-WU loop exceeds those budgets, the sprint loop halts and routes to PM regardless of mode (per per-WU Hard Rule #7).

---

## See also

- [`../autonomous-wu-verification/SKILL.md`](../autonomous-wu-verification/SKILL.md) — the per-WU skill this loops over.
- [`../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md`](../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md) — the PM-owned skill that closes the sprint after this skill returns control.
- [`../../../8fa-senior-pm/skills/project-register/SKILL.md`](../../../8fa-senior-pm/skills/project-register/SKILL.md) — register-write discipline.
- [`../coverage-audit/SKILL.md`](../coverage-audit/SKILL.md) — sprint-level coverage gap analysis when the roll-up surfaces unmet QOs.
