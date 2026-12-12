# Lint Stub: 8FA-UX-02 — Permission predicate required on mutating elements

> Rule: 8FA-UX-02
> Tool: Semgrep (preferred) + custom Angular template lint
> Severity: error (string-literal predicate); warning (missing predicate on mutating action)
> Scope: `src/app/features/**/*.html` and `*.component.ts` template strings

## Intent

Two sub-rules:

### Sub-rule A — String-literal permission strings forbidden

The first argument to the active domain's permission predicate (e.g. `*scHasPermission`) MUST be a registry reference, not a string literal.

### Sub-rule B — Mutating elements without a permission ancestor

Any element whose `(click)` handler calls a method matching the **mutation keyword list** SHOULD have an ancestor (or itself) carrying the permission directive.

Mutation keyword list (regex): `\b(save|submit|delete|approve|reject|update|create|move|archive|restore|publish|unpublish|cancel|complete)\b`

## Sub-rule A — Semgrep rule

```yaml
rules:
  - id: 8fa-ux-02-no-literal-permission-string
    message: "Permission predicate string must come from PERMISSIONS registry, not a string literal (8FA-UX-02)"
    languages: [html]
    severity: ERROR
    pattern-either:
      - pattern: |
          *scHasPermission="'$STR'"
      - pattern: |
          *scHasPermission='"$STR"'
    paths:
      include:
        - "src/app/features/**/*.html"
        - "src/app/shared/**/*.html"
      exclude:
        - "**/*.spec.ts"
```

(Semgrep HTML pattern syntax may need adjustment based on the actual Semgrep version and Angular template handling. The rule logic is what matters.)

### Test cases — Sub-rule A

| Case | Input | Expected |
|---|---|---|
| Registry reference | `*scHasPermission="permissions.approvals.approve"` | No error |
| String literal | `*scHasPermission="'approvals.approve'"` | Error |
| Computed string | `*scHasPermission="'approvals.' + action"` | Error (also flag separately if possible) |

## Sub-rule B — Custom Angular template lint

Pseudocode:

```
parse template AST
for each element with (click)="$expr":
  if $expr matches mutation keyword regex:
    walk up ancestors looking for *scHasPermission
    if no ancestor has *scHasPermission AND this element doesn't:
      report: "Mutating action lacks permission directive (8FA-UX-02). Wrap element or ancestor with *scHasPermission."
```

### Test cases — Sub-rule B

| Case | Input | Expected |
|---|---|---|
| Compliant | `<div *scHasPermission="permissions.x.delete"><button (click)="delete(id)">…</button></div>` | No warning |
| Direct gate | `<button *scHasPermission="permissions.x.delete" (click)="delete(id)">…</button>` | No warning |
| Missing gate | `<button (click)="delete(id)">…</button>` (no ancestor with directive) | Warning |
| Non-mutating | `<button (click)="toggleExpand()">…</button>` | No warning |

## False-positive risk

**Sub-rule A:** Low. String literals are unambiguous.

**Sub-rule B:** Medium. Method name matching is heuristic — `cancelDialog()` is not a mutation; `archiveTab()` (UI tab archiving, not data) is not a mutation. **Run as warning, not error.** Allow inline suppression with `<!-- 8fa-ux-02-allow: <reason> -->`.

## Wiring

1. Place Sub-rule A YAML in `.cursor/standards-checks/rules/8fa-ux/8fa-ux-02.yaml`.
2. Add to the standards-checks runner: `bash .cursor/standards-checks/run.sh --ruleset 8fa-ux`.
3. Sub-rule B requires a custom Angular template lint plugin or AST walker — defer to a follow-up WU.
4. CI integration: add as a gate after typecheck.

## Out of scope for this stub

- Detecting *which* permission string should be on a given element (that's authoring responsibility).
- Detecting permission strings that don't exist in the registry (separate rule, requires registry parsing).
