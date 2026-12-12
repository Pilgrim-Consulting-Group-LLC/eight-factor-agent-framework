# Skill: Security triage (Validate phase)

Lightweight pre-implementation triage to determine whether Security review is needed **before** Phase 3 (Implement), not after.

## When to use

Run this checklist during Phase 2 (Validate) for every unit. It takes under 60 seconds.

## Inputs

- Brief or unit-of-work description
- Paths in scope

## Outputs

- **No flags** — proceed to Implement (Phase 3). Security reviews at normal Phase 5.
- **Any flag** — route to Security Manager for review **before** Phase 3.

## Triage checklist

Answer yes/no for each. Derived from the [8FA-SEC-01 trigger table](../../standards/8FA-SEC-01-security-baseline.md).

| # | Question | Y/N |
|---|----------|-----|
| 1 | Does the brief add or change authentication, session handling, or login/logout flows? | |
| 2 | Does it modify authorization, roles, permissions, or tenant (`agencyId` / `clientId`) boundaries? | |
| 3 | Does it introduce a new public HTTP route, webhook, downloader, proxy path, or unauthenticated API surface? | |
| 4 | Does it handle PII, payment data, health data, or account-sensitive information? | |
| 5 | Does it add or upgrade a dependency with network, auth, browser-execution, or crypto reach? | |
| 6 | Does it change secrets, environment config, or trusted-proxy behavior? | |
| 7 | Does it alter CORS, CSP, cookie attributes, TLS settings, or other browser trust behavior? | |
| 8 | Does it create or modify input validation, file uploads, or outbound requests to external services? | |

## Routing

- **0 flags** — no early Security involvement. Proceed to Phase 3. Security reviews at Phase 5 only if the completion report surfaces new risk.
- **1+ flags** — hand the brief to Security Manager before Phase 3. Cite the flag numbers and the companion `8FA-SEC-*` shards from the trigger table.

## References

- [8FA-SEC-01 — trigger table](../../standards/8FA-SEC-01-security-baseline.md)
- [ORCHESTRATION.md — Phase 2](../../../../ORCHESTRATION.md)
