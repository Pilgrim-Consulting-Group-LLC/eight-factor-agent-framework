# Skill: Threat modeling (lightweight)

Use for new routes, auth changes, third-party integrations, risky browser behavior, downloader/proxy behavior, or changed data flows.

## Output

- entry points
- trusted vs untrusted inputs
- primary abuse cases
- mitigations present
- residual risks / rollback path

## Default companion shards

- `8FA-SEC-01` for triggers and auth/session posture
- `8FA-SEC-02` for tenant/authorization risk
- `8FA-SEC-05` for unsafe input or external-fetch behavior
- `8FA-SEC-09` when the API surface changed
