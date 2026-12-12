---
name: scaffold-service
description: >-
  Creates a complete Angular service trio for the Studio Commander prototype:
  the TypeScript interface in core/models/, the InjectionToken in core/tokens/,
  and the stub implementation in core/services/. Registers the token in
  app.config.ts. Use when adding a new data domain, when the user says
  "create a service", "add a service for X", "scaffold the service layer", or
  "wire up data for X".
---

# Scaffold Service

Creates the full SOLID service layer for one data domain: interface → token → stub → registration.

## When to Use

- Adding a new API endpoint that doesn't have a service yet
- Extracting data logic that currently lives inline
- Creating the service for a new feature screen

See [service-patterns.md](service-patterns.md) for injectable examples.

---

## Steps

### 1. Define the interface (`core/models/`)

```typescript
// src/app/core/models/xxx.model.ts
export interface XxxData {
  id: string;
  // ... fields matching the JSON from api-contracts.md
}

export interface IXxxService {
  getData(): Observable<XxxData>;
  // one method per API call — no god methods
}
```

One file per domain. Import from `rxjs` only (`Observable`). No Angular imports here.

---

### 2. Create the InjectionToken (`core/tokens/service.tokens.ts`)

Add to the existing tokens file — never create a separate file per token:

```typescript
// src/app/core/tokens/service.tokens.ts
import { InjectionToken } from '@angular/core';
import { IXxxService } from '../models/xxx.model';

export const XXX_SERVICE = new InjectionToken<IXxxService>('IXxxService');
```

---

### 3. Create the stub implementation (`core/services/`)

```typescript
// src/app/core/services/xxx-stub.service.ts
import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { IXxxService, XxxData } from '../models/xxx.model';
import { environment } from '../../../environments/environment';

@Injectable()
export class XxxStubService implements IXxxService {
  private readonly http = inject(HttpClient);
  private readonly base = environment.apiBase;

  getData(): Observable<XxxData> {
    return this.http.get<XxxData>(`${this.base}/xxx/endpoint`);
  }
}
```

**Rules:**
- Class name ends in `StubService` to distinguish from future real service
- `implements IXxxService` is required — catches interface drift at compile time
- URL comes from `environment.apiBase` — never hardcoded
- Return types match the interface exactly

---

### 4. Register in `app.config.ts`

```typescript
// src/app/app.config.ts
import { XXX_SERVICE } from './core/tokens/service.tokens';
import { XxxStubService } from './core/services/xxx-stub.service';

export const appConfig: ApplicationConfig = {
  providers: [
    provideHttpClient(),
    // existing providers...
    { provide: XXX_SERVICE, useClass: XxxStubService },
  ]
};
```

---

### 5. Add the stub JSON data file

Create `stub-api/data/xxx.json` matching the interface shape.
Then add the route in `stub-api/server.js`:
```javascript
app.get('/api/xxx/endpoint', (_req, res) => res.json(readData('xxx.json')));
```

See the **add-stub-route** skill for the full route-addition workflow.

---

## Post-Scaffold Checklist

- [ ] Interface defined in `core/models/` with no Angular imports
- [ ] Token added to `core/tokens/service.tokens.ts` (not a new file)
- [ ] Stub service `implements` the interface
- [ ] URL uses `environment.apiBase`
- [ ] Registered in `app.config.ts`
- [ ] JSON data file created in `stub-api/data/`
- [ ] Route added to `stub-api/server.js`
- [ ] `npm run lint:security` passes
