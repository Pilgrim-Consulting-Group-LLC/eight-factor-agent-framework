# Lint Stub: 8FA-UX-06 — Spacing scale fidelity

> Rule: 8FA-UX-06
> Tool: Stylelint
> Severity: error
> Scope: All `.scss` files outside `_tokens.scss` and `_breakpoints.scss`

## Intent

All `padding`, `margin`, `gap`, `top`, `right`, `bottom`, `left`, `inset`, and `row-gap`/`column-gap` values MUST be:

- A token reference: `var(--sc-space-N)`.
- `0`, `auto`, or `100%`.

Any other literal value is forbidden.

## Implementation

This is a custom Stylelint rule because off-the-shelf rules don't combine "must be a CSS variable from a specific allow-list" with "specific properties only."

```js
// stylelint-rules/8fa-ux-06-spacing-scale.js
const SPACING_PROPERTIES = new Set([
  'padding', 'padding-top', 'padding-right', 'padding-bottom', 'padding-left',
  'padding-inline', 'padding-block', 'padding-inline-start', 'padding-inline-end',
  'margin', 'margin-top', 'margin-right', 'margin-bottom', 'margin-left',
  'margin-inline', 'margin-block', 'margin-inline-start', 'margin-inline-end',
  'gap', 'row-gap', 'column-gap',
  'top', 'right', 'bottom', 'left',
  'inset', 'inset-inline', 'inset-block'
]);

const ALLOWED_LITERAL_VALUES = new Set(['0', 'auto', '100%', 'inherit', 'unset', 'initial']);

const ALLOWED_TOKEN_PATTERN = /^var\(--sc-space-\d+\)$/;

module.exports = {
  ruleName: "8fa-ux/spacing-scale",
  rule: (primary) => {
    return (root, result) => {
      root.walkDecls((decl) => {
        if (!SPACING_PROPERTIES.has(decl.prop)) return;
        // Split shorthand values
        const values = decl.value.trim().split(/\s+/);
        for (const v of values) {
          if (ALLOWED_LITERAL_VALUES.has(v)) continue;
          if (ALLOWED_TOKEN_PATTERN.test(v)) continue;
          // Calc expressions referencing only spacing tokens are allowed
          if (/^calc\(/.test(decl.value) && /var\(--sc-space-\d+\)/.test(decl.value)) continue;
          // Otherwise: violation
          result.warn(
            `Spacing value "${v}" must be a --sc-space-* token, 0, auto, or 100% (8FA-UX-06)`,
            { node: decl }
          );
        }
      });
    };
  }
};
```

## Test cases

| Case | Input | Expected |
|---|---|---|
| Token | `padding: var(--sc-space-4);` | No error |
| Multiple tokens | `padding: var(--sc-space-2) var(--sc-space-4);` | No error |
| Zero | `margin: 0;` | No error |
| Auto | `margin: 0 auto;` | No error |
| Off-scale literal | `padding: 13px;` | Error |
| Off-scale literal | `gap: 18px;` | Error |
| em / rem | `padding: 1.5rem;` | Error |
| Calc with token | `padding: calc(var(--sc-space-4) + 4px);` | No error (best-effort heuristic) |

## Allow-listed files

- `src/styles/_tokens.scss` (defines tokens themselves)
- `src/styles/_breakpoints.scss` (may contain layout primitives)

Configure via Stylelint overrides.

## False-positive risk

Low for explicit literals. Some risk on `calc()` expressions — the heuristic above passes any calc that contains a token, which may miss "calc(var(--sc-space-4) + 13px)" violations. Acceptable trade-off; review on case-by-case basis.

## Wiring

1. Place rule at `stylelint-rules/8fa-ux-06-spacing-scale.js`.
2. Reference from `.stylelintrc.json` plugin list.
3. Run against codebase. Migrate violations. Enable as CI gate.
