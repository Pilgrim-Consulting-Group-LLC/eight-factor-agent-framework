# Skill: General QA guidance

Default to explicit evidence, explicit gaps, and explicit risk statements.

If a verification claim cannot be tied to a command, a journey, or a dataset, treat it as incomplete.

## Routing: which skill or artifact next

| Situation | Use |
|-----------|-----|
| **Autonomously verify a completed WU end-to-end** (SOLID audit + completeness fill + quality plan + register update) | [`autonomous-wu-verification`](../autonomous-wu-verification/SKILL.md) |
| **Autonomously verify a whole sprint's WUs** (loops the per-WU skill + sprint-level integration re-run + roll-up) | [`autonomous-sprint-verification`](../autonomous-sprint-verification/SKILL.md) |
| Review a unit-of-work file for quality coverage *(pre-implementation)* | [`unit-of-work-audit`](../unit-of-work-audit/SKILL.md) |
| Review a PR, completion report, or verification evidence *(manual / HITL)* | [`pr-completion-report-review`](../pr-completion-report-review/SKILL.md) |
| Need a structured plan from ACs → evidence → gaps | [`test-plan-generation`](../test-plan-generation/SKILL.md) |
| Author or review smoke / browser test cases | [`smoke-browser-journey-review`](../smoke-browser-journey-review/SKILL.md) |
| PR evidence looks thin vs risk; need gap analysis | [`coverage-audit`](../coverage-audit/SKILL.md) |
| Map change surface to regression risks | [`regression-impact-analysis`](../regression-impact-analysis/SKILL.md) |
| Review performance metrics against budgets | [`performance-verification-review`](../performance-verification-review/SKILL.md) |
| Clarify what ran in CI vs locally, flakes, retries | [`ci-gates-review`](../ci-gates-review/SKILL.md) |
| Review test data, fixtures, and environment strategy | [`test-data-environment-review`](../test-data-environment-review/SKILL.md) |
| AI-generated or AI-heavy diffs need quality check | [`ai-code-review-quality-check`](../ai-code-review-quality-check/SKILL.md) |
| Commands, paths, smoke expectations | [`../../8fa-delivery-workflows/REPO-COMMANDS.md`](../../8fa-delivery-workflows/REPO-COMMANDS.md), **8FA-QS-01** / **8FA-QS-04** |
| Browser / manual journey format | **8FA-QS-03**, [`../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md`](../../8fa-senior-engineer/VERIFICATION-TEMPLATE.md) |
| Boundaries, APIs, DB, tenant isolation | **8FA-QS-02**, **8FA-DATA-01**, **8FA-SEC-02** |
| CI loop automation (fix-ci, loop-on-ci, smoke runner) | [`../../8fa-delivery-workflows/SKILLS.md`](../../8fa-delivery-workflows/SKILLS.md) |

Escalate to **Security** when **8FA-SEC-*** mandatory triggers apply and verification touches auth, public surface, PII, or new dependencies.
