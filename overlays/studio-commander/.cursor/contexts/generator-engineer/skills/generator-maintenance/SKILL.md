# Skill: Generator maintenance and evolution

## When to use

- Editing **`tools/generator/**/*.ts`**
- Adding a new emitter, template, or validation rule
- Splitting large modules (prefer **artifact-sized files**, preserve public barrels)
- Debugging **twin-run**, **golden SHA**, or **`generate:screens`** failures

## Mental model

1. **`index.ts`** — discovers descriptors, validates, applies ts-morph patches to aggregate routes/nav metadata, invokes **`emitV2WorkspaceScreens`** for v2 workspaces.
2. **`validation.ts`** — single gate: schema + binding references; failures abort before I/O.
3. **`v2-workspace/pipeline.ts`** — orchestrates workspace shell, list, list-item, detail shell, overview / tabs, stub data, tokens — delegates to **`v2-workspace/**/*.ts`** builders.
4. **Legacy / parallel helpers** — `list-operation*.ts`, `record-operation*.ts`, `routes.ts`, `edit-workspace-emit*.ts`, `detail-field-group-tab-*.ts` remain entry points for specific artifact families; follow existing import patterns.

## Safe change checklist

1. **Prefer types-first** — if the change needs new descriptor data, extend **`frontend/src/app/shared/descriptors/*.types.ts`** first.
2. **Keep emits deterministic** — pure string builders side-effect free; I/O only through established helpers (`io.ts`, manifest).
3. **Exhaustive unions** — when switching on descriptor discriminant fields, satisfy workspace TypeScript exhaustive-switch rule (`never` branches).
4. **Imports at top** — no inline dynamic imports in generator sources.

## Regression commands

Run all that apply before declaring done:

```bash
cd tools/generator && npx tsc --noEmit && npm test
cd ../../frontend && npm run generate:screens
```

- **Golden mismatch** — if pilot aggregates changed intentionally, update `tools/generator/fixtures/golden/v2-aggregates.sha256` with the printed **actual** hash from the test failure and record the reason in the PR/commit body.
- **Output churn** — when refactoring emitters without intentional behavior change, use **`git diff frontend/src`** after codegen to confirm only expected paths move (ideally zero diff).

## Refactor guidance

Follow **`docs/generator/refactor2.md`**: no public API drift unless coordinated; **`emitV2WorkspaceScreens`** stays the exported orchestration surface from `v2-workspace/index.ts` / `pipeline.ts` barrel; imports flow **foundation → builders → orchestrator** without cycles.

## When to pull another persona

| Situation | Escalate to |
|-----------|-------------|
| Product scope / new screen program | **PM** |
| NG-13 / routing architecture | **Architect** + **Senior Engineer** norms |
| UX template / token semantics for new card layout | **UX Designer** |
