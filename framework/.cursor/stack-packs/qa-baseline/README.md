# `qa-baseline` Stack Pack

Eight cross-stack QA standards (QS-01..QS-08) that any project can adopt to give its QA persona a full Quality-Plan-ready foundation.

## What this pack covers

| ID | Topic |
|----|-------|
| QS-01 | Verification evidence and acceptance coverage (paired with WU `acceptance_ids[]` + `verifier_command`) |
| QS-02 | Integration testing and data isolation |
| QS-03 | Smoke and manual journey verification |
| QS-04 | CI gates and flake discipline (with formal promotion criteria) |
| QS-05 | AI-assisted code review expectations |
| QS-06 | Test data management and environment strategy |
| QS-07 | Performance regression testing |
| QS-08 | Contract and integration testing |

## Why use this pack

The agnostic [`qa-core`](../../contexts/qa-core/CONTEXT.md) defines the QA persona's scope, the QA Verification Loop, and the standards-enforcement matrix doctrine — but it does **not** ship a starter set of QS standards. This pack is that starter set, ready for the QA persona to fold into its Quality Plan.

A project that adopts this pack gains:

- A consistent "evidence per acceptance criterion" bar (QS-01).
- Integration / smoke / contract test discipline (QS-02 / QS-03 / QS-08).
- A formal CI-promotion process and flake-quarantine policy (QS-04).
- Explicit AI-assisted review expectations — vital with LLM-authored code (QS-05).
- Test-data and environment hygiene (QS-06).
- Performance-regression baselines and a path to automated perf CI (QS-07).

## Adoption (15 minutes)

1. Copy `standards/QS-*.md` into your project's standards collection.
2. Add the matrix rows from [`STANDARDS-REGISTRY.md`](STANDARDS-REGISTRY.md) to your `standards-enforcement-matrix.md`.
3. Customize the validation matrix in [QS-01](standards/QS-01-verification-evidence-and-acceptance-coverage.md) and the critical-path journey table in [QS-03](standards/QS-03-smoke-and-manual-journey-verification.md) for your stack.
4. Reference these standards from your QA persona's Quality Plan.

## Tier mapping

| Tier | What this pack contributes |
|------|----------------------------|
| `lightweight` / `minimal` | QS-01, QS-02, QS-04, QS-05 (basics). Defer QS-07 (perf CI) and QS-08 (formal contract testing). |
| `standard` | All eight, with CI-enforced lint/static/unit/integration; formal CI promotion process. |
| `enterprise` | All eight, with CI-enforced perf regression (Lighthouse CI / k6 / query benchmarks) and consumer-driven contracts (Pact). |

## Source attribution

Disidentified from a real project layer (see [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) for the source). The originals (`HM-QS-01..07` + `HM-TEST-01`) reference Bitbucket Pipelines, PHPUnit, Pnpm, Lighthouse, and ClickHouse specifics; this pack abstracts the principles for any CI / test-runner / OLAP combination while preserving every concrete control.
