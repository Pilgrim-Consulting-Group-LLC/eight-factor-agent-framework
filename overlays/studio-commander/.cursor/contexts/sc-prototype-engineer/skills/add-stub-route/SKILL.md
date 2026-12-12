---
name: add-stub-route
description: >-
  Adds a new route to the Studio Commander Express.js stub API server. Creates
  the JSON data file in stub-api/data/, registers the route in stub-api/server.js,
  and updates the TypeScript model if needed. Use when adding a new API endpoint,
  when the user says "add a stub route", "add data for X", "create a mock endpoint",
  or when a new service method needs backing data.
---

# Add Stub Route

Three-part operation: JSON data file → Express route → TypeScript model.

## Reference files

| File | Purpose |
|---|---|
| `stub-api/server.js` | Express app — add route here |
| `stub-api/data/*.json` | Static JSON responses |
| `src/app/core/models/*.model.ts` | TypeScript interfaces |
| `docs/prototype-agent/api-contracts.md` | Full contract spec for all planned endpoints |

---

## Steps

### 1. Create the JSON data file

Location: `stub-api/data/<resource>.json`

Shape must match the TypeScript interface exactly. Use realistic-looking fake data:
- Names from the Studio Commander lexicon (studios, members, campaigns)
- Numbers in plausible ranges (health score 60–95, revenue $500–$5,000)
- Dates as ISO-8601 strings

```json
{
  "studioId": "studio-001",
  "name": "Northside Academy",
  "score": 74,
  "trend": "up"
}
```

### 2. Add the route to server.js

Open `stub-api/server.js` and add the route **before** the `app.listen()` call, in the grouped section:

```javascript
// ── Dashboard routes ─────────────────────────────────────────────────────
app.get('/api/dashboard/summary',     (_req, res) => res.json(readData('dashboard-summary.json')));
app.get('/api/dashboard/symon',       (_req, res) => res.json(readData('dashboard-symon.json')));
app.get('/api/dashboard/sera',        (_req, res) => res.json(readData('dashboard-sera.json')));
app.get('/api/dashboard/kpi',         (_req, res) => res.json(readData('dashboard-kpi.json')));
// ← add new route here, in the correct group
```

Use only `GET` for all read operations. Keep naming consistent with the interface: `/api/<domain>/<resource>`.

### 3. Update the TypeScript model (if new)

If the response shape doesn't already have an interface:

```typescript
// src/app/core/models/<domain>.model.ts
export interface NewResourceData {
  studioId: string;
  name: string;
  score: number;
  trend: 'up' | 'down' | 'flat';
}
```

Then add the service method to the matching interface:
```typescript
export interface INewService {
  getResource(): Observable<NewResourceData>;
}
```

### 4. Restart the stub server

The stub server must be restarted to pick up the new route:
```bash
# From the project root
npm run dev:api   # or kill and re-run `node stub-api/server.js`
```

### 5. Smoke test

```bash
curl http://localhost:3100/api/<your>/<route>
```

Should return your JSON with `Content-Type: application/json`.

---

## Checklist

- [ ] `stub-api/data/<file>.json` created with realistic data
- [ ] Route added to `stub-api/server.js` in the correct group
- [ ] TypeScript model updated or verified
- [ ] Stub server restarted
- [ ] `curl` smoke test passes
- [ ] Service method returns the new data shape
