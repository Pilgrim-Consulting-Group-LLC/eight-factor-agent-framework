# Phase 1 audit findings

**Source repositories audited:** `commander/new-day` (primary, ~389 files under `.cursor`), `commander/aspnet-core` (knowledge-base skill only).

## Reusable framework assets

| Category | Count (approx.) | Destination |
|----------|-----------------|-------------|
| `SKILL.md` playbooks | 116 source → 124 portable (incl. stack-packs) | `framework/.cursor` |
| Persona contexts | 9 portable personas | `framework/.cursor/contexts` |
| Cursor rules | 11 portable `.mdc` | `framework/.cursor/rules` |
| State machine + orchestration | 1 tree | `framework/.cursor/state-machine` |
| Stack packs | 4 packs | `framework/.cursor/stack-packs` |
| Standards checks | Semgrep + UX rules | `framework/.cursor/standards-checks` |
| Registers | templates/schema only | `framework/.cursor/registers` |

## Excluded or overlay

| Asset | Reason |
|-------|--------|
| `devops-*` skills, `senior-devops` context | Product infra hostnames, AKS/Helm specifics |
| `sc-ux-designer`, generator, prototype engineers | Studio Commander product UX/codegen |
| Live `projects.json`, PROJECT-REGISTER | Client/project data |
| `pre-deploy-api-uat`, `huddle-transcripts` | Environment-specific credentials/workflows |
| `descriptor-driven-screens` skill | Tigerrock generator paths → `overlays/studio-commander` |

## Duplication / coupling notes

- Knowledge-base skill duplicated in `new-day` and `aspnet-core` — consolidated generic version in framework.
- DBA skills referenced TiDB Cloud user/host — replaced with `${TIDB_USER}` / `${TIDB_HOST}` placeholders.
- PM skills reference Google Drive IDs — `${GOOGLE_DRIVE_FOLDER_ID}` env var.

## Original repos

Extraction is **copy-only**; Commander source repositories were not modified by this framework publish process.