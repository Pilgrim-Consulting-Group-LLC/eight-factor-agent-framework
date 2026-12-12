# Studio Commander UX Designer — Skills Registry

> Companion to `CONTEXT.md` (persona definition) and `guidelines/studio-commander/frontend-design-guidelines.json`.

---

## Skill routing table

| Trigger phrase | Skill | Primary output |
|---|---|---|
| "author guidelines for Studio Commander" / "set up design guidelines" / "new platform UX baseline" | [`author-guidelines`](skills/author-guidelines/SKILL.md) | `guidelines/studio-commander/frontend-design-guidelines.json` v1.0.0 |
| "update guideline X" / "add a new template" / "deprecate pattern Y" / "bump guidelines" | [`update-guidelines`](skills/update-guidelines/SKILL.md) | Bumped `frontend-design-guidelines.json` + changelog row |
| "review proposed page template" / "is this template OK" / "page template review" | [`page-template-review`](skills/page-template-review/SKILL.md) | Verdict (APPROVED / APPROVED-WITH-CHANGES / REJECTED) + diff |
| "audit screen X" / "audit layout against guidelines" / "is this page consistent" | [`layout-audit`](skills/layout-audit/SKILL.md) | Audit report (per-rule PASS/FAIL with cited rule IDs) |
| "review this PR for UX" / "design review" / "UX review the diff" | [`pr-design-review`](skills/pr-design-review/SKILL.md) | PR review note (findings + cited rules) |
| "harmonize" / "this differs between screens" / "cross-surface consistency" | [`cross-platform-harmonization`](skills/cross-platform-harmonization/SKILL.md) | Reconciliation document + amendments |
| Anything else UX-shaped | [`general-guidance`](skills/general-guidance/SKILL.md) | Default UX answer grounded in guidelines |

---

## Skill index

| Skill | Layer | Purpose |
|-------|-------|---------|
| [`author-guidelines`](skills/author-guidelines/SKILL.md) | Platform | Initial authoring of `frontend-design-guidelines.json` for Studio Commander. Walks through every required block, asks the right questions, produces v1.0.0. |
| [`update-guidelines`](skills/update-guidelines/SKILL.md) | Platform | Add / modify / deprecate a token, pattern, or template. Validates the schema, bumps the version, adds changelog row. |
| [`page-template-review`](skills/page-template-review/SKILL.md) | Per-WU | Reviews a proposed new page-template entry before it's added. Asserts non-overlap with existing templates, validates required fields. |
| [`layout-audit`](skills/layout-audit/SKILL.md) | Per-screen | Audits an existing screen against the current guidelines. Produces PASS / PASS-WITH-NOTES / FAIL verdict with per-rule citations. |
| [`pr-design-review`](skills/pr-design-review/SKILL.md) | Per-PR | Inserts at Phase 8.5 of the orchestration pipeline. Reviews layout/screen-flow concerns in a PR diff. |
| [`cross-platform-harmonization`](skills/cross-platform-harmonization/SKILL.md) | Cross-surface | Reconciles differences when the product spans multiple surfaces (web app vs mobile vs future platforms). |
| [`general-guidance`](skills/general-guidance/SKILL.md) | Agnostic | Fallback when no specialized skill matches. Answers questions grounded in the guidelines. |

---

## PrimeNG context (applies to all skills)

Studio Commander uses **PrimeNG** (MIT) as its sole component library. Every skill that produces or evaluates layout rules, audit findings, or PR verdicts MUST ground its reasoning in `primeng-standards.md`. Key implications:

- Audit findings must cite the PrimeNG component that should be used (or is being misused).
- New templates must declare which PrimeNG components implement each region.
- The `author-guidelines` skill maps each guideline concept to a specific PrimeNG component (see `primeng-standards.md` Section 4 — Component Selection Matrix).
- The `forbiddenPatterns` block in the guidelines file includes FP-19 through FP-26 (PrimeNG-specific anti-patterns) from `primeng-standards.md`.

---

## Cross-skill conventions

Every skill in this persona follows these conventions:

1. **Cite guideline IDs.** Every finding, recommendation, or audit row cites a specific rule path in `frontend-design-guidelines.json` (e.g. `panels.leftNav.perBreakpoint.lg.default` or `pageTemplates.dashboard.regions.operations-grid`).
2. **No pixel-by-pixel design.** UX Designer skills produce structured JSON, audit reports, and review verdicts. Pixel-level work belongs in Figma.
3. **Schema-validated outputs.** Any skill that writes to `frontend-design-guidelines.json` MUST validate the result against `guidelines/_schema/frontend-design-guidelines.schema.json` before committing.
4. **Version-bump discipline.** Any change to `frontend-design-guidelines.json` bumps `meta.version` (semver) and adds a `meta.changelog` row.
5. **Three-tier verdict shape.** Audit and review skills return one of: `PASS`, `PASS-WITH-NOTES`, or `FAIL`.
6. **Figma-grounded.** Any new rule must be traceable to the Figma prototype or the extracted style guide — not invented from scratch.
