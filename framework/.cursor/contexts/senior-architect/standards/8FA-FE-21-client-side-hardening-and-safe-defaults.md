# 8FA-FE-21 — Client-side hardening and safe defaults

**Stack:** React 19 + TypeScript 5.9 + Vite 7 (`src/client/`, `src/index.html`)
**Evidence:** `src/client/src/`, `src/index.html`

## Intent

No existing shard covers client-side security beyond auth. The codebase has multiple low-grade footguns: `window.location.href` writes that could become open-redirect vectors if URLs ever flow from user input, unwrapped `localStorage` reads, no documented stance on `dangerouslySetInnerHTML`, no CSP. The server is rightly the security boundary, but the client should not *create* attack surface.

## Rules

1. **Validate all `localStorage` reads with Zod.** Don't trust that `localStorage` contains what you wrote — browser extensions, older app versions, and direct user edits can corrupt it. Use `lib/safeStorage.ts` (8FA-FE-09 R16) which wraps reads in `schema.safeParse` and returns the default on failure:
   ```ts
   getJSON: <T>(key: string, schema: ZodType<T>, defaultValue: T): T => {
     try {
       const raw = localStorage.getItem(MS_PREFIX + key);
       if (!raw) return defaultValue;
       const result = schema.safeParse(JSON.parse(raw));
       return result.success ? result.data : defaultValue;
     } catch {
       return defaultValue;
     }
   },
   ```

2. **Validate all URL search params before use.** `useSearch()` returns a string the user controls — treat it like network input. Use a Zod schema parse-with-default before passing any search-param value to a tRPC hook, mutation, or navigation call (8FA-FE-08 R12).

3. **`dangerouslySetInnerHTML` requires sanitization.** Any use MUST:
   - Pass the HTML through `dompurify` before rendering
   - Carry a paired `// 8fa-html: <reason and source>` comment in the same expression
   - No exceptions for "internal" content — internal data eventually contains user-supplied content
   ```tsx
   // 8fa-html: rendered from Klaviyo template stored in DB — sanitized before insertion
   <div dangerouslySetInnerHTML={{ __html: DOMPurify.sanitize(htmlContent) }} />
   ```

4. **No `window.location.href = userDerivedValue` ever.** The 26 existing callsites in the codebase all use literal strings — keep it that way. If redirect paths come from `?redirect=` search params, validate that the value is same-origin and starts with `/` before navigating:
   ```ts
   const redirect = searchParams.get('redirect') ?? '/dashboard';
   const safe = redirect.startsWith('/') && !redirect.startsWith('//') ? redirect : '/dashboard';
   navigate(safe);
   ```

5. **CSP `<meta>` tag in `src/index.html`.** Minimum policy:
   ```html
   <meta http-equiv="Content-Security-Policy" content="
     default-src 'self';
     img-src 'self' data: https:;
     style-src 'self' 'unsafe-inline';
     script-src 'self';
     connect-src 'self' <api-origins>;
   ">
   ```
   Loosen only with documented reasons. CSP catches injection bugs that the rest of the standards stop earlier in the chain.

6. **No third-party scripts via `<script src>` injected at runtime.** Analytics and embeds are loaded via the build pipeline so the CSP's `script-src` can stay tight. If a vendor requires runtime injection, document the exception and add their origin to the CSP explicitly.

7. **No `eval`, `new Function`, or `setTimeout(stringArg)`.** ESLint's `no-eval` and `no-implied-eval` rules (8FA-FE-12) enforce this.

8. **Outbound `target="_blank"` always uses `rel="noopener noreferrer"`.** Reverse-tabnabbing prevention. Explicit is safer than relying on browser defaults.

9. **No secrets in client bundles.** API keys, signing secrets, and any value that grants server-side capability MUST live in server env. The client receives short-lived, scoped tokens from server endpoints — never a static key. (Cross-link: 8FA-SEC-08.)

10. **HTTPS-only assumptions.** App code MAY assume `window.isSecureContext === true` and MAY use APIs gated on it (`crypto.subtle`, `navigator.clipboard`). Local dev runs on HTTPS via Vite's `--https` flag or a local proxy.

## Verification

- `rg "dangerouslySetInnerHTML" src/client` — every hit has a paired `// 8fa-html:` comment AND a `DOMPurify.sanitize` call in the same expression.
- `rg "window\.location\.href\s*=" src/client` — every hit is a literal string OR is immediately preceded by a same-origin validation.
- `rg "target=\"_blank\"" src/client | grep -v "noopener"` returns 0 hits.
- CSP `<meta>` tag present in `src/index.html`.
- `rg "localStorage\.getItem\|localStorage\.setItem" src/client | grep -v "safeStorage"` returns 0 hits (all access goes through `lib/safeStorage.ts`).

## Companions

8FA-SEC-01 (auth), 8FA-SEC-04 (PII handling), 8FA-SEC-08 (secrets), 8FA-FE-09 (localStorage discipline via safeStorage), 8FA-FE-10 (auth UI + redirect handling), 8FA-FE-08 (URL validation).

## Owner persona

Security Manager (review required for any change to this shard or to `dangerouslySetInnerHTML` / CSP / redirect logic) + Senior Architect (client hardening patterns) + Senior Engineer (per-WU compliance).
