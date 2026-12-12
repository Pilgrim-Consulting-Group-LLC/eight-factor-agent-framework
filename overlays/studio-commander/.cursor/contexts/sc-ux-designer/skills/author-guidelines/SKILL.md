# Skill: Author Guidelines

> Initial authoring of `frontend-design-guidelines.json` for Studio Commander. Walks through every required block and produces v1.0.0.

## Activation

- "author guidelines for Studio Commander"
- "set up design guidelines"
- "create the UX baseline"

---

## Non-negotiables

1. Every output is validated against `guidelines/_schema/frontend-design-guidelines.schema.json` before committing.
2. Every rule is traceable to the Figma prototype or the style guide — no invented rules.
3. `meta.version` starts at `1.0.0`.
4. Generated derived artifacts (tokens.ts, design-tokens.css) are noted as TODO for the Prototype Engineer to run after authoring.

---

## Reference inputs

| Input | Source |
|---|---|
| **Style guide** (read first — primary source) | `.cursor/contexts/sc-ux-designer/style-guide.md` |
| Figma prototype | `https://www.figma.com/proto/90AJxKLTSA5LxttLHqzs59/New-Day?node-id=1-2` |
| Component hierarchy | `docs/prototype-agent/component-hierarchy.md` |
| Existing design tokens | `prototype/src/styles/_tokens.scss` |
| Sample guidelines | `guidelines/_examples/frontend-design-guidelines.sample.json` |

---

## Steps

### 1. Establish the meta block

```json
{
  "meta": {
    "platform": "studio-commander",
    "displayName": "Studio Commander",
    "version": "1.0.0",
    "owner": "sc-ux-designer",
    "stack": "angular",
    "lastReviewed": "{{today}}",
    "accessibilityFloor": { "wcag": "AA", "companionStandard": "8FA-NG-10" },
    "companionStandards": ["8FA-NG-01", "8FA-NG-03", "8FA-NG-08", "8FA-NG-10", "8FA-NG-12"]
  }
}
```

### 2. Define breakpoints

Based on the style guide's breakpoint declarations. Studio Commander is primarily a desktop app with tablet support:
- `xs` (0–479px), `sm` (480–767px), `md` (768–1023px), `lg` (1024–1439px), `xl` (1440+px)
- `designReferenceWidth: 1440` (Figma frame width)
- `mobileFirst: true`

### 3. Define spacing scale

Read the "Spacing / Layout" section of `style-guide.md` for the spacing tokens. Also check `prototype/src/styles/_tokens.scss` for any `--space-*` tokens already in use. Map them to the `space.0`–`space.10` scale with intent annotations. Align `intentMap` with the actual use patterns in the prototype.

### 4. Define grid

Studio Commander uses a two-column shell (left nav + content area). Within the content area:
- Declare `contentSectionPatterns` matching the dashboard's operations grid, KPI row, Win card/Health score layout.
- Add `studio-commander-specific` patterns if the prototype uses non-standard spans.

### 5. Catalog surfaces

Read the "Elevation / Shadows" section of `style-guide.md`. Map to the schema's `tiers` object:
- `page` (the dark background), `card` (the default card surface), `raised` (dropdowns/popovers), `modal`, `tooltip`
- Include the AI-persona panel surface as a named tier if it has distinct treatment (e.g. Symon uses a gradient card surface).

### 6. Catalog panels

Studio Commander's panel patterns (from the prototype and Figma):
- `topAppBar` — if present; studio name / logo left, global actions right
- `leftNav` — primary navigation; expanded by default on lg+, collapsed on md, hidden on sm-
- `personaPanel` — the Symon / Sera AI panel sections (count as a panel pattern in the layout grid, NOT a nav panel)
- `approvalInbox` — right-side or inline panel for approval queue items

For each: declare `dockStates`, `perBreakpoint` behavior, `expandedWidth`, `collapsedWidth`.

### 7. Catalog page templates

From the HTML prototype screens and Figma:
- `dashboard` — Command Center / Engine Health overview
- `approval-inbox` — Approval queue with item detail
- `media-vault` — Media asset browser
- `pipeline` — Pipeline execution status
- `audit-log` — Tabular audit log

For each: required regions, optional regions, `gridPattern`, `primaryAction` position, `loadingPattern`, `emptyStatePattern`.

### 8. Define screen flow rules

- `primaryAction` positions per template
- `navigation` — left nav is primary; in-page tabs are secondary
- `notifications` — toast top-right (lg+) / top full-width (sm-); banners below top app bar; modals centered overlay
- `modal` — reserved for confirmation and destructive actions

### 9. Define grouping rules

From the style guide and prototype patterns:
- `hierarchyOfSeparation` — min 4 levels: shared-surface → whitespace-space.3 → whitespace-space.5 → separate-surfaces
- Rules about AI persona cards, KPI rows, win cards

### 10. Define interaction patterns

- `loading` — skeleton for dashboard (matches card shapes), inline-spinner for AI responses (streaming), progress for file uploads in Media Vault
- `empty` — first-run vault (large), filtered-no-results (medium), inline card empty (small)
- `error` — section-error (one card fails, others work — matching Prototype Engineer's `vm$` error state)
- `confirmation` — destructive (delete media asset), non-destructive (approve/reject), undo (archive)

### 11. Define typography

Read the "Typography" section of `style-guide.md`. Studio Commander uses:
- Primary: `Inter` (or the font specified in the Figma)
- Mono: `JetBrains Mono` (for code / technical values)
- Map Figma text styles to the schema's named `ramp` entries

### 12. Define color tokens

Read the "Color System" section of `style-guide.md`. It contains global color variables, surface colors, text colors, semantic colors (success/warning/danger), AI persona colors (Symon/Sera), gradients, and border tokens. Map to the schema's `color.tokens` format (light + dark pairs). For Studio Commander's dark-first design, the `dark` value is the primary and the `light` value may be approximated.

### 13. Define shape (radius, shadow) and motion tokens

Read the "Shapes / Radius" and "Elevation / Shadows" sections of `style-guide.md`. Cross-reference with `_tokens.scss` for any radius or shadow variables already declared.

### 14. Define accessibility block

WCAG AA floor. Link to 8FA-NG-10. Studio Commander specific: AI panels must be keyboard-navigable; streaming text must be announced via aria-live.

### 15. Define forbidden patterns

Adapt the base 15 FP-* entries from the sample guidelines. Add Studio Commander-specific ones:
- `FP-16`: "Symon and Sera panels stacked vertically on lg+ without a side-by-side option"
- `FP-17`: "Live AI streaming text that does not announce via aria-live"
- `FP-18`: "KPI row expansion state that is not keyboard-activatable"

### 16. Declare governance

Owner: `sc-ux-designer`. Patch/minor: direct edit. Major: requires Prototype Engineer lead concurrence. Review cadence: quarterly + on any new screen template.

### 17. Add codegen block

```json
{
  "codegen": {
    "regenerationCommand": "npm run design:generate",
    "ciCheck": "npm run design:verify"
  }
}
```

### 18. Validate and commit

```bash
# Validate against schema (run from prototype root)
npx ajv validate -s .cursor/contexts/sc-ux-designer/guidelines/_schema/frontend-design-guidelines.schema.json \
                 -d .cursor/contexts/sc-ux-designer/guidelines/studio-commander/frontend-design-guidelines.json
```

Set `meta.version = "1.0.0"` and add the initial changelog row.

---

## Outputs

| Output | Location |
|---|---|
| Guidelines file | `.cursor/contexts/sc-ux-designer/guidelines/studio-commander/frontend-design-guidelines.json` |
| Codegen TODO | Note for Prototype Engineer: run `npm run design:generate` to produce `tokens.ts` + `design-tokens.css` |

---

## See also

- [`../update-guidelines/SKILL.md`](../update-guidelines/SKILL.md)
- [`../../CONTEXT.md`](../../CONTEXT.md) — non-negotiables and what "done" looks like
