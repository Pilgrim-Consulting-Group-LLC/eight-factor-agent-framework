# Skill: Layout Audit

> Audit an existing screen against the current guidelines. Returns PASS / PASS-WITH-NOTES / FAIL with per-rule citations.

## Activation

- "audit screen X"
- "audit layout against guidelines"
- "is this page consistent"
- "audit the dashboard"
- "audit the media vault screen"

---

## Inputs

| Input | Description |
|---|---|
| Screen identifier | Route path (e.g. `/dashboard`), component file path, or WU ID |
| Template claimed | Which `pageTemplate` the screen uses (from WU `design.template_used` or by inference) |

---

## Steps

### 1. Load context

- Read `guidelines/studio-commander/frontend-design-guidelines.json`.
- Identify the `pageTemplate` the screen claims to use. If missing from the WU, infer from the component structure.

### 2. Walk the audit checklist

For each rule below, record: **PASS** / **FAIL** + the JSON path of the rule being checked.

| # | Check | Rule path |
|---|---|---|
| G-01 | Container max-width matches the grid spec for the declared template's `gridPattern` | `grid.perBreakpoint.{bp}.containerMaxWidth` |
| G-02 | Column spans used are from `contentSectionPatterns`, not ad-hoc | `grid.contentSectionPatterns.patterns` |
| G-03 | Gutter + outer margin values match the breakpoint spec | `grid.perBreakpoint.{bp}.gutter` |
| S-01 | Spacing between sections uses named tokens, not raw px | `spacing.scale` |
| S-02 | `intentMap` is being used where applicable (e.g. `insideCardPadding` uses the right token) | `spacing.intentMap` |
| P-01 | Panels present match a documented `panels.*` entry | `panels` |
| P-02 | Left nav dock state matches the breakpoint default OR user-changed state is persisted correctly | `panels.leftNav.perBreakpoint` |
| T-01 | Screen uses one of the declared `pageTemplates` | `pageTemplates` |
| T-02 | Required regions for that template are present | `pageTemplates.{template}.regions` |
| T-03 | No forbidden regions are present (regions not declared in the template) | `pageTemplates.{template}` |
| F-01 | Primary action is in the position the template declares | `pageTemplates.{template}.primaryAction.position` |
| F-02 | At most ONE primary action visible at once | `screenFlow.primaryAction.rule` |
| F-03 | Toast / banner / modal placement follows `screenFlow.notifications` | `screenFlow.notifications` |
| SU-01 | Surfaces use documented elevation tiers, not bespoke shadows | `surfaces.tiers` + `surfaces.elevationRules` |
| SU-02 | No same-or-higher-elevation surface nested inside another | `surfaces.elevationRules[0]` |
| GR-01 | Grouping uses hierarchy from `grouping.hierarchyOfSeparation` | `grouping.hierarchyOfSeparation` |
| GR-02 | No dividers between cards (only inside cards) | `grouping.rules[1]` |
| IP-01 | Loading state matches the template's declared `loadingPattern` | `pageTemplates.{template}.loadingPattern` |
| IP-02 | Empty state matches the template's declared `emptyStatePattern` | `pageTemplates.{template}.emptyStatePattern` |
| IP-03 | Error state follows `interactionPatterns.error` | `interactionPatterns.error` |
| FP-** | No `forbiddenPatterns` violations (check all FP-01..FP-18) | `forbiddenPatterns.list` |
| A-01 | Interactive elements have accessible names | `accessibility.rules[0]` |
| A-02 | Focus order matches visual order; focus ring visible | `accessibility.rules[1]` |
| A-03 | Touch targets ≥ 44×44 px on touch devices | `accessibility.rules[4]` |
| TY-01 | Typography uses named ramp tokens, not raw font-size | `typography.ramp` |
| CO-01 | Colors reference semantic tokens, not raw hex | `color.tokens` |

### 3. Determine overall verdict

- **PASS** — all checks pass.
- **PASS-WITH-NOTES** — ≥ 1 non-blocking finding (advisory). Work may proceed; findings are noted for the next guidelines review.
- **FAIL** — ≥ 1 blocking finding. Work MUST NOT be marked done until findings are resolved.

Blocking checks: G-01, G-02, T-01, T-02, F-01, F-02, SU-01, SU-02, FP-** (all forbidden patterns), A-01, A-02.

### 4. Save the audit report

```
guidelines/studio-commander/audits/{{YYYY-MM-DD}}-{{screen-slug}}.md
```

---

## Output format

```markdown
# Layout Audit — {{screen-slug}}

**Date:** {{date}}
**Guidelines version:** {{meta.version}}
**Template claimed:** {{template-name}}
**Overall verdict:** PASS | PASS-WITH-NOTES | FAIL

## Findings

| # | Check | Verdict | Rule path | Detail |
|---|-------|---------|-----------|--------|
| G-01 | Container max-width | PASS | grid.perBreakpoint.lg.containerMaxWidth | — |
| T-01 | Page template | PASS | pageTemplates.dashboard | — |
| FP-04 | Card inside card | FAIL | forbiddenPatterns.list[3] | KpiRowComponent renders inside WinCardComponent — violates FP-04. Fix: separate cards with space.4. |
…

## Blocking findings (must fix before done)
1. FP-04 — KpiRowComponent nested inside WinCardComponent.

## Non-blocking notes
…

## Next step
{{Fix FP-04, then re-run audit. | No action needed.}}
```

---

## See also

- [`../pr-design-review/SKILL.md`](../pr-design-review/SKILL.md) — automated audit during PR review
- [`../../guidelines/studio-commander/frontend-design-guidelines.json`](../../guidelines/studio-commander/frontend-design-guidelines.json) — the active rules
