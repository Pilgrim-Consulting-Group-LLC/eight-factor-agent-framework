# Integrate into an existing repository

## Before you merge

1. **Inventory** your current `.cursor/` or `AGENTS.md` instructions.
2. **Backup**: `cp -a .cursor .cursor.backup-$(date +%Y%m%d)`.
3. **Dry run**:

```bash
/path/to/eight-factor-agent-framework/scripts/install-framework.sh \
  --target . --dry-run
```

## Selective adoption

You do not need the full tree:

| Need | Copy from framework |
|------|---------------------|
| Security reviews only | `contexts/senior-security-manager/` + `rules/senior-security-manager.mdc` + `stack-packs/security-baseline-web/` |
| QA gates | `contexts/senior-qa/` + `rules/senior-qa.mdc` + `stack-packs/qa-baseline/` |
| PM / delivery | `contexts/senior-pm/` + `state-machine/` + `rules/senior-pm.mdc` |

Use `rsync` with explicit paths instead of `install-framework.sh` when cherry-picking.

## Resolving conflicts

- **Duplicate rule names** — Rename your local rule or disable one in Cursor settings; prefer 8FA names for cross-team consistency.
- **Conflicting engineer standards** — Keep product-specific guidance in a new overlay under your repo (e.g. `.cursor/overrides/`) and document precedence in `CONTEXT.md`.
- **Registers** — Never overwrite an existing `projects.json`; merge JSON manually using `projects.schema.json`.

## Product overlay (Studio Commander example)

```bash
install-framework.sh --target . --overlay studio-commander
```

Review overlay files for hostnames and paths; replace with your environment variables before sharing outside your organization.

## Staying current

Track this framework as a git submodule or periodic vendor copy:

```bash
rsync -a --delete \
  ~/src/eight-factor-agent-framework/framework/.cursor/ \
  ./.cursor/
```

Use `--delete` only after reviewing the diff — it removes files not present in upstream.