# Stack Pack — `qa-baseline` — Standards Registry

> Eight cross-stack QA standards (QS-01..QS-08) covering verification evidence, integration testing, manual journeys, CI gates, AI-assisted review, test data management, performance regression, and contract testing. Each row drops into your project's [`standards-enforcement-matrix.md`](../../contexts/pm-framework-core/templates/standards-enforcement-matrix.md).

## Pack metadata

| Field | Value |
|-------|-------|
| Pack id | `qa-baseline` |
| Pack scope | Cross-stack QA discipline (evidence, integration, smoke, CI, AI review, test data, performance, contract) |
| Pack version | 1.0.0 |
| Source | Promoted from a real project layer (preserved verbatim under [`.cursor/examples/project-layers/heatmap/`](../../examples/project-layers/heatmap/) as `HM-QS-01..07` + `HM-TEST-01`) and disidentified for general use |
| Default tier alignment | All tiers; full validation matrix and CI promotion criteria are `tier: standard`+; perf-CI and contract-CI rows are `tier: standard`+ |

## Standards in this pack

| Standard ID | Title | Default `enforcement` | Tier gate |
|-------------|-------|-----------------------|-----------|
| **QS-01** | [Verification evidence and acceptance coverage](standards/QS-01-verification-evidence-and-acceptance-coverage.md) | `peer-review` (QA + Engineer) + `automated:integration-test` for `verifier_command` | All tiers; full matrix `tier: standard`+ |
| **QS-02** | [Integration testing and data isolation](standards/QS-02-integration-testing-and-data-isolation.md) | `peer-review` (QA) + `automated:integration-test` | All tiers when WU touches > 1 layer |
| **QS-03** | [Smoke and manual journey verification](standards/QS-03-smoke-and-manual-journey-verification.md) | `peer-review` + `manual-audit:per-PR` (high-risk WUs); aspirational `automated:e2e` | All tiers when user-facing surface changes |
| **QS-04** | [CI gates and flake discipline](standards/QS-04-ci-gates-and-flake-discipline.md) | `peer-review` (QA + Architect on promotion) + `automated:ci-config-lint` | All tiers; formal promotion `tier: standard`+ |
| **QS-05** | [AI-assisted code review expectations](standards/QS-05-ai-assisted-code-review-expectations.md) | `peer-review` + `manual-audit:per-PR` for AI-authored framework changes | All tiers |
| **QS-06** | [Test data management and environment strategy](standards/QS-06-test-data-management-and-environment-strategy.md) | `peer-review` (QA) + `manual-audit:quarterly` | All tiers; environment matrix `tier: standard`+ |
| **QS-07** | [Performance regression testing](standards/QS-07-performance-regression-testing.md) | `peer-review` (QA + Architect) + `automated:lighthouse-ci\|k6\|jmeter\|<query-benchmark>` (when wired) | When perf-sensitive surface changes; CI perf `tier: standard`+ |
| **QS-08** | [Contract and integration testing](standards/QS-08-contract-and-integration-testing.md) | `peer-review` + `automated:contract-test\|schema-validation` (Pact / OpenAPI / JSON Schema) | When API contracts exist; mandatory `tier: standard`+ |

## How to adopt this pack in a real project

1. **Copy** `standards/QS-*.md` into your project's standards collection at `.cursor/contexts/{your-project}-standards/standards/QS-*.md`.
2. **Add the rows** above to `docs/projects/{slug}/standards-enforcement-matrix.md`. Replace `automated:<tool>` placeholders with the actual tools you've wired (`pytest`, `vitest`, `phpunit`, `jest`, `lighthouse-ci`, `pact-broker`, etc.).
3. **Customize the [QS-01](standards/QS-01-verification-evidence-and-acceptance-coverage.md) validation matrix** for your stack (which lint / static / unit / build / smoke / perf commands you actually run).
4. **Customize the [QS-03](standards/QS-03-smoke-and-manual-journey-verification.md) critical-path journey table** with your project's actual journeys.
5. **Wire each `automated:*` row** to a real CI step. The QS-04 promotion criteria gate when a local-only check graduates to a CI-enforced gate.
6. **For the QA persona to author its Quality Plan**, use these standards as the foundation — see the agnostic [`qa-core`](../../contexts/qa-core/CONTEXT.md) handoff protocol.

## Companions

- **`solid-cross-stack`** — testability is the cleanest mechanical signal of SOLID-DIP compliance.
- **`security-baseline-web`** — many QS rows reference SEC standards (SEC-02 negative cases in QS-02; SEC-04 in QS-06).
- **`simplicity-audit-pack`** — over-engineered test infra is itself a QS-05 anti-pattern.

## Versioning

Semver. **Major** = breaking change to standard ID, mandatory checklist rows, or default `enforcement`. **Minor** = new optional content. **Patch** = wording, examples, anti-patterns.
