# Skill: Auth and session review

Use when work changes login/logout, password reset, 2FA, cookies, token handling, or session propagation between frontend and backend.

## Review outputs

- user/session boundary touched
- cookie/token/session assumptions that changed
- affected `8FA-SEC-*` IDs
- mitigations present
- residual risk and rollback/disable note

## Default shards

- `8FA-SEC-01`
- `8FA-SEC-03`
- `8FA-SEC-07`
- `8FA-SEC-08` when secrets/config changed
