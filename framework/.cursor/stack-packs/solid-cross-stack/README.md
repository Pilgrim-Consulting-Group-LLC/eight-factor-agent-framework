# `solid-cross-stack` Stack Pack

Single-standard pack delivering **SOLID-01** — a cross-stack reference for how the five SOLID principles apply concretely across object-oriented backends, async/event handlers, module-style services, batch/ETL, component-based frontends, and the data layer.

## Why use this pack

LLM-generated code drifts toward god classes, anemic models, and inline-instantiated dependencies unless explicitly gated. SOLID is the highest-leverage cross-stack design discipline an adopter can pick up cheaply on day 1 — it pays back as soon as the project has more than one stack or more than two engineers.

## What's inside

| Path | Purpose |
|------|---------|
| `STANDARDS-REGISTRY.md` | Pack metadata, default enforcement, adoption recipe |
| `standards/SOLID-01-solid-principles-across-stacks.md` | The standard itself, with cross-stack mapping tables, principle-tension hierarchy, anti-patterns, and a pre-completion checklist |

## Adoption (5 minutes)

1. Copy `standards/SOLID-01-*.md` into your project's standards collection.
2. Add the matrix row from [`STANDARDS-REGISTRY.md`](STANDARDS-REGISTRY.md) to your `standards-enforcement-matrix.md`.
3. Embed the SOLID Fitness Checklist into your completion-report template.

## Tier mapping

| Tier (declared in your project register) | What this pack contributes |
|------------------------------------------|----------------------------|
| `lightweight` / `minimal` | SRP + DIP only; checklist abbreviated |
| `standard` | Full SOLID checklist; `peer-review` enforcement |
| `enterprise` | Full SOLID checklist; `peer-review` PLUS `automated:<tool>` (Semgrep / NetArchTest / equivalent), wired into the WU `verifier_command` |

The `tier` field itself is a project-specific concern; it can ride on the project register as either `mode` (already in the agnostic schema as `standard|lightweight`) or as a dedicated decision in `decisions[]`. The agnostic core does not (yet) define an `enterprise` mode — `enterprise` here means "any project that opts to wire automated SOLID detection."
