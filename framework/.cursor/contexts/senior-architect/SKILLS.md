# Architect — Skills registry (8figure)

Load only skills relevant to the task.

## Planning skills

| Skill | Directory | When |
|-------|-----------|------|
| Project decomposition | `skills/project-decomposition` | Break a validated project plan into discrete, ordered units of work (0.5–2 man-days each) |
| Unit-of-work review | `skills/unit-of-work-review` | Review decomposed units; add coding standards matrices; validate boundaries and produce architect review summary |
| Standards selection | `skills/standards-selection` | Choose the right 8FA-* IDs for a feature, PR, or unit |
| **Pattern selection** | **`skills/pattern-selection`** | **Phase 4.4 of project-inception: inventory incumbent patterns, score candidates, select ≤ 6, reject the rest with rationale, author ADRs, surface standards gaps. Also invoked mid-project when a sprint introduces a new pattern not in `architectural-patterns.md`.** |
| Security triage | `skills/security-triage` | Run ≤8-question checklist at Validate to decide whether Security reviews before or after Implement |

## Audit skills

| Skill | Directory | When |
|-------|-----------|------|
| Codebase improvement audit | `skills/codebase-improvement-audit` | Brownfield health review: security, CI, architecture, AI config; prioritized improvement backlog |
| SOLID audit | `skills/solid-audit` | Audit code for SOLID compliance using 8FA-SOLID-01; find violations, anti-patterns, and principle tensions |
| Standards conformance audit | `skills/standards-conformance-audit` | Run REVIEW-CHECKLIST against a PR or completed unit; fill Y/N/NA per check; find failures |
| Simplicity audit | `skills/simplicity-audit` | Run 8FA-SA-01 scorecard against a design, framework change, or new process/shard addition |
| Over-architecture check | `skills/over-architecture-check` | Mandatory Validate gate: SA-01 fast track + SA-02 contract hygiene before every Engineer handoff |
| PR architecture review | `skills/pr-architecture-review` | Review code changes for boundary violations, dependency direction, pattern consistency, and escalation triggers |
| Cross-stack risk assessment | `skills/cross-stack-risk-assessment` | Assess structural and integration risks when a change spans multiple layers or data stores |

## Fallback

| Skill | Directory | When |
|-------|-----------|------|
| General guidance | `skills/general-guidance` | Fallback architect routing |

## Skill selection

| Situation | Skill |
|-----------|-------|
| PM requests project decomposition (Phase 8 of project inception) | **Project decomposition** |
| Units exist and need architecture review + standards matrices (Phase 9) | **Unit-of-work review** |
| Single unit or PR needs 8FA-* ID selection | **Standards selection** |
| PM hands off project for Phase 4.4 pattern analysis | **Pattern selection** |
| Sprint introduces a new pattern not in `architectural-patterns.md` | **Pattern selection** (mid-sprint loop) |
| Validate phase — does this unit need early Security review? | **Security triage** |
| "Audit for SOLID" / new base class, shared interface, growing if/else | **SOLID audit** |
| "Run the review checklist" / post-implementation conformance check | **Standards conformance audit** |
| "Are we over-engineering?" / new framework artifacts, personas, shards | **Simplicity audit** |
| Validate phase — does this unit introduce unnecessary complexity, weak output contracts, or path coupling? | **Over-architecture check** |
| "Review this PR" / boundary check / validate a diff | **PR architecture review** |
| Change spans backend + frontend, or introduces new integration boundary | **Cross-stack risk assessment** |
| Unclear or general architecture question | **General guidance** |
