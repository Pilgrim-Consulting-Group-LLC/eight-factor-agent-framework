# Integrate into a new repository

## Bootstrap

```bash
FRAMEWORK=~/src/eight-factor-agent-framework
APP=~/src/new-product

mkdir -p "$APP"
cd "$APP" && git init

$FRAMEWORK/scripts/install-framework.sh --target "$APP"
```

## Recommended `.gitignore` additions

```
.cursor/registers/projects.json
.cursor/registers/PROJECT-REGISTER.md
knowledge-base/
.kb-tooling/
```

## Stack pack selection

Enable packs by referencing them from architect/engineer skills or copying pack README guidance into your ADR folder. Default install includes all packs under `.cursor/stack-packs/`.

## First sprint

1. **senior-pm** — `project-inception` + `project-register` skills → fill register from template.
2. **senior-architect** — solution shapes under `contexts/senior-architect/patterns/`.
3. **senior-engineer** — `implement-unit` + `standards-check`.
4. **senior-qa** / **senior-security-manager** — autonomous verification skills before merge.

## CI hook (optional)

Copy `standards-checks/run.sh` invocation into your pipeline for Semgrep rules under `.cursor/standards-checks/semgrep/`.