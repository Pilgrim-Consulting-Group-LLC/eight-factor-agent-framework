# 8FA — Delivery workflows

Repo-local **CI, PR, merge, ship, and smoke-test** guidance. Adapted from Cursor Team Kit patterns; this folder is the **8FA-owned** reference for any codebase.

## What to use

1. [`SKILLS.md`](SKILLS.md) — delivery skill registry
2. [`REPO-COMMANDS.md`](REPO-COMMANDS.md) — **edit per repo** with real commands
3. [`agents/ci-watcher.md`](agents/ci-watcher.md) — optional CI monitoring

## Maintenance

1. When CI or scripts change, update **REPO-COMMANDS.md** first.
2. Keep **STACK.md** verifier gates aligned with REPO-COMMANDS.
3. Update skill docs when **this repo's** workflow changes.

## Adoption

New repo: run **adoption-assessment** after `install-framework.sh`.