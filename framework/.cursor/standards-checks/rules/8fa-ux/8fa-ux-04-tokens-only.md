# Lint Stub: 8FA-UX-04 — Tokens-only styling

> Rule: 8FA-UX-04
> Tool: Stylelint (preferred) + Semgrep (catches inline styles in templates)
> Severity: error
> Scope: All `.scss` files outside the central token file and theme override file. Inline `style=` attributes in templates.

## Intent

No literal colors, no literal fonts, no `:root` declarations outside the central token file.

## Sub-rule A — No literal colors in SCSS

Stylelint with `color-no-hex`, `color-named`, and custom rules:

```json
{
  "extends": ["stylelint-config-standard-scss"],
  "rules": {
    "color-no-hex": [true, {
      "message": "Hex colors forbidden. Use a token from src/styles/_tokens.scss (8FA-UX-04)"
    }],
    "color-named": ["never", {
      "message": "Named colors forbidden. Use a token (8FA-UX-04)"
    }],
    "color-function-notation": "modern"
  },
  "overrides": [{
    "files": ["src/styles/_tokens.scss", "src/styles/_shell-prime-overrides.scss"],
    "rules": {
      "color-no-hex": null,
      "color-named": null
    }
  }]
}
```

Add a custom rule to forbid `rgb()`, `rgba()`, `hsl()`, `hsla()` outside the token file:

```js
// stylelint-rules/8fa-ux-04-no-color-functions.js
module.exports = {
  ruleName: "8fa-ux/no-color-functions",
  rule: (primary, options, context) => {
    return (root, result) => {
      root.walkDecls((decl) => {
        if (/(rgba?|hsla?)\s*\(/i.test(decl.value)) {
          // emit warning
        }
      });
    };
  }
};
```

## Sub-rule B — No literal `font-family` outside tokens file

```json
{
  "rules": {
    "font-family-no-missing-generic-family-keyword": null,
    "8fa-ux/no-font-family-declaration": [true]
  }
}
```

The custom rule forbids any `font-family:` declaration in files other than `_tokens.scss` (the only file allowed to declare font-families) and forbids using anything but `var(--sc-font-*)` references elsewhere.

## Sub-rule C — No `:root` declarations outside tokens file

```js
// stylelint-rules/8fa-ux-04-no-root-declarations.js
// Forbid `:root { --xyz: ... }` outside src/styles/_tokens.scss
```

## Sub-rule D — No inline-style hex/colors in templates (Semgrep)

```yaml
rules:
  - id: 8fa-ux-04-no-inline-color
    message: "Inline color forbidden. Use SCSS class with tokens (8FA-UX-04)"
    languages: [html]
    severity: ERROR
    pattern-regex: 'style="[^"]*(#[0-9a-fA-F]{3,8}|rgba?\(|hsla?\()[^"]*"'
    paths:
      include:
        - "src/app/**/*.html"
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Token reference | `color: var(--sc-text-primary);` | No error |
| Hex literal | `color: #1a73e8;` | Error |
| rgba literal | `background: rgba(0, 0, 0, 0.2);` | Error |
| Named color | `color: red;` | Error |
| Hex in tokens file | `--sc-success: #047857;` in `_tokens.scss` | No error (allow-listed file) |
| Inline style | `<div style="color: #fff">…</div>` | Error |
| Inline class | `<div class="sc-text-primary">…</div>` | No error |

## False-positive risk

**Sub-rule A:** Very low. Stylelint handles color detection robustly.

**Sub-rule B:** Low.

**Sub-rule C:** Low.

**Sub-rule D:** Medium — inline `style="..."` may legitimately contain non-color values. The regex specifically targets color values; review false positives if reported.

## Wiring

1. Install `stylelint`, `stylelint-config-standard-scss`.
2. Place config at root `.stylelintrc.json`.
3. Place custom rule files in `stylelint-rules/`.
4. Place Semgrep rule at `.cursor/standards-checks/rules/8fa-ux/8fa-ux-04.yaml`.
5. Run against codebase. Migrate violations. Then enable as CI gate.
