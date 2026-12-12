# Skill: PR Design Review

> Inserts at Phase 8.5 of the implementation pipeline. Reviews layout and screen-flow concerns in a PR diff. Returns a structured review note.

## Activation

- "review this PR for UX"
- "design review"
- "UX review the diff"
- "Phase 8.5 review"

---

## Inputs

| Input | Required |
|---|---|
| PR URL, branch name, or diff content | Yes |
| WU file (`design.template_used` + `design.guidelines_version`) | Recommended — inferred if absent |

---

## Steps

1. **Read** the WU's `design.template_used` and `design.guidelines_version`. If absent, infer from the diff.

2. **Identify page-level layout files** in the diff:
   - `prototype/src/app/features/*/pages/**`
   - `prototype/src/app/app.routes.ts` (new routes = new screens)
   - Layout components (shell, grid containers, panel wrappers)
   - SCSS files touching layout (grid, spacing, surface)

3. **For each touched page**, run `layout-audit` (mentally or by pointing to the file). Record findings using the same format.

4. **Stale guidelines check.** Is `design.guidelines_version` in the WU older than the current `meta.version`? If yes, flag as `STALE-GUIDELINES-REFERENCE` — the WU should be updated to cite the current version.

5. **New-template-without-review check.** Are any new templates / panels / patterns being introduced inline (not present in `guidelines/studio-commander/frontend-design-guidelines.json` and not through `page-template-review`)? This is a **FAIL** — process violation.

6. **Token discipline.** Are there raw hex values, raw px values, or raw font-size values in the diff's SCSS? Flag as a FAIL (matches the Prototype Engineer's `npm run lint:security` gate).

7. **Produce the PR review note.** One comment with:
   - Overall verdict (PASS / PASS-WITH-NOTES / FAIL)
   - Per-finding table (rule path, severity, description, fix)
   - Explicit list of blocking items if FAIL

---

## Output format

```markdown
## UX Design Review

**Guidelines version checked:** {{meta.version}}
**Template(s) in scope:** {{list}}
**Overall verdict:** PASS | PASS-WITH-NOTES | FAIL

### Findings

| Severity | Rule path | File | Finding | Fix |
|----------|-----------|------|---------|-----|
| Blocking | pageTemplates.dashboard.primaryAction.position | dashboard-page.component.html | Primary action is in `body`, not `header.right` as the dashboard template requires. | Move CTA button to the page header region. |
| Advisory | spacing.intentMap.insideCardPadding | win-card.component.scss | Card uses `var(--space-4)` (16px); guidelines require `space.5` (24px) for card inner padding. | Update to `var(--space-5)`. |

### Blocking items (must fix before merge)
1. Primary action position — see finding above.

### Non-blocking notes
1. Card inner padding advisory — suggest fixing in a follow-up.

### Stale guidelines check
{{Guidelines version in WU matches current version — no action needed.}}

### New-template check
{{No undeclared templates introduced — PASS.}}
```

---

## See also

- [`../layout-audit/SKILL.md`](../layout-audit/SKILL.md) — the underlying audit logic
- [`../update-guidelines/SKILL.md`](../update-guidelines/SKILL.md) — update the guidelines if new patterns should be formalized
