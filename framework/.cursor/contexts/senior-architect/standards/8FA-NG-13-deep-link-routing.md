# 8FA-NG-13 — Deep-link routing: URL-first navigation with contextual actions

**Stack:** Angular Router (standalone components) + `withComponentInputBinding()` + `provideRouter`
**Evidence:** `app.routes.ts`, `features/{slice}/{slice}.routes.ts`, `?action=` query param contracts
**Enforcement:** `peer-review` + `automated:eslint` (no `ActivatedRoute.snapshot` direct reads)
**Companion shards:** 8FA-NG-06 (routing topology, guards, lazy-loading), 8FA-NG-05 (state), 8FA-NG-03 (component design)

---

## Intent

Every meaningful screen state — which section is open, which tab is active, which record is selected, which detail tab is showing, and which dialog/action is pending — must be **fully expressible as a URL**. A shared link must reproduce the exact screen state for any authorized user, survive a browser refresh, and work correctly with the browser Back / Forward buttons. Tab and sub-tab navigation is **router-driven**, never component signal state.

---

## URL shape — canonical contract

```
/{section}/{sub-section}/{record-id}/{detail-tab}?action={verb}&{filter-params}
```

| Segment | Type | Example | Notes |
|---|---|---|---|
| `section` | path | `people` `billing` `events` | Maps to left-nav item. |
| `sub-section` | path (child route) | `members` `transactions` | Maps to top-dock tab. |
| `record-id` | path param | `123` | Identifies an entity; absence = list view. |
| `detail-tab` | path (child route) | `scorecard` `notes` | Maps to detail-page tab. |
| `action` | query param | `create` `edit` `generate` | Opens a specific dialog/panel. |
| Filter state | query params | `?source=google&status=active` | Volatile UI state; never path. |

### Worked examples

```
/people/members                       → People section, Members tab (list)
/people/members/active                → Members, Active sub-tab
/people/members/123                   → Member detail, record 123
/people/members/123/scorecard         → Member 123, Scorecard detail tab
/people/members/123/scorecard?action=edit  → Member 123, Scorecard, edit dialog open
/people/members?action=create         → Members list + Add Member dialog open
/billing/transactions                 → Billing, Transactions tab
/billing/unpaid?action=generate       → Billing, Unpaid + Generate dialog
/events/45/registration               → Event 45, Registration tab
```

---

## Rules

### R-1 Tabs are routes, never signal state

Every top-dock tab and every detail-screen tab **is a child route with its own `loadComponent`**. Components MUST NOT store active-tab as a signal, class field, or service property.

```ts
// ✅ Tab is a route
{
  path: 'people',
  loadComponent: () => import('./features/people/people.component'),
  children: [
    { path: '',         redirectTo: 'members', pathMatch: 'full' },
    { path: 'members',  loadComponent: () => import('./features/people/members/members.component'),
      children: [
        { path: '',         redirectTo: 'active', pathMatch: 'full' },
        { path: 'active',   loadComponent: () => import('.../active.component') },
        { path: 'inactive', loadComponent: () => import('.../inactive.component') },
        { path: ':memberId', loadComponent: () => import('.../member-detail.component'),
          children: [
            { path: '',          redirectTo: 'scorecard', pathMatch: 'full' },
            { path: 'scorecard', loadComponent: () => import('.../scorecard.component') },
            { path: 'notes',     loadComponent: () => import('.../notes.component') },
          ]
        },
      ]
    },
    { path: 'prospects', ... },
    { path: 'partners',  ... },
    { path: 'accounts',  ... },
  ]
}

// ❌ Tab as component state — forbidden in production code
activeTab = signal<'members' | 'prospects'>('members');
```

### R-2 Section layout components own the tab strip and a `<router-outlet>`

Each section component (e.g. `PeopleComponent`, `BillingComponent`) renders:
1. A tab strip using `routerLink` + `routerLinkActive`.
2. A `<router-outlet>` for the active child route.

It contains **no data-fetching logic** — it is a layout shell only.

```html
<!-- people.component.html -->
<nav class="sc-top-dock">
  <a routerLink="members"   routerLinkActive="active">Members</a>
  <a routerLink="prospects" routerLinkActive="active">Prospects</a>
  <a routerLink="partners"  routerLinkActive="active">Partners</a>
  <a routerLink="accounts"  routerLinkActive="active">Accounts</a>
</nav>
<router-outlet />
```

### R-3 Route params are read via signal inputs (`withComponentInputBinding`)

`provideRouter(routes, withComponentInputBinding())` MUST be configured. Path params and query params are consumed as `input()` / `input.required()` signal inputs. `ActivatedRoute.snapshot.params` and `ActivatedRoute.snapshot.queryParams` are forbidden in new code.

```ts
// ✅ Signal input — reads :memberId from the route path
export class MemberDetailComponent {
  readonly memberId = input.required<string>(); // auto-bound by router
}

// ❌ Forbidden in new code
constructor(private route: ActivatedRoute) {
  this.id = this.route.snapshot.params['memberId'];
}
```

### R-4 Transient UI actions are `?action=verb` query params

Dialog open / panel reveal / button pre-trigger states are encoded as `?action={verb}`. The component reads the `action` input and opens the correct dialog reactively. On close, navigate with `{ action: null }`.

```ts
// Reactive action gate — component reads query param as input
export class MembersComponent {
  readonly action = input<string | null>(null); // bound from ?action=

  constructor() {
    effect(() => {
      if (this.action() === 'create') {
        this.dialog.open(AddMemberDialog);
      }
    });
  }
}

// Close the dialog — clear the action query param
closeDialog(): void {
  void this.router.navigate([], {
    queryParams: { action: null },
    queryParamsHandling: 'merge',
  });
}
```

### R-5 `?action` values are typed constants per feature

Allowed action verbs for a feature are declared as a const object in the feature's `{slice}.routes.ts` or a companion `{slice}.actions.ts`. No free-text action strings scattered across templates.

```ts
// members.actions.ts
export const MemberActions = {
  Create: 'create',
  Edit:   'edit',
  Delete: 'delete',
} as const;
export type MemberAction = (typeof MemberActions)[keyof typeof MemberActions];
```

### R-6 Section shell drives `showTopDock` via route `data`

Routes that should not render the top dock strip set `data: { showTopDock: false }`. The `ShellComponent` reads the leaf route `data` on `NavigationEnd` (as implemented in `shell.component.ts`) and signals to `ShellLayoutStore`.

```ts
// Welcome: no top dock
{ path: 'welcome', data: { showTopDock: false }, ... }

// Feature pages: top dock visible (default true)
{ path: 'people', data: { showTopDock: true }, ... }
```

### R-7 `title` is declarative per route

Every leaf route carries a `title` property. `TitleStrategy` appends the product name. `document.title` is never set imperatively.

```ts
{ path: 'members', title: 'Members', ... }
{ path: ':memberId', title: 'Member Detail', ... }
```

### R-8 Scroll restoration and same-URL reload are global

```ts
provideRouter(
  routes,
  withComponentInputBinding(),
  withInMemoryScrolling({
    scrollPositionRestoration: 'enabled',
    anchorScrolling: 'enabled',
  }),
  withRouterConfig({ onSameUrlNavigation: 'reload' }),
)
```

### R-9 Filter/sort state is query params, never localStorage

Volatile list-view state (search query, active filters, sort column, pagination offset) lives in query params so that filtered views are shareable. Persistent user preferences (layout, theme) go in `SafeStorageService` per 8FA-NG-05 R12.

### R-10 `canMatch` guards gate section access

Permission and auth guards use `canMatch` so the lazy bundle is not loaded for unauthorized users. The `PERMISSION_ADAPTER` injection token (already wired in `app.config.ts`) is called from functional guards.

```ts
export const permissionGuard = (permission: string): CanMatchFn =>
  () => inject(PERMISSION_ADAPTER).isGranted(permission);

{ path: 'billing', canMatch: [permissionGuard(PermissionNames.navigation.leftNav.billing)], ... }
```

---

## Design guardrails

1. **Single Responsibility:** Section components are layout shells; child route components are content.
2. **Open/Closed:** New tabs are new child routes — no `@if (tab === 'x')` branches in section shells.
3. **Interface Segregation:** `?action=` contracts are typed per slice; no cross-slice action strings.
4. **Dependency Inversion:** Tabs read permission grants from `PERMISSION_ADAPTER` token, not from concrete adapter.

---

## Verification gates

```bash
# Every section path uses loadChildren / loadComponent (no eager imports)
rg "loadComponent|loadChildren" frontend/src/app/app.routes.ts

# No ActivatedRoute.snapshot direct reads in new feature code
rg "snapshot\.params|snapshot\.queryParams" frontend/src/app/features

# Signal input binding is configured
rg "withComponentInputBinding" frontend/src/app/app.config.ts

# No in-component activeTab signal for tab switching
rg "activeTab\s*=\s*signal" frontend/src/app/features

# Scroll restoration configured
rg "scrollPositionRestoration" frontend/src/app/app.config.ts
```

---

## Owner persona

**Senior Architect** — top-level URL contract, route tree topology, `?action=` naming conventions.
**Senior Engineer** — within-slice child routes, typed action constants, `permissionGuard` wiring.
**QA** — verify that deep links reproduce screen state (bookmark + refresh test), back/forward navigation, dialog-open URLs.

---

## Document control

| Version | Date | Notes |
|---------|------|-------|
| 1.0 | 2026-04-29 | Initial authoring — SC platform routing architecture. Extends 8FA-NG-06. |
