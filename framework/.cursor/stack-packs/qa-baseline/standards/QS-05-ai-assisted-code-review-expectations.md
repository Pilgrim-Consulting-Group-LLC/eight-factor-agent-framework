# QS-05 — AI-assisted code review expectations

**Applies to:** changes created or substantially shaped by AI assistance, including framework / docs work and application code.
**Enforcement:** `peer-review` (any reviewer) + `manual-audit:per-PR` (mandatory for AI-authored framework changes).
**Tier alignment:** required across all tiers; the framework-change subset is mandatory regardless of tier.

## Intent

AI assistance speeds delivery but increases the risk of:

- **invented conventions** (the model fabricates a function / file / command that doesn't exist)
- **shallow verification** (the model claims a check ran without running it)
- **misplaced abstractions** (clean-looking code in the wrong layer)
- **confident but wrong explanations** of repo behavior
- **scope creep dressed as completeness** (the model "improves" things outside the WU scope)

## Review expectations

1. **Verify that claimed commands, files, and flows exist** in this repo. If a Completion Report cites `npm run check-perf`, run it; if the script doesn't exist, the report is wrong.
2. **Prefer repo-specific examples** over generic best-practice language.
3. **Check for over-scoped or framework-shaped changes** that exceed the stated brief — the WU §0 `verifier_command` and `acceptance_ids[]` define the scope; anything beyond is non-WU work.
4. **Confirm that standards cited are the ones actually relevant** to the touched paths.
5. When a change introduces a new template, persona, workflow step, or shard, ask whether it **reduces engineer effort or only increases ceremony** — if the latter, push back per the simplicity counterweight (`simplicity-audit-pack`).

## Verification expectations

- Run or document the **real validation commands** for the touched stack (per [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) validation matrix).
- For docs / process changes, **verify cross-links and artifact flow** rather than assuming conceptual correctness is enough.
- For AI-authored standards or shards, **disidentification audit applies** — see the agnostic [`DISIDENTIFICATION-AUDIT.md`](../../../../DISIDENTIFICATION-AUDIT.md).

## Specific anti-patterns

| Anti-pattern | What to do |
|--------------|------------|
| AI cites file paths that don't exist | Reject the report; require re-verification |
| AI claims `tests pass` without showing output | Require actual command invocation evidence |
| AI invents a coding convention "as best practice" | Demand a precedent in this repo or a cited standard |
| AI adds a new abstraction "to be safe" | Apply the simplicity audit; remove if no second consumer exists |
| AI rewrites adjacent code "while we're here" | Reject the diff; ask for a focused revision |
| AI claims a regression-test file proves correctness when it only mocks | Require integration-level verification per [QS-02](QS-02-integration-testing-and-data-isolation.md) |

## Companions

- [QS-01](QS-01-verification-evidence-and-acceptance-coverage.md) — evidence and acceptance coverage
- **`simplicity-audit-pack`** — the YAGNI counterweight for AI-generated abstraction
- **`security-baseline-web/SEC-06`** — dependency / supply-chain review when AI introduces new packages
