# Skill: Unit brief authoring

## Non-negotiables (Hard Rules)

1. **Briefs are for one-off work outside a project package.** If the work is part of a project (i.e. a `docs/features/{slug}/` package exists or should exist), use [`../rolling-wave-decomposition/SKILL.md`](../rolling-wave-decomposition/SKILL.md) instead. Briefs do not bypass the complex-project gate ([`../../../../rules/8fa-complex-project-gate.mdc`](../../../../rules/8fa-complex-project-gate.mdc)).
2. **Plain-language summary is mandatory.** Briefs open with the rendered [`non-technical-summary.snippet.md`](../../templates/non-technical-summary.snippet.md) (six headings, plain language, no jargon), even when the brief itself is short.
3. **In-scope and out-of-scope are explicit.** Both lists are required; "out of scope: nothing" is a valid answer but must be stated.
4. **Proposed 8FA-* IDs are required.** At least one applicable 8FA-* shard (e.g. 8FA-NODE-*, 8FA-ARCH-*, 8FA-TRPC-*, 8FA-DRIZZLE-*, 8FA-FE-*, 8FA-LLM-*, 8FA-INTEGRATIONS-*, 8FA-QS-*, 8FA-SEC-*) must be cited. "Apply best practices" is not a standard.
5. **Acceptance criteria are testable.** Each criterion is observable and verifiable in CI or by manual checklist; subjective adjectives ("clean", "fast") are not acceptance criteria.
6. **Rollback is documented when risk is non-trivial.** If the change touches production behavior, a rollback or feature-flag note is required.
7. **Briefs are linked from the global aggregator** ([`.cursor/registers/PROJECT-REGISTER.md`](../../../../registers/PROJECT-REGISTER.md)) under a "standalone briefs" section so we always know what one-off work is in flight.

## Outputs

Per unit:

- problem statement
- acceptance criteria
- files / paths in scope
- out-of-scope paths
- proposed 8FA-* IDs
- verification expectations
- rollback / feature-flag note when risk is non-trivial

## Template

Use [`../../BRIEF-TEMPLATE.md`](../../BRIEF-TEMPLATE.md) for normal work and [`../../../../prompts/templates/implementation-unit.template.md`](../../../../prompts/templates/implementation-unit.template.md) when a fuller execution unit is needed.

## 8figure hints

- `src/server/` work usually starts with **8FA-NODE-01**, **8FA-NODE-02**, **8FA-ARCH-01**, and at least one of **8FA-TRPC-01** (if a tRPC procedure changes) / **8FA-DRIZZLE-01** (if Drizzle queries change), plus relevant **8FA-SEC-*** / **8FA-QS-*** companions
- `src/client/` work usually starts with **8FA-FE-01**, **8FA-FE-02**, **8FA-FE-03**, **8FA-FE-04**, and **8FA-QS-03** when the change is user-facing
- LLM call sites pull in **8FA-LLM-01**
- External integrations / OAuth / webhooks pull in **8FA-INTEGRATIONS-01**
- Auth, new routes, tenancy (`agencyId` / `clientId`), PII, or new dependencies should pull in **8FA-SEC-*** companions, not only **8FA-SEC-01**
