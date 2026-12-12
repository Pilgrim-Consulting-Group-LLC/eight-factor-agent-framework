---
name: scaffold-angular-component
description: >-
  Scaffolds a complete standalone Angular component for the Studio Commander
  prototype following SOLID principles. Creates the component class, template,
  SCSS, and wires loading/error states. Use when creating any new component
  in the prototype Angular app, when the user says "create a component",
  "scaffold a component", "add a new component", or "build the X component".
---

# Scaffold Angular Component

Creates a fully wired standalone Angular component following the prototype's architecture.

## Before You Start

1. Identify whether this is **smart (container)** or **dumb (presentational)**
   - Smart: fetches data via injected service token, handles loading/error
   - Dumb: pure `@Input()` / `@Output()`, no service injection
2. Identify the parent feature path: `features/dashboard/components/` or `shared/components/`
3. Get the component's `@Input()` interface name from `api-contracts.md`

See [patterns.md](patterns.md) for full code templates.

---

## Steps

### 1. Create the directory

```
src/app/
  features/dashboard/components/<component-name>/
    <component-name>.component.ts
    <component-name>.component.html
    <component-name>.component.scss
```

Or for shared:
```
src/app/shared/components/<component-name>/
```

### 2. Write the component class

**Dumb component template:**
```typescript
import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { XxxData } from '../../../core/models/xxx.model';

@Component({
  selector: 'sc-xxx',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './xxx.component.html',
  styleUrl: './xxx.component.scss',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class XxxComponent {
  @Input({ required: true }) data!: XxxData;
  @Output() actionClicked = new EventEmitter<void>();
}
```

**Smart component template:**
```typescript
import { Component, inject, OnInit, ChangeDetectionStrategy } from '@angular/core';
import { AsyncPipe } from '@angular/common';
import { Observable, startWith, catchError, map, of } from 'rxjs';
import { XXX_SERVICE } from '../../../core/tokens/service.tokens';
import { XxxData } from '../../../core/models/xxx.model';
import { LoadingSkeletonComponent } from '../../../shared/components/loading-skeleton/loading-skeleton.component';
import { ErrorStateComponent }      from '../../../shared/components/error-state/error-state.component';

type ViewState = { state: 'loading' } | { state: 'loaded'; data: XxxData } | { state: 'error' };

@Component({
  selector: 'sc-xxx-container',
  standalone: true,
  imports: [AsyncPipe, LoadingSkeletonComponent, ErrorStateComponent],
  templateUrl: './xxx-container.component.html',
  styleUrl: './xxx-container.component.scss',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class XxxContainerComponent {
  private readonly service = inject(XXX_SERVICE);

  readonly vm$: Observable<ViewState> = this.service.getData().pipe(
    map(data  => ({ state: 'loaded' as const, data })),
    startWith(  { state: 'loading' as const }),
    catchError(() => of({ state: 'error' as const }))
  );
}
```

### 3. Write the template

**Smart component template:**
```html
@if (vm$ | async; as vm) {
  @switch (vm.state) {
    @case ('loading') { <sc-loading-skeleton /> }
    @case ('error')   { <sc-error-state />   }
    @case ('loaded')  { <sc-xxx [data]="vm.data" /> }
  }
}
```

**Dumb component template:** write the HTML directly using design tokens for all styles.

### 4. Write the SCSS

```scss
:host {
  display: block;
}

.xxx {
  padding: var(--space-5);
  border-radius: var(--radius-card);
  background: var(--card-bg);
  border: 1px solid var(--border-card);
}
```

**Never** hardcode hex values or px values. Use tokens from `src/styles/_tokens.scss`.

### 5. Export from feature barrel (if shared)

If adding to `shared/components/`, add a re-export line to `shared/components/index.ts`.

---

## Post-Scaffold Checklist

- [ ] `ChangeDetectionStrategy.OnPush` applied
- [ ] All `@Input()` properties have TypeScript model types (no `any`)
- [ ] Template uses `@if` / `@switch` / `@for` (not `*ngIf`)
- [ ] All styles use CSS custom properties
- [ ] `npm run lint:security` passes with zero errors
- [ ] Renders stub data correctly at `http://localhost:4200`
