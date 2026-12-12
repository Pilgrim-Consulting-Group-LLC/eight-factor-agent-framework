# Skill: Page Template Review

> Review a proposed new page-template entry before it's added to the guidelines catalog. Returns APPROVED / APPROVED-WITH-CHANGES / REJECTED.

## Activation

- "review proposed page template"
- "is this template OK"
- "page template review for {{name}}"
- "should I add a new template for X"

---

## Inputs required

| Input | Description |
|---|---|
| Template name | Kebab-case (e.g. `approval-inbox`) |
| Description | ≥ 20 characters describing the template's purpose |
| Required regions | List of regions that must be present |
| Optional regions | List of regions that may be present |
| Primary-action position | Where the primary CTA lives |
| Grid pattern | Which `contentSectionPatterns` entry it uses |
| Example | Route or component path of the first screen that will use it |
| WU reference | The work unit that prompted this template |

---

## Steps

1. **Compare against existing templates.** List the existing templates in `pageTemplates`. Reject if > 70% structural overlap with an existing template — the proposer should extend the existing template instead (add optional regions, not a new template).

2. **Verify all required schema fields are present:** `description` (≥ 20 chars), `regions` (each with `required` + `contains`), at least one `example`.

3. **Verify no conflicts with `forbiddenPatterns`.** Walk each FP-* entry and confirm the proposed template doesn't mandate a forbidden pattern.

4. **Verify screen-flow rule compatibility.** Does the `primaryAction.position` match the platform's `screenFlow.primaryAction.positions` options? Does the template's notification behavior align with `screenFlow.notifications`?

5. **Verify the grid pattern exists.** The `gridPattern` value MUST reference a pattern in `grid.contentSectionPatterns.patterns`. If it doesn't exist, either propose a new pattern via `update-guidelines` first, or return APPROVED-WITH-CHANGES requiring the pattern to be added.

6. **Verdict:**
   - **APPROVED** — template is clean, add via `update-guidelines` (minor bump).
   - **APPROVED-WITH-CHANGES** — template is valid but needs specific amendments before adding. List them.
   - **REJECTED** — template is not needed (extend an existing one) or violates a forbidden pattern. Explain why and propose the alternative.

7. **If APPROVED or APPROVED-WITH-CHANGES:** add the template to `pageTemplates` via `update-guidelines`.

---

## Output format

```
## Page Template Review: {{template-name}}

**Verdict:** APPROVED | APPROVED-WITH-CHANGES | REJECTED

### Overlap check
- Existing templates reviewed: {{list}}
- Overlap with nearest: {{template-name}} — {{overlap %}} — {{verdict}}

### Schema validation
- [ ] description ≥ 20 chars
- [ ] required regions declared
- [ ] at least one example
- [ ] gridPattern exists in contentSectionPatterns

### Forbidden-pattern check
- FP-01..FP-18: PASS | FAIL ({{which FP, why}}

### Screen-flow compatibility
- primaryAction.position: {{value}} — {{PASS/FAIL}}

### Findings (if any)
{{numbered list of findings for APPROVED-WITH-CHANGES or REJECTED}}

### Next step
{{Add to guidelines via update-guidelines / Amend proposal as follows / Extend {{existing-template}} instead}}
```

---

## See also

- [`../update-guidelines/SKILL.md`](../update-guidelines/SKILL.md) — add the template once approved
- [`../../CONTEXT.md`](../../CONTEXT.md) — "done" criteria for the guidelines file
