# Skill: Browser and API exposure review

Use when public routes, CORS/CSP/header behavior, browser token/cookie handling, or downloader/proxy surfaces change.

## Review outputs

- widened surface or origin assumptions
- browser vs server trust boundary
- expected callers and abuse assumptions
- required security verification path

## Default shards

- `8FA-SEC-03`
- `8FA-SEC-05`
- `8FA-SEC-07`
- `8FA-SEC-09` when the API surface changed materially
