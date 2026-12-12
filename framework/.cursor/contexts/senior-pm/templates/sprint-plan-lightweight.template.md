<!--
Layer: Agnostic
Purpose: Lightweight sprint plan for projects in `mode: lightweight` (per project-register).

Eligibility (all must be true):
- Team size ≤ 4 engineers
- No tenant-isolation, auth, session, payment, or PII surface in this sprint's WUs
- Data classification ≤ 2 across all WUs in this sprint
- Sprint length ≤ 2 weeks
- Total committed effort ≤ 10 eng-days

If any of these become false, the sprint MUST upgrade to the standard 12-section
`sprint-plan.template.md` BEFORE engineers begin implementation.

Non-negotiables that still apply (do not strip):
- One sprint per file; rolling-wave precondition (reflection before next sprint)
- WU sizing 0.5–2 man-days per WU
- 8FA-* IDs cited per WU
- Engineer completion-report rules (`completion-report` skill rule #2 WU `verifier_command` + rule #3 stack-mandatory gates)
- Register update on every WU status change

What is dropped vs the standard template: full executive summary, full risk register
recap, demo plan, retrospective scaffolding (still happens, but is not pre-templated here).
-->

# Sprint plan (lightweight) — {Project Name} — S-{NN}

| Field | Value |
|-------|-------|
| Sprint ID | S-{NN} |
| Mode | lightweight |
| Project | {Project Name} (`docs/features/{slug}/`) |
| Status | planned / in_progress / complete / blocked |
| Capacity (eng-days) | <integer, ≤ 10> |
| Starts / ends | YYYY-MM-DD / YYYY-MM-DD |

---

## §1 Sprint goal

<One sentence in plain language. If you need more, the sprint or the goal is too big.>

---

## §1.5 Cross-cutting preflight (R3 — short form)

> Even in lightweight mode the preflight is mandatory. Any **Y** in rows 2 / 3 / 5 / 8 (auth, `agencyId` / `clientId` tenancy, LLM call sites, external integrations / webhooks) immediately disqualifies the sprint from lightweight mode and forces upgrade to the standard template before any WU starts.

| # | Concern | This sprint? | Notes |
|---|---------|--------------|-------|
| 1 | Observability | Y / Defer / N-A | |
| 2 | Auth / session / OAuth | N-A required to stay lightweight | |
| 3 | **Tenant isolation `agencyId` / `clientId`** | N-A required to stay lightweight | |
| 4 | Drizzle migration / backfill | Y / Defer / N-A | |
| 5 | **LLM call sites** (prompt / model / tool / agent change) | N-A required to stay lightweight | |
| 6 | Performance (Drizzle, bundle, LLM latency / token, pool) | Y / Defer / N-A | |
| 7 | Rollback (flag, migration revert, data recovery) | Y / Defer / N-A | |
| 8 | External integrations / webhooks / OAuth | N-A required to stay lightweight | |
| 9 | Documentation fallout | Y / Defer / N-A | |

---

## §2 Work unit manifest

| WU | Title | Owner | Mode | Estimate | Status |
|----|-------|-------|------|----------|--------|
| {PREFIX}-{NN} | <title> | <eng> | lightweight / standard | <hrs / days> | planned |

> Each WU links to a file using either [`work-unit-lightweight.template.md`](../../../prompts/templates/work-unit-lightweight.template.md) (≤ 4h, no SEC surface) or the standard [`unit-of-work.template.md`](../../../prompts/templates/unit-of-work.template.md). A lightweight sprint **may** contain standard WUs; a standard sprint may contain lightweight WUs.

---

## §3 Dependencies & risks (top 3 only)

| # | Dependency / risk | Mitigation |
|---|-------------------|------------|
| 1 | | |
| 2 | | |
| 3 | | |

---

## §4 Quality / Security gates

- [ ] Engineer completion-report mandatory gates (per [`completion-report` skill](../../../contexts/8fa-senior-engineer/skills/completion-report/SKILL.md) rule #2 verifier_command + rule #3 stack-mandatory) run for every WU.
- [ ] Standards-check (`bash .cursor/standards-checks/run.sh --changed`) green per WU once shipped.
- [ ] No security review skipped if **any** WU touches SEC surface (in which case the sprint must upgrade to standard mode first).

---

## §5 Sprint Definition of Done

- [ ] All WUs in §2 are `complete` (not `partial` / `blocked`).
- [ ] Every WU has a completion report with §V evidence.
- [ ] Lightweight-eligibility conditions still hold for every WU; none silently upgraded scope.
- [ ] Sprint reflection ([`reassess-after-sprint-NN.md`](../../../prompts/templates/reassess-after-sprint.template.md) when it exists, otherwise a 5-bullet inline summary in the project register's `sprints[].reflection_file`) is filed before the next sprint is decomposed.
- [ ] Project register `sprints[].work_units[].status` matches reality.
