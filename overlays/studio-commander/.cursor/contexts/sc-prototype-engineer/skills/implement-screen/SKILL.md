---
name: implement-screen
description: >-
  Implements a complete Studio Commander prototype screen from a Figma node,
  screen spec, or feature description. Decomposes the screen into smart/dumb
  components, scaffolds each one, wires stub services, and verifies the result.
  Use when the user says "implement the X screen", "build the X page", "code up
  the X feature", or provides a Figma URL for a screen to build.
---

# Implement Screen

Full end-to-end workflow for delivering a working prototype screen.

## Reference documents

- `docs/prototype-agent/component-hierarchy.md` — canonical component tree
- `docs/prototype-agent/api-contracts.md` — API routes and payload shapes
- `docs/prototype-agent/architecture.md` — folder structure and SOLID rules
- `.cursor/contexts/sc-prototype-engineer/skills/scaffold-angular-component/` — component scaffolding
- `.cursor/contexts/sc-prototype-engineer/skills/scaffold-service/` — service scaffolding
- `.cursor/contexts/sc-prototype-engineer/skills/add-stub-route/` — stub data wiring
- `~/Work/StudioCommander/Style-Guide/style-guide.md` — colors, tokens, spacing

---

## Phase 1 — Decompose

1. Name the screen (matches the route in the tab navigation, e.g. `dashboard`, `pipeline`, `media-vault`)
2. List the **data groups** visible on the screen (each group → one service call)
3. For each data group, identify:
   - Is it a **card**, **list**, **panel**, or **row**?
   - Does any existing shared component cover it? Check `shared/components/`
   - What `@Input()` shape does it need? Find or define a model

Write a quick decomposition sketch in a comment block before coding:
```
// Screen: Dashboard
// ├── DashboardContainerComponent (smart) — fetches summary, tomorrow
// │   ├── WinCardComponent (dumb) — @Input() winCard: WinCardData
// │   ├── HealthScoreGaugeComponent (dumb) — @Input() health: HealthScoreData
// │   └── KpiRowComponent (dumb, ×N) — @Input() kpi: KpiRow
// └── PersonaPanelComponent × 2 (smart) — @Input() persona: 'symon' | 'sera'
```

---

## Phase 2 — Scaffold

For each component in the tree (bottom-up — dumb first, smart last):

1. Run the scaffold script or manually create files per `scaffold-angular-component` skill
2. For each service needed, follow `scaffold-service` skill
3. For each API route needed, follow `add-stub-route` skill

---

## Phase 3 — Implement

Work bottom-up. For each dumb component:

1. Write the TypeScript model in `core/models/` (if not yet existing)
2. Fill in the template — match Figma/prototype visual layout
3. Apply SCSS using only design tokens from `_tokens.scss`
4. Verify `ChangeDetectionStrategy.OnPush` is set

For each smart component:

1. Inject the service token (not the concrete class)
2. Build `vm$` with the `startWith / map / catchError` pattern
3. Render loading skeleton and error state in the template

---

## Phase 4 — Wire the Route

Add the screen to the Angular router if not already present:

```typescript
// src/app/app.routes.ts
{ path: 'screen-name', component: ScreenNameContainerComponent }
```

Add a tab entry to `stub-api/data/tabs.json`:
```json
{ "id": "screen-name", "label": "Screen Name", "icon": "material_icon_name", "route": "/screen-name" }
```

---

## Phase 5 — Verify

```bash
npm run dev:all          # starts Angular + stub API concurrently
```

Manual checklist:
- [ ] Screen renders without console errors
- [ ] Loading skeleton appears on first load (no flickering)
- [ ] Error state appears when stub returns 500 (temporarily add `throw new Error()` in stub)
- [ ] All interactions (buttons, expansions, tabs) respond
- [ ] Responsive at 1280px and 1440px
- [ ] No hardcoded colors or pixel values in SCSS

```bash
npm run lint:security    # zero errors required
```

---

## Figma Integration

When a Figma URL is provided, use the Figma MCP before coding:

1. Extract `fileKey` and `nodeId` from the URL
2. Call `get_design_context` to get component code, screenshot, and hints
3. Map Figma color variables to the `_tokens.scss` equivalents from the style guide
4. Use the screenshot as a layout reference; do not copy CSS positions literally

Figma file: `https://www.figma.com/proto/90AJxKLTSA5LxttLHqzs59/New-Day`
