# Skill: Autonomous sprint security review

> **Layer:** 8figure
> Sprint-level wrapper around [`autonomous-wu-security-review`](../autonomous-wu-security-review/SKILL.md). Loops the per-WU review across every WU in `security_review`, runs a sprint-level Semgrep + posture sweep against the union diff to catch cross-WU issues, files a sprint security audit summary, and signals "ready for reflection" to the PM.

## Activation

- "Load security and review sprint {S-NN}"
- "security verify sprint {S-NN}" / "security close sprint {S-NN}"
- Implicit: QA's [`autonomous-sprint-verification`](../../../8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md) writes `next_action.activation_phrase = "Load security and review sprint {S-NN}"` once every WU in the sprint has reached `security_review`.

---

## Non-negotiables

1. **Per-WU rules apply.** Every Hard Rule from [`autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) holds.
2. **Order WUs by dependency.** Process WUs in the same topological order QA used (read `sprints[].work_units[].depends_on[]`). A WU that fails Security cannot be revisited until its dependency is closed.
3. **Stop-on-first-Critical-escalation default.** A `must_not_touch_paths[]` Critical or a third-strike Engineer subagent failure halts the loop and routes to PM. The user may re-invoke with `mode: continue` to verify the remaining WUs anyway (rare; only for genuinely independent WUs).
4. **Sprint-level scan AFTER per-WU loop.** Cross-WU posture checks run only once every WU has been individually closed (or escalated). The union diff at sprint tip catches issues per-WU scans miss (e.g. a redirector in WU-A combined with a fetcher in WU-B becoming an SSRF surface).
5. **Sprint cannot move to reflection until every WU is `complete` AND the sprint-level Semgrep scan is clean AND the sprint-level Snyk scan returns 0 new-in-sprint Critical/High CVEs.** This skill writes the final `next_action.owner: "PM"` only when all three hold.
6. **`artifacts.security_audit.*` is updated only by this sprint-level skill.** Per-WU reviews leave it alone.

---

## Inputs

| Input | Where to find it |
|-------|------------------|
| `{S-NN}` | From the activation phrase |
| Project slug | From the working directory or recently mentioned project |
| Project register | `docs/features/{slug}/project-register.json` |
| Sprint plan | `sprints[].plan_path` for `{S-NN}` |
| Security plan (when present) | `docs/features/{slug}/security-plan.md` |
| Per-WU security review reports | `docs/features/{slug}/security-review/{WU-id}-security-review.md` for every WU touched by the loop |
| `mode` (optional) | `default` (stop on first PM escalation) or `continue` |

---

## Outputs

1. **Per-WU security review reports** — delegated to the per-WU skill.
2. **`docs/features/{slug}/security-review/{S-NN}-sprint-security-review.md`** — sprint roll-up + cross-WU findings ([§ Sprint report shape](#sprint-report-shape)).
3. **`docs/features/{slug}/SECURITY-AUDIT-SUMMARY.md`** (or update existing) — the project-level security audit summary; this is the field referenced by `artifacts.security_audit.path` in the register.
3. **Sprint-level Semgrep capture** at `docs/features/{slug}/security-review/{S-NN}-sprint-semgrep.json`.
4. **Sprint-level Snyk capture** at `docs/features/{slug}/security-review/{S-NN}-sprint-snyk.json` — full SCA sweep of the sprint's dependency delta.
5. **Register updates** — every per-WU register update (delegated), plus a sprint-level `artifacts.security_audit.*` advance and a final `next_action` to PM.

---

## Phases

```
Phase 1            Phase 2                  Phase 3                     Phase 3.5               Phase 4              Phase 5
Plan the     ──▶  Loop autonomous-     ──▶ Sprint-level Semgrep ──▶ Sprint-level Snyk ──▶ Document sprint ──▶ Update register
loop              wu-security-review        + posture sweep              full SCA sweep           report             (artifacts.security_audit
                  per WU                    on union diff                                                             advance + next_action)
```

### Phase 1 — Plan the loop

1. **Read the register.** Confirm `sprints[]` contains `{S-NN}` and that every WU in it is in `security_review` (the QA precondition). If any WU is still `qa_review`, stop with `next_action.owner: "QA"`. If any is `in_progress` / `pending`, stop with `next_action.owner: "Engineer"`.
2. **Build the WU list.** Filter `sprints[].work_units[]` to those with `status: "security_review"`. WUs already `complete` are skipped silently.
3. **Topological sort by `depends_on`.** Same algorithm as QA's sprint loop.
4. **Print the plan** to the assistant transcript:

   ```text
   Sprint {S-NN} security review plan:
     1. {WU-id} — {title}
     2. {WU-id} — {title}
        (depends on: {WU-id-list})
   Mode: {default | continue}
   ```

### Phase 2 — Loop autonomous-wu-security-review

For each WU in topological order:

1. **Invoke the per-WU skill** with the activation phrase verbatim (`Load security and review {WU-id}`).
2. **Aggregate the result** — record the per-WU verdict (`complete` / `in_progress`), the per-WU finding counts, and the user-triage decisions.
3. **Apply the halt rule.**
   - **Default mode** — a per-WU PM escalation (must_not_touch_paths Critical) halts the loop. The sprint's `next_action` becomes the per-WU `next_action` (PM). Skip Phase 3–5 (only the per-WU register writes have been applied).
   - **`mode: continue`** — record the failure, skip dependent WUs, proceed to the next WU whose dependencies all closed.

### Phase 3 — Sprint-level Semgrep + posture sweep

Once the loop terminates with at least one WU advanced to `complete`, run a sprint-level scan against the union diff at sprint tip:

1. **Invoke [`semgrep-scan-and-triage`](../semgrep-scan-and-triage/SKILL.md)** with `scope: "sprint"`, `{S-NN}`, the union of changed-files lists across every `complete` WU in the sprint. Capture to `docs/features/{slug}/security-review/{S-NN}-sprint-semgrep.json`.
2. **Add cross-WU posture checks.** These catch interactions per-WU scans missed:

   | Trigger (in the union diff) | Cross-WU posture check | Severity if fails |
   |-----------------------------|------------------------|-------------------|
   | Two WUs both touched the same tRPC procedure | Combined input/output schema is still well-formed (no duplicated middleware, no auth bypass) | High |
   | A redirector / proxy was added in WU-A AND an outbound HTTP client was added in WU-B | Combined surface is not exploitable for SSRF | Critical |
   | A new public route in WU-A AND a permission change in WU-B | The combined matrix still enforces tenant isolation | Critical |
   | Drizzle schema migration in WU-A AND a query change in WU-B | The combined query plan still has the tenant predicate AND `EXPLAIN ANALYZE` is acceptable (no full-table scan) | High |
   | A new env var in WU-A AND a deploy / config change in WU-B | The env var is plumbed through correctly AND not exposed via `import.meta.env.VITE_*` | Critical |
   | LLM call site changes across two or more WUs | Aggregate token-cost / latency budget for the sprint stays within 8FA-LLM-01 caps | High |

3. **Triage cross-WU findings** the same way the per-WU skill does. Critical → spawn an Engineer subagent against the union diff (the prompt cites both originating WUs and lists `must_not_touch_paths[]` as the union of both); Medium / Low → ask the user via `AskQuestion`.

   - If a sprint-level Critical finding requires a fix, both originating WUs are bumped: their `status` rolls back to `in_progress` and `next_action.owner: "Engineer"`. The sprint cannot close until those WUs re-enter `qa_review → security_review → complete`.

### Phase 3.5 — Sprint-level Snyk full SCA sweep

Always runs, regardless of whether any individual WU touched `package.json`. This is a dedicated end-of-sprint dependency audit covering the full tree as it stands at sprint tip.

1. **Invoke [`snyk-scan-and-triage`](../snyk-scan-and-triage/SKILL.md)** with `scope: "sprint"`, `{S-NN}`, and the union of changed-packages across every `complete` WU in the sprint. Capture to `docs/features/{slug}/security-review/{S-NN}-sprint-snyk.json`.

2. **Apply the same Critical-auto-fix / ask-user pattern as per-WU.** The Snyk counts summary from the skill drives routing:

   | Finding category | Routing |
   |-----------------|---------|
   | Critical or High, `introduced_in_sprint: true`, `is_upgradable OR is_patchable` | `auto_fix` — spawn an Engineer subagent with the sprint-level fix prompt below |
   | Critical, `introduced_in_sprint: true`, no fix available | `escalate_pm` — halt; set `next_action.owner: "PM"` |
   | Critical or High, `introduced_in_sprint: false` (pre-existing) | `ask_user` — present via `AskQuestion` with strong recommendation |
   | Medium or Low (any) | `ask_user` (same 4-option pattern as per-WU Phase D) |
   | `isIgnored: true` | `surface_only` — log in §Snyk; do not gate on it, but surface the ignore count |

3. **Sprint-level Snyk fix Engineer subagent prompt:**

   ```text
   description: Snyk dependency remediation for sprint {S-NN}
   subagent_type: generalPurpose
   readonly: false
   prompt: |
     Remediate the Snyk vulnerabilities listed below for sprint {S-NN}.
     These are dependency-level CVEs introduced by this sprint's package changes.
     This is a Security-driven, scope-bounded patch — no feature changes.

     Inputs:
     - Sprint: {S-NN}
     - Snyk JSON capture: docs/features/{slug}/security-review/{S-NN}-sprint-snyk.json
     - Vulnerabilities to fix (verbatim):
         {snyk_triage_table — auto_fix rows only}
     - Remediation types per finding:
         {remediation_type_table from snyk-scan-and-triage §Remediation types}
     - Sprint verifier command: {sprint_verifier_command}

     For each vulnerability:
     1. Apply the remediation type (direct upgrade / transitive upgrade / snyk protect).
        Use pnpm: pnpm update {pkg}@{fixed_version}
     2. After ALL upgrades, run pnpm install (rebuild lockfile).
     3. Then run:
          pnpm lint && pnpm typecheck
          {sprint_verifier_command}
        All MUST exit 0.
     4. Re-run snyk test --json and confirm the fixed CVE IDs no longer appear.

     Constraints:
     - Do NOT change package versions beyond what is required for the Snyk fix.
     - Do NOT upgrade packages that are NOT listed in the vulnerabilities table.
     - Do NOT touch any path listed in must_not_touch_paths across the sprint's WUs.

     Deliverables:
     1. pnpm update commands run (one per finding).
     2. pnpm install output.
     3. pnpm lint && pnpm typecheck exit codes.
     4. sprint verifier_command output (last 5–20 lines).
     5. snyk test --json snippet showing the fixed CVE IDs no longer appear.
   ```

4. **Re-run Snyk** after the Engineer subagent fix to confirm `new-in-sprint Critical/High` count = 0. If still > 0 after two retries, set `next_action.owner: "PM"` with an `escalate_pm` `decisions[]` entry.

5. **Cross-WU Snyk posture note.** After the scan, check for this specific cross-WU interaction:

   | Trigger | Posture check | Severity if fails |
   |---------|---------------|-------------------|
   | Two WUs each introduced a different version of the same transitive dependency (version conflict in `pnpm-lock.yaml`) | The resolved version used at runtime is the higher (patched) one — verify via `pnpm ls {pkg}` | High |
   | Any WU introduced a dependency that pulls in a known problematic package (e.g. a deprecated dep with an open Critical CVE that has no fix) | Surface to PM for a remove-or-accept decision | Critical (escalate_pm) |

### Phase 4 — Document the sprint security review

Write `docs/features/{slug}/security-review/{S-NN}-sprint-security-review.md` per [§ Sprint report shape](#sprint-report-shape).

Then file or update `docs/features/{slug}/SECURITY-AUDIT-SUMMARY.md` — this is the artifact `artifacts.security_audit.path` references in the register. Append a `## Sprint {S-NN}` section (don't rewrite earlier sprints) with verdict, sprint-level Semgrep counts, and any sprint-level findings. The summary's `verdict` is one of `Approved` / `Approved with conditions` / `Needs revision`:

| Sprint outcome | Verdict |
|----------------|---------|
| Per-WU loop clean AND sprint-level Semgrep scan clean AND Snyk 0 new-in-sprint Critical/High | `Approved` |
| Above, but Medium / Low Snyk / Semgrep findings accepted as residual risk by user | `Approved with conditions` |
| Per-WU loop or sprint-level Semgrep scan had unresolved Critical | `Needs revision` |
| Snyk found unresolved Critical / High new-in-sprint CVE (no fix or PM escalation) | `Needs revision` |

### Phase 5 — Sprint-level register update

Atomic write recipe (same as per-WU skill).

#### Phase 5.1 — Sprint-level evidence + decisions

- Append an `evidence_artifacts[]` row pointing at the sprint security review report.
- Append `evidence_artifacts[]` rows for any sprint-level Semgrep Critical fixes (analogous to per-WU Phase F.1).
- Append an `evidence_artifacts[]` row pointing at the sprint-level Snyk JSON capture (`verification_method: "static_analysis"`, `command: "snyk test --all-projects --json"`, `expected_condition: "0 new-in-sprint Critical/High CVEs"`, `actual_result: "..."`, `verdict: "pass" | "fail"`, `artifact_path: "docs/features/{slug}/security-review/{S-NN}-sprint-snyk.json"`).
- Append `evidence_artifacts[]` rows for any sprint-level Snyk Critical/High fixes (analogous to per-WU Phase F.1).
- Append `decisions[]` entries for sprint-level user-triage decisions (`recorded_by: "Security (autonomous sprint review synthesis)"`).

#### Phase 5.2 — `artifacts.security_audit.*` advance

This is the sprint skill's exclusive write (per Hard Rule #6):

```jsonc
"security_audit": {
  "included": true,
  "status": "complete",        // or "in_progress" if Critical unresolved
  "path": "docs/features/{slug}/SECURITY-AUDIT-SUMMARY.md",
  "last_updated": "{ISO-8601}",
  "verdict": "APPROVED" | "APPROVED WITH CONDITIONS" | "NEEDS REVISION",
  "blocking_items": [...],     // Critical findings that escalated to PM
  "conditions_resolved": [...] // From the per-WU loop's user-triage decisions
}
```

If the project register's `artifacts.security_audit.included` is `false` (low-risk single-layer project per `unit-of-work-audit`), this skill flips it to `true` only when sprint-level findings warrant — otherwise leave `included: false` and document the decision in the sprint review report's "Coverage limitations" section.

#### Phase 5.3 — Sprint-level `next_action`

| Sprint outcome | `next_action.owner` | `next_action.activation_phrase` |
|----------------|---------------------|---------------------------------|
| Every WU `complete` AND sprint-level Semgrep scan clean AND Snyk 0 new-in-sprint Critical/High | `PM` | `Load PM` (PM runs `sprint-reflection` to move sprint `active → reflection → closed`) |
| Sprint-level Semgrep scan surfaced Critical → bumped WU(s) back to `in_progress` | `Engineer` | `Load engineer and implement {WU-id}` (the first bumped WU) |
| Sprint-level Snyk: Critical/High new-in-sprint CVE fixed → all clean | `PM` | `Load PM` |
| Sprint-level Snyk: Critical/High with no fix (`escalate_pm`) | `PM` | `Load PM` (PM decides: remove dep, replace, accept with rationale) |
| Sprint-level Snyk: Engineer subagent fix applied → re-run clean | `PM` | `Load PM` |
| Sprint-level Semgrep scan surfaced Critical-in-`must_not_touch_paths[]` (cross-WU conflict) | `PM` | `Load PM` (PM triages the cross-WU architectural conflict) |
| Per-WU loop halted on PM escalation (default mode) | `PM` | `Load PM` (per-WU `next_action` already written; this skill leaves it alone) |

#### Phase 5.4 — Bump `register_version` and roll up to global

Always. Mirror to `.cursor/registers/PROJECT-REGISTER.md` + `projects.json`.

---

## Register-write authority

Inherits the per-WU [Register-write authority](../autonomous-wu-security-review/SKILL.md#register-write-authority) and adds the sprint-scoped fields below.

| Field | Security may write? | Notes |
|-------|---------------------|-------|
| `artifacts.security_audit.*` | **Yes** (this skill is the canonical writer) | Per Phase 5.2. |
| Sprint-scope `state_transitions[]` (`scope: "sprint"`) | **No** — PM-owned per [`../../../../state-machine/sprint-lifecycle.yml`](../../../../state-machine/sprint-lifecycle.yml) | This skill signals "ready for reflection" via `next_action`; the PM writes the `active → reflection` transition through `sprint-reflection`. |
| `sprints[].status` (sprint roster) | **No** — PM-owned | |

---

## Sprint report shape

`docs/features/{slug}/security-review/{S-NN}-sprint-security-review.md`

```markdown
# Security Review — Sprint {S-NN}: {sprint title}

**Reviewer:** Senior Security Manager (autonomous-sprint-security-review)
**Date:** {ISO-8601 timestamp}
**Mode:** default / continue
**Sprint outcome:** All WUs cleared / Partial — N of M cleared / Blocked at WU-NN
**Project security_audit verdict (post-write):** APPROVED / APPROVED WITH CONDITIONS / NEEDS REVISION
**Register version after review:** {N → N+M}

---

## §1 — Per-WU verdicts (delegated)

| Order | WU | Title | Per-WU verdict | Per-WU report |
|-------|----|----|----------------|---------------|
| 1 | {WU-id} | {title} | complete / in_progress | `security-review/{WU-id}-security-review.md` |

---

## §2 — Sprint-level Semgrep run

**Scope:** union diff across every `complete` WU in {S-NN}
**JSON capture:** `docs/features/{slug}/security-review/{S-NN}-sprint-semgrep.json`
**Counts (initial):** Critical: N, High: N, Medium: N, Low: N, Info: N
**Counts (post-fix):** Critical: 0, High: …, Medium: …, Low: …, Info: …

---

## §2b — Sprint-level Snyk SCA sweep

**Scope:** full dependency tree at sprint tip; new-in-sprint packages highlighted
**JSON capture:** `docs/features/{slug}/security-review/{S-NN}-sprint-snyk.json`
**Run command:** `snyk test --all-projects --json`
**New-in-sprint packages scanned:** {N packages from pnpm-lock.yaml diff}
**Counts (initial, new-in-sprint):** Critical: N, High: N, Medium: N, Low: N
**Counts (initial, pre-existing):** Critical: N, High: N, Medium: N, Low: N
**Counts (post-fix, new-in-sprint):** Critical: 0, High: 0, …
**Auto-fix CVEs resolved:** {Snyk IDs}
**Escalated to PM (no fix available):** {Snyk IDs or "none"}
**Snyk policy file (`.snyk`) present?** yes / no (N findings hidden by policy)

---

## §3 — Sprint-level posture findings

| Trigger (cross-WU) | Posture check | Originating WUs | Severity | Verdict |
|--------------------|---------------|-----------------|----------|---------|
| {trigger} | {check} | {WU-A, WU-B} | Critical / High / … | pass / fail / fixed |

---

## §4 — Cross-WU triage

| ID | Severity | Rule | File:Line | Originating WUs | Disposition |
|----|----------|------|-----------|-----------------|-------------|

---

## §5 — Engineer subagent invocations (sprint-level)

| ID | Findings closed | Diff summary | Re-verification commands |
|----|------------------|--------------|--------------------------|

---

## §6 — User triage transcript (sprint-level)

| Question | Severity | Finding | User answer | Action taken |
|----------|----------|---------|-------------|---------------|

---

## §7 — Aggregate roll-up

| Concern | Sprint coverage | Notes |
|---------|-----------------|-------|
| Tenant isolation (`agencyId` / `clientId`) — 8FA-SEC-02 + 8FA-DRIZZLE-01 | covered / partial | … |
| LLM cost / latency aggregate — 8FA-LLM-01 | within budget / over | aggregate token-cost delta vs baseline |
| Outbound integrations / webhooks — 8FA-INTEGRATIONS-01 | covered / partial | … |
| OWASP API alignment — 8FA-SEC-09 | covered / partial | … |
| Dependency / supply chain (Snyk) — 8FA-SEC-06 | clean / conditions / needs revision | new-in-sprint CVEs: {counts}; pre-existing deferred: {N} |
| Snyk policy file hiding findings | {N hidden or "none"} | … |

---

## §8 — Decisions appended (sprint-level)

| ID | Type | Summary |
|----|------|---------|

---

## §9 — Coverage limitations

| Ruleset / domain | Status | Follow-up |
|------------------|--------|-----------|
| 8fa-data Semgrep | placeholder_only | Author rules for 8FA-DATA-* |

---

## §10 — Register update

| Field | Before | After |
|-------|--------|-------|
| `artifacts.security_audit.status` | `complete` / `not_required` | `complete` / `in_progress` |
| `artifacts.security_audit.verdict` | … | APPROVED / APPROVED WITH CONDITIONS / NEEDS REVISION |
| `artifacts.security_audit.blocking_items` | … | [...] |
| `next_action.owner` | … | … |
| `next_action.activation_phrase` | … | … |
| `register_version` | N | N+M |
```

---

## See also

- [`../autonomous-wu-security-review/SKILL.md`](../autonomous-wu-security-review/SKILL.md) — the per-WU skill this loops over.
- [`../semgrep-scan-and-triage/SKILL.md`](../semgrep-scan-and-triage/SKILL.md) — the SAST scanning building block (Phase 3).
- [`../snyk-scan-and-triage/SKILL.md`](../snyk-scan-and-triage/SKILL.md) — the SCA dependency-scanning building block (Phase 3.5).
- [`../../../8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md`](../../../8fa-senior-qa/skills/autonomous-sprint-verification/SKILL.md) — the QA loop that hands off to this skill.
- [`../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md`](../../../8fa-senior-pm/skills/sprint-reflection/SKILL.md) — the PM-owned skill that closes the sprint after this skill returns control.
