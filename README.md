# Eight-Factor Agent (8FA) Framework

Enterprise-grade **Cursor agent instructions** for multi-persona software delivery: PM, architect, engineer, QA, security, DBA, initiative orchestration, standards enforcement, and stack-specific packs.

Extracted and generalized from production use on full-stack web products. The portable core lives under `framework/`; product-specific extensions live under `overlays/`.

## What you get

| Layer | Contents |
|-------|----------|
| **Personas** | Cursor rules (`.mdc`) + `contexts/*/CONTEXT.md` for senior PM, architect, engineer, QA, security, DBA, initiative manager, vibe-coder |
| **Skills** | 100+ `SKILL.md` playbooks (sprint planning, verification, security reviews, implementation units, etc.) |
| **Orchestration** | State machine docs, handoff protocols, delivery workflows |
| **Stack packs** | Security baseline, QA baseline, SOLID cross-stack, simplicity audit |
| **Tooling** | Standards checks (Semgrep + UX rule pack), optional knowledge-base sync skill |
| **Overlays** | Reference `studio-commander` overlay (DevOps deploy skills, SC UX, generator) — scrub before use outside your org |

## Quick start

```bash
git clone https://github.com/Pilgrim-Consulting-Group-LLC/eight-factor-agent-framework.git
cd eight-factor-agent-framework
./scripts/validate-framework.sh

# Install into an existing repo (merge copy)
./scripts/install-framework.sh --target /path/to/your-repo
```

Open the repo in **Cursor**. Persona rules under `.cursor/rules/` activate by filename/glob; skills are loaded when relevant per skill `description` frontmatter.

## Documentation

| Doc | Topic |
|-----|--------|
| [docs/architecture.md](docs/architecture.md) | Layout, personas, dependencies |
| [docs/getting-started.md](docs/getting-started.md) | First-time setup |
| [docs/integrate-new-repo.md](docs/integrate-new-repo.md) | Greenfield bootstrap |
| [docs/integrate-existing-repo.md](docs/integrate-existing-repo.md) | Brownfield adoption |
| [docs/customization.md](docs/customization.md) | New skills, personas, overlays |
| [docs/governance.md](docs/governance.md) | Versioning, contributions, security |
| [docs/AUDIT-FINDINGS.md](docs/AUDIT-FINDINGS.md) | Source audit notes |
| [framework/.cursor/HOW-THE-FRAMEWORK-WORKS.md](framework/.cursor/HOW-THE-FRAMEWORK-WORKS.md) | Runtime behavior (in-tree) |

## Repository layout

```
framework/.cursor/     # Portable assets (copy this into projects)
overlays/              # Optional product extensions
scripts/               # extract, sanitize, validate, install
docs/                  # Adoption guides
.github/               # CI validation
```

## License

MIT — see [LICENSE](LICENSE). Attribution: derived from internal 8-Factor / Studio Commander agent work; sanitized for reuse.

## Security

Do not commit live `registers/projects.json`, Drive folder IDs, or credentials. Run `./scripts/validate-framework.sh` before release. See [SECURITY.md](SECURITY.md).