# SEC-05 — Input validation, uploads, injection, and outbound trust

**Applies to:** new inputs, file upload / download paths, third-party APIs, webhooks, outbound requests, downloader / proxy behavior, and any feature where the app fetches or processes user-supplied URLs / content.
**Enforcement:** `peer-review` (security manager) + `automated:semgrep` (no raw SQL string concatenation; no unescaped HTML rendering; SSRF guards present on outbound fetch helpers).
**Tier alignment:** required across all tiers.

## Rules

1. **Validate and normalize untrusted input on the server** even if the frontend already constrains it.
2. Treat outbound systems as fallible and potentially abusive; document what is trusted and what is retried.
3. File upload / download and fetched-content paths must define **allowed formats, size limits, and content-type validation**.
4. New proxy or external-fetch behavior must document how abuse, **SSRF-style access**, and unrestricted retrieval are prevented.
5. High-risk input surfaces must be paired with explicit **negative-case verification**.
6. **No user-supplied content may be rendered unescaped in HTML output.** Use of `v-html`, `dangerouslySetInnerHTML`, `Html.Raw`, `mark_safe`, equivalent template `\| safe` filters, etc. requires explicit justification and sanitization (e.g. DOMPurify or server-side sanitizer).
7. **All database queries must use parameterized queries or ORM / query-builder methods.** String concatenation of user input into SQL is prohibited.
8. **All shell / process invocations must avoid string concatenation of user input.** Use `argv`-style invocation, never `shell=True`-style with interpolation.

## Stack-family guidance

### Object-oriented backends (PHP / Java / .NET / Ruby on Rails)
- Use the framework's validation layer (Laravel's `FormRequest`, Symfony's `Validator`, Spring's `@Valid`, ASP.NET model binding + DataAnnotations, Rails strong params).
- Use the framework's parameterized query API (Eloquent, Doctrine, JPA, Entity Framework, ActiveRecord). Raw queries must use placeholder binding (`?` / named parameters), never string interpolation.
- Access request data through the framework's request abstraction, never via raw `$_POST`, `request.GET`, etc.

### Module-style backends (Node.js / TypeScript, Python / FastAPI / Django, Go)
- Use schema-validation libraries (`zod`, `yup`, `joi`, `pydantic`, `marshmallow`, `go-playground/validator`) at the request boundary.
- Use parameterized DB queries (`pg` `$1`, `mysql2` `?`, `psycopg2` `%s`, `sqlx`, `gorm`). Avoid template-string SQL.

### Component-based frontends (Vue / React / Angular / Svelte)
- The default templating auto-escapes. Do **not** bypass with `v-html` / `dangerouslySetInnerHTML` / `[innerHTML]` / `{@html}` unless content is sanitized server-side or by a trusted client sanitizer (DOMPurify).
- If you must, add a code comment citing **SEC-05** with the reason and the sanitizer used.
- Client-side validation improves UX but is **not** a security boundary — server-side validation is always required.

### Proxy / downloader / external-fetch paths

- Maintain a **URL allowlist** or **domain allowlist** for outbound fetch targets. Default-deny for unknown domains.
- **Block requests to private / link-local IP ranges** to prevent SSRF: `127.0.0.0/8`, `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, `169.254.0.0/16` (incl. `169.254.169.254` cloud-metadata endpoint), `0.0.0.0/8`, IPv6 equivalents (`::1/128`, `fc00::/7`, `fe80::/10`).
- Enforce **response size limits and timeouts** on all outbound requests.
- **Do not follow redirects blindly** — validate every redirect target against the same allowlist rules.
- Resolve hostnames yourself before connecting (DNS rebinding defense), or use a library that pins resolved IPs through the redirect chain.

## Review prompts

- What input crosses into the system, and where is it validated?
- Could the change introduce injection, unsafe file handling, or hidden trust in client-provided fields?
- Does an outbound call expand the blast radius for retries, rate limits, or leaked secrets?
- Could a proxy, scraper, or downloader path fetch or act on resources it should never reach?
- Are uploads checked for actual content type (magic-byte sniff), not just declared `Content-Type`?

## Expected evidence

- Server-side validation point identified.
- Negative-case example for bad input or forbidden fetch.
- Note about outbound allowlist / SSRF guardrails if external URLs are involved.

## Companions

- **SEC-06** — dependency / supply-chain review
- **SEC-07** — browser / API surface protections
- **SEC-10** — CSRF protection for state-changing endpoints
- **SEC-11** — rate limiting and abuse prevention
- **`qa-baseline`** stack pack — integration verification, negative cases
