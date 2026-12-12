# Skill: General Guidance

> Answer Angular, SCSS, RxJS, Signals, stub-API, and design-token questions. Route to a specific skill if the task is a build task.

## Activation

- "How do I…?" (Angular / SCSS / RxJS / Signals question)
- "What's the pattern for…?"
- "Explain how X works in this prototype"
- Any implementation question that doesn't map cleanly to a build skill

---

## Routing decision

Before answering in freeform, check whether the question is actually a build task:

| If the user wants to… | Route to |
|---|---|
| Create a new component | `skills/scaffold-angular-component` |
| Create a service + token + stub | `skills/scaffold-service` |
| Add a new API endpoint | `skills/add-stub-route` |
| Build an entire screen | `skills/implement-screen` |
| Run / fix SAST | `skills/sast-scan` |
| Understand a pattern or concept | Answer here |

---

## Commonly asked questions

### What is the smart/dumb component split?

- **Smart (container):** fetches data by injecting a service token, holds `vm$` observable, passes data down via `@Input()`. Never renders visual HTML directly — delegates to dumb children.
- **Dumb (presentational):** pure `@Input()` / `@Output()`. No service injection. Renders exactly what it receives. Reusable across screens.

### How does the service injection token pattern work?

```typescript
// 1. Interface (core/models/xxx.model.ts) — no Angular imports
export interface IXxxService {
  getData(): Observable<XxxData>;
}

// 2. Token (core/tokens/service.tokens.ts)
export const XXX_SERVICE = new InjectionToken<IXxxService>('IXxxService');

// 3. Stub (core/services/xxx-stub.service.ts)
@Injectable()
export class XxxStubService implements IXxxService { ... }

// 4. Wire (app.config.ts)
{ provide: XXX_SERVICE, useClass: XxxStubService }

// 5. Consume (any component)
private readonly service = inject(XXX_SERVICE);
```

### How do I use Angular Signals for local state?

```typescript
// Component-local state — prefer signals over BehaviorSubject
readonly isExpanded = signal(false);
readonly tabIndex   = signal(0);

// Derived state
readonly activeTab = computed(() => TABS[this.tabIndex()]);

// Mutation
toggle(): void { this.isExpanded.update(v => !v); }
```

### How do I apply the loading/error state pattern?

```typescript
type ViewState =
  | { state: 'loading' }
  | { state: 'loaded'; data: XxxData }
  | { state: 'error' };

readonly vm$: Observable<ViewState> = this.service.getData().pipe(
  map(data  => ({ state: 'loaded' as const, data })),
  startWith(  { state: 'loading' as const }),
  catchError(() => of({ state: 'error' as const }))
);
```

```html
@if (vm$ | async; as vm) {
  @switch (vm.state) {
    @case ('loading') { <sc-loading-skeleton /> }
    @case ('error')   { <sc-error-state />   }
    @case ('loaded')  { <sc-xxx [data]="vm.data" /> }
  }
}
```

### What design tokens are available?

All tokens are defined in `prototype/src/styles/_tokens.scss`. Categories:

| Category | Example tokens |
|---|---|
| Text | `--text-primary`, `--text-secondary`, `--text-muted`, `--text-inverse` |
| Surfaces | `--bg-base`, `--card-bg`, `--sidebar-bg`, `--panel-bg` |
| Borders | `--border-card`, `--border-subtle`, `--border-focus` |
| Spacing | `--space-1` through `--space-10` (4px increments) |
| Radius | `--radius-sm`, `--radius-card`, `--radius-pill`, `--radius-full` |
| Brand | `--symon-primary`, `--sera-primary`, `--accent-teal`, `--accent-green` |
| Semantic | `--success`, `--warning`, `--critical`, `--neutral` |

### How do I add a new design token?

1. Add the CSS custom property to `prototype/src/styles/_tokens.scss` in the appropriate section.
2. Document it in `~/Work/StudioCommander/Style-Guide/style-guide.md` under the matching category.
3. Use it in the component SCSS: `color: var(--my-new-token);`

### How do I add a new tab to the navigation?

1. Add an entry to `stub-api/data/tabs.json`:
   ```json
   { "id": "my-screen", "label": "My Screen", "icon": "material_icon", "route": "/my-screen" }
   ```
2. Add the route to `prototype/src/app/app.routes.ts`.
3. Build the screen container using the `implement-screen` skill.

### How do I restart the development environment?

```bash
# From prototype root:
npm run dev:all       # starts Angular (port 4200) + stub API (port 3100) concurrently

# Or separately:
npm start             # Angular only
node stub-api/server.js   # stub API only
```

---

## See also

- [`../CONTEXT.md`](../CONTEXT.md) — non-negotiables and hard stops
- [`../../../docs/prototype-agent/architecture.md`](../../../docs/prototype-agent/architecture.md) — folder structure
- [`../../../docs/prototype-agent/api-contracts.md`](../../../docs/prototype-agent/api-contracts.md) — all stub routes
