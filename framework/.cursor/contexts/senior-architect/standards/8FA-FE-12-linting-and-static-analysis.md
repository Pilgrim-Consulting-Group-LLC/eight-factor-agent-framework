# 8FA-FE-12 — Linting and static analysis

**Stack:** ESLint (flat config) + TypeScript ESLint + various plugins (`src/client/`, `src/shared/`)
**Evidence:** `eslint.config.js` (to be created), `src/package.json`

## Intent

Make the 8FA-FE-* prose rules machine-enforceable. Cursor can self-correct against ESLint in a way it cannot against prose. The lint config IS the executable specification of standards — the rules in this shard translate the most important prose rules into lint errors that block CI.

## Rules

1. **Adopt ESLint flat config** (`eslint.config.js` at the repo root) with:
   - `typescript-eslint` (strict preset)
   - `eslint-plugin-react-hooks`
   - `eslint-plugin-jsx-a11y`
   - `eslint-plugin-react`
   - `eslint-plugin-tailwindcss`
   - `eslint-plugin-import` (for import ordering)

2. **Required rules — all `"error"`:**
   ```js
   '@typescript-eslint/no-explicit-any': 'error',
   '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }],
   '@typescript-eslint/consistent-type-imports': 'error',
   'react-hooks/rules-of-hooks': 'error',
   'react-hooks/exhaustive-deps': 'error',
   'jsx-a11y/alt-text': 'error',
   'jsx-a11y/click-events-have-key-events': 'error',
   'jsx-a11y/no-static-element-interactions': 'error',
   'jsx-a11y/aria-props': 'error',
   'no-console': ['error', { allow: ['warn', 'error'] }],
   'no-eval': 'error',
   'no-implied-eval': 'error',
   ```

3. **`pnpm lint` script** in `package.json` runs `eslint src/client src/shared --max-warnings=0`. `lint` is added to the pre-completion gate alongside `check`, `format`, `test`.

4. **`--max-warnings=0` in CI.** The CI step `Frontend lint` fails if any warning is emitted.

5. **`eslint-disable` comments require a paired `// reason: …` comment AND an issue link.**
   ```ts
   // eslint-disable-next-line @typescript-eslint/no-explicit-any -- reason: third-party lib type missing, tracked in 8fa-1234
   ```

6. **Custom rule: forbid imports from `@/pages/*` outside `App.tsx` and `app/routes.tsx`.** This encourages the slice migration — code that imports directly from `@/pages/` instead of through a `features/` slice public surface should be flagged during review.

7. **Gradual rollout.** When first adopting ESLint on an existing codebase, the initial `eslint.config.js` may set high-volume violations to `"warn"` with a suppression count tracked in a comment. Each sprint reduces the count. By refactor completion, all rules are at `"error"`.

## Verification

- `pnpm lint` exits 0 (`--max-warnings=0`).
- `rg "eslint-disable" src/client | rg -v "reason:"` returns 0 hits.
- CI step `Frontend lint` is green.

## Companions

8FA-FE-02 (quality gates — `pnpm lint` is now a mandatory gate), 8FA-FE-13 (import ordering), 8FA-FE-06 (a11y rules).

## Owner persona

Senior Standards Process Engineer (authors and maintains `eslint.config.js`) + Senior Engineer (runs the gates).
