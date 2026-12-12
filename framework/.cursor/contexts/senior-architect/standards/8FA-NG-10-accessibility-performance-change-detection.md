# 8FA-NG-10 — Accessibility, performance, change-detection budgets

**Stack:** Angular CDK a11y module, Angular DevTools profiler, Lighthouse CI, performance budgets in `angular.json`
**Evidence:** `angular.json` budgets, `cdk-a11y` usage, Lighthouse runs
**Enforcement:** CI budget gate (`ng build`) + `automated:eslint` (a11y template rules) + Lighthouse CI

## Intent

Accessibility and performance are not "phase 2" concerns — they are observable from day 1 and degrade silently under feature pressure. Bake budgets and a11y discipline into the core contract.

## Rules

### Accessibility

1. **Every interactive element has an accessible name.** Buttons have visible text or `aria-label`. Icon-only buttons/links have mandatory `aria-label`. ESLint `@angular-eslint/template/no-positive-tabindex` enforced.
2. **Use semantic HTML first.** `<button>` for actions, `<a>` for navigation, `<input>` + `<label>` for fields. `<div (click)>` is forbidden — it's a tabindex / focus / keyboard / role accessibility failure.
3. **Focus management on route change.** Configure router scroll behavior + a focus-management service that moves focus to the page's `<h1>` on navigation, so screen-reader users hear the new page.
4. **Modals trap focus and restore on close.** Use Angular CDK `FocusTrap` + `LiveAnnouncer` for screen-reader announcements of dynamic content.
5. **Color contrast meets WCAG AA at minimum.** All text + interactive elements pass automated contrast checks.
6. **Form errors are announced.** Form-field error messages have `role="alert"` (or are linked via `aria-describedby` + `aria-live="polite"`). The shared `<app-form-field>` (8FA-NG-07) handles this.
7. **No motion-only feedback.** Animations are accompanied by text or color cues. Respect `prefers-reduced-motion`.
8. **Keyboard-only navigation works end-to-end.** Every critical path is operable without a mouse (part of the manual 8FA-QS-03 verification).

### Performance

9. **Bundle size budgets enforced in `angular.json`.**
   ```jsonc
   "budgets": [
     { "type": "initial", "maximumWarning": "500kb", "maximumError": "1mb" },
     { "type": "anyComponentStyle", "maximumWarning": "4kb", "maximumError": "8kb" }
   ]
   ```
   A budget MUST exist and CI fails on breach.
10. **Lazy load every feature slice.** Initial bundle contains only `app/`, `core/`, `shared/`, and the landing route. Every other slice is lazy.
11. **`OnPush` is the default change-detection strategy** (8FA-NG-03 R2). Default CD multiplies render cost across the tree.
12. **`@defer` blocks for below-the-fold or heavy components.** Use Angular's `@defer (on viewport)` / `@defer (on idle)` for components that aren't immediately needed — analytics widgets, charts, video players.
13. **Images are responsive and lazy.** Use `NgOptimizedImage` (`provideAngularImage()` registered in app providers). Every `<img>` migrated to `<img ngSrc="..." width="…" height="…">` with explicit dimensions to avoid CLS.
14. **Third-party scripts are loaded asynchronously and from a single registration point.** No inline `<script>` tags scattered across components.
15. **Web Vitals are measured.** LCP, INP, and CLS are reported via the same backend logging path as errors (8FA-NG-08). A Lighthouse CI run on every PR (or nightly on main) tracks regressions.

### Change-detection budgets

16. **Components subscribe to ≤ 5 signals or observables.** A component with > 5 reactive sources is a refactor candidate — extract child components or a slice service.
17. **No `async` pipe inside `@for` loops over large lists** without virtualization. Use Angular CDK `<cdk-virtual-scroll-viewport>` for lists > ~200 items.
18. **`track` is mandatory in `@for`.** ESLint rule from 8FA-NG-02 R12 enforces this.
19. **No DOM manipulation outside `Renderer2` or directives.** `document.querySelector(...)` in components is forbidden — it bypasses Angular's hydration/SSR safety.

## Design guardrails

1. **Performance and accessibility are first-class acceptance criteria, not aspirations.** A WU that ships a feature with a Lighthouse score regression is incomplete.

## Verification

- `npm run build -- --configuration=production` exits 0 with no budget breaches.
- Lighthouse CI run produces scores ≥ project floor (Performance ≥ 80, Accessibility ≥ 95).
- `rg "<div .*\\(click\\)" src/app` returns 0 hits.
- `rg "document\\.(querySelector|getElementById)" src/app` returns 0 hits (excluding tests).
- Every `<img>` uses `ngSrc` (reviewer check).

## Companions

8FA-NG-03 (OnPush + signals), 8FA-NG-07 (form a11y), 8FA-NG-12 (AI-friendliness), 8FA-FE-05, 8FA-FE-06, 8FA-FE-15, 8FA-QS-03.

## Owner persona

Senior Engineer (per-component a11y/perf) + Senior Architect (budgets, lazy-loading topology, third-party stack).
