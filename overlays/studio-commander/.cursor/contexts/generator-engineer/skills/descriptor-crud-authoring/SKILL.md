# Skill: Descriptor CRUD authoring (v2 + entities)

## When to use

- Adding or changing **`frontend/src/app/descriptors/entities/*.entity.json`** or **`screens/*.descriptor.json`**
- Choosing **list presentations** (table, map, cards/tiles, calendar) and **card/tile styling hooks**
- Configuring **detail tabs**, read-only **display formats**, **edit modals**, **relationship** tabs, **`extensions`** (hooks / SCSS fragments)
- Answering "what descriptor field controls X on the generated screen?"

## Procedure

### 1. Read the TypeScript contract first

Open the smallest slice of **`frontend/src/app/shared/descriptors/screen-descriptor.types.ts`** and **`entity-definition.types.ts`** that contains the feature you need. JSON must satisfy these types after schema compilation.

### 2. Entity descriptor (`*.entity.json`)

- **`attributes`** — id, labels, types, enums, required flags; drives models and stub seeds.
- **`relationships`** — FK + optional **`displayKey`** for denormalized labels in summaries and filter dropdowns.
- **`seedData`** — every required attribute + display keys present on each row.

### 3. Screen descriptor — navigation & routing

- **`navigation`**: `navGroup`, `sortKey`, `label`, `iconClass`, **`permissionKey`** (must exist in `permission-names.ts` or nav gates strip the screen).
- **`routing`**: `segment`, `routeKey`, optional **`featurePath`** when the feature folder differs from `entityKey`.

### 4. List view — columns, filters, presentation

- **`views.list.columns`** — `id`, `field`, `header`, optional `format` (`text` \| `number` \| `date`).
- **`views.list.filters`** — `single-select` or `multi-select`; **`source.kind`** `'entity'` (options from another entity list) or `'static'`.
- **`views.list.defaultPresentation`** — `'table'` \| `'map'` \| `'cards'` \| `'calendar'`.
  - **Cards** presentation uses **`views.tile`** (title/subtitle/icon/corner tag bindings).
  - **Map** requires **`views.map`** (`latField`, `lngField`, `labelFields`).
  - **Calendar** on the list requires **`views.calendar`** (`eventEntityKey`, `occurredAtField`, etc.).

### 5. Tile / "card" row content

- **`views.tile.titleField`**, **`subtitleField`**, optional **`iconField`** (PrimeIcons class on summary row).
- **`cornerTagIcons`** — wire **`tagCodesField`** on the summary row to **`tag`** seeds; bind corners (`topLeft`, `topRight`, …) to summary fields that resolve to **`pi pi-*`** classes.
- **Tier / slot variants:** for `'generated-with-slots'` or `'custom'`, **`customMetadata.cardStyle`** documents known list-item variants (e.g. **`approval-card`**) so codegen and hand-written slots stay aligned — check existing pilots for examples before inventing a new token.

### 6. Detail — tabs, sections, formats

- Each tab has a **`path`** (route segment) and **`title`**.
- Overview sections: **`fields`** with **`kind`**, optional **`displayFormat`** (`mediumDate`, `cityState`, `percent`, … — see `ScDetailFieldDisplayFormat`).
- **`tabKind: 'calendar'`** tabs — separate from list calendar; declare event entity + FK to parent.
- **Edit surfaces** — follow **`ScDetailSectionEditDescriptor`** / **`editModals`** in types; generator emits dialogs and patch handlers only where types allow.

### 7. Extensions — additive customization

Under **`extensions`** (see `ScV2ExtensionsConfig`):

- **`classHooks`** — merged `_Hooks` into generated list class (see `merge-class-hooks.ts`).
- **`templateFiltersSlot`** / **`scssExtra`** — inject markup/styles without copying whole templates.
- **Per-tab hooks** — `fieldGroupTabHooks`, `relationshipListTabHooks`, etc., keyed by tab **`path`**.

Paths are **relative to the descriptor file** and must resolve under `frontend/src/`.

### 8. Validate end-to-end

```bash
cd frontend && npm run generate:screens
cd ../tools/generator && npx tsc --noEmit && npm test
```

Fix validator messages at the source types + JSON; do not patch generated files as the primary fix.

### 9. Visual / UX alignment

If the question is **which tokens or layout grid** a "card" should use, pull **`UX Designer`** context (`frontend-design-guidelines.json`, style guide) and encode the outcome as **descriptor fields + optional `scssExtra`**, not raw hex/spacing in generated SCSS unless already consistent with SC tokens.

## Reference pilots

Compare against committed descriptors under `frontend/src/app/descriptors/screens/` — e.g. map/calendar/tile patterns in pilots like **staff**, **partners**, **prospect**, **media** — before introducing new conventions.
