# Knowledge base — team setup

## Per-workspace checklist

1. Create or designate a Google Drive folder for shared docs.
2. Set `GOOGLE_DRIVE_FOLDER_ID` in team docs or each developer's shell profile (not in git).
3. Copy this skill into `.cursor/skills/knowledge-base/` when adopting the 8FA framework.
4. On first use, run sync only after the user confirms download.

## Cache layout

```
<workspace>/
  knowledge-base/          # synced content (gitignored everywhere)
  .kb-tooling/venv/        # gdown / optional tooling
  your-repo/
    .cursor/skills/knowledge-base/
```

## Multi-repo monorepos

All repos under the same workspace folder share one cache. Point agents at the
same workspace parent so paths resolve consistently.