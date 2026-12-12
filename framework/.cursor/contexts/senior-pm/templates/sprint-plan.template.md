<!--
Layer: Agnostic
Purpose: Per-sprint contract authored by the PM (with Architect input on decomposition seams)
once a prior sprint reflection has been filed (or for Sprint 01, immediately after Phase 8 of
project inception). Lives at `docs/features/{slug}/sprints/sprint-NN-{slug}.md`.

HARD RULES (non-negotiable):
1. One sprint plan per sprint. Sprint IDs are zero-padded: S-01, S-02, …
2. The sprint goal is ONE sentence in plain language. If you need more sentences, the goal is too big.
3. Work units in this sprint MUST each be sized 0.5 to 2 man-days. Anything larger is split.
4. The WU manifest table lives in §6 of THIS file AND in `sprints[].work_units[]` of the project register.
5. The Sprint DoD is enumerated and observable. "Done" is not an opinion.
6. The sprint plan opens with the rendered non-technical executive summary from `non-technical-summary.snippet.md`.
7. Reflection (`reassess-after-sprint-NN.md`) MUST be filed before the next sprint can be decomposed
   (rolling-wave precondition; enforced by `skills/rolling-wave-decomposition/SKILL.md`).
-->

# Sprint plan — {Project Name} — S-{NN} — {sprint slug}

| Field | Value |
|-------|-------|
| **Sprint ID** | S-{NN} |
| **Project** | {Project Name} (`docs/features/{slug}/`) |
| **Parent milestone** | M{X.Y} from `project-plan.md` |
| **Status** | planned / in_progress / qa_review / security_review / complete / blocked / deferred |
| **Capacity (eng-days)** | <integer> |
| **Starts / ends** | YYYY-MM-DD / YYYY-MM-DD |
| **Owner** | PM |

---

{{INCLUDE: ./non-technical-summary.snippet.md}}

<!--
Replace the include directive above with the rendered six-paragraph executive summary.
Heading must be `## Executive summary (non-technical)`.
-->

---

## §1 Plain-language brief

<2–4 sentences for an executive sponsor or non-technical stakeholder: what gets shipped this sprint, why now, who benefits, what they will be able to see or do at sprint end.>

---

## §2 Sprint goal

**Goal (one sentence, plain language):** <e.g. "Customers can save and reload a custom dashboard layout.">

A successful sprint demo would show: <one sentence describing the demoable outcome.>

---

## §2.5 Cross-cutting concerns preflight (R3 — deep-research feedback) — 8figure-tuned

> Filled at sprint open per [`../skills/rolling-wave-decomposition/SKILL.md`](../skills/rolling-wave-decomposition/SKILL.md) Step 1.5. Each row is **Y** (in this sprint), **Defer S-NN** (logged as `decisions[]` in the project register with `tags: ["cross-cutting"]`), or **N-A** with a one-line reason.

| # | Concern | 8figure detail | Probable 8FA-* | This sprint? | Notes / WU IDs |
|---|---------|----------------|---------------|--------------|----------------|
| 1 | Observability | logs / metrics / Sentry / structured errors / correlation ID | 8FA-NODE-03, 8FA-OBS-01, 8FA-FE-03 | Y / Defer S-NN / N-A | |
| 2 | Auth / session | session, CSRF, admin routes, OAuth callbacks | 8FA-SEC-01, 8FA-SEC-03, 8FA-SEC-10 | Y / Defer S-NN / N-A | |
| 3 | **Tenant isolation `agencyId` / `clientId` filtering** | every tenant-scoped Drizzle query, tRPC procedure, agent/cron, LLM context | 8FA-SEC-02, 8FA-DRIZZLE-01, 8FA-LLM-01 | Y / Defer S-NN / N-A | |
| 4 | Data migration / backfill | Drizzle DDL, data move, backfill, expand-contract | 8FA-DATA-02, 8FA-DATA-04, 8FA-DRIZZLE-01, 8FA-DEPLOY-01 | Y / Defer S-NN / N-A | |
| 5 | **LLM call sites** | new prompt / model swap / new tool / new agent | 8FA-LLM-01 | Y / Defer S-NN / N-A | |
| 6 | Performance risk | bundle, Drizzle query, missing index, LLM latency/token, pool saturation | 8FA-FE-05, 8FA-DATA-04, 8FA-DATA-07, 8FA-NODE-06, 8FA-LLM-01, 8FA-QS-07 | Y / Defer S-NN / N-A | |
| 7 | Rollback | feature flag / Drizzle migration revert / data recovery | 8FA-DEPLOY-01, 8FA-DATA-08 | Y / Defer S-NN / N-A | |
| 8 | External integrations / webhooks | third-party APIs, OAuth, webhooks (auto-forces `mode: standard`) | 8FA-INTEGRATIONS-01, 8FA-SEC family | Y / Defer S-NN / N-A | |
| 9 | Documentation fallout | PR-CHECKLIST, RELEASE-ROLLBACK, walkthrough | — | Y / Defer S-NN / N-A | |

---

## §3 In scope / out of scope

| In scope (paths or behaviors) | Out of scope |
|-------------------------------|--------------|
| `src/client/features/dashboard/*` | Mobile app |
| `src/server/dashboards/router.ts`, `services/`, `repos/` | Marketing site |
| `src/server/db/schema/dashboards.ts` (Drizzle) | Admin tools |
| Customer-facing UX | |

---

## §4 Work unit manifest (full detail — this sprint only)

> Rolling-wave: future sprints stay one-line goals in the project register `sprints[].goal` until reflection closes this sprint.

| WU ID | Title | Effort (days) | Owner | Depends on | Status |
|-------|-------|---------------|-------|-----------|--------|
| {PREFIX}-NN | <title> | 0.5 / 1 / 1.5 / 2 | Engineer | — | pending |
| {PREFIX}-NN | <title> | … | Engineer | {PREFIX}-NN | pending |

**Total committed effort:** <sum> eng-days
**Capacity:** <see header> eng-days
**Buffer:** <capacity − committed> eng-days

WU files live under `docs/features/{slug}/units-of-work/`. Each WU file follows [`../../../prompts/templates/unit-of-work.template.md`](../../../prompts/templates/unit-of-work.template.md) and MUST have §13 AI Implementation Notes populated when an AI agent is the engineer.

---

## §5 Dependency graph

```mermaid
graph LR
  WU1[{PREFIX}-NN]
  WU2[{PREFIX}-NN]
  WU3[{PREFIX}-NN]
  WU1 --> WU2
  WU1 --> WU3
```

ASCII fallback:

```
{PREFIX}-NN ──┬─▶ {PREFIX}-NN
              └─▶ {PREFIX}-NN
```

---

## §6 Capacity and assignment

| Owner | Capacity (days) | Committed (days) | Notes |
|-------|-----------------|------------------|-------|
| Engineer A | … | … | |
| Engineer B | … | … | |
| Architect | <review days> | … | Validate, decomposition tweaks |
| QA | <review days> | … | Test plan, audit |
| Security | <review days, if included> | … | Audit |

---

## §7 Gates and reviews

| Gate | Owner | When | Evidence |
|------|-------|------|----------|
| 8FA-* selection confirmed | Architect | Before WU implementation | Updated coding standards matrix per WU |
| Security triage | Architect → Security | Before WU implementation | Verdict in `units-of-work/ARCHITECT-REVIEW-SUMMARY.md` |
| QA test plan | QA | Mid-sprint | Updated `quality-plan.md`; per-WU quality matrix |
| QA verification | QA | End of WU | `VERIFICATION-TEMPLATE.md` evidence |
| Security review | Security | End of sprint (if included) | Updated `units-of-work/SECURITY-AUDIT-SUMMARY.md` |
| PR description | Engineer | Per WU | Per `docs/framework/PR-CHECKLIST.md` |

---

## §8 Demo (end of sprint)

**Audience:** <PM, Product, Customer Success, sponsor>
**Demo script (3–5 steps):**

1. <step>
2. <step>
3. <step>

**Demo data prerequisites:** <fixtures, accounts, agencyId / clientId>

---

## §9 Sprint Definition of Done

The sprint is **DONE** when ALL of these are true:

- [ ] All WUs in §4 are status `complete` or explicitly `deferred` with rationale.
- [ ] Each completed WU has its quality matrix populated with evidence.
- [ ] Each completed WU has a completion report.
- [ ] PR(s) merged or staged per `docs/framework/PR-CHECKLIST.md`.
- [ ] QA audit summary updated for the WUs in this sprint.
- [ ] Security audit summary updated (if included) for the WUs in this sprint.
- [ ] Demo executed (or explicitly waived in the closeout note).
- [ ] Sprint reflection filed: `docs/features/{slug}/sprints/reassess-after-sprint-{NN}.md` per [`../skills/sprint-reflection/SKILL.md`](../skills/sprint-reflection/SKILL.md).
- [ ] Project register updated: sprint status → `complete`, WU statuses synced, `next_action` advanced, `register_version` bumped.

---

## §10 Closeout note (filled at sprint end)

| Item | Value |
|------|-------|
| **Goal achieved?** | yes / partial / no |
| **WUs completed** | <count> of <total> |
| **WUs deferred** | <list of WU IDs and rationale> |
| **Carry-over to next sprint** | <list> |
| **Demo done?** | yes / no — <reason if no> |
| **Reflection file** | `reassess-after-sprint-{NN}.md` |
| **Amendments filed?** | yes / no — <link to AMD-NNN> |
| **Register version after closeout** | {N} |

---

## §11 References

- Project background: `../project-background.md`
- Project plan: `../project-plan.md`
- Quality plan: `../quality-plan.md`
- Security plan (if included): `../security-plan.md`
- Risk plan: `../risk-management-plan.md`
- Project register: `../project-register.{md,json}`
- Units of work: `../units-of-work/`
- Prior sprint reflection (if any): `./reassess-after-sprint-{NN-1}.md`
