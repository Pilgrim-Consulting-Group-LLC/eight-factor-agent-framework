# 8figure — Delivery workflows

This bundle contains repo-local **CI, PR, merge, ship, and smoke-test** guidance adapted from Cursor Team Kit patterns for 8figure.

## What to use

1. **This repo** — [`SKILLS.md`](SKILLS.md) for the delivery skill registry, [`REPO-COMMANDS.md`](REPO-COMMANDS.md) for the actual commands, and [`agents/ci-watcher.md`](agents/ci-watcher.md) for optional CI monitoring.
2. **Editor / plugin** — Cursor Team Kit can still provide similar built-in skills, but this folder is the 8figure-owned reference.

## Upstream basis and drift

This bundle is derived from **Cursor Team Kit** ideas and selectively aligned to 8figure paths.

- See [`UPSTREAM.md`](UPSTREAM.md) for the source plugin/cache reference and adaptation note.
- Keep 8figure commands authoritative over upstream examples when they differ.

## Maintenance

1. When adding CI or scripts, update **REPO-COMMANDS.md** first.
2. Update **8FA-QS-01** / related QA shards if the verification model changes.
3. Update skill docs here when the actual workflow changes, not just when upstream changes.
