# SEC-06 — Dependencies and supply-chain review

**Applies to:** new or upgraded packages (npm / yarn / pnpm, composer, pip / poetry / uv, nuget, cargo, gem, go modules), especially libraries with network, auth, crypto, browser-execution, scraping, or data-processing reach.
**Enforcement:** `peer-review` (security manager) + `automated:<lockfile-policy-tool>` (`npm audit`, `pnpm audit`, `composer audit`, `pip-audit`, `dotnet list package --vulnerable`, `cargo audit`, etc.) + optional `automated:dependabot|renovate` for vulnerable-version detection.
**Tier alignment:** required across all tiers when adding / upgrading deps; the SBOM / pin policy is `tier: standard` and above.

## Rules

1. New dependencies must have a **clear reason to exist** and must not duplicate capability already in the repo.
2. Packages that touch **auth, crypto, network access, browser execution, scraping, or data export** deserve explicit review.
3. **Lockfiles are part of the review surface** — dependency changes without lockfile accountability are incomplete.
4. If the package materially **increases blast radius**, the review must say what the **fallback or rollback path** is.
5. The audit command for the project's package manager(s) must be wired into CI; any new high / critical vulnerability fails the build.
6. (Tier `standard` and above) — pin direct dependencies to an exact version OR to a minor-range with weekly-cadence Dependabot / Renovate updates. Avoid open-ended `^` / `~` ranges on cryptography, auth, and HTTP libraries.

## Review prompts

- Why is this package needed?
- Does the repo already have equivalent capability?
- Does it affect auth, network access, crypto, browser execution, or secrets?
- What is the fallback if the dependency misbehaves or introduces a security issue?
- Is the package actively maintained? (commit cadence, open-issue ratio, security-policy file present)
- Is the package's GitHub / source URL the canonical one (typosquatting check)?

## Expected evidence

- Dependency rationale in PR or completion report.
- Package risk note for high-impact libs (network, auth, crypto, browser).
- Audit command output captured in CI logs.

## Companions

- **SEC-05** — input / outbound trust (libraries that perform outbound calls inherit SEC-05 obligations)
- **SEC-08** — secrets / environment handling when the dependency uses credentials
- **`qa-baseline`** stack pack — CI gate truthfulness
