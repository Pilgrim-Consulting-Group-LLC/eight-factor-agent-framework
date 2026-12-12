# Architecture

## Design goals

1. **Portable core** — `framework/.cursor` installs as a drop-in `.cursor` tree without product URLs, credentials, or org paths.
2. **Overlays** — Optional `overlays/<name>/` merges product-specific rules/skills (DevOps runbooks, branded UX) without polluting the core.
3. **Discoverability** — Each skill is a directory with `SKILL.md` and YAML frontmatter (`name`, `description`) for Cursor skill discovery.
4. **Persona pairing** — Each major persona has:
   - A Cursor rule: `rules/<persona>.mdc` (activation + constraints)
   - A context package: `contexts/<persona>/` (`CONTEXT.md`, `skills/`, templates)

## Major directories (under `framework/.cursor`)

| Path | Role |
|------|------|
| `rules/` | Cursor rule files tied to personas and gates |
| `contexts/` | Persona home directories and skill libraries |
| `state-machine/` | Delivery phase definitions and transitions |
| `registers/` | Project register **templates** and JSON schema (live data stays local) |
| `stack-packs/` | Cross-cutting standards bundles (SEC-*, QS-*, SOLID, simplicity) |
| `standards-checks/` | Runnable Semgrep + markdown UX checks |
| `skills/knowledge-base/` | Optional external doc sync (opt-in download) |

## Relationships

```mermaid
flowchart TB
  subgraph cursor [Cursor IDE]
    Rules[rules/*.mdc]
    Skills[SKILL.md libraries]
  end
  Rules --> Contexts[contexts/*/CONTEXT.md]
  Contexts --> Skills
  Skills --> StackPacks[stack-packs]
  Skills --> StateMachine[state-machine]
  Registers[registers/templates] --> PM[senior-pm skills]
```

## Naming conventions

- Skills: `contexts/<persona>/skills/<kebab-name>/SKILL.md`
- Rules: `rules/<persona-or-gate>.mdc`
- Standards: `stack-packs/<pack>/standards/<ID>-<slug>.md`

## Metadata

Every `SKILL.md` should start with:

```yaml
---
name: skill-id
description: >-
  One paragraph for discovery — when the agent should load this skill.
---
```

## What we intentionally excluded from the portable core

- Live `projects.json` / PROJECT-REGISTER with client names
- Product DevOps deploy skills and infrastructure hostnames (moved to `overlays/studio-commander`)
- SC-only UX / generator / prototype engineer contexts (overlay)
- Hard-coded Google Drive folder IDs and database credentials (replaced with env placeholders)