# Skill: Completion report

> **Audience:** Engineer (human or AI) closing out a unit of work.
> **Purpose:** Produce a completion report that QA, Security, and the PM can trust without re-running the whole verification matrix manually.

The completion report is **not** the place to declare a unit done. It is the place to **prove** it. Every claim ("tests pass", "lint clean", "no new warnings") must be backed by a runnable command and a verifiable artifact (URL, path, paste, or commit hash). Unverified completion reports are the single biggest source of QA round-trips and shifted-right defects in this framework.

## Output

Use [`../../../../prompts/templates/completion-report.template.md`](../../../../prompts/templates/completion-report.template.md).

---

## Non-negotiables (Hard Rules)

1. **No completion report without a green local quality gate.** Every command in §V (Verification) of the template must have actually been run on the engineer's machine (or in CI on the engineer's branch) before the report is filed. Pasted output, link to a CI run, or a commit hash on the matching branch is required as evidence — "passed locally" without evidence does not count.
2. **Step 0 is the WU's `verifier_command`** (R2 — deep-research feedback). Before any other command, the Engineer runs the single canonical command in the WU's front matter `verifier_command` field, captures it as §V row V0 with evidence, and lists every `acceptance_ids` value V0 covered. If V0 is green, the remaining stack-mandatory rows below are still required (they are the localized diagnostics that V0 should be wrapping anyway). If V0 is red, the Engineer drops down to Steps 1–6 of WU §13.5 to localize the failure, fixes, and re-runs V0 until green. **No completion report ships with V0 red.**
3. **The mandatory commands are stack-aware.** The Engineer runs the relevant set from the table below before declaring complete:

   | Stack touched | Commands (run from repo root unless noted) | Pass criterion |
   |---------------|--------------------------------------------|----------------|
   | **Server (Node 24 + TS, Express + tRPC + Drizzle)** | `pnpm lint`, `pnpm typecheck` | 0 lint errors; `tsc --noEmit` clean |
   | Server tests | `pnpm test` (Vitest, server) — and the WU's targeted suite path when one exists | All tests pass; new logic covered (8FA-NODE-05) |
   | **Drizzle migrations (when schema/migrations touched)** | `pnpm db:migrate:dry-run` (or equivalent) on a disposable schema; `EXPLAIN ANALYZE` for new query shapes | Forward + rollback succeed; EXPLAIN evidence captured (8FA-DATA-02 + 8FA-DATA-04) |
   | **Client (React 19 + Vite 7 + TS)** | `pnpm lint`, `pnpm typecheck`, `pnpm build` | 0 lint errors; `tsc --noEmit` clean; Vite build succeeds with no new warnings |
   | Client tests | `pnpm test` (Vitest, client; React Testing Library when configured per 8FA-FE-07) | All tests pass |
   | **LLM call site (when touched)** | Vitest with mocked `LLMProvider` covering Zod-parse + tool shape; cost / latency budget evidence | Pass; budget evidence cited (8FA-LLM-01) |
   | **Outbound integration / webhook (when touched)** | Vitest with recorded fixtures: good signature / bad signature / replay / 429 / timeout | Pass (8FA-INTEGRATIONS-01) |
   | **Standards check (when shipped)** | `bash .cursor/standards-checks/run.sh --changed` | 0 ERROR-severity findings; WARNING findings triaged |
   | **Security dependency scan (when SEC-touched)** | `pnpm audit` | No new advisories at the severity gate from 8FA-SEC-06 |
   | **Smoke / browser** | Manual or `pnpm exec playwright test` (when configured per 8FA-QS-03 / 8FA-QS-04) | Documented in [`../../VERIFICATION-TEMPLATE.md`](../../VERIFICATION-TEMPLATE.md) |

4. **§13 commands from the WU are also mandatory.** If the unit's `§13.5 Commands the agent should run` table lists additional or stack-specific commands, those run too. The engineer does not pick and choose.
5. **Each command in the report shows evidence.** Acceptable evidence: (a) the last 5–20 lines of stdout, (b) a CI run URL on the same commit, (c) a screenshot for browser steps with the timestamp visible, (d) a commit hash where the green run is recorded in the build log. "I ran it and it passed" is not evidence.
6. **8FA-* IDs cited match the unit's coding standards matrix.** No silent additions, no silent omissions. Deviations require a Standards feedback row.
7. **Unit ID + outcome + new register status MUST appear in the report's Handoff section** so the PM can advance `sprints[].work_units[].status` cleanly.
8. **If any mandatory command fails or was skipped, the report's Outcome is `partial` or `blocked`** — never `complete`. A skipped command is a `blocked` outcome with the reason named.
9. **No invented test counts.** If you paste "15 tests, 15 passed", you must be able to point to the run that emitted those numbers. QA reserves the right to re-run and reject the report on mismatch.
10. **Machine-readable `evidence_artifacts` YAML block is mandatory** (mechanical-enforcement, deep-research-2 / M1). The block at the very end of the template MUST be filled and MUST mirror the §V Acceptance criteria coverage matrix one-to-one — every AC-NN listed in the WU front matter `acceptance_ids[]` needs at least one entry with `verdict: pass` for the WU to legitimately move to `complete`. Each entry MUST include: `wu_id`, `acceptance_id` (matching `^AC-[0-9]{2,}$`), `verification_method` (one of the schema enum values: `automated_test | lint | static_analysis | semgrep | manual_qa | code_review | metric_threshold | log_inspection | spec_inspection | other`), `artifact_path`, `expected_condition`, `actual_result`, `verdict`, `recorded_at` (ISO-8601). The PM appends each entry to the project register's top-level `evidence_artifacts[]` array on hand-off and the entry's `id` (`EV-NNN`) is then back-linked into `sprints[].work_units[].evidence_ids[]`. `validate-project-register.sh --check-evidence` will reject a `status: complete` WU whose ACs aren't fully covered.

---

## Minimum content

- What changed (paths, modules, user-facing behavior)
- §V Verification table — one row per mandatory command from rule #2 + every command in WU §13.5, each with command, exit code, evidence (paste / URL / commit), pass/fail
- 8FA-* IDs applied (matches WU's coding-standards matrix)
- Risks / follow-ups
- `## Standards feedback` when the framework was unclear or insufficient (route to Standards Process Engineer)
- Handoff: next owner (QA, Security, PM, or none) + unit ID + new status

---

## Self-check before filing

- [ ] Every row in §V has command **and** evidence (not just a green check).
- [ ] All commands from WU §13.5 are represented.
- [ ] All commands from rule #2's table relevant to the touched stack are represented.
- [ ] **`tsc --noEmit` (or stack-equivalent `typecheck`) exits with 0 errors AND 0 warnings.** A unit is never `complete` while TypeScript reports any error or warning — even in files the unit did not directly touch. The full-project typecheck must be clean.
- [ ] The WU's `§13.4 Files NOT to touch` list was respected.
- [ ] 8FA-* IDs in the report match WU's coding-standards matrix.
- [ ] Outcome reflects reality (`complete` only if all mandatory gates passed).
- [ ] PR description cites the same 8FA-* IDs and links to this completion report.
- [ ] `evidence_artifacts` YAML block at the end of the report is filled, every WU `acceptance_id` is covered by ≥1 entry with `verdict: pass`, and every entry has `verification_method`, `artifact_path`, `expected_condition`, `actual_result`, `recorded_at`.

---

## Anti-patterns

- ❌ "Tests passed locally" with no paste, link, or commit hash.
- ❌ Skipping `pnpm typecheck` or `pnpm lint` because "it was clean before my change."
- ❌ Skipping `pnpm lint` because "I didn't touch components."
- ❌ Marking a unit `complete` while `tsc --noEmit` reports any errors or warnings — even in unrelated files. TypeScript must be clean project-wide.
- ❌ Suppressing TS errors with `// @ts-ignore` or `// @ts-expect-error` without a comment citing the exact reason and a tracked issue. Suppression lines that silence real problems are treated the same as leaving errors unfixed.
- ❌ Inventing test counts to make the report look complete.
- ❌ Quietly omitting a command from WU §13.5 because it was inconvenient.
- ❌ Marking a unit `complete` with a gate skipped — that is `partial` or `blocked`, not `complete`.
- ❌ Citing 8FA-* IDs the unit's matrix didn't list, without raising it as Standards feedback.
- ❌ Leaving the trailing `evidence_artifacts` YAML block empty or with placeholder values — `validate-project-register.sh --check-evidence` will fail the PR.
- ❌ Entering `verdict: pass` in the YAML block while the §V coverage matrix shows `partial` or `not-met` — the two views MUST agree.

---

## See also

- [`../../VERIFICATION-TEMPLATE.md`](../../VERIFICATION-TEMPLATE.md) — verification evidence shape.
- [`../../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../../8fa-delivery-workflows/REPO-COMMANDS.md) — canonical commands per stack.
- [`../../../../prompts/templates/completion-report.template.md`](../../../../prompts/templates/completion-report.template.md) — the actual template.
- [`../../../../prompts/templates/unit-of-work.template.md`](../../../../prompts/templates/unit-of-work.template.md) §13.5 — per-unit command list.
- [`../standards-check/SKILL.md`](../standards-check/SKILL.md) — local standards-linter check (when shipped).
