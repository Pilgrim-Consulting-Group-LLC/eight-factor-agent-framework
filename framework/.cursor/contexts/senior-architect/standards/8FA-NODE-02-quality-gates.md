# 8FA-NODE-02 — Node.js quality gates (lint, type-check, tests)

**Stack:** Node.js services and scripts  
**Evidence:** ESLint, TypeScript compiler, test runner (Jest or Vitest)

## Intent

Define the minimum quality bar for Node.js code: what tools run, when they run, and what a passing build means.

## Commands (canonical)

```bash
npm run lint          # ESLint
npm run typecheck     # tsc --noEmit
npm run test          # unit tests
npm run test:ci       # tests with coverage (CI)
```

Adjust command names to match the project's `package.json` scripts. Document deviations in the project README.

## Rules

1. **ESLint with TypeScript rules.** Use `@typescript-eslint/recommended` or equivalent. Enable `no-explicit-any` as a warning minimum.
2. **Type-checking is not optional.** `tsc --noEmit` must pass before merge. Do not suppress errors with `@ts-ignore` unless accompanied by a comment explaining why and a ticket to fix.
3. **Test runner.** Use Jest or Vitest consistently within a project. Do not mix test frameworks.
4. **Pre-commit quality.** At minimum, lint + type-check on changed files before PR. Full test suite in CI.
5. **No `any` proliferation.** Prefer `unknown` with type narrowing. Track `any` count and do not increase it without justification.
6. **Dependency audit.** Run `npm audit` periodically. Critical/high vulnerabilities block merge unless explicitly accepted with a timeline to fix.

## Policy

1. New code must pass lint + type-check + tests before merge.
2. Coverage should not decrease on changed files. Aim for ≥ 70% on business logic modules.
3. Fix new lint violations rather than disabling rules. Disabling a rule requires a code comment explaining the exception.
4. **Code formatting.** Use Prettier (or the project's configured formatter) for consistent style. If a Node.js project shares the repo's Prettier config, run it. If no formatter is configured yet, adopt the same Prettier config as `frontend/` for consistency. Formatting is a pre-commit concern, not a review concern — automate it.

## Companions

- **8FA-NODE-01** — project structure and TypeScript configuration.
- **8FA-NODE-05** — testing strategy depth.
- **8FA-NODE-07** — dependency management and monorepo integration.
- **8FA-FE-02** — frontend ESLint/Prettier (shared patterns).
- **8FA-SEC-06** — supply-chain and dependency review.
- **8FA-QS-04** — CI gates and flake discipline.
