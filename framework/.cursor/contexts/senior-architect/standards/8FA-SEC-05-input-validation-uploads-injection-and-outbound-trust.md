# 8FA-SEC-05 — Input validation, uploads, injection, and outbound trust

**Applies to:** new inputs, file upload/download paths, third-party APIs, webhooks, outbound requests, downloader/proxy behavior, and features where the app fetches or processes user-supplied URLs/content.

## Rules

1. Validate and normalize untrusted input on the server even if the frontend already constrains it.
2. Treat outbound systems as fallible and potentially abusive; document what is trusted and what is retried.
3. File upload/download and fetched-content paths must define allowed formats, size limits, and content-type validation.
4. New proxy or external-fetch behavior must document how abuse, SSRF-style access, and unrestricted retrieval are prevented.
5. High-risk input surfaces must be paired with explicit negative-case verification.
6. No user-supplied content may be rendered unescaped in HTML output. Use of `v-html` or equivalent requires explicit justification and sanitization.
7. All database queries must use parameterized queries or ORM/query-builder methods. String concatenation of user input into SQL is prohibited.

## Stack-specific guidance

### Express + tRPC (server)

- All tRPC procedure inputs MUST be validated by a Zod schema declared on the procedure (`.input(z.object({ … }))`) per 8FA-TRPC-01. Reject ad-hoc `req.body` parsing inside service code.
- For raw Express routes (webhooks, file uploads, OAuth callbacks), apply a Zod parse on the body BEFORE calling into a service. Do not pass `req.body` directly to a service.
- All MySQL queries MUST go through Drizzle ORM (parameterised) per 8FA-DRIZZLE-01. The escape hatch `sql.raw()` is forbidden for any expression that contains user input — use `sql\`…\`` template tags so values are bound as parameters.
- LLM tool inputs and outputs are also untrusted input — validate both with Zod per 8FA-LLM-01 R1, R6.

### React 19 + Vite 7 (client)

- React escapes `{value}` interpolations by default. Do not bypass with `dangerouslySetInnerHTML` unless the content has been sanitized server-side or through a trusted sanitizer (e.g. DOMPurify); when used, add a code comment citing this shard and explain why it is safe.
- Markdown / Tiptap / rich-text rendering paths must run untrusted HTML through DOMPurify (or equivalent) and pin the allowlist of tags/attrs in a single shared config.
- Client-side validation improves UX but is not a security boundary — server-side Zod validation is always required.

### Proxy / downloader / external-fetch paths

- Maintain a URL allowlist or domain allowlist for outbound fetch targets. Default-deny for unknown domains.
- Block requests to private/internal IP ranges (127.0.0.0/8, 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.169.254) to prevent SSRF.
- Enforce response size limits and timeouts on all outbound requests.
- Do not follow redirects blindly — validate the redirect target against the same allowlist rules.

## 8figure-specific focus

- screenshot/proxy-style downloads and any agent that follows a user-supplied URL
- uploaded creative assets, brand kits, or CSV/PDF imports
- webhook inputs from Stripe, Meta, Google, and other integrations (see 8FA-INTEGRATIONS-01)
- report and narrative generators that can amplify abuse via expensive queries or LLM calls
- raw `sql.raw(...)` usage that bypasses Drizzle's parameter binding
- prompt assembly that concatenates untrusted text without delimiters (8FA-LLM-01)

## Review prompts

- What input crosses into the system, and where is it validated?
- Could the change introduce injection, unsafe file handling, or hidden trust in client-provided fields?
- Does an outbound call expand the blast radius for retries, rate limits, or leaked secrets?
- Could a proxy, scraper, or downloader path fetch or act on resources it should never reach?

## Expected evidence

- server-side validation point identified
- negative-case example for bad input or forbidden fetch
- note about outbound allowlist/guardrails if external URLs are involved

## Companions

- **8FA-SEC-06** — dependency and supply-chain review
- **8FA-SEC-07** — browser and API surface protections
- **8FA-SEC-10** — CSRF protection for state-changing endpoints
- **8FA-SEC-11** — rate limiting and abuse prevention
- **8FA-TRPC-01** — tRPC procedure shape, Zod input validation, error mapping
- **8FA-DATA-04** — query optimization (parameterized query enforcement, check #4)
- **8FA-QS-02** — integration verification
- **8FA-QS-03** — smoke/manual verification when the abuse path is user-facing
