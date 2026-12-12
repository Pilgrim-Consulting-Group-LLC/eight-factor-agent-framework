# Stack Pack — `solid-cross-stack` — Standards Registry

> A small, opinionated cross-stack pack containing the canonical SOLID-applied-across-stacks reference and the metadata an adopter needs to drop it into their project's [`standards-enforcement-matrix.md`](../../contexts/pm-framework-core/templates/standards-enforcement-matrix.md).

## Pack metadata

| Field | Value |
|-------|-------|
| Pack id | `solid-cross-stack` |
| Pack scope | All stacks; cross-cutting design discipline |
| Pack version | 1.0.0 |
| Source | Promoted from a real project layer (preserved verbatim under [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) as `HM-SOLID-01`) and disidentified for general use |
| Default tier alignment | `tier: standard` and `tier: enterprise` adopt fully; `tier: minimal` adopts SRP + DIP only |

## Standards in this pack

| Standard ID | Title | Default `enforcement` | Notes |
|-------------|-------|-----------------------|-------|
| **SOLID-01** | [SOLID principles applied across web/service stacks](standards/SOLID-01-solid-principles-across-stacks.md) | `peer-review` (architect) | Mechanical detection of god classes / fat interfaces / inline DI is `automated:semgrep` when paired with the optional `rules/` ruleset (not shipped in v1.0.0). Promotion path: when a project ships its own Semgrep wiring, change this row to `automated:semgrep` and reference the ruleset path. |

## How to adopt this pack in a real project

1. **Copy** `standards/SOLID-01-solid-principles-across-stacks.md` into your project's standards collection at `.cursor/contexts/{your-project}-standards/standards/SOLID-01-*.md` (or wherever your project layer keeps its standards).
2. **Add a row** to `docs/projects/{slug}/standards-enforcement-matrix.md`:

   ```markdown
   | SOLID-01 | SOLID across stacks | peer-review (architect) | Architect sign-off in completion report; cite the SOLID Fitness Checklist | All WUs that touch ≥ 1 of: new shared abstractions, new base classes, multi-consumer modules, cross-stack changes |
   ```

3. **Embed the SOLID Fitness Checklist** (the block at the end of [`SOLID-01`](standards/SOLID-01-solid-principles-across-stacks.md)) into your completion-report template as a paired-evidence section keyed by `acceptance_ids[]`.
4. **For `tier: enterprise`** projects, also wire automated detection (Semgrep / NetArchTest / equivalent) into your project's `verifier_command` (per [`work-unit.md`](../../contexts/pm-framework-core/templates/work-unit.md) §13.1) and update the matrix row's `enforcement` to `automated:<tool>` plus `peer-review`.

## Companions

- **`simplicity-audit-pack`** — the YAGNI counterweight. SOLID without simplicity discipline produces over-engineered abstractions.
- **`qa-baseline`** — testability is the cleanest mechanical signal of SOLID-DIP compliance.
- **`security-baseline-web`** — inline-instantiated dependencies and god classes are frequently also the source of inline-secret and outbound-trust violations.

## Versioning

This pack follows semver. **Major** = breaking change to standard ID, mandatory checklist rows, or default `enforcement` value. **Minor** = new optional companion content (additional standards, optional Semgrep ruleset). **Patch** = wording, examples, anti-pattern table additions.
