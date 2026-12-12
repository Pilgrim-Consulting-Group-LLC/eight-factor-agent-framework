# Syncing upstream framework into a product repo

## Option A — Install script (recommended)

```bash
FRAMEWORK=~/src/eight-factor-agent-framework
$FRAMEWORK/scripts/install-framework.sh --target ~/src/my-app
# Re-apply local STACK.md / REPO-COMMANDS.md edits if needed (back up first)
```

## Option B — Git submodule

```bash
cd ~/src/my-app
git submodule add https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework.git tools/8fa-framework
tools/8fa-framework/scripts/install-framework.sh --target .
```

Pin submodule to a release tag (`v1.1.0`) for stability.

## Option C — Vendor copy with rsync

```bash
rsync -a --exclude 'registers/projects.json' \
  ~/src/eight-factor-agent-framework/framework/.cursor/ \
  ~/src/my-app/.cursor/
```

Use `--dry-run` first. Never use `--delete` unless you intend to remove local-only skills.

## After every sync

1. `./scripts/qa-target-repo.sh --target .`
2. Diff `STACK.md` and `REPO-COMMANDS.md` against backup
3. Run your normal CI pipeline