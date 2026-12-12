# 8FA-CS-01 — Solution structure and project layout (n-layer, ABP)

**Stack:** ASP.NET Zero classic — ASP.NET Core + Angular variant. ABP n-layer solution generated from the Zero template.
**Evidence:** `*.sln`, `aspnet-core/src/*`, `angular/` (companion SPA), `*.csproj` files
**Enforcement:** `peer-review` + `automated:netarchtest` (layer-violation assertions in CS-02 R7) + `automated:ci-folderscan`

## Intent

Standardize how ASP.NET Zero classic solutions are organized so navigation, build, deployment, and code generation stay predictable as the codebase grows. The ABP n-layer layout (Core / Application / EntityFrameworkCore / Web.Host / Web.Core) is the canonical shape — this shard codifies the conventions that keep that shape coherent under feature pressure, including how **feature modules** organize within the layered projects.

## Rules

1. **Canonical project layout (ASP.NET Core + Angular variant).** The solution under `aspnet-core/` MUST contain at minimum these projects:
   ```
   aspnet-core/
     src/
       MyProject.Core.Shared/         — string constants, consts, enums shared across all layers
       MyProject.Core/                — domain layer: entities, domain services, repository interfaces, authorization
       MyProject.Application.Shared/  — DTOs, AppService interfaces, permission names (referenced by SPA-side codegen)
       MyProject.Application/         — Application Services (the use-case layer); AutoMapper profiles
       MyProject.EntityFrameworkCore/ — DbContext, EF Core configurations, migrations, repository implementations
       MyProject.Web.Core/            — shared web infrastructure: filters, model binders, controllers base
       MyProject.Web.Host/            — host project: Startup/Program, Swagger, SignalR hubs, dependency registrations
       MyProject.GraphQL/             — (optional) GraphQL schema and resolvers
       MyProject.Migrator/            — console runner for DB migrations (used in deployment)
     test/
       MyProject.Tests.Base/          — shared test infrastructure
       MyProject.Application.Tests/   — Application Service tests
       MyProject.Web.Tests/           — Web API tests (rare; most coverage at the AppService layer)
   angular/                           — Angular SPA (governed by 8FA-NG-01..12)
   ```
2. **Layer dependency direction is unidirectional and enforced.**
   ```
   Web.Host → Web.Core → Application → Core ← EntityFrameworkCore
                                  ↘   ↑
                           Application.Shared → Core.Shared
   ```
   - `Core` depends on **nothing project-internal except `Core.Shared`**.
   - `EntityFrameworkCore` depends on `Core` (implements `Core`'s repository interfaces).
   - `Application` depends on `Core` and `Application.Shared` — never on `EntityFrameworkCore` or `Web.*`.
   - `Web.Host` is the composition root; it depends on everything below.
   This is the **one architectural invariant** that, when violated, signals the codebase is rotting. Enforce mechanically (CS-02 R7).
3. **Feature modules are folders within layered projects.** A "Books" feature does NOT get its own top-level project. Every layer contains a `Books/` folder with layer-appropriate artifacts:
   ```
   Core/Books/                          — Book entity, IBookRepository, BookManager, BookConsts
   Application.Shared/Books/            — IBookAppService, BookDto, CreateBookInput, BookListInput
   Application/Books/                   — BookAppService, BookMapProfile (AutoMapper)
   EntityFrameworkCore/Books/           — BookConfiguration (EF), BookRepository (if specialized)
   ```
   This is vertical-slice within an n-layer skeleton — the .NET-idiomatic equivalent of 8FA-ARCH-01.
4. **Cross-feature access goes through the AppService interface in `Application.Shared`.** A feature that needs Book data depends on `IBookAppService` (or, for domain-layer collaboration, `BookManager`) — never on `BookAppService` (concrete) or directly on `IRepository<Book>` from outside the Books feature.
5. **One root namespace per project, mirroring the folder path.** `MyProject.Application.Books` for `Application/Books/`. ABP relies on this convention for its module reflection scanning.
6. **`*.csproj` are SDK-style and minimal.** New projects use `<Project Sdk="Microsoft.NET.Sdk">` (or `Microsoft.NET.Sdk.Web` for Web projects). Don't hand-list compile items — the SDK auto-includes.
7. **`Directory.Build.props` at `aspnet-core/` sets cross-project defaults.** Target framework, nullable, treat-warnings-as-errors, analyzer packages. Per-project overrides only for documented exceptions.
8. **No `MyProject.Common` / `MyProject.Utilities` god-projects.** Shared helpers go in `Core.Shared` (constants, enums) or `Core` (cross-feature domain primitives). A "miscellaneous" project is a refactor target the moment it exists.
9. **`Web.Host` contains no business logic.** `Startup.cs` / `Program.cs`, DI registration, SignalR hubs (thin), middleware, Swagger only. Code that reads or writes domain data lives in `Application/`.
10. **One `*Module` class per project.** Each ABP-aware project has exactly one class deriving from `AbpModule`. Cross-cutting feature wiring goes in `PreInitialize()` / `Initialize()` / `PostInitialize()` — NOT scattered across `Startup.cs`.
11. **The Angular SPA (under `angular/`) is governed by 8FA-NG-01..12.** The boundary is the OpenAPI / Swagger contract emitted from `Web.Host` (8FA-CS-05). They are separate deployables.
12. **Feature additions touch every layer in one PR.** A new `Books` feature is one PR that adds the entity (Core), DTOs (Application.Shared), AppService (Application), EF configuration + migration (EntityFrameworkCore), and the corresponding Angular slice (8FA-NG-01). Cross-layer PRs are the norm — do not split by layer.

## Design guardrails

1. **Single Responsibility (S):** Each project owns one architectural concern. A class in `Application/` that opens a `DbContext` is in the wrong place.
2. **Open/Closed (O):** New features are new folders + new ABP `*Module` registrations, never branches inside existing AppServices or controllers.
3. **Dependency Inversion (D):** `Application/` depends on `IBookRepository` (defined in `Core/`) — the implementation in `EntityFrameworkCore/` is wired by ABP's DI container. No `Application/` class news up an EF entity.

## Verification

- Project references are reviewed mechanically:
  ```bash
  # Application must NOT reference EntityFrameworkCore or Web.*
  rg -l "EntityFrameworkCore|Web\\." aspnet-core/src/*.Application/*.csproj
  ```
  returns 0 hits.
- `dotnet build` succeeds with zero warnings (8FA-CS-02 R3).
- Every feature folder under `Core/`, `Application.Shared/`, `Application/`, `EntityFrameworkCore/` follows the same skeleton (reviewer check; documented in `CONTRIBUTING.md`).
- `find aspnet-core/src -type d -name "Common" -o -name "Utilities" -o -name "Helpers"` returns 0 hits.

## Companions

8FA-CS-02 (quality gates), 8FA-CS-03 (domain), 8FA-CS-04 (application services), 8FA-CS-12 (naming), 8FA-ARCH-01 (vertical slices), 8FA-NG-01 (Angular pairing), 8FA-SOLID-01.

## Owner persona

Senior Architect (cross-layer boundaries) + Senior Engineer (within-feature folder layout).
