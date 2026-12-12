# Engineer — Skills registry (8figure)

**Delivery workflows:** see [`../8fa-delivery-workflows/SKILLS.md`](../8fa-delivery-workflows/SKILLS.md) for CI/PR/ship mechanics.

| Skill | Directory | When |
|-------|-----------|------|
| Read task brief | `skills/read-task-brief` | Start of every unit |
| Implement unit | `skills/implement-unit` | Core delivery |
| Write tests | `skills/write-tests` | Add or update checks for behavior changes |
| Completion report | `skills/completion-report` | Close the unit and hand off to QA/Security |
| General guidance | `skills/general-guidance` | Fallback implementation routing |

## Handoff skills

Generate copy-paste prompts to request reviews from other personas.

| Skill | Directory | When |
|-------|-----------|------|
| Request QA review (unit) | `skills/request-qa-review-unit` | Hand off a single completed unit for QA audit |
| Request QA review (all units) | `skills/request-qa-review-all-units` | Request QA audit across all completed units in a project |
| Request Security review (unit) | `skills/request-security-review-unit` | Hand off a single completed unit for security audit |
| Request standards review | `skills/request-standards-review` | Ask Architect to validate 8FA-* standards selection for a unit |
| Request solution review | `skills/request-architect-solution-review` | Ask Architect to review the implemented solution for boundary and design conformance |

## Product / domain skills

| Skill | Path | When |
|-------|------|------|
| PageSpeed report generator | [`../../skills/pagespeed-report-generator/SKILL.md`](../../skills/pagespeed-report-generator/SKILL.md) | PSI/Lighthouse JSON → layered report |
| **Descriptor-driven screen generation** | [`skills/descriptor-driven-screens/SKILL.md`](skills/descriptor-driven-screens/SKILL.md) | Author entity + screen JSON descriptors, run `npm run generate:screens`, verify TypeScript, and smoke-test the Angular dev server for any new entity list/detail screen |

Optional traceability: [`WORK-UNIT.md`](WORK-UNIT.md). Small vertical slices: [`../../../docs/framework/FAST-PATH-full-stack.md`](../../../docs/framework/FAST-PATH-full-stack.md).
