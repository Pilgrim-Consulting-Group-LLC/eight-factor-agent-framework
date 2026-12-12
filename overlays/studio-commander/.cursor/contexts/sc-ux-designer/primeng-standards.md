# Studio Commander — PrimeNG Component Standards

> **Owner:** `sc-ux-designer`
> **Status:** v1.0.0 · 2026-04-29
> **Applies to:** `prototype/` Angular 17+ app
> **License:** MIT (80+ core PrimeNG components — see Licensing section)

---

## 1. Why PrimeNG

Studio Commander is a **data-heavy operations app** — approval queues, pipeline monitors, media asset grids, audit logs, KPI dashboards, and scheduler views. Angular Material's component coverage stops well short of what this domain needs. PrimeNG closes that gap:

| Need | PrimeNG component | Material equivalent |
|---|---|---|
| Rich data table (sort, filter, freeze columns, row expand, virtual scroll) | `p-table` | `mat-table` — limited |
| Media asset grid | `p-dataView` + `p-galleria` | None |
| Scheduler / calendar | `p-calendar`, `p-fullCalendar` | None |
| Advanced charts (Chart.js wrapper) | `p-chart` | None |
| File upload (drag-and-drop, progress) | `p-fileUpload` | None |
| In-place editing in rows | `p-inplace`, `p-cellEditor` | None |
| Tree / folder nav | `p-tree`, `p-treeTable` | None |
| Multi-select with chips | `p-multiSelect` | `mat-select` (limited) |
| Toast / notification stack | `p-toast` | `MatSnackBar` (limited) |
| Sidebar / drawer | `p-sidebar` | `mat-sidenav` |

**Decision:** PrimeNG is the **primary component library** for Studio Commander. Angular Material is **not used** — choosing both causes token conflicts and redundant CSS.

---

## 2. Licensing

| Tier | License | Included components |
|---|---|---|
| **PrimeNG Free** | MIT | 80+ components — table, form inputs, overlays, panels, charts, menus, media |
| **PrimeNG Pro** | Commercial subscription | Premium themes, PrimeFlex Pro, extended support |
| **PrimeFlex** | MIT | CSS utility library (optional; we use SCSS + our own tokens instead) |

**Rule:** Only free MIT-licensed PrimeNG components are used in this prototype. No Pro subscription is required. The `primeng` npm package is the only dependency; do not install `primeng-pro` or any licensed theme package.

---

## 3. Theming Strategy

### 3.1 Use the Aura preset as base

PrimeNG v17+ ships a new design-token system via "presets" (`Aura`, `Material`, `Lara`, `Nora`). Studio Commander uses **`Aura`** as the base — it is clean, neutral, and requires the fewest overrides to reach the Studio Commander look.

In `app.config.ts`:

```typescript
import { providePrimeNG } from 'primeng/config';
import Aura from '@primeng/themes/aura';

export const appConfig: ApplicationConfig = {
  providers: [
    providePrimeNG({
      theme: {
        preset: Aura,
        options: { darkModeSelector: false }  // Studio Commander is light-mode only (v1)
      }
    })
  ]
};
```

### 3.2 Map PrimeNG CSS variables to Studio Commander tokens

PrimeNG exposes its design tokens as CSS custom properties on `:root`. Override them in `prototype/src/styles/_primeng-theme.scss`, which is imported in `styles.scss` **after** the Aura preset loads.

**Do not** edit Aura's source files. **Do not** use `::ng-deep` to reach PrimeNG internals.

```scss
// _primeng-theme.scss
// Maps PrimeNG Aura CSS vars → Studio Commander tokens

:root {
  // --- Primary / action color (Sera teal)
  --p-primary-color:            #{$color-teal-action};        // #005f5a
  --p-primary-hover-color:      #{$color-teal-action-border}; // #009689
  --p-primary-active-color:     #{$color-teal-action};
  --p-primary-color-text:       #ffffff;

  // --- Surface & page
  --p-surface-0:    #{$color-page-bg};      // #e6e9e9
  --p-surface-50:   #{$color-card-muted};   // #f8f8f8
  --p-surface-100:  #{$color-card};         // #ffffff
  --p-surface-200:  #{$color-border-card};  // #d9d9d9
  --p-surface-900:  #{$color-text-primary}; // #1a1a1a

  // --- Text
  --p-text-color:             #{$color-text-primary};     // #1a1a1a
  --p-text-muted-color:       #{$color-text-subdued};     // #707070
  --p-text-hover-color:       #{$color-text-near-black};  // #2d2d2d

  // --- Border
  --p-content-border-color:   #{$color-border-card};      // #d9d9d9
  --p-overlay-border-color:   #{$color-border-standard};  // #cdcdcd

  // --- Semantic
  --p-green-500:    #{$color-success};      // #00a63e
  --p-yellow-500:   #{$color-amber-symon};  // #e58704
  --p-red-500:      #{$color-critical-red}; // #a40000

  // --- Focus ring
  --p-focus-ring-color:       #{$color-teal-action-border}; // #009689
  --p-focus-ring-width:       2px;
  --p-focus-ring-offset:      2px;

  // --- Border radius (matches Studio Commander shape tokens)
  --p-border-radius-sm:       var(--radius-sm);   // 4px
  --p-border-radius-md:       var(--radius-md);   // 8px
  --p-border-radius-lg:       var(--radius-lg);   // 12px

  // --- Font
  --p-font-family:            var(--font-primary); // 'Inter', system-ui, sans-serif
  --p-font-size:              14px;               // body.md in type ramp
}
```

> The `$color-*` and `var(--*)` references above are defined in `_tokens.scss`. Any token that doesn't yet exist in `_tokens.scss` must be added there first — never use raw hex values in `_primeng-theme.scss`.

### 3.3 Symon and Sera variant overrides

Symon and Sera AI panel components receive per-card CSS variable overrides scoped to their host element — not a global override:

```scss
// In the Symon card's component SCSS
:host {
  --p-card-border-color: #{$color-amber-symon};   // #e58704
  --p-card-header-bg:    #{$color-amber-symon};
}

// In the Sera card's component SCSS
:host {
  --p-card-border-color: #{$color-sera-teal};     // #009689
  --p-card-header-bg:    #{$color-sera-teal-dark}; // #005f5a
}
```

---

## 4. Component Selection Matrix

For each guideline concept, this is the **mandated** PrimeNG component to use. Deviating from this matrix requires a `page-template-review` + `update-guidelines` amendment.

### 4.1 Layout & Panels

| Guideline concept | PrimeNG component | Notes |
|---|---|---|
| Left navigation | `p-panelMenu` inside a custom shell | Use custom shell; `p-panelMenu` handles nested nav items |
| Bottom drawer (mobile) | `p-sidebar` with `position="bottom"` | `styleClass="sc-bottom-drawer"` for height control |
| Right inspector | `p-sidebar` with `position="right"` | Pushes content on `md+`; full-screen on `sm-` |
| Page-level skeleton | `p-skeleton` | Match the number of rows/cards to the expected content shape |
| Top app bar | Custom component (no PrimeNG equivalent) | PrimeNG's `p-menubar` is not suitable for the Studio Commander shell |

### 4.2 Data & Lists

| Guideline concept | PrimeNG component | Notes |
|---|---|---|
| Data table (list-page, audit-log) | `p-table` | Use `[virtualScroll]="true"` for > 100 rows; freeze first column for mobile |
| Media vault grid | `p-dataView` with `layout="grid"` | Toggle between grid and list; use `p-dataViewLayoutOptions` for the toggle |
| Media lightbox | `p-galleria` | Full-screen with thumbnail navigation |
| Tree / folder structure | `p-tree` | Media Vault folder taxonomy |
| Tree table | `p-treeTable` | Hierarchical audit logs if needed |
| Paginator | `p-paginator` | Always pair with `p-table` and `p-dataView` |

### 4.3 Forms & Inputs

| Guideline concept | PrimeNG component | Notes |
|---|---|---|
| Text input | `p-inputtext` | `[fluid]="true"` for full-width fields |
| Dropdown / select | `p-select` (v17+) or `p-dropdown` | `[filter]="true"` for > 8 options |
| Multi-select with chips | `p-multiSelect` | Display mode `"chip"` |
| Date picker | `p-datepicker` (v17+) or `p-calendar` | `[showTime]="true"` for scheduled pipeline runs |
| Text area | `p-textarea` | Auto-resize with `[autoResize]="true"` |
| Toggle | `p-toggleswitch` (v17+) or `p-inputSwitch` | Use for binary settings |
| Checkbox | `p-checkbox` | Never use for single true/false; use toggle instead |
| Radio group | `p-radioButton` | Group with `RadioButtonGroup` directive |
| File upload | `p-fileUpload` | `mode="advanced"`, `[multiple]="true"` for Media Vault uploads |
| Search input | `p-iconField` + `p-inputIcon` + `p-inputtext` | Matches the Studio Commander search bar style |
| Slider / range | `p-slider` | `[range]="true"` for date range filters |
| Color picker | `p-colorpicker` | Only in creative/brand asset contexts |

### 4.4 Overlays & Notifications

| Guideline concept | PrimeNG component | Maps to guideline |
|---|---|---|
| Toast (transient feedback) | `p-toast` | `screenFlow.notifications.toast` — position `"top-right"` on `lg+`, full-width top on `sm-` |
| Persistent banner | Custom component | PrimeNG's `p-messages` maps to `screenFlow.notifications.banner` — use `[closable]="false"` for persistent state |
| Confirmation dialog | `p-confirmdialog` | `screenFlow.modal` — maps to destructive confirmation |
| Non-blocking message | `p-messages` | `screenFlow.notifications.inline` — inline form/section errors |
| Context menu | `p-contextmenu` | Right-click on media assets in the vault |
| Popover / tooltip | `p-popover` + `p-tooltip` | `p-tooltip` for labels only; `p-popover` for rich preview on hover |
| Overflow menu (kebab) | `p-menu` with `[popup]="true"` | Secondary actions in `screenFlow.primaryAction.secondaryActions` |
| Speed dial | `p-speeddial` | Do not use — violates `screenFlow.primaryAction.rule` (multiple primaries) |

### 4.5 Charts & Data Visualization

| Guideline concept | PrimeNG component | Notes |
|---|---|---|
| Line / bar / area chart | `p-chart` with Chart.js type | Pass `options` object with Studio Commander color tokens |
| Gauge / donut | `p-chart` with `type="doughnut"` | Studio Health Score gauge |
| KPI stat tile | Custom component | No PrimeNG equivalent; `p-card` with custom content projection |
| Progress bar | `p-progressbar` | `[showValue]="false"` for ambient progress; `[showValue]="true"` for uploads |

### 4.6 Navigation & Menus

| Guideline concept | PrimeNG component | Notes |
|---|---|---|
| In-page tabs (secondary nav) | `p-tabview` | One `p-tabPanel` per tab; lazy-load content with `[cache]="false"` |
| Breadcrumbs | `p-breadcrumb` | `screenFlow.navigation.tertiary` — render inside page body, not in top app bar |
| Steps / wizard progress | `p-steps` | `wizard-page` template; `[readonly]="true"` until step is complete |
| Tag / badge | `p-tag` | Status pills (Pending, Approved, Rejected) |
| Chip | `p-chip` | Filter chips on list pages |
| Accordion | `p-accordion` | Use sparingly; forbidden inside tabs (FP-03) |

---

## 5. Override Policy

### 5.1 Permitted override mechanisms (in order of preference)

1. **CSS custom property on `:root`** — Global token override in `_primeng-theme.scss`. Use for any Studio Commander design token that maps to a PrimeNG token.
2. **CSS custom property on `:host`** — Component-scoped override. Use when a component has a variant appearance (Symon/Sera cards, alert rows).
3. **`styleClass` input** — Pass a BEM modifier class. Define the modifier in the component's SCSS. The modifier only changes properties that `_primeng-theme.scss` doesn't already control.
4. **PrimeNG passthrough (`pt`)** — Use `[pt]` to inject classes or attributes into PrimeNG's internal DOM slots when a structural change is unavoidable (e.g. adding `aria-label` to a generated element).

### 5.2 Forbidden override mechanisms

| Mechanism | Reason | Fix |
|---|---|---|
| `::ng-deep` in component SCSS | Pierces encapsulation; breaks on PrimeNG upgrades | Use `:host` CSS custom property override or `[pt]` passthrough |
| `/deep/` or `>>>` selectors | Deprecated, same problem | Same fix |
| Raw hex values in component SCSS | Bypasses the token system | Define the color in `_tokens.scss` first |
| Importing from `node_modules/primeng/**/*.scss` | Internal paths change on upgrades | Override only via `:root` / `:host` CSS variables |

---

## 6. p-table Standards (Data-Heavy App Core)

`p-table` is the most-used PrimeNG component in Studio Commander. These rules apply every time it appears:

| Rule | Standard |
|---|---|
| Virtual scroll | Enable `[virtualScroll]="true"` + `[virtualScrollItemSize]="48"` for lists > 100 rows |
| Lazy loading | Use `[lazy]="true"` + `(onLazyLoad)` for server-side pagination; never load all rows upfront |
| Column freeze | Freeze the first (identifier) column on mobile — `[frozen]="true"` on the `<ng-template pFrozenColumn>` |
| Row selection | Use `selectionMode="single"` for detail-page navigation; `selectionMode="multiple"` for bulk-action-bar flows |
| Empty state | Always provide `<ng-template pTemplate="emptymessage">` — never show a blank table; use `empty-state.medium` pattern |
| Loading state | `[loading]="vm.loading"` — PrimeNG shows a skeleton overlay automatically when `loading` is true |
| Responsive | `[responsiveLayout]="'scroll'"` — horizontal scroll on narrow viewports |
| Row expansion | Use `<ng-template pTemplate="rowexpansion">` for approval queue details; the expanded row uses `surface.tiers.raised` background |

---

## 7. p-toast Configuration

Centrally configure the global `p-toast` in `AppComponent` (one instance for the whole app):

```html
<!-- app.component.html -->
<p-toast
  position="top-right"
  [breakpoints]="{ '768px': { width: '100%', right: '0', top: '0' } }"
  [life]="4000"
  styleClass="sc-toast">
</p-toast>
```

Severity-to-duration mapping (matches `screenFlow.notifications.toast`):

| Severity | `p-toast` severity | Life (ms) |
|---|---|---|
| Info | `"info"` | 4000 |
| Success | `"success"` | 4000 |
| Warning | `"warn"` | 6000 |
| Error | `"error"` | 8000 |

Inject `MessageService` from `primeng/api` into services (never into components directly) to show toasts. This keeps the component SAST clean and maintains SRP.

---

## 8. PrimeNG-Specific Forbidden Patterns

These extend the platform's `forbiddenPatterns` list in `frontend-design-guidelines.json`. Any screen that violates them receives a `FAIL` in layout audit.

| ID | Pattern | Rationale | Fix |
|---|---|---|---|
| FP-19 | `p-dialog` opened from within another `p-dialog` | Stacks modals — violates FP-01 | Use multi-step within one dialog or navigate to a route |
| FP-20 | `p-speeddial` used as the page's primary action | Ambiguous, multi-primary — violates FP-05 | Use a standard `button.primary` in the page header |
| FP-21 | `::ng-deep` in any component SCSS targeting a PrimeNG selector | Breaks on upgrades | Use CSS custom property overrides or `[pt]` passthrough |
| FP-22 | `p-accordion` nested inside `p-tabview` | Tabs inside accordions — violates FP-03 | Restructure as a split-view or separate route |
| FP-23 | `p-table` without `[virtualScroll]` when row count can exceed 100 | Performance — main thread jank | Enable `[virtualScroll]="true"` + `[virtualScrollItemSize]` |
| FP-24 | `p-chart` color values hardcoded in component TypeScript | Bypasses token system | Inject the token service and read `--p-primary-color` et al. at runtime |
| FP-25 | `p-messages` used for transient feedback (auto-dismisses) | Use toast instead; `p-messages` is for persistent inline state | Use `p-toast` for transient feedback |
| FP-26 | Raw `primeng/api` `MessageService.add()` called directly from a component class | SRP violation — component handles presentation AND side-effect | Wrap in a `NotificationService` that the component injects |

---

## 9. Accessibility Expectations for PrimeNG Components

PrimeNG is ARIA-compliant by default. Studio Commander adds the following above the PrimeNG baseline:

| Component | Additional requirement |
|---|---|
| `p-table` | `[ariaLabel]` on the table host; `pSortableColumnAriaLabel` on sortable columns |
| `p-dialog` | `[focusTrap]="true"` (default in PrimeNG — verify not overridden); focus restores to trigger on close |
| `p-toast` | Toasts have `role="status"` for info/success; `role="alert"` for warning/error |
| `p-calendar` | Keyboard navigation must work end-to-end; test with Tab + Arrow keys |
| `p-fileUpload` | Drag zone has `role="button"` and accepts Enter/Space keyboard activation |
| `p-sidebar` | Focus is trapped when open; Tab cycles within the drawer |
| `p-chart` | Provide `[ariaLabel]` describing the chart; consider a data-table alternative for screen readers |

---

## 10. Version Pinning

Pin the PrimeNG version in `package.json`:

```json
{
  "dependencies": {
    "primeng": "17.x.x",
    "primeicons": "7.x.x"
  }
}
```

- **No `^` or `~` prefix** — PrimeNG minor releases sometimes change CSS variable names.
- Upgrades go through the UX Designer persona's `update-guidelines` skill to assess token drift.
- Run `npm run design:verify` after any PrimeNG upgrade to detect generated artifact drift.

---

## 11. File layout

```
prototype/
  src/
    styles/
      _tokens.scss              ← Studio Commander design tokens (source of truth)
      _primeng-theme.scss       ← CSS variable overrides mapping PrimeNG → SC tokens
      styles.scss               ← imports: _tokens, _primeng-theme, (Aura preset loads via providePrimeNG)
    app/
      app.config.ts             ← providePrimeNG({ theme: { preset: Aura, options: { darkModeSelector: false } } })
      app.component.html        ← global <p-toast> and <p-confirmdialog>
      core/
        services/
          notification.service.ts  ← wraps MessageService; components never call MessageService directly
```

---

## Document control

| Version | Date | Notes |
|---|---|---|
| 1.0.0 | 2026-04-29 | Initial authoring — establishes PrimeNG as the component framework for Studio Commander. |
