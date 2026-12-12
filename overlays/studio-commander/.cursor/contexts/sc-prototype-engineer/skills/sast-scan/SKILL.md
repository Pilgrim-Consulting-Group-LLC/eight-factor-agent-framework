---
name: sast-scan
description: >-
  Runs the full SAST (Static Application Security Testing) toolchain for the
  Studio Commander prototype and fixes violations. Covers ESLint security rules,
  npm audit, and DOM sanitization checks. Use when the user says "run SAST",
  "run the security scan", "check for security issues", "fix security lint
  errors", before committing, or when ESLint reports security rule violations.
---

# SAST Scan

Runs and fixes all security checks in the prototype pipeline.

## Reference

Full toolchain spec: `docs/prototype-agent/sast-plan.md`

---

## Quick Run

```bash
# From prototype/ root:
npm run lint:security          # ESLint security rules only
npm run lint                   # Angular-ESLint + security together
npm audit --audit-level=high   # dependency vulnerabilities
```

A clean build reports zero warnings and zero errors. If either command exits non-zero, proceed to the fix steps below.

---

## ESLint Security Violations — Fix Guide

| Rule | What it flags | How to fix |
|---|---|---|
| `security/detect-object-injection` | `obj[userInput]` | Use a Map or explicit allowlist |
| `security/detect-non-literal-regexp` | `new RegExp(variable)` | Use a literal `/pattern/` |
| `no-unsanitized/property` | Raw `innerHTML` assignment | Use `scSecureHtml` directive |
| `no-unsanitized/method` | `element.insertAdjacentHTML(...)` | Refactor to Angular template binding |
| `@typescript-eslint/no-explicit-any` | `any` type | Add a proper interface |
| `@angular-eslint/no-lifecycle-call` | `ngOnInit()` called directly | Trigger via Angular lifecycle |

### Fixing innerHTML violations

Never assign raw HTML to `innerHTML`. Use the project's safe directive:

```typescript
// ✅ Safe: scSecureHtml directive uses DomSanitizer.bypassSecurityTrustHtml
<p [scSecureHtml]="trustedContent"></p>

// ❌ Unsafe: fires no-unsanitized
<p [innerHTML]="content"></p>
```

If `scSecureHtml` doesn't exist yet, create it:

```typescript
// src/app/shared/directives/secure-html.directive.ts
import { Directive, ElementRef, Input, inject } from '@angular/core';
import { DomSanitizer, SafeHtml } from '@angular/platform-browser';

@Directive({
  selector: '[scSecureHtml]',
  standalone: true,
})
export class SecureHtmlDirective {
  private readonly el = inject(ElementRef);
  private readonly sanitizer = inject(DomSanitizer);

  @Input()
  set scSecureHtml(value: string) {
    const safe: SafeHtml = this.sanitizer.bypassSecurityTrustHtml(value);
    this.el.nativeElement.innerHTML = safe as string;
  }
}
```

### Fixing object injection violations

```typescript
// ❌ Flagged
const value = config[userKey];

// ✅ Fixed — explicit allowlist
const ALLOWED_KEYS = ['name', 'score', 'trend'] as const;
type AllowedKey = typeof ALLOWED_KEYS[number];

function safeGet(config: Record<AllowedKey, unknown>, key: string): unknown {
  if (!ALLOWED_KEYS.includes(key as AllowedKey)) return undefined;
  return config[key as AllowedKey];
}
```

---

## npm audit Violations

```bash
npm audit --audit-level=high
```

For each high/critical vulnerability:
1. Check if a patched version is available: `npm audit fix`
2. If not auto-fixable: `npm audit fix --force` (review breaking changes first)
3. If the package is in `devDependencies` only, risk is lower — document in `docs/prototype-agent/sast-plan.md`

---

## Pre-commit Hook Verification

The pre-commit hook (`husky` + `lint-staged`) must be installed and functioning:

```bash
npx husky install              # run once after npm install
cat .husky/pre-commit          # verify hook exists
```

Expected hook content:
```bash
#!/usr/bin/env sh
. "$(dirname "$0")/_/husky.sh"
npx lint-staged
```

Expected `lint-staged` config in `package.json`:
```json
"lint-staged": {
  "prototype/**/*.ts": ["eslint --config prototype/.eslintrc.security.json --fix"]
}
```

---

## Post-Fix Checklist

- [ ] `npm run lint:security` exits 0
- [ ] `npm run lint` exits 0
- [ ] `npm audit --audit-level=high` exits 0
- [ ] No raw `innerHTML` bindings remain
- [ ] No `any` types remain in component or service files
- [ ] Pre-commit hook fires on `git commit`
