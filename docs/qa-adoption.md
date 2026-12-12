# QA and adoption playbook

Give this checklist to anyone rolling out 8FA across repositories.

## Framework repo (maintainers)

```bash
./scripts/qa-framework.sh
./scripts/generate-catalog.sh   # refresh framework/catalog.json
```

CI runs `validate-framework.sh` on every PR; run full QA before tagging releases.

## Each target application repo

```bash
git clone https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework.git
./eight-factor-agent-framework/scripts/install-framework.sh --target /path/to/app
./eight-factor-agent-framework/scripts/qa-target-repo.sh --target /path/to/app --report /tmp/8fa-qa.md
```

### Required human edits after install

1. **`.cursor/STACK.md`** — paths, verifier commands, enabled packs
2. **`REPO-COMMANDS.md`** — real `gh`, `npm`, `dotnet`, CI commands for this repo
3. **`.gitignore`** — registers and knowledge-base paths (install script prints reminders)

### Cursor session

1. Enable **`framework-adoption.mdc`** for the first session (optional).
2. Run skills **adoption-assessment** → **codebase-improvement-audit**.
3. Implement top improvements in priority order; avoid merging conflicting legacy `AGENTS.md` without a plan.

## Tiered rollout

| Tier | Audience | Contents |
|------|----------|----------|
| A | All repos | Security + QA personas, delivery-workflows |
| B | Active products | + PM, engineer, architect, state-machine |
| C | Data-heavy | + DBA persona, standards-checks in CI |

## Angular vs other frontends

`standards-checks/rules/8fa-ux` assumes Angular. For React/Vue/Svelte, use SEC/QS/SOLID packs and your own ESLint rules; do not enable 8fa-ux Semgrep rules.