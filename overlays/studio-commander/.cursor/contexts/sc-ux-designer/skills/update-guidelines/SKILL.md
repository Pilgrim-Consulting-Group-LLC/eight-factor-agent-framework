# Skill: Update Guidelines

> Add / modify / deprecate a token, pattern, or template in `frontend-design-guidelines.json`. Validates schema, bumps version, adds changelog row.

## Activation

- "update guideline X"
- "add a new template"
- "deprecate pattern Y"
- "bump the guidelines"
- "add spacing token"

---

## When to use

- A new pattern emerges that should be standardized (e.g. the Approval Inbox needs a new panel layout).
- A token needs adjustment (e.g. `spacing.intentMap.insideCardPadding` needs to change from `space.4` to `space.5`).
- A pattern is being deprecated and replaced.
- A new page template is being added (use `page-template-review` first to validate it, then call this skill).

---

## Steps

1. **Read** the current `guidelines/studio-commander/frontend-design-guidelines.json`.
2. **Confirm** the change with the user: what is the rule path, what is the old value, what is the new value, and why.
3. **Make the edit.**
4. **Validate** against `guidelines/_schema/frontend-design-guidelines.schema.json`.
5. **Determine semver level:**
   - **Patch** — wording change, new optional field, new example.
   - **Minor** — new pattern / template / token added without breaking existing usage.
   - **Major** — breaking change (removed token, changed rule semantics, changed schema-required field, accessibility rule loosened).
6. **Bump** `meta.version`.
7. **Add** `meta.changelog` row:
   ```json
   {
     "version": "{{new-version}}",
     "date": "{{today}}",
     "author": "sc-ux-designer",
     "summary": "{{one-line description}}",
     "breaking": false,
     "migrationNotes": null
   }
   ```
8. **If major:** confirm Prototype Engineer lead concurrence per governance policy. Note the concurrence in the changelog row's `summary`.
9. **Note** the codegen TODO for the Prototype Engineer: run `npm run design:generate` to regenerate `tokens.ts` and `design-tokens.css`.
10. **Commit.**

---

## Deprecation pattern

When deprecating a token or pattern rather than removing it:

```json
"space.9": {
  "value": 6,
  "px": 96,
  "use": "marketing / landing-page hero regions only",
  "deprecated": true,
  "deprecatedSince": "1.2.0",
  "replacedBy": null
}
```

Deprecated entries remain in the document for two minor versions before removal in a major. The TypeScript codegen emits `@deprecated` JSDoc for deprecated tokens.

---

## See also

- [`../page-template-review/SKILL.md`](../page-template-review/SKILL.md) — validate a new template before adding it
- [`../../CONTEXT.md`](../../CONTEXT.md) — governance policy for major bumps
