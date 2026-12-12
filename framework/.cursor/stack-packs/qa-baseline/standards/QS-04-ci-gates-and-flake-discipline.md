# QS-04 — CI gates and flake discipline

**Applies to:** all changes that rely on CI, local validation, or repeated retries to claim confidence.
**Enforcement:** `peer-review` (QA + Architect on promotion) + `automated:ci-config-lint` (verify the project's `bitbucket-pipelines.yml` / `.github/workflows/*.yml` / `.gitlab-ci.yml` matches the documented gate list).
**Tier alignment:** required across all tiers; the formal promotion criteria are `tier: standard` and above.

## Intent

Govern the difference between:

- a **real quality gate** (CI-enforced, blocks merge)
- a **local-only expectation** (engineer is expected to run; not enforced)
- a **flaky signal** (must not be silently retried into acceptance)

## Rules

1. **Do not imply a gate is enforced** if it only ran locally. Use the validation matrix in [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) to distinguish.
2. If CI fails, capture the **failing gate and the resolution** rather than summarizing with "CI is green now."
3. If a check is flaky, **note the flake and create a follow-up item**; do not normalize repeated retries without explanation.
4. If a risky change lacks a suitable gate, that gap belongs in the Completion Report.

## CI promotion criteria

A local-only check should be promoted to a CI-enforced gate when it meets all of:

| Criterion | Threshold |
|-----------|-----------|
| **Stability** | < 2% flake rate over the last 30 days of local runs (or initial CI trial period) |
| **Speed** | Adds < 5 minutes to the PR pipeline (including setup) |
| **Independence** | Requires no external service calls, staging credentials, or shared mutable state |
| **Value** | Catches a class of defect that has escaped review at least once, OR guards a High / Critical-tier surface per [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) |

### Promotion process

1. Engineer or QA proposes the promotion in a PR or completion report, citing the criteria above.
2. Architect reviews pipeline impact (total CI time, parallelization options).
3. If approved, add the step to the CI config, add a row to the [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) validation matrix, and update this shard's project-layer baseline section.

## Flake taxonomy

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Test passes locally, fails in CI | Hidden dependency on local env, time zone, locale, network | Pin env in CI; mock external; use UTC |
| Test passes on retry without code change | Race condition, async timing, shared mutable state | Replace `sleep`/`setTimeout` with explicit waits; isolate state per test |
| Test fails sporadically across environments | Order-dependent state | Each test owns setup/teardown; randomize order in CI |
| Test fails after unrelated PR merges | Hidden coupling via shared fixture | Split shared fixture into per-test fixtures |
| Test takes > 30s and "sometimes times out" | Performance regression masked as flake | Profile; either accept the longer budget or fix the regression |

## Quarantine workflow

When a test is identified as flaky:

1. **Mark it as skipped or excluded** in the test runner config with a comment citing the follow-up item ID.
2. **Open a follow-up WU** to investigate. Do not let quarantined tests accumulate without owners.
3. **Re-enable** only when the root cause is fixed, not when "the flake hasn't fired in a few days."

A high quarantine rate (> 5% of suite) is a Quality Plan red flag — the QA persona should escalate.

## Review questions

- Which checks were CI-enforced?
- Which checks were local-only?
- Did any check require retries or environment-specific workarounds?
- Is the current gate strong enough for the risk of the change?
- Should any local-only check be promoted based on the criteria above?

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — evidence mapping & validation matrix
- [QS-03](QS-03-smoke-and-manual-journey-verification.md) — manual/E2E smoke discipline
- Agnostic [`qa-core`](../../../contexts/qa-core/CONTEXT.md) — Quality Plan ownership
