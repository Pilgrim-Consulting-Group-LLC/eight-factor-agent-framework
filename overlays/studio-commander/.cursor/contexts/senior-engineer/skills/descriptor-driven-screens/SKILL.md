# Skill: Descriptor-Driven Screen Generation

## When to use

Use this skill whenever you need to add a new entity screen to the Studio Commander Angular production app (`frontend/src/`). The generator is the **only** way to create entity list / detail screens — never hand-write them. This skill covers:

1. Authoring an **entity descriptor** (seed data, attributes, relationships)
2. Authoring a **screen descriptor** (navigation, routing, columns, filters, detail tabs)
3. Registering the **permission key**
4. Running the **generator**
5. Verifying with **TypeScript + generator tests**
6. **Smoke-testing** in the dev server

---

## Key paths

| Artifact | Path |
|---|---|
| Entity descriptor | `frontend/src/app/descriptors/entities/{entityKey}.entity.json` |
| Screen descriptor | `frontend/src/app/descriptors/screens/{entityKey}-v2.descriptor.json` |
| Entity definition types | `frontend/src/app/shared/descriptors/entity-definition.types.ts` |
| Screen descriptor types | `frontend/src/app/shared/descriptors/screen-descriptor.types.ts` |
| Permission registry | `frontend/src/app/core/permissions/permission-names.ts` |
| Generator entry point | `tools/generator/index.ts` |
| Generator manifest (write-path guard) | `tools/generator/manifest.ts` |
| Golden SHA-256 | `tools/generator/fixtures/golden/v2-aggregates.sha256` |

---

## Step 1 — Author the entity descriptor

File: `frontend/src/app/descriptors/entities/{entityKey}.entity.json`

```json
{
  "definitionVersion": "1.0",
  "entityKey": "myEntity",
  "singular": "My Entity",
  "plural": "My Entities",
  "routeSegment": "my-entities",
  "attributes": [
    { "id": "id",    "label": "ID",   "type": "id",     "required": true },
    { "id": "name",  "label": "Name", "type": "string", "required": true },
    { "id": "status","label": "Status","type": "enum",  "required": true, "enumValues": ["Active","Inactive"] }
  ],
  "relationships": {
    "parentRef": {
      "entityKey": "parentEntityKey",
      "foreignKey": "parentEntityId",
      "displayKey": "parentEntityName"
    }
  },
  "seedData": [
    { "id": "ent-0001", "name": "Example", "status": "Active", "parentEntityId": "par-0001", "parentEntityName": "Parent Name" }
  ]
}
```

**Notes:**
- `parentRef` is optional — omit it for top-level entities.
- `displayKey` enables the denormalized display field (e.g., `parentEntityName`) included in seed data and summary models; the generator uses it to power filter dropdowns.
- `associations` (many-to-many) are also supported — see `entity-definition.types.ts` for the full schema.
- Every seed data record must include all required attributes plus any denormalized `displayKey` values.

---

## Step 2 — Author the screen descriptor

File: `frontend/src/app/descriptors/screens/{entityKey}-v2.descriptor.json`

```json
{
  "descriptorVersion": "2.0",
  "entityKey": "myEntity",
  "screenId": "myEntity",
  "title": "My Entities",
  "tier": "generated",
  "entity": {
    "modulePath": "../../../core/models/my-entity.model",
    "summaryType": "MyEntitySummary",
    "detailType": "MyEntityDetail",
    "serviceInjector": "injectMyEntityService"
  },
  "navigation": {
    "navGroup": "locations",
    "sortKey": 40,
    "label": "My Entities",
    "iconClass": "pi pi-tag",
    "permissionKey": "Pages.MyEntities"
  },
  "routing": {
    "segment": "my-entities",
    "routeKey": "myEntity"
  },
  "views": {
    "list": {
      "columns": [
        { "id": "name",   "field": "name",   "header": "Name",   "format": "text" },
        { "id": "status", "field": "status", "header": "Status", "format": "text" }
      ],
      "filters": [
        {
          "id": "parentEntityId",
          "label": "Parent Entity",
          "filterParam": "parentEntityId",
          "type": "single-select",
          "source": { "kind": "entity", "entityKey": "parentEntityKey", "displayField": "name", "valueField": "id" }
        },
        {
          "id": "status",
          "label": "Status",
          "filterParam": "status",
          "type": "multi-select",
          "source": { "kind": "static", "options": [{"label":"Active","value":"Active"},{"label":"Inactive","value":"Inactive"}] }
        }
      ]
    },
    "tile": {
      "titleField": "name",
      "subtitleField": "status"
    }
  },
  "detail": {
    "tabs": [
      {
        "path": "overview",
        "title": "Overview",
        "sections": [
          {
            "id": "basic",
            "title": "Details",
            "fields": [
              { "id": "name",   "label": "Name",   "kind": "text" },
              { "id": "status", "label": "Status", "kind": "text" }
            ]
          }
        ]
      }
    ]
  }
}
```

**Navigation groups:** `"people"` | `"locations"` | `"topLevel"` | `"marketing"`

**Filter source kinds:**
- `"entity"` — loads options from another entity's service; `displayField` shown in dropdown, `valueField` used in the filter parameter.
- `"static"` — hardcoded `options` array of `{ label, value }`.

**Filter types:** `"single-select"` (renders `<p-select>`) | `"multi-select"` (renders `<p-multiselect>`)

**Column formats:** `"text"` | `"date"` | `"currency"` | `"badge"` | `"entity-ref"`

---

## Step 3 — Register the permission key

File: `frontend/src/app/core/permissions/permission-names.ts`

Add the new entity's page permission to `PermissionNames.pages`:

```typescript
export const PermissionNames = {
  // ...
  pages: {
    // existing entries ...
    myEntity: 'Pages.MyEntities',   // ← add this
  },
} as const;
```

The `allPermissionNameValues()` helper automatically picks up the new key, granting it in the stub authentication adapter. Without this step the nav item and page will be silently stripped by the permission filter.

---

## Step 4 — Run the generator

```bash
# From the workspace root
cd /Users/kennpalm/source/tigerrock/frontend
npm run generate:screens
```

The generator (`tools/generator/index.ts` via `tsx`) will:
- Validate every descriptor against the JSON schema.
- Emit ~130+ files atomically into `frontend/src/app/generated/` and `frontend/src/app/features/{entityKey}/`.
- Update `app-routes.ts` and `entity-nav.entries.ts` via ts-morph AST patches.
- Print a summary of written files. Any validation error aborts before writing.

**If the generator exits with errors**, fix the descriptor JSON — the validator messages are precise. Common mistakes:
- `entityKey` mismatch between entity and screen descriptors.
- Missing required fields in `seedData`.
- Unknown `navGroup` value.

---

## Step 5 — Verify TypeScript and generator tests

```bash
# 1. Full type check — must be zero errors before filing done
cd /Users/kennpalm/source/tigerrock/frontend
npx tsc --noEmit 2>&1 && echo "✓ Zero TypeScript errors"

# 2. Generator unit tests (twin-run + golden SHA-256)
cd /Users/kennpalm/source/tigerrock/tools/generator
npm test
```

If the generator tests fail with **"golden hash mismatch"**, update the hash:

```bash
cd /Users/kennpalm/source/tigerrock/tools/generator
npm run generate          # produces fresh aggregate
npm test 2>&1 | grep "actual"   # copy the 'actual' SHA-256 from the error output
# Paste it into: tools/generator/fixtures/golden/v2-aggregates.sha256
npm test                  # must now pass
```

---

## Step 6 — Start the dev server and smoke-test

```bash
cd /Users/kennpalm/source/tigerrock/frontend
npm start    # alias for ng serve — listens on http://localhost:4200
```

**Smoke-test checklist:**
- [ ] New entity appears in the correct nav group (left sidebar).
- [ ] List page loads with correct columns and seed data rows.
- [ ] Filters render (dropdown / multi-select) and reduce the visible rows when selected.
- [ ] Clicking a row navigates to the detail page (URL changes to `/{segment}/{id}/overview`).
- [ ] All detail tabs are present and display the correct fields.
- [ ] No console errors or Angular template errors (`NG2`, `NG4`).
- [ ] No TypeScript errors at build time (watch for red banner in the terminal).

If the dev server is already running, Angular HMR will pick up the generated files automatically — no restart needed.

---

## Reference: existing descriptor pairs

| Entity | Screen descriptor | Entity descriptor |
|--------|------------------|-------------------|
| Franchise | `franchise-v2.descriptor.json` | `franchise.entity.json` |
| Franchisee | `franchisee-v2.descriptor.json` | `franchisee.entity.json` |
| Region | `region-v2.descriptor.json` | `region.entity.json` |
| Studio | `studio-v2.descriptor.json` | `studio.entity.json` |
| Staff (pilot) | `staff-v2-pilot.descriptor.json` | `staff.entity.json` |
| Partners (pilot) | `partners-v2-pilot.descriptor.json` | *(no entity json — hand-built model)* |

Use these as working references when creating new descriptors.

---

## Type-schema sources of truth

- **Screen descriptor:** `frontend/src/app/shared/descriptors/screen-descriptor.types.ts`
- **Entity definition:** `frontend/src/app/shared/descriptors/entity-definition.types.ts`

These TypeScript types are compiled into JSON schemas by the generator's `validation.ts` module at startup. If you add new descriptor properties, update the TypeScript types first — the schema follows automatically.
