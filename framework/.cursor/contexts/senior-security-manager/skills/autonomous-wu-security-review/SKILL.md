# Skill: Autonomous WU security review

> **Layer:** 8figure
> The Security Manager's end-to-end loop for closing a WU that QA has handed off in `security_review`. Runs Semgrep + posture review against the WU's diff, **auto-fixes Critical findings via an Engineer subagent**, **asks the user what to do about Medium / Low findings via `AskQuestion`**, documents the review, and writes the legal `security_review → complete` (or `security_review → in_progress`) transition into the project register.

## Activation

- "Load security and review {WU-id}"
- "security verify {WU-id}" / "security close {WU-id}"
- Implicit: QA's [`autonomous-wu-verification`](../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md) writes `next_action.activation_phrase = "Load security and review {WU-id}"` after every successful per-WU verification.

---

## Non-negotiables (Hard Rules)

1. **Do not write `security_review → complete` while any Critical finding is unresolved.** Critical findings (per [`../semgrep-scan-and-triage/SKILL.md`](../semgrep-scan-and-triage/SKILL.md) §4) MUST be auto-fixed by an Engineer subagent or escalated to PM. Anything less and the legal transition is `security_review → in_progress`, owner `Engineer`.
2. **Spawn subagents — do not write fixes yourself.** The Security Manager persona does not edit production code. Engineer subagents apply fixes; this skill captures evidence and routes.
3. **Subagent prompts are scoped contracts.** Every `Task` invocation includes (a) the WU file path, (b) the QA verification report path, (c) the Semgrep JSON capture path, (d) the specific Critical finding(s) to fix (file + line + rule), (e) the verifier_command, and (f) the `must_not_touch_paths[]` list.
4. **Ask the user about Medium and Low findings — do not auto-decide.** Use `AskQuestion` with the four-option pattern in [§ Asking the user](#asking-the-user). Defaulting to "fix everything" is a violation; defaulting to "fix nothing" is a violation. The user owns the policy call for non-Critical findings.
5. **Critical-in-`must_not_touch_paths[]` is always a PM escalation.** The Engineer subagent cannot fix it (the path is forbidden by the WU's contract); set `security_review → in_progress` and route to PM. Document the conflict in `decisions[]`.
6. **Re-run Semgrep after every Engineer subagent fix.** Trust nothing the subagent claims about "fixed" — re-execute `semgrep-scan-and-triage` to confirm the count of Critical findings dropped to 0 (or to the count post-PM-acknowledged exclusions).
7. **Register writes follow the project-register skill's JSON-first discipline.** Security's autonomous authority is bounded — see [§ Register-write authority](#register-write-authority).
8. **Append-only history.** Every Semgrep run creates a new `evidence_artifacts[]` row; `state_transitions[]` is append-only; `decisions[]` is append-only.

---

## Inputs

| Input | Where to find it |
|-------|------------------|
| `{WU-id}` | From the activation phrase (`Load security and review RF-03` → `RF-03`) |
| WU file | Globbed under `docs/features/*/units-of-work/{WU-id}-*.md` |
| Project slug | Parent folder of the WU file |
| Project register | `docs/features/{slug}/project-register.json` |
| QA verification report | `docs/features/{slug}/qa-verification/{WU-id}-verification.md` (must exist; if missing, stop and route to QA) |
| Security plan (when present) | `docs/features/{slug}/security-plan.md` — for cited threats (T-NN) and controls |
| Changed files | `git diff --name-only <merge-base>..HEAD` for the WU's branch |
| Cited shards | `8FA-SEC-*` IDs in the WU's coding-standards matrix + cross-cutting shards (`8FA-LLM-01`, `8FA-INTEGRATIONS-01`, `8FA-DATA-04`) |

---

## Outputs

1. **`docs/features/{slug}/security-review/{WU-id}-security-review.md`** — the per-WU security review report (template in [§ Security review report shape](#security-review-report-shape)).
2. **`docs/features/{slug}/security-review/{WU-id}-semgrep.json`** — the raw Semgrep JSON capture (delegated to the scan skill).
3. **`evidence_artifacts[]` rows** — appended to `project-register.json`: at minimum one row per Critical finding closed (the re-scan that confirmed it's clean), one row per AC re-verified after a fix, one row pointing at the security review report.
4. **`sprints[].work_units[]` advance** — `status` moves to `complete` (clean) or `in_progress` (Critical unresolved or PM escalation).
5. **`state_transitions[]` entry** — `scope: "work_unit"`, `actor: "Security"`, `evidence_id` populated.
6. **`next_action`** — re-derived per the [Activation phrase mapping](../../../8fa-senior-pm/skills/project-register/SKILL.md#activation-phrase-mapping).
7. **Optional `decisions[]` entries** — for user-chosen Medium / Low dispositions (defer / accept residual risk) and for any Critical-in-`must_not_touch_paths[]` PM escalation.

---

## Phases

```
Phase A           Phase B               Phase C                    Phase D                Phase E             Phase F
Inventory ──▶ Run Semgrep + ──▶ Auto-fix Critical    ──▶ Ask user about    ──▶ Document the ──▶ Update register
the diff       triage                  via Engineer                 Medium / Low                review              (JSON-first,
                                       subagent                                                                      validated,
                                                                                                                     next_action)
```

### Phase A — Inventory the diff

1. Read the WU file's front matter for `must_not_touch_paths[]`, `acceptance_ids[]`, `verifier_command`, and `forbidden_dependencies[]`.
2. Read the QA verification report's §A SOLID audit and §C quality-plan execution to understand what's already been verified. If the report is missing, stop with `next_action.owner: "QA"` (the WU was advanced to `security_review` without a QA report — a register integrity bug; surface to PM via `decisions[]` and stop).
3. Compute the changed files list (`git diff --name-only <merge-base>..HEAD`). If empty, log it and proceed to Phase B with an empty scope (Semgrep will return `empty_diff: true` and Phase D will be a no-op).

### Phase B — Run Semgrep + posture triage

1. **Invoke [`semgrep-scan-and-triage`](../semgrep-scan-and-triage/SKILL.md)** with `scope: "wu"`, `{WU-id}`, the changed-files list, and the union of all rulesets (`8fa-arch`, `8fa-obs`, `8fa-sec`).
2. **Add posture findings.** The Semgrep run catches mechanical patterns. Layer manual posture checks on top, *only when* the WU's diff matches the relevant trigger:

   | Trigger (in the diff) | Posture check (cited shard) | Severity if fails |
   |-----------------------|------------------------------|-------------------|
   | New / modified Drizzle query that touches a shared table | Tenant predicate (`agencyId` / `clientId`) is in the SQL, not just middleware (8FA-SEC-02 + 8FA-DRIZZLE-01) | Critical |
   | New / modified tRPC procedure | `.input` and `.output` Zod schemas present; auth middleware on the router (8FA-TRPC-01 + 8FA-SEC-01) | High |
   | New / modified LLM call site | Zod-validated output; cost / latency cap; tenant scoping in the prompt context (8FA-LLM-01) | Critical |
   | New webhook handler | Signature verification + replay protection + raw body retention (8FA-INTEGRATIONS-01 R7-R9) | Critical |
   | New outbound HTTP client | Shared client with timeout / allowlist; SSRF protection if URL is user-supplied (8FA-INTEGRATIONS-01 R5) | High |
   | New env var / config | Read via the typed `env` loader; not exposed via `import.meta.env.VITE_*` if secret (8FA-SEC-08) | Critical |
   | New dependency in `package.json` or `pnpm-lock.yaml` change | **Invoke [`snyk-scan-and-triage`](../snyk-scan-and-triage/SKILL.md)** with `scope: "wu"`, the WU's changed-packages list. Critical/High new-in-sprint CVEs with a fix available → `auto_fix` (handled in Phase C alongside Semgrep Criticals via the same Engineer subagent, adding `pnpm update {pkg}` to its patch list). Critical/High with no fix → `escalate_pm`. Medium/Low → ask user in Phase D. All `pnpm audit` mentions in the WU's quality plan are superseded by this Snyk call. (8FA-SEC-06) | Critical (new-in-sprint with fix) / High (new-in-sprint no fix) / ask_user (pre-existing) |

   Each posture finding is appended to the same triage table with `rule_id: "posture-check"` so it flows through Phase C / D uniformly.
3. **Stop early if no findings AND no posture concerns.** Skip to Phase E (no Critical to fix, no Medium / Low to ask about). Document "Clean — no findings" in the review report.

### Phase C — Auto-fix Critical findings (Engineer subagent)

For each Critical finding (Semgrep + posture):

1. **If the finding is inside `must_not_touch_paths[]`** — skip auto-fix; record as a PM escalation (`Critical-PM-escalation` in the report's findings section). Do not spawn a subagent.
2. **Otherwise**, group adjacent findings by file (an Engineer subagent can fix multiple findings in one file in a single pass). Spawn the Engineer subagent:

   ```text
   description: Apply Critical security fixes for {WU-id}
   subagent_type: generalPurpose
   readonly: false
   prompt: |
     Apply the Critical security fixes listed below for work unit {WU-id}.
     This is a Security-driven, scope-bounded patch — not a feature change.

     Inputs:
     - WU file: {wu_file_path}
     - QA verification report: {qa_verification_report_path}
     - Semgrep JSON capture: {semgrep_json_capture_path}
     - Critical findings to fix (verbatim):
         {findings_table}
     - Verifier command: {verifier_command_from_register}
     - Cited shards: {sec_shard_ids} plus the rule's originating shard

     Constraints:
     - Only modify the file:line ranges listed in `Critical findings to fix`.
     - Do NOT touch any path in must_not_touch_paths: {must_not_touch_paths}.
     - Do NOT introduce new feature behaviour — fix the security issue with the
       minimal patch (e.g. move a hardcoded secret to .env via the typed env
       loader; add the missing tenant predicate to a Drizzle query; add Zod
       output validation to an LLM call; add signature verification to a
       webhook handler; upgrade a vulnerable dependency via `pnpm update {pkg}@{fixed_version}`).
     - For dependency upgrades: run `pnpm install` after the update to rebuild
       the lockfile.
     - Run after each fix and before finishing:
         pnpm lint && pnpm typecheck
         {verifier_command_from_register}
       All MUST exit 0.

     Deliverables:
     1. The diff (file paths + a one-line rationale per file) tying back to
        each Critical finding ID (F-NN) in the input table.
     2. The exact commands you ran and their last 5–20 lines of output. The
        verifier_command MUST be among them.
     3. A short "Behaviour preservation" statement naming each AC-NN you
        re-exercised after the fix (the QA verification report lists them).
   ```

3. **Re-run Semgrep + Snyk** after the Engineer subagent reports complete:
   - Call [`semgrep-scan-and-triage`](../semgrep-scan-and-triage/SKILL.md) again with the same scope to confirm Semgrep Critical count dropped to 0.
   - If the WU diff included a `package.json` / `pnpm-lock.yaml` change (Snyk was invoked in Phase B), call [`snyk-scan-and-triage`](../snyk-scan-and-triage/SKILL.md) again to confirm that all `auto_fix` CVEs are resolved (new Critical/High `introduced_in_sprint` count = 0).

   - If still > 0: spawn the Engineer subagent **once more** with the residual findings. If a third re-run still has Critical findings, stop. Set `security_review → in_progress`, route to PM, and append a `decisions[]` entry recording the failure mode (`recorded_by: "Security (autonomous review synthesis)"`).
   - If = 0: append a fresh `evidence_artifacts[]` row pointing at the post-fix Semgrep JSON; proceed to Phase D.

4. **PM escalations from step 1** — bundle all Critical-in-`must_not_touch_paths[]` findings into a single `decisions[]` entry; set `security_review → in_progress`; route to PM; skip Phase D and Phase E except for the documentation step.

### Phase D — Ask the user about Medium and Low findings

Only runs when Phase C completed without escalation.

1. **Group findings by file + rule** so the user sees one question per logical concern (not 30 questions for 30 lines that all match the same rule).
2. **Use `AskQuestion`** with one question per finding group. Each question offers four options:

   ```text
   {N of M} — {Severity}: {rule_id} in {file_path}:{line_range}

   {message — short paraphrase}

   Snippet:
   {code_snippet}

   Cited shard: {shard_id}
   ```

   Options:

   | Option ID | Label |
   |-----------|-------|
   | `fix_now` | Fix now — spawn Engineer subagent to patch in this WU |
   | `defer_to_backlog` | Defer — log a follow-up Standards-feedback item, do not fix in this WU |
   | `accept_residual` | Accept residual risk — record in `decisions[]` and proceed |
   | `false_positive` | False positive — propose a Semgrep rule refinement to Standards Process Engineer |

3. **Apply the user's choices.**

   | Option | Action this skill takes |
   |--------|------------------------|
   | `fix_now` | Add the finding to a "deferred fix bundle"; once all questions are answered, spawn one Engineer subagent (same prompt template as Phase C, with severity adjusted) to apply all `fix_now` patches in a single pass. Re-run Semgrep + verifier. Record a fresh evidence row. |
   | `defer_to_backlog` | Append a `decisions[]` entry: `recorded_by: "Security (autonomous review synthesis)"`, `summary: "Deferred Medium/Low Semgrep finding {rule_id} at {file}:{line} — to be addressed by a future Standards-feedback follow-up"`. Add a `## Standards feedback` line in the security review report's §F. |
   | `accept_residual` | Append a `decisions[]` entry: `recorded_by: "Security (autonomous review synthesis)"`, `summary: "Accepted residual risk for {rule_id} at {file}:{line} per user policy call during {WU-id} security review"`. Record in the review report's §F "Residual risk register". |
   | `false_positive` | Append a `decisions[]` entry routing to the Standards Process Engineer (no Engineer subagent fix): `summary: "False-positive Semgrep finding {rule_id} at {file}:{line} flagged for rule refinement"`. Add a `## Standards feedback` line. |

4. **If no user is reachable** (the activation was scripted — check by emitting `AskQuestion` and seeing if a response arrives within the session). The skill's safe default is **`defer_to_backlog`** for every Medium / Low finding (NEVER `accept_residual` — residual-risk acceptance is a deliberate human decision). Record this fallback in the report's §F.

### Phase E — Document the security review

Write `docs/features/{slug}/security-review/{WU-id}-security-review.md` per [§ Security review report shape](#security-review-report-shape). The report MUST be authored before the register write — it is the proof for the `security_review → complete` transition.

### Phase F — Update the project register

Per the JSON-first discipline in [`../../../8fa-senior-pm/skills/project-register/SKILL.md`](../../../8fa-senior-pm/skills/project-register/SKILL.md). Atomic write recipe:

```bash
cd docs/features/{slug}/
cp project-register.json project-register.json.tmp
# apply Security-owned edits to project-register.json.tmp …
bash ../../../scripts/validate-project-register.sh .
mv project-register.json.tmp project-register.json
```

#### Phase F.1 — Append `evidence_artifacts[]` rows

At minimum:
- One row pointing at the security review report (`verification_method: "manual_qa"`, `notes: "Security review report"`, `artifact_path: "docs/features/{slug}/security-review/{WU-id}-security-review.md"`, `wu_id: "{WU-id}"`, `acceptance_id: "AC-XX"` — pick the AC most representative; or one row per AC if the review re-exercised them).
- One row per Critical finding closed (`verification_method: "static_analysis"`, `command: "bash .cursor/standards-checks/run.sh --changed --ruleset 8fa-sec"`, `expected_condition: "0 Critical findings"`, `actual_result: "0 Critical findings post-fix"`, `verdict: "pass"`, `artifact_path: "docs/features/{slug}/security-review/{WU-id}-semgrep.json"`).
- **When Snyk was run (dep change in WU diff):** one row pointing at the post-fix Snyk JSON (`verification_method: "static_analysis"`, `command: "snyk test --all-projects --json"`, `expected_condition: "0 new-in-sprint Critical/High CVEs"`, `actual_result: "..."`, `verdict: "pass"`, `artifact_path: "docs/features/{slug}/security-review/{WU-id}-snyk.json"`).
- One row per re-run verifier_command (`verification_method: "automated_test"`).

#### Phase F.2 — Advance `sprints[].work_units[].status`

Per the legal Security-owned moves in [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml):

| Outcome | Legal transition |
|---------|------------------|
| Phase B clean OR Phase C resolved every Critical AND Phase D handled all Medium / Low | `security_review → complete` |
| Critical unresolved (third re-run still red, or PM escalation) | `security_review → in_progress` |

Both transitions require `evidence_id` (state-machine constraint); the row from Phase F.1 satisfies it.

#### Phase F.3 — Append `state_transitions[]`

`scope: "work_unit"`, `subject_id: "{WU-id}"`, `actor: "Security"`, `evidence_id` from Phase F.1, `note` summarising the verdict (e.g. `"3 Critical fixed via Engineer subagent; 2 Medium deferred per user; 1 Low accepted as residual risk"`).

#### Phase F.4 — Re-derive `next_action`

| Outcome | `next_action.owner` | `next_action.activation_phrase` |
|---------|---------------------|---------------------------------|
| WU `complete` AND more WUs in this sprint awaiting Security | `Security` | `Load security and review {NEXT-WU-id}` |
| WU `complete` AND this was the last WU in the sprint awaiting Security AND a sprint-level Security review has not yet run | `Security` | `Load security and review sprint {S-NN}` |
| WU `complete` AND the sprint-level Security review has already run clean | `PM` | `Load PM` (PM runs `sprint-reflection`) |
| WU bounced to `in_progress` (Critical unresolved or PM escalation) | `Engineer` (third re-run still red) **or** `PM` (must_not_touch_paths conflict) | `Load engineer and implement {WU-id}` **or** `Load PM` |

#### Phase F.5 — Bump `register_version` and roll up to global

Always. If `next_action.owner` or top-level `status` changed, mirror into `.cursor/registers/PROJECT-REGISTER.md` + `projects.json` per project-register Hard Rule #7.

---

## Asking the user

Use `AskQuestion` with one question per Medium / Low finding group (collapse multiple matches of the same rule in the same file into a single question). Sample shape:

> Title: Security review — {WU-id} — Medium / Low triage ({N} questions)
>
> Question 1: `8fa-arch-02-r1-no-cross-slice-imports` in `src/server/modules/foo/baz.ts:11-13`
> The import `import { something } from '../bar/internal'` crosses a module-slice boundary. Cited shard: 8FA-ARCH-02.
> Options:
> - Fix now — spawn Engineer subagent to patch in this WU
> - Defer — log a follow-up Standards-feedback item
> - Accept residual risk — record in decisions[] and proceed
> - False positive — propose Semgrep rule refinement

Limit each `AskQuestion` call to ≤ 5 questions to keep the cognitive load manageable. If there are > 5 Medium / Low groups, page through them in batches; the user's answers from batch N inform the prompt context for batch N+1 (e.g. if the user `defer`s every cross-slice-import in batch 1, batch 2 can collapse the rest into a single "do same as batch 1?" question).

---

## Register-write authority

Security is authorised to edit only the fields listed below when running this skill. Anything else routes back to PM via `next_action`.

| Field | Security may write? | Notes |
|-------|---------------------|-------|
| `evidence_artifacts[]` | **Append-only** | Per Phase F.1. |
| `sprints[].work_units[].status` | **Yes**, within the table in Phase F.2 | Only `security_review → complete` and `security_review → in_progress`. |
| `sprints[].work_units[].evidence_ids[]` | **Append-only** | Mirrors the new EV-NNN rows. |
| `state_transitions[]` | **Append-only** | `scope: "work_unit"`; `actor: "Security"`. |
| `next_action` | **Yes** | Re-derived per Phase F.4. |
| `decisions[]` | **Append-only**, `recorded_by: "Security (autonomous review synthesis)"` | For Phase C PM escalations and Phase D user-chosen dispositions. |
| `register_version`, `last_updated` | **Always** | |
| `artifacts.security_audit.*` | **Append/update only when this is the sprint-level review's final write** — see [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md). For per-WU reviews, leave it alone. | |
| Sprint roster, scope, mode, amendments | **No** | PM-owned. |

---

## Security review report shape

`docs/features/{slug}/security-review/{WU-id}-security-review.md`

```markdown
# Security Review — {WU-id}: {WU title}

**Reviewer:** Senior Security Manager (autonomous-wu-security-review)
**Date:** {ISO-8601 timestamp}
**Verifier command (V0):** `{verifier_command}`
**Overall verdict:** Clean / Approved with conditions / Engineer rework / PM escalation
**Register version after review:** {N → N+1}

---

## §A — Static analysis run (Semgrep + Snyk)

**Rulesets run (Semgrep):** 8fa-arch, 8fa-obs, 8fa-sec
**Semgrep JSON capture:** `docs/features/{slug}/security-review/{WU-id}-semgrep.json`
**Semgrep run command:** `bash .cursor/standards-checks/run.sh --changed`
**Semgrep run output (last 5–20 lines):**
```
…
```
**Semgrep counts (initial scan):** Critical: N, High: N, Medium: N, Low: N, Info: N
**Semgrep counts (post-fix re-scan):** Critical: 0, High: …, Medium: …, Low: …, Info: …

**Snyk run triggered by dep change?** yes / no
**Snyk JSON capture (if run):** `docs/features/{slug}/security-review/{WU-id}-snyk.json`
**Snyk run command (if run):** `snyk test --all-projects --json`
**Snyk counts (initial, new-in-sprint only):** Critical: N, High: N, Medium: N, Low: N
**Snyk counts (post-fix, new-in-sprint only):** Critical: 0, High: 0, …

---

## §B — Posture findings (manual layer)

| Trigger | Posture check | Cited shard | Severity | Verdict |
|---------|---------------|-------------|----------|---------|
| {Drizzle query touched} | `agencyId` / `clientId` predicate present | 8FA-SEC-02 + 8FA-DRIZZLE-01 | Critical | pass |

---

## §C — Triage table (Semgrep + posture)

| ID | Severity | Rule | File:Line | Message | In must_not_touch? | Proposed | User decision (Med/Low) | Final disposition |
|----|----------|------|-----------|---------|---------------------|----------|-------------------------|-------------------|
| F-01 | Critical | 8fa-sec-08-no-hardcoded-secrets-ts | … | … | no | Auto-fix | n/a | Fixed (Engineer subagent SUB-01) |
| F-02 | Medium | … | … | … | no | Ask user | defer_to_backlog | Logged as Standards-feedback STD-01 |

---

## §D — Engineer subagent invocations

| ID | Phase | Findings closed | Diff summary | Re-verification commands |
|----|-------|-----------------|--------------|--------------------------|
| SUB-01 | C | F-01, F-03 | … | `pnpm lint && pnpm typecheck && {verifier_command}` |

---

## §E — User triage transcript (Phase D)

| Question | Severity | Finding | User answer | Action taken |
|----------|----------|---------|-------------|---------------|
| Q1 | Medium | F-02 | defer_to_backlog | DEC-NNN appended; STD-01 added |

---

## §F — Decisions appended

| ID | Type | Summary |
|----|------|---------|
| DEC-NNN | Deferred Medium | … |
| DEC-NNN | Accepted residual risk | … |
| DEC-NNN | PM escalation (must_not_touch_paths conflict) | … |

---

## §G — Register update

| Field | Before | After |
|-------|--------|-------|
| `sprints[].work_units[id={WU-id}].status` | `security_review` | `complete` / `in_progress` |
| `evidence_artifacts[]` rows appended | — | EV-NNN … EV-NNN |
| `state_transitions[]` row appended | — | ST-NNN |
| `decisions[]` rows appended | — | DEC-NNN … DEC-NNN |
| `next_action.owner` | … | … |
| `next_action.activation_phrase` | … | … |
| `register_version` | N | N+1 |

---

## §H — Coverage limitations

When the Semgrep run flagged `placeholder_only: true` for a ruleset family (no real rules wired), record it here so the next sprint's Standards Process Engineer review can prioritise rule authoring.

| Ruleset | Status | Follow-up |
|---------|--------|-----------|
| 8fa-data | placeholder_only | Author rules for 8FA-DATA-01 / 8FA-DATA-04 (PII deletion, query placement) |
```

---

## See also

- [`../semgrep-scan-and-triage/SKILL.md`](../semgrep-scan-and-triage/SKILL.md) — the Semgrep mechanics this skill calls.
- [`../autonomous-sprint-security-review/SKILL.md`](../autonomous-sprint-security-review/SKILL.md) — the sprint-level wrapper.
- [`../unit-of-work-audit/SKILL.md`](../unit-of-work-audit/SKILL.md) — the *pre-implementation* security audit; this skill is its post-implementation twin.
- [`../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md`](../../../8fa-senior-qa/skills/autonomous-wu-verification/SKILL.md) — the QA loop that hands off to this skill.
- [`../../../8fa-senior-pm/skills/project-register/SKILL.md`](../../../8fa-senior-pm/skills/project-register/SKILL.md) — the JSON-first discipline Phase F follows.
- [`../../../../state-machine/wu-lifecycle.yml`](../../../../state-machine/wu-lifecycle.yml) — the legal `security_review → *` transitions.
