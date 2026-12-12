# Skill: Dependency and supply-chain review

Use when npm dependencies are added or upgraded in security-sensitive areas.

## Review points

1. Why is the package needed?
2. Does the repo already have equivalent capability?
3. Does it affect auth, network access, crypto, browser execution, or secrets?
4. What is the fallback if the dependency misbehaves?

## Default shards

- `8FA-SEC-06`
- `8FA-SEC-08` when credentials or secret-bearing integrations are involved
- `8FA-SEC-05` when the package widens outbound or fetched-content behavior
