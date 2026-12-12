# 8FA-NODE-07 — Dependency management, versioning, and monorepo integration

**Stack:** Node.js 24 + TypeScript — Express + tRPC server, scripts, agent / cron runners, integration workers, Vite client  
**Evidence:** `package.json` and lock files at the repo root and any workspaces, `pnpm` workspace config, `.nvmrc` or `engines.node`

## Intent

Standardize how Node.js dependencies are managed, versioned, and organized within the 8figure monorepo so that new packages are discoverable, supply-chain risk is contained, and build reproducibility is guaranteed.

## Rules

1. **Every deployable or testable Node.js artifact has its own `package.json`.** A standalone script that imports third-party modules must have a `package.json` in its directory (or in a shared workspace root). Do not rely on hoisted dependencies from a parent directory without an explicit workspace relationship.
2. **Pin dependency versions.** Use exact versions (`"zod": "3.22.4"`) or lock files to guarantee reproducible installs. Avoid unpinned ranges (`"^"`, `"~"`) in production dependencies unless the project has CI-enforced integration tests that catch breakage.
3. **Lock files are committed.** `package-lock.json` (npm) or `pnpm-lock.yaml` (pnpm) must be committed and kept up to date. PRs that change `package.json` without updating the lock file are incomplete.
4. **One package manager per workspace.** Do not mix npm and pnpm in the same workspace tree. Document the chosen manager in the project README and enforce via `packageManager` field or `engines` in `package.json`.
5. **Monorepo workspace setup.** When adding a new Node.js package (e.g. a separate worker, CLI, or shared library), use `pnpm` workspaces. Register the new package in the root workspace config. Do not create isolated dependency trees that duplicate shared packages.
6. **Separate production and dev dependencies.** `dependencies` contains only what the deployed artifact needs. Test runners, linters, type-check tools, and build-only packages belong in `devDependencies`.
7. **Node.js version pinning.** Specify the target Node.js version via `.nvmrc` or `engines.node` in `package.json`. All developers and CI run the same major version.
8. **New dependency justification.** Adding a new dependency requires a brief justification (in the PR description or commit message) covering: what it does, why an existing dependency or built-in module cannot serve the need, and its maintenance/download health. Cross-reference **8FA-SEC-06** for supply-chain review.
9. **Periodic dependency updates.** Run `npm outdated` or equivalent at least monthly. Critical/high security vulnerabilities block merge per **8FA-NODE-02** rule 6 and **8FA-SEC-06**.
10. **No phantom dependencies.** Every `import` or `require` must resolve to a package listed in the local `package.json`. Do not rely on transitive dependencies that happen to be installed by another package.

## Design guardrails

1. **Single Responsibility (S):** Each `package.json` owns one deployable or testable concern. A package that mixes a CLI tool, a long-running worker, and a shared library should be split.
2. **Interface Segregation (I):** Shared internal packages export only the functions consumers need. Do not create a "commons" package that every project depends on for unrelated utilities.
3. **Dependency Inversion (D):** Application code depends on the package's public API, not on its internal file paths. Use the `exports` field in `package.json` to control the public surface.

## Verification

- Every directory with Node.js code that imports third-party modules has a `package.json`.
- Lock file is committed and consistent with `package.json`.
- No phantom dependency warnings from `npm ls` or equivalent.
- `.nvmrc` or `engines.node` specifies the target Node.js version.
- New dependency additions include justification in the PR.

## Companions

- **8FA-NODE-01** — project structure and TypeScript configuration.
- **8FA-NODE-02** — quality gates (dependency audit).
- **8FA-SEC-06** — supply-chain and dependency review.
- **8FA-SA-01** — simplicity audit (avoid unnecessary dependencies).
