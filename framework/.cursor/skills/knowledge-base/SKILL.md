---
name: knowledge-base
description: >-
  Reads shared project context from a team document store (Google Drive or local
  mirror) configured per workspace. Use when the user mentions the knowledge
  base, or needs domain context, specs, requirements, or architecture notes.
  Downloading is strictly opt-in — never sync automatically.
---

# Knowledge Base

Teams often keep specs and architecture notes outside git. This skill reads from
a **workspace-level cache** (sibling of your repos) and can refresh it only when
the user explicitly asks.

## Golden rule: downloading is opt-in

- If the cache exists, read it directly.
- **NEVER** run sync or cloud commands without explicit user confirmation.

## Configuration

Set in your repo or shell environment:

| Variable | Purpose |
|----------|---------|
| `GOOGLE_DRIVE_FOLDER_ID` | Drive folder ID for `gdown` sync |
| `KNOWLEDGE_BASE_REMOTE` | Optional `rclone` remote name (default: `gdrive`) |

Document your folder ID in `.cursor/skills/knowledge-base/reference.md` (not committed secrets).

## Paths (outside git)

Relative to the **workspace folder** (parent directory that contains this repo):

| Item | Path |
|------|------|
| Shared cache | `<workspace>/knowledge-base/` |
| Tooling venv | `<workspace>/.kb-tooling/venv` |
| Sync script | `.cursor/skills/knowledge-base/scripts/sync-knowledge-base.sh` |

## Reading the cache

Use `Glob` / `Grep` / `Read` under `<workspace>/knowledge-base/`.

## Sync (user must approve first)

```bash
export GOOGLE_DRIVE_FOLDER_ID="your-folder-id"
".cursor/skills/knowledge-base/scripts/sync-knowledge-base.sh"
# Or: sync-knowledge-base.sh --rclone
```

See `reference.md` for onboarding checklist for new repos.