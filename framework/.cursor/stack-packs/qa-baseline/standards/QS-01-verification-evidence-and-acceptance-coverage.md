# QS-01 — Verification evidence and acceptance coverage

**Applies to:** all changes; strongest expectations when acceptance criteria, manual verification, and CI / local evidence must be reconciled.
**Enforcement:** `peer-review` (QA + Engineer) + `automated:integration-test` for the `verifier_command` defined in WU §13.1.
**Tier alignment:** required across all tiers. The validation matrix is required for `tier: standard` and above.

## Intent

This is the entry shard for the QA lane. It answers:

- How does each acceptance criterion map to evidence?
- Which gates are CI-enforced vs local-only vs manual?
- How is a partial verification recorded honestly?

It pairs with the agnostic core's [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md) and [`work-unit.md`](../../../contexts/pm-framework-core/templates/work-unit.md) §0 / §13.1 (`verifier_command` + `acceptance_ids[]`).

## Verification evidence rules

1. **Every acceptance criterion (AC-N) declared in WU §0 `acceptance_ids[]` MUST be matched to evidence in the Completion Report.**
2. Evidence MUST name the **exact command, browser flow, API path, or dataset** used.
3. If verification is partial, **say what was not covered and why**.
4. Do not label a change "verified" only because lint / static analysis passed.
5. The Completion Report MUST list every `automated:*` row from the standards-enforcement matrix that applies, plus its run output / link.

## Validation matrix (tier-gated)

Adopters must replace the placeholder commands with their stack's actual commands and ship the table in their project layer.

| Stack family | Command (project-layer fills in) | CI-enforced? | Evidence in Completion Report |
|--------------|----------------------------------|--------------|--------------------------------|
| Lint / format | `<lint-cmd>` | Yes (`tier: standard`+) | Pass/fail; only paste output if troubleshooting |
| Static analysis / type check | `<static-cmd>` (e.g. `tsc --noEmit`, `phpstan`, `mypy`, `ruff`, `dotnet build /warnaserror`) | Yes (`tier: standard`+) | Pass/fail |
| Unit / component tests | `<unit-test-cmd>` | Yes if stable + < 5 min (per [QS-04](QS-04-ci-gates-and-flake-discipline.md)) | Test count + pass/fail; paste failures |
| Integration tests | `<integration-test-cmd>` | Yes when stable | Tests run + pass/fail; data-isolation note per [QS-02](QS-02-integration-testing-and-data-isolation.md) |
| Build / bundle | `<build-cmd>` | When build-impacting changes | Bundle size delta if relevant per [QS-07](QS-07-performance-regression-testing.md) |
| Smoke / manual journey | per [QS-03](QS-03-smoke-and-manual-journey-verification.md) | No (manual until automation exists) | Journey list + outcome per AC-N |
| Performance regression | per [QS-07](QS-07-performance-regression-testing.md) | When perf-sensitive surface | Metrics + budget pass/fail |

## Pre-merge expectations by risk tier

| Risk tier | Typical change | Required evidence |
|-----------|----------------|-------------------|
| **Low** | Docs, copy, format-only | None beyond CI lint |
| **Medium** | Logic in one layer; small UI or API change | Unit tests pass; one AC-linked check if user-visible |
| **High** | Cross-stack, API contract, auth, tenant, migration, or data path | Unit + integration tests; at least one journey + risky API/data note per [QS-03](QS-03-smoke-and-manual-journey-verification.md) |
| **Critical** | Core domain queries, payment paths, security-critical logic | Full integration; mandatory Architect / Security sign-off per project's matrix |

If you cannot meet a tier's bar, **say so in the Completion Report** and cite the gap. Per the agnostic [`engineer-core` working contract](../../../contexts/engineer-core/CONTEXT.md), an honest gap is acceptable; a silent skip is not.

## Flake policy

If a test is flaky, **quarantine with a follow-up item**; do not silently retry without noting it. See [QS-04](QS-04-ci-gates-and-flake-discipline.md).

## Companions

- **QS-02..QS-08** in this pack
- Agnostic [`completion-report.md`](../../../contexts/pm-framework-core/templates/completion-report.md) — the primary evidence artifact
- Agnostic [`work-unit.md`](../../../contexts/pm-framework-core/templates/work-unit.md) §0 / §13.1 — `acceptance_ids[]` + `verifier_command`
- **`solid-cross-stack`** — testability is the cleanest mechanical signal of SOLID-DIP compliance
