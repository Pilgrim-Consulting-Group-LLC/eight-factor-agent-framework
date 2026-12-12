# Service Patterns Reference

---

## Current Service Tokens (registered in app.config.ts)

| Token | Interface | Stub Class | API Endpoint |
|---|---|---|---|
| `STUDIO_SERVICE` | `IStudioService` | `StudioStubService` | `/api/studio`, `/api/tabs` |
| `SYMON_SERVICE` | `ISymonService` | `SymonStubService` | `/api/dashboard/symon` |
| `SERA_SERVICE` | `ISeraService` | `SeraStubService` | `/api/dashboard/sera` |
| `KPI_SERVICE` | `IKpiService` | `KpiStubService` | `/api/dashboard/kpi-intelligence` |
| `DASHBOARD_SERVICE` | `IDashboardService` | `DashboardStubService` | `/api/dashboard/summary`, `/api/dashboard/tomorrow` |

---

## Consuming a Token in a Component

```typescript
@Component({ ... })
export class PersonaPanelComponent {
  private readonly symon = inject(SYMON_SERVICE);

  readonly vm$ = this.symon.getBriefing().pipe(
    map(data  => ({ state: 'loaded' as const, data })),
    startWith(  { state: 'loading' as const }),
    catchError(() => of({ state: 'error' as const }))
  );
}
```

Never do:
```typescript
// ❌ Injects concrete class — violates DIP
private readonly symon = inject(SymonStubService);
```

---

## Multiple Methods on One Service

Group related endpoints under one service. Do NOT create a service per endpoint.

```typescript
export interface IDashboardService {
  getSummary(): Observable<DashboardSummaryResponse>;
  getTomorrowBriefing(): Observable<TomorrowBriefingResponse>;
}
```

---

## Swapping Stub → Real (future)

Change only `app.config.ts` — zero component changes:

```typescript
// Development (current)
{ provide: SYMON_SERVICE, useClass: SymonStubService }

// Production (future swap)
{ provide: SYMON_SERVICE, useClass: SymonApiService }
```

The `SymonApiService` will implement the same `ISymonService` interface, so TypeScript will enforce compatibility.

---

## Error Handling in Services

Services do not catch errors — they let them propagate. The smart component's `catchError` in the `vm$` pipe handles display:

```typescript
// ✅ Service: let errors propagate
getData(): Observable<XxxData> {
  return this.http.get<XxxData>(`${this.base}/endpoint`);
}

// ✅ Component: catch and map to error state
readonly vm$ = this.service.getData().pipe(
  map(data  => ({ state: 'loaded' as const, data })),
  startWith(  { state: 'loading' as const }),
  catchError(() => of({ state: 'error' as const }))
);
```
