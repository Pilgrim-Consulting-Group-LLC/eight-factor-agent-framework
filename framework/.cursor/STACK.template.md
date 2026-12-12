# Project stack profile (8FA)

Copy this file to `STACK.md` in the same directory and fill it in. Agents read **STACK.md** before applying stack-specific skills (engineer, DBA, standards-checks).

## Project

| Field | Value |
|-------|--------|
| Name | `my-product` |
| Repo type | monorepo \| single-app \| library |

## Code layout

| Layer | Path(s) | Notes |
|-------|---------|--------|
| Frontend | e.g. `src/`, `frontend/` | Framework: React / Vue / Angular / none |
| Backend | e.g. `api/`, `server/` | Runtime: Node / .NET / Go / etc. |
| Shared | | DTOs, contracts |
| Infrastructure | `deploy/`, `.github/` | IaC, CI |

## Verifier gates (run before “done”)

List the commands your CI uses. Engineers must run these locally when closing a unit:

```bash
# Examples — replace with your repo
npm run lint
npm test
npm run build
```

| Gate | Command |
|------|---------|
| Lint | |
| Typecheck | |
| Unit tests | |
| Build | |

## Database (if any)

| Field | Value |
|-------|--------|
| Engine | PostgreSQL / MySQL / SQL Server / none |
| Migration tool | Flyway / EF / Drizzle / Alembic / none |
| Local connection | env var name only, e.g. `DATABASE_URL` |

## Applicable 8FA packs

Check what you installed under `.cursor/stack-packs/`:

- [ ] `security-baseline-web` — always recommended for web apps
- [ ] `qa-baseline` — always recommended
- [ ] `solid-cross-stack` — recommended for multi-layer apps
- [ ] `simplicity-audit-pack` — recommended for greenfield / refactors
- [ ] `standards-checks/` Semgrep — enable rules matching your languages
- [ ] `standards-checks/rules/8fa-ux` — **Angular only**; skip for other frontends

## Delivery commands

Point agents at your repo’s command sheet:

| Doc | Path |
|-----|------|
| CI / PR commands | `.cursor/contexts/delivery-workflows/REPO-COMMANDS.md` |

## Overlays

| Overlay | Purpose |
|---------|---------|
| (none) | Portable 8FA only |
| `studio-commander` | Example product overlay |

## Custom conventions

- Max file LOC (soft / hard):
- Branch naming:
- Forbidden patterns: