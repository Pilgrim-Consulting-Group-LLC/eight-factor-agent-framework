# Component Patterns Reference

Detailed templates for all recurring component patterns in the Studio Commander prototype.

---

## Badge Pill Usage

```html
<sc-badge-pill
  label="Completed"
  variant="success"
  [timestamp]="item.badge?.timestamp"
/>
```

Valid `variant` values: `success | teal | warning | critical | neutral | purple | live | scheduled`

---

## Section Header Usage

```html
<sc-section-header label="Daily Summary" />
<sc-section-header label="What I did this morning" level="subsection" />
```

---

## Action Item Row Usage

```html
<sc-action-item-row
  [title]="item.title"
  [body]="item.body"
  [severity]="item.severity"
  [badge]="item.badge"
  [cta]="item.cta"
  (ctaClicked)="onCtaClicked(item.id)"
/>
```

---

## CTA Button Usage

```html
<sc-cta-button
  label="Review Recovery Campaign"
  variant="teal"
  [avatarUrl]="cta.avatarUrl"
  trailingIcon="arrow_forward"
  (clicked)="onApprove()"
/>
```

---

## Delta Badge Usage

```html
<sc-delta-badge
  [value]="delta.value"
  [direction]="delta.direction"
  [description]="delta.description"
/>
```

---

## Avatar Usage

```html
<sc-avatar
  [src]="persona.avatarUrl"
  size="lg"
  borderColor="--symon-primary"
  [alt]="persona.name"
/>
```

---

## Persona Panel Pattern

Both Symon and Sera use the same `PersonaPanelComponent`. Differentiated by `persona` input:

```html
<div class="operations-grid">
  <sc-persona-panel persona="symon" />
  <sc-persona-panel persona="sera"  />
</div>
```

The component resolves the correct service token internally based on `persona` value:
```typescript
readonly service = this.persona === 'symon'
  ? inject(SYMON_SERVICE)
  : inject(SERA_SERVICE);
```

---

## KPI Row Expansion Pattern

```typescript
readonly expandedRows = signal<Set<string>>(new Set());

toggle(id: string): void {
  this.expandedRows.update(set => {
    const next = new Set(set);
    next.has(id) ? next.delete(id) : next.add(id);
    return next;
  });
}
```

```html
@for (kpi of kpiRows; track kpi.id) {
  <sc-kpi-row
    [kpi]="kpi"
    [isExpanded]="expandedRows().has(kpi.id)"
    (toggleExpanded)="toggle(kpi.id)"
  />
}
```

---

## Inline Bold Text Pattern

Many body text strings from the API contain `**bold**` markdown. Render with a simple pipe:

```typescript
// shared/pipes/markdown-bold.pipe.ts
@Pipe({ name: 'mdBold', standalone: true, pure: true })
export class MarkdownBoldPipe implements PipeTransform {
  transform(value: string): string {
    return value.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
  }
}
```

Use with the `scSecureHtml` directive (never raw `innerHTML`):
```html
<p [scSecureHtml]="item.body | mdBold"></p>
```

---

## Gradient Card Pattern

Win card and Health Score card use inline gradient backgrounds. Map from API data to CSS:

```typescript
readonly winGradient = 'linear-gradient(107.67deg, rgb(26,41,27) 3.32%, rgb(24,99,29) 141.04%)';
readonly healthGradient = 'linear-gradient(102.08deg, rgb(23,21,44) 2.28%, rgb(78,71,146) 111.74%)';
```

```html
<div class="win-card" [style.background]="winGradient">
  ...
</div>
```
