# 8FA-UX-* Standards — Index

> Owner: 8fa-senior-uiux
> Total shards: 25 (UX-01..UX-25)
> Domain-agnostic. Project bindings live in `.cursor/domains/<project>/ui/`.

This index is the authoritative registry of UX-* IDs. When a screen, PR, or WU brief references a UX-* ID, it MUST resolve through this file.

## Layer

All shards in this index are **generic / domain-agnostic**. They state rules in terms of roles and predicates. They are bound to concrete project artifacts via the active domain overlay's `BINDINGS.md`.

## Shard groups

### Hard constraints — `hard-constraints.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-01 | Component primitive contract | Yes (lint) |
| 8FA-UX-02 | Permission gating predicate | Partial (lint detects missing predicate on mutating elements) |
| 8FA-UX-03 | Reactive forms only | Yes (lint) |
| 8FA-UX-04 | Tokens-only styling | Yes (lint / Semgrep) |

### Layout — `layout.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-05 | Page container pattern | Partial (visual review) |
| 8FA-UX-06 | Spacing scale fidelity | Yes (lint) |
| 8FA-UX-07 | Field grouping & alignment | No (judgment) |
| 8FA-UX-08 | Logical sectioning | No (judgment) |

### Forms — `forms.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-09 | Field labels | Partial (a11y lint) |
| 8FA-UX-10 | Placeholders & helper text | No (judgment) |
| 8FA-UX-11 | Validation message placement | Partial (lint detects orphan controls) |
| 8FA-UX-12 | Form-control naming fidelity | Partial (lint) |

### Data display — `data-display.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-13 | Table primitive contract | Yes (lint) |
| 8FA-UX-14 | Status, badge, and semantic color use | Yes (lint / Semgrep) |
| 8FA-UX-15 | Empty states | No (judgment + review) |
| 8FA-UX-16 | Loading and async states | Partial (lint detects unresolved suspense) |

### Responsive & accessibility — `responsive-and-a11y.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-17 | Mobile-first responsive contract | No (visual review) |
| 8FA-UX-18 | Breakpoint mixin fidelity | Yes (lint) |
| 8FA-UX-19 | Accessibility minimums | Yes (a11y lint) |
| 8FA-UX-20 | Notification & confirmation patterns | Partial |

### Governance — `governance.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-21 | Routing & navigation registration | Yes (lint detects orphan routes) |
| 8FA-UX-22 | Test coverage per archetype | Partial (spec presence check) |
| 8FA-UX-23 | Reusable component extraction policy | No (governance — architect approval) |
| 8FA-UX-24 | Stub / fixture data wiring | Yes (lint) |

### Local-LLM delegation — `local-llm-delegation.md`

| ID | Title | Mechanical enforcement |
|---|---|---|
| 8FA-UX-25 | Local-LLM delegation scope and logging | Process — verified via DELEGATION-LOG presence |

## How to cite

In WU briefs, PR descriptions, and spec files, cite as `8FA-UX-NN`. In code comments, cite sparingly and only where the rule is non-obvious from the surrounding code:

```ts
// Per 8FA-UX-02: mutating action gated on registry permission, not literal
<button *scHasPermission="permissions.approvals.approve">Approve</button>
```

## Versioning

Shards are version-stamped at the top of each file. When a rule materially changes (not editorial), increment the shard version and add an entry to `CHANGELOG.md`. Screens authored against an older version remain valid until a sprint explicitly migrates them.
