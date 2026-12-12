---
name: adoption-assessment
description: >-
  Assess how 8FA fits an existing repository: inventory AI config, detect stack,
  find conflicts, and propose a selective install or improvement plan. Use when
  adopting the framework, onboarding a new repo, or QA-ing framework install.
---

# Skill: Adoption assessment

## Goal

Produce an actionable plan so 8FA helps **this** codebase without breaking existing workflows or duplicating instructions.

## Steps

1. **Inventory existing AI assets**
   - `.cursor/` (rules, skills, agents)
   - `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, root `RULE*.md`
   - Note overlaps with 8FA personas (PM, architect, engineer, QA, security)

2. **Stack profile**
   - Read or draft `.cursor/STACK.md` from `STACK.template.md`
   - Record verifier commands the repo actually uses (from `package.json`, `Makefile`, `.github/workflows`)

3. **Run mechanical QA** (when framework repo is available locally)

   ```bash
   /path/to/eight-factor-agent-framework/scripts/qa-target-repo.sh --target .
   ```

4. **Recommend adoption tier**

   | Tier | Contents |
   |------|----------|
   | A — Minimal | `delivery-workflows`, `senior-security-manager`, `security-baseline-web`, `qa-baseline` |
   | B — Delivery | Tier A + `senior-pm`, `senior-engineer`, `senior-qa`, `state-machine/` |
   | C — Full | Tier B + architect, DBA (if DB), initiative manager, standards-checks |

5. **Conflict resolution**
   - If duplicate rule names: rename local or disable one; document in STACK.md
   - If engineer instructions contradict: keep product truth in STACK.md § Custom conventions; trim portable skills to reference STACK

6. **Improvement backlog**
   - Missing REPO-COMMANDS.md entries
   - Missing `.gitignore` for `registers/projects.json`
   - Semgrep rules not wired in CI
   - Skills without STACK-aware verifier gates

## Output contract

Deliver a short markdown report:

- **Stack summary** (languages, key paths)
- **Current AI coverage** (what exists today)
- **Recommended tier** and rsync/install commands
- **Top 5 improvements** the framework enables (specific files or workflows)
- **Risks** (secrets, overwrites, angular-only UX rules on non-Angular repos)