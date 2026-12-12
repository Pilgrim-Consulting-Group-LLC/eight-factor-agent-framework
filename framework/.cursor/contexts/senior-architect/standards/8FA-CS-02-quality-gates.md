# 8FA-CS-02 — Quality gates (analyzers, nullable refs, warnings-as-errors)

**Stack:** .NET 8/9, C# 12/13, Roslyn analyzers, EditorConfig, nullable reference types
**Evidence:** `Directory.Build.props`, `.editorconfig`, `.globalconfig`, `*.csproj` `<TreatWarningsAsErrors>` settings
**Enforcement:** `automated:roslyn` + `automated:dotnet-format` + `automated:netarchtest` + `automated:ci`

## Intent

Define the mechanical, run-locally-and-in-CI quality gates the Engineer must pass before declaring a backend WU complete. Gates are intentionally narrow: nullable reference types catch most defects; analyzers encode bespoke rules; treating warnings as errors keeps the build from rotting.

## Rules

1. **Nullable reference types are enabled solution-wide.** `Directory.Build.props`:
   ```xml
   <PropertyGroup>
     <Nullable>enable</Nullable>
     <LangVersion>latest</LangVersion>
     <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
     <WarningsNotAsErrors>NU1605</WarningsNotAsErrors>
     <EnforceCodeStyleInBuild>true</EnforceCodeStyleInBuild>
     <AnalysisLevel>latest-recommended</AnalysisLevel>
     <AnalysisMode>AllEnabledByDefault</AnalysisMode>
     <ImplicitUsings>enable</ImplicitUsings>
   </PropertyGroup>
   ```
2. **`#nullable disable` is forbidden in new code.** Existing legacy files that disable nullable are tracked refactor targets.
3. **`dotnet build` MUST pass with zero warnings.** `--warnaserror` is the default. New `#pragma warning disable` requires a paired comment: `// TODO(CS-1234): re-enable analyzer X after migrating Y`.
4. **`dotnet format --verify-no-changes` MUST pass before completion.** Engineer runs `dotnet format` to auto-fix, then verifies. CI fails on any drift.
5. **`.editorconfig` is the formatting source of truth.** It MUST set:
   - 4-space indent for C# (`*.cs`)
   - 2-space indent for `*.csproj`, `*.json`, `*.yml`, `*.xml`
   - `dotnet_diagnostic.CSxxxx.severity = error` for the curated rule set below
   - `csharp_style_*` preferences (file-scoped namespaces, var-where-apparent, expression-bodied members for one-liners only)
6. **Analyzer rules — non-negotiable severity = error.**
   - `CA1062` — validate arguments of public methods
   - `CA2007` — `ConfigureAwait(false)` (when not using ABP's UoW interceptor)
   - `CA1822` — mark members as static where applicable
   - `CA1825` — avoid zero-length array allocations
   - `CA1840` — use `Environment.CurrentManagedThreadId`
   - `CA1848` — use `LoggerMessage` delegates for hot paths (warning)
   - `IDE0005` — remove unnecessary usings (error)
   - `IDE0079` — remove unnecessary suppression (error)
   - `IDE0090` — `new(...)` over `new Type(...)` where target-typed
   - `VSTHRD200` — async method names end with `Async`
   - `VSTHRD100` — avoid `async void` (use `async Task`)
   - `VSTHRD110` — observe result of async calls
7. **Layer-violation enforcement via NetArchTest or ArchUnitNET.** A test in `MyProject.Tests.Base.Architecture` asserts:
   ```csharp
   [Fact]
   public void Application_Should_Not_Reference_EntityFrameworkCore()
   {
       var result = Types.InAssembly(typeof(MyProjectApplicationModule).Assembly)
           .Should()
           .NotHaveDependencyOn("MyProject.EntityFrameworkCore")
           .GetResult();
       result.IsSuccessful.Should().BeTrue(string.Join(", ", result.FailingTypeNames ?? Array.Empty<string>()));
   }
   ```
   Equivalent assertions: `Core` does not reference `EntityFrameworkCore` or `Application` or `Web.*`; `Application` does not reference `Web.*`.
8. **No `dynamic`.** New `dynamic` requires Architect sign-off and a tracked refactor ticket.
9. **`var` where the inferred type is not visually obvious is forbidden.** `var x = GetSomething();` is ambiguous; `var orders = new List<Order>();` is fine.
10. **No `#region` blocks in new code.** Regions hide complexity. Existing regions are removed during touch-and-go refactors.
11. **No magic strings for permissions, settings, feature flags, or cache keys.** Constants live in `*.Core.Shared/Authorization/AppPermissions.cs`, `*.Core.Shared/Settings/AppSettings.cs`, etc.
12. **No bare `TODO` / `FIXME`.** Required format: `// TODO(CS-1234): description`. Roslyn analyzer or pre-commit hook fails CI on bare TODOs.
13. **`async`/`await` discipline.**
    - Public AppService methods MUST be `async Task<T>`. Sync APIs are a legacy pattern.
    - No `.Result` / `.Wait()` / `.GetAwaiter().GetResult()` outside of `Program.cs` startup. Enforced by `VSTHRD002`.
14. **No `async void`** except for event handlers (rare in ABP code).
15. **`CancellationToken` propagation.** Public AppService methods that initiate async work accept `CancellationToken cancellationToken = default` and pass it through to EF Core / HTTP / external calls.

## Design guardrails

1. **Compile-time over runtime.** Prefer typed DTOs + nullable reference types + analyzer rules over runtime null-checks scattered throughout method bodies.
2. **Mechanical enforcement beats reviewer vigilance.** Every rule above that can become an analyzer SHOULD become one over time.

## Verification

- `dotnet build --no-incremental` exits 0 with zero warnings.
- `dotnet format --verify-no-changes` exits 0.
- `dotnet test --filter Category=Architecture` exits 0 (NetArchTest assertions).
- Forbidden-pattern scans:
  - `rg "#nullable disable" aspnet-core/src` — 0 hits (excluding documented legacy files).
  - `rg "\\.Result|\\.Wait\\(\\)|GetAwaiter\\(\\)\\.GetResult\\(\\)" aspnet-core/src` — 0 hits outside `Program.cs` / `Migrator/`.
  - `rg "dynamic " aspnet-core/src --type cs` — 0 hits.
  - `rg "// ?(TODO|FIXME)[^(]" aspnet-core/src` — 0 hits.

## Companions

8FA-CS-01, 8FA-CS-04, 8FA-CS-13 (AI-friendliness), 8FA-NG-02 (Angular companion), 8FA-NODE-02 (parallel patterns), 8FA-AI-01.

## Owner persona

Senior Engineer (runs the gates) + Senior Standards Process Engineer (curates the analyzer rule set).
