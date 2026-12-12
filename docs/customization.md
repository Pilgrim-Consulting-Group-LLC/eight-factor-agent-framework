# Customization and extension

## Add a skill

1. Create `contexts/<persona>/skills/<your-skill>/SKILL.md`.
2. Add YAML frontmatter with `name` and `description`.
3. Link from `contexts/<persona>/SKILLS.md` or `INDEX.md` if present.
4. Run `../../scripts/validate-framework.sh` from a framework checkout (or port checks).

## Add a persona

1. `rules/<persona>.mdc` — globs, always-on constraints, skill pointers.
2. `contexts/<persona>/CONTEXT.md` — role charter, inputs/outputs, escalation.
3. Optional `handoff-protocols/` for cross-persona prompts.

## Team overlay in your repo

```
your-repo/.cursor/
  overlays/team-name/   # optional; merge via install script pattern
```

Keep portable skills in sync with upstream 8FA; keep employer-specific deploy steps in overlay only.

## Stack packs

Add a directory under `stack-packs/<pack-name>/` with `README.md`, `STANDARDS-REGISTRY.md`, and `standards/*.md`. Reference pack IDs from security/QA skills.