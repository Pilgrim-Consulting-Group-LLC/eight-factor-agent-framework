---
name: codebase-improvement-audit
description: >-
  Cross-cutting audit of a repository for quality, security, delivery, and AI
  instruction hygiene. Suggests concrete improvements and maps them to 8FA skills
  and stack packs. Use for brownfield onboarding or periodic health reviews.
---

# Skill: Codebase improvement audit

Stack-agnostic review. Always read `.cursor/STACK.md` first.

## Dimensions

| Area | Look for | 8FA mapping |
|------|----------|-------------|
| **Security** | Hardcoded secrets, missing authz tests, weak CI | `senior-security-manager`, SEC-* pack, `secrets-config-review` |
| **Testing** | Flaky CI, missing smoke path, low critical-path coverage | `senior-qa`, QS-* pack, `ci-gates-review` |
| **Architecture** | Cross-module imports, god files, missing boundaries | `senior-architect`, SOLID pack, `simplicity-audit` |
| **Delivery** | No PR template, unclear verify steps | `delivery-workflows`, update `REPO-COMMANDS.md` |
| **AI hygiene** | Stale AGENTS.md, conflicting rules | `adoption-assessment`, `STACK.md` |
| **DB** | Ad-hoc migrations, missing backup story | `senior-dba` skills (if applicable) |

## Process

1. Scan repo structure (build files, CI workflows, deploy folders).
2. Run verifiers from STACK.md; note failures as improvement items.
3. Optional: `.cursor/standards-checks/run.sh` if Semgrep is installed.
4. Prioritize: **P0** security/data loss, **P1** CI/regression risk, **P2** maintainability, **P3** polish.

## Output

Numbered improvement list with:

- Finding (evidence: path or command output)
- Suggested change (small, reviewable)
- Owner persona skill to execute
- Acceptance check

Do not implement P0–P1 without user confirmation on a production branch.