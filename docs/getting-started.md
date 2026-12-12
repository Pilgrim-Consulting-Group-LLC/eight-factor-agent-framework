# Getting started

## Prerequisites

- [Cursor](https://cursor.com) with project rules and agent skills enabled
- Bash, `rsync`, and `rg` (ripgrep) for validation scripts

## 1. Obtain the framework

```bash
git clone https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework.git
cd eight-factor-agent-framework
./scripts/validate-framework.sh
```

## 2. Install into your application repo

```bash
./scripts/install-framework.sh --target ~/src/my-app
```

This merges `framework/.cursor` into `my-app/.cursor`. Existing files with the same path are overwritten — commit or back up first.

## 3. Configure stack profile

Edit `.cursor/STACK.md` (created from `STACK.template.md` on install): paths, verifier commands, database engine, enabled packs.

```bash
/path/to/eight-factor-agent-framework/scripts/qa-target-repo.sh --target .
```

## 4. Initialize local-only state

```bash
cd ~/src/my-app
cp .cursor/registers/projects.template.json .cursor/registers/projects.json
# Edit PROJECT-REGISTER from template when starting a program of work
```

Keep `projects.json` and filled registers **out of git** (add to `.gitignore` if your team stores them locally).

## 5. Configure optional knowledge base

```bash
export GOOGLE_DRIVE_FOLDER_ID="your-team-folder-id"
# Document the ID in reference.md for your org; never commit secrets.
```

Agents will only sync when the user explicitly approves running `sync-knowledge-base.sh`.

## 6. Invoke personas in Cursor

- Mention the role: e.g. “Act as senior PM and run project inception.”
- Or pin rules: enable `senior-pm.mdc` for the session.
- Skills load automatically when descriptions match the task.

Read `framework/.cursor/ORCHESTRATION.md` for multi-agent sprint flows.