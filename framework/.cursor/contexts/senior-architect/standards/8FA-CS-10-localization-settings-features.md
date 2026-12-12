# 8FA-CS-10 — Localization, settings, feature management, customization points

**Stack:** ABP localization (XML / JSON sources), `ISettingManager`, `IFeatureChecker`, ABP setting + feature providers
**Evidence:** `*.Core/Localization/MyProject/`, `*.Core/Configuration/AppSettingProvider.cs`, `*.Core/Authorization/AppFeatureProvider.cs`
**Enforcement:** `peer-review` + `automated:roslyn` (hardcoded-string scan, appsettings-feature-flag scan)

## Intent

Localization, settings, and features are the three "configurable runtime" surfaces in ABP. The discipline here is to USE them consistently and avoid hardcoding strings, magic numbers, or feature flags scattered through code.

## Rules

### Localization

1. **All user-facing strings are localized.** Permission display names, exception messages, validation messages, email subjects, audit log descriptions — even on English-only projects. The cost of `L("Key")` from day one is trivial; the cost of retrofitting is high.
2. **Localization sources live in `*.Core/Localization/MyProject/`.** XML or JSON files per language. The default source name is registered in `MyProjectCoreModule.PreInitialize()`.
3. **Localization keys are lowerCamelCase or kebab-case (pick one project-wide).** Document the choice in `CONTRIBUTING.md`.
4. **Code retrieves strings via `L("Key")`** in classes deriving from `ApplicationService` / `MyProjectControllerBase` / `DomainService`. For other classes, inject `ILocalizationManager`.
5. **Missing keys fail loudly in dev.** Configure `LocalizationSettings.MissingLocalizationStringFallback = MissingLocalizationStringFallbackBehavior.Throw` in non-prod environments. Production falls back to default culture.

### Settings

6. **All configurable values are ABP settings, not `appsettings.json` keys** (except infrastructure config like connection strings).
7. **Settings are declared in `AppSettingProvider`:**
   ```csharp
   new SettingDefinition(
       AppSettings.UserManagement.IsCookieConsentEnabled,
       defaultValue: "true",
       scopes: SettingScopes.Application | SettingScopes.Tenant,
       isVisibleToClients: true)
   ```
8. **Setting names are constants in `*.Core.Shared/AppSettings.cs`.** Hierarchical naming: `Module.SubModule.SettingName`. Use the same constants in code that reads settings.
9. **Setting scope is intentional.** `Application` (host-level, all tenants), `Tenant` (per-tenant), `User` (per-user). Default to the narrowest scope that satisfies the use case.
10. **Settings exposed to the SPA carry `isVisibleToClients: true`.** Settings that contain secrets or admin-only config carry `false`. The SPA fetches visible settings via `AbpUserConfigurationService` (8FA-NG-04 / 8FA-NG-05).

### Features (multi-tenancy editions)

11. **Features are declared in `AppFeatureProvider`** (8FA-CS-07 R14). Consumed via `IFeatureChecker`:
    ```csharp
    if (await FeatureChecker.IsEnabledAsync(AppFeatures.AdvancedReporting)) { ... }
    ```
12. **Feature constants live in `*.Core.Shared/AppFeatures.cs`.** Same naming + constant discipline as settings.

### Customization points

13. **Domain customization via partial classes** is the ASP.NET Zero way. To add a property to `User`, write a partial class in `*.Core/Authorization/Users/`. Don't fork ABP code.
14. **AppService customization via inheritance** is preferred over modifying generated code. Inherit and override OR replace the registration in DI.
15. **DI replacement is explicit.** When replacing a framework default:
    ```csharp
    Configuration.ReplaceService<IClock, MyProjectClock>(DependencyLifeStyle.Singleton);
    ```
16. **No reflection-based "extension" patterns.** Reflection-based dynamic attribute scanning (beyond what ABP itself does) makes the codebase opaque to AI agents and human reviewers alike.

## Design guardrails

1. **Single Responsibility (S):** A setting controls one knob.
2. **Open/Closed (O):** New configurable behavior is a new setting/feature, not an `if/else` branch in code.

## Verification

- `rg "\\\"[A-Z][^\\\"]+\\\"" aspnet-core/src/*.Application --type cs | rg -v "L\\(\"|nameof\\(|using "` is reviewed for un-localized strings.
- Settings registered in `AppSettingProvider` match constants in `AppSettings.cs`.
- `appsettings.json` does NOT contain feature flags or business-config knobs.

## Companions

8FA-CS-04 (AppServices use settings/features), 8FA-CS-07 (features registered alongside permissions), 8FA-NG-04 (SPA reads SPA-visible settings), 8FA-NG-08 (toast / error messages localized).

## Owner persona

Senior Architect (setting / feature taxonomy) + Senior Engineer (per-feature localization + setting wiring).
