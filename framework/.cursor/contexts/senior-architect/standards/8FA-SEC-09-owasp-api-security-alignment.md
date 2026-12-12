# 8FA-SEC-09 — OWASP API security alignment

**Applies to:** changed API surfaces, public routes, webhook endpoints, downloader/proxy services, and any review where API abuse classes should be checked systematically.

## Intent

Provide a lightweight mapping from common API abuse themes to the 8figure security shards. This is a **review aid**, not a duplicate security standard.

## Mapping

| API abuse theme (summary) | Primary 8figure shards |
|---------------------------|------------------------|
| Broken object-level authorization / IDOR | 8FA-SEC-02 |
| Broken authentication | 8FA-SEC-01, 8FA-SEC-03 |
| Broken function-level authorization | 8FA-SEC-02 |
| Excessive data exposure / unsafe analytics exposure | 8FA-SEC-02, 8FA-SEC-04, 8FA-DATA-01 |
| Unsafe consumption of third-party APIs | 8FA-SEC-05, 8FA-SEC-06, 8FA-SEC-08 |
| SSRF / unrestricted external fetch | 8FA-SEC-05, 8FA-SEC-07 |
| Security misconfiguration | 8FA-SEC-03, 8FA-SEC-07, 8FA-SEC-08 |
| Mass assignment / unsafe property binding | 8FA-SEC-05 |
| Sensitive business flow abuse | 8FA-SEC-01, 8FA-SEC-02, 8FA-SEC-05 |
| Unrestricted resource consumption / abuse amplification | 8FA-SEC-11, 8FA-SEC-05, 8FA-QS-03, 8FA-QS-04 |

## Rules

1. Do not duplicate mitigation text from `8FA-SEC-01` through `8FA-SEC-08`; cite those shards in the work unit, PR, or review.
2. When a route, public endpoint, webhook, or proxy path changes, reviewers should scan this table and confirm the relevant shards were actually cited.
3. Evidence should map to concrete `8FA-SEC-*` IDs, not only say “OWASP reviewed.”

## Expected evidence

- list of cited `8FA-SEC-*` IDs for the changed API surface
- note of any abuse class that was intentionally not in scope

## Companions

- **8FA-SEC-01** through **8FA-SEC-11**
- **8FA-QS-02** / **8FA-QS-03** for integration and abuse-path verification
