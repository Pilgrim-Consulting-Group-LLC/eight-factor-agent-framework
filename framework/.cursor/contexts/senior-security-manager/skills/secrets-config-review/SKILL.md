# Skill: Secrets and config review

Use when a change adds or alters env variables, cloud/API credentials, webhook secrets, session secrets, or frontend-visible runtime config.

## Review outputs

- new or widened secret/config scope
- classification: public / environment-specific / secret
- storage and rotation expectation
- client exposure risk

## Default shards

- `8FA-SEC-04`
- `8FA-SEC-08`
- `8FA-SEC-03` when cookie or trusted-proxy behavior also changed
