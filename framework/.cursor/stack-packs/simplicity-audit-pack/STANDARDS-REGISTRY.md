# Stack Pack — `simplicity-audit-pack` — Standards Registry

> Two cross-stack discipline standards (SA-01, SA-02) plus two reusable Architect skills (`simplicity-audit`, `over-architecture-check`). The YAGNI counterweight to `solid-cross-stack` and the structural-hygiene companion to the agnostic core's templates.

## Pack metadata

| Field | Value |
|-------|-------|
| Pack id | `simplicity-audit-pack` |
| Pack scope | Architect-owned discipline; over-architecture / artifact-bloat detection; output-contract integrity; standards-feedback queue hygiene |
| Pack version | 1.0.0 |
| Source | Promoted from real project layers (preserved verbatim under [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) as `HM-SA-01..02` and [`.cursor/examples/project-layers/360/`](../../examples/project-layers/360/) as `SIMPLICITY-AUDIT.md`). The disidentified SA-01 here uses the more thorough 360 version as its base, with the heatmap persona/handoff dimension folded in. |
| Default tier alignment | All tiers; the formal feedback-queue (SA-02 Concern C) is `tier: standard`+ |

## Standards in this pack

| Standard ID | Title | Default `enforcement` | Tier gate |
|-------------|-------|-----------------------|-----------|
| **SA-01** | [Simplicity Audit: Over-Architecture & Context-Engineering Artifact Check](standards/SA-01-simplicity-audit.md) | `peer-review` (Architect) + `manual-audit:per-WU` (Validate gate) | All tiers; mandatory for any WU adding framework artifacts |
| **SA-02** | [Output contracts and structural hygiene](standards/SA-02-output-contracts-and-structural-hygiene.md) | `peer-review` (Architect, QA, PM at handoff) + `automated:schema-lint` for Completion Report front matter (when wired) + `automated:linkcheck` | All tiers; gap queue (Concern C) `tier: standard`+ |

## Skills in this pack

| Skill | Purpose | Owning persona |
|-------|---------|----------------|
| [`skills/simplicity-audit/`](skills/simplicity-audit/SKILL.md) | Run the SA-01 scorecard end-to-end against a design proposal | Architect |
| [`skills/over-architecture-check/`](skills/over-architecture-check/SKILL.md) | Two-minute Validate-phase gate combining SA-01 fast-track + SA-02 contract hygiene | Architect |

## How to adopt this pack in a real project

1. **Copy** `standards/SA-*.md` into your project's standards collection at `.cursor/contexts/{your-project}-standards/standards/SA-*.md`.
2. **Copy** `skills/{simplicity-audit,over-architecture-check}/` into the **Architect** persona's skills directory at `.cursor/contexts/{your-project}-architect/skills/`.
3. **Add the rows** to `docs/projects/{slug}/standards-enforcement-matrix.md`:

   ```markdown
   | SA-01 | Simplicity audit | peer-review (Architect) + manual-audit:per-WU | Validate-phase gate output recorded in WU brief; over-architecture-check skill output | Every WU adding framework artifacts; every WU with new abstraction layer / shared module / persona / standard |
   | SA-02 | Output contracts & structural hygiene | peer-review + automated:schema-lint + automated:linkcheck | LSP compliance check at PR review; gap queue entry on every Architect Validate flag and Engineer Completion Report standards-feedback section | Every Completion Report; every WU touching framework files |
   ```

4. **Wire the Architect persona** to run `over-architecture-check` at every Validate phase as a non-negotiable gate. The agnostic [`architect-core`](../../contexts/architect-core/CONTEXT.md) handoff protocol can be augmented by the project layer to require this skill.
5. **Set up the standards gap queue** at `{CONTEXTS_ROOT}/{standards-persona}/standards-gap-queue.md` per [SA-02 §C](standards/SA-02-output-contracts-and-structural-hygiene.md).

## Companions

- **`solid-cross-stack`** — the principled-design companion. SOLID without SA-01 produces over-engineered abstractions; SA-01 without SOLID produces clever fragility. They are tie-breakers in opposite directions.
- **`qa-baseline/QS-05`** — AI-assisted code review expectations. LLM-authored code is the highest source of completeness-theater that SA-01 / SA-02 catch.
- Agnostic [`completion-report.md`](../../contexts/pm-framework-core/templates/completion-report.md) — the base contract that SA-02 §A validates.
- Agnostic [`work-unit.md`](../../contexts/pm-framework-core/templates/work-unit.md) — §0 front matter is the schema SA-02 §A's per-AC evidence rows mirror.

## Versioning

Semver. **Major** = breaking change to standard ID, mandatory checklist rows, or default `enforcement`. **Minor** = new optional skill or audit dimension. **Patch** = wording, examples, anti-patterns.
