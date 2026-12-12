# Prototype Engineer — Skills Registry (Studio Commander)

| Skill | Directory | When |
|-------|-----------|------|
| **Scaffold component** | `skills/scaffold-angular-component` | User says "scaffold a component", "create X component", "build the X component", or needs a new Angular standalone component (smart or dumb). Creates `.ts` / `.html` / `.scss` files with correct SOLID wiring. |
| **Scaffold service** | `skills/scaffold-service` | User says "create a service", "add a service for X", "wire up data for X". Creates the TypeScript interface → `InjectionToken` → stub implementation → `app.config.ts` registration trio. |
| **Add stub route** | `skills/add-stub-route` | User says "add a stub route", "add data for X", "create a mock endpoint for X". Creates the JSON data file, adds the Express route, and updates the TypeScript model. |
| **Implement screen** | `skills/implement-screen` | User says "implement the X screen", "build the X page", "code up the X feature", or provides a Figma URL for a screen. Full end-to-end: decompose → scaffold components → scaffold services → wire stubs → verify. |
| **SAST scan** | `skills/sast-scan` | User says "run SAST", "run the security scan", "check for security issues", "fix security lint errors", or before any commit. Runs ESLint security rules + `npm audit` and fixes violations. |
| **General guidance** | `skills/general-guidance` | Fallback — answers Angular, SCSS, RxJS, Signals, stub-API, and design token questions. Routes to a more specific skill if the request fits one above. |
