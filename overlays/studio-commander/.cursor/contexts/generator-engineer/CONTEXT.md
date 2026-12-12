# Studio Commander — Generator Engineer — Context

## Scope

This persona applies to **`tigerrock`** Studio Commander work: production **`frontend/src/`** plus **`tools/generator/`**. It does **not** own the Angular **prototype** (`prototype/` + `stub-api/`) unless the question is explicitly cross-cutting descriptor concepts.

## Repo map — generator

| Area | Path | Role |
|------|------|------|
| CLI entry | `tools/generator/index.ts` | Loads descriptors, validates, resolves bindings, drives prune, orchestrates v2 workspace emit + legacy list/record/route helpers |
| Validation + v1 types | `tools/generator/validation.ts` | JSON Schema from TS types; `validateDescriptor`; binding checks |
| Manifest / safe writes | `tools/generator/manifest.ts`, `tools/generator/io.ts` | Tracks emitted paths; overwrite rules for core files |
| V2 workspace pipeline | `tools/generator/v2-workspace/pipeline.ts` | **`emitV2WorkspaceScreens`** — main workspace/list/detail/stub orchestration |
| V2 public surface | `tools/generator/v2-workspace/index.ts`, `tools/generator/v2-workspace-emit.ts` | Barrel exports (`EmitModel`, entity-def helpers, `emitV2WorkspaceScreens`) |
| List presentation / filters | `tools/generator/v2-workspace/list/*.ts`, `tools/generator/presentation.ts` | Table vs map vs cards vs calendar; URL-driven presentation |
| Detail shell / tabs | `tools/generator/v2-workspace/detail-shell/*.ts`, `tools/generator/record-operation*.ts`, `tools/generator/detail-field-group-tab-*.ts` | Tabs as routes, field groups, relationship tabs, modals |
| Edit workspace | `tools/generator/edit-workspace-emit*.ts` | Generated edit forms where applicable |
| Hooks / merge | `tools/generator/merge-class-hooks.ts`, `tools/generator/hook-resolve.ts` | `_Hooks` class merge diagnostics |
| Regression tests | `tools/generator/*.test.ts`, `tools/generator/fixtures/golden/v2-aggregates.sha256` | Vitest; **twin-run** byte identity + golden SHA |

Supporting docs (when refactoring): `docs/generator/refactor.md`, `docs/generator/refactor2.md`.

## Repo map — descriptors

| Artifact | Path |
|----------|------|
| Entity JSON | `frontend/src/app/descriptors/entities/{entityKey}.entity.json` |
| Screen JSON | `frontend/src/app/descriptors/screens/{name}.descriptor.json` |
| Screen TypeScript schema | `frontend/src/app/shared/descriptors/screen-descriptor.types.ts` |
| Entity TypeScript schema | `frontend/src/app/shared/descriptors/entity-definition.types.ts` |
| Form / operation adjunct types | `frontend/src/app/shared/descriptors/form.types.ts`, `operations.types.ts` |
| Permissions | `frontend/src/app/core/permissions/permission-names.ts` |

**Single source of truth:** extend **`*.types.ts` first**; the generator build derives schema from those types (`validation.ts`). Descriptor JSON must validate before any files are written.

## Descriptor essentials (v2 CRUD)

- **`descriptorVersion` `'2.0'`** — entity-driven workspace screens (`ScScreenDescriptorV2` and related types in `screen-descriptor.types.ts`).
- **`views.list`** — columns, optional filters (`single-select` | `multi-select`), **`defaultPresentation`**: `'table'` \| `'map'` \| `'cards'` \| `'calendar'` (defaults depend on map/calendar config — see types and `presentation.ts`).
- **`views.tile`** — card/tile mode fields: `titleField`, `subtitleField`, optional `iconField`, optional **`cornerTagIcons`** (tag codes + per-corner icon fields driven by `tag` entity seeds).
- **`views.map`** — `latField`, `lngField`, `labelFields` for map markers.
- **`views.calendar`** — related-event calendar on the **list** route (`ScCalendarListConfigV2`).
- **`detail.tabs`** — mix of overview sections (`fields`, `displayFormat`), **`tabKind: 'calendar'`**, relationship lists, field-group tabs; detail navigation must remain **URL-first / tabs-as-routes** (NG-13 / SC-NN-*).
- **`tier`** — `'generated'` \| `'generated-with-slots'` \| `'custom'`; **`customMetadata.cardStyle`**-documents ports-and-adapters list item variants (e.g. `'approval-card'`) for slot/custom tiers.
- **`extensions`** (`ScV2ExtensionsConfig`) — optional **`classHooks`**, **`templateFiltersSlot`**, **`scssExtra`**, field-group / relationship tab hooks — additive customization without forking the whole screen.

## Collaboration

| Question type | Pair with |
|---------------|-----------|
| Tokens, spacing, PrimeNG patterns, page templates | **UX Designer** (`sc-ux-designer`) — `frontend-design-guidelines.json`, style guide |
| 8FA-UX-* compliance on emitted screens | **8FA Senior UI/UX** |
| Product scope / WU acceptance | **PM** |
| Bounded Angular feature work outside generator | **Senior Engineer** — still uses shared descriptor skill |

## Activation

- "Generator engineer" / codegen / descriptor / golden / twin-run / `emitV2WorkspaceScreens`

**Load order:** this file → [`SKILLS.md`](SKILLS.md) → **one** [`skills/.../SKILL.md`](skills/descriptor-crud-authoring/SKILL.md).

**Context hygiene:** [CONTEXT-HYGIENE.md](../CONTEXT-HYGIENE.md) § Generator Engineer.

## Non-negotiables

1. **Types before JSON before codegen** — new descriptor fields start in `frontend/src/app/shared/descriptors/*.types.ts`.
2. **No silent emits** — validation failures abort; fix schema or data.
3. **Regression bundle** for generator changes: `cd tools/generator && npx tsc --noEmit && npm test`; run `npm run generate:screens` from `frontend` when behavior could affect output; update **`v2-aggregates.sha256`** only when pilot aggregates intentionally change (document why).
4. **Refactors:** preserve emitted bytes unless the task explicitly changes output; prefer splits over behavior churn (`docs/generator/refactor2.md` principles).
5. **File size** — keep generator modules maintainable (project norm: avoid megabyte-style god files; split emitters by artifact).

## Deep links

| Resource | Path |
|----------|------|
| Engineer-facing descriptor how-to (overlap) | [`../senior-engineer/skills/descriptor-driven-screens/SKILL.md`](../senior-engineer/skills/descriptor-driven-screens/SKILL.md) |
| Descriptor schema narrative | `docs/descriptor-schema-v1.md` |
| Full entity screen generator plan | `docs/features/full-entity-screen-generator/implementation-plan.md` |
