# 8FA-CS-07 — Multi-tenancy, permissions, authorization (ABP Module Zero)

**Stack:** ABP Module Zero — `Tenant`, `Edition`, `User`, `Role`, `Permission`, `Feature`. Multi-tenancy via `IMustHaveTenant` / `IMayHaveTenant`. Authorization via `[AbpAuthorize]` and `IPermissionChecker`.
**Evidence:** `*.Core/Authorization/AppPermissions.cs`, `*.Core/Authorization/Roles/`, `*.Application/Features/{Feature}/{Feature}AppService.cs` `[AbpAuthorize]` attributes
**Enforcement:** `peer-review` (security-elevated) + `automated:roslyn` (missing-auth-attribute scan) + `automated:netarchtest`

## Intent

Multi-tenancy and permissions are the two highest-leverage security surfaces in ASP.NET Zero classic. Tenant data leaks and missing permission checks are the failure modes that turn a feature ship into an incident. Standardize the discipline so every new feature is tenant-safe and permission-checked by default.

## Rules

### Tenancy

1. **Every domain entity is classified.** When you create a new entity, it MUST implement one of:
   - `IMustHaveTenant` — entity belongs to a tenant; tenant ID is required.
   - `IMayHaveTenant` — entity may belong to a tenant or to the host.
   - Neither — host-only entity (e.g. `Edition`, `Tenant`, `Setting` rows scoped to host).
   The choice is documented in a header comment on the entity.
2. **`AbpSession.TenantId` is the source of truth for the current tenant.** NEVER read tenant ID from the input DTO — that's a privilege escalation path.
3. **Cross-tenant operations are rare and explicit.** Code that genuinely needs to operate across tenants opens a UoW with `DisableFilter`:
   ```csharp
   using (_unitOfWorkManager.Current.DisableFilter(AbpDataFilters.MayHaveTenant))
   using (_unitOfWorkManager.Current.SetTenantId(targetTenantId))
   {
       var data = await _repo.GetAllListAsync();
   }
   ```
   This pattern is reviewed in PR by Security. Default-deny is the norm.
4. **Host vs tenant code is explicit.** Host-only methods carry `[AbpAuthorize(AppPermissions.Pages_Tenants)]` or `[MultiTenancySides(MultiTenancySides.Host)]`.
5. **`TenantId` columns are non-nullable for `IMustHaveTenant` entities.** EF Core configuration enforces this. Code does NOT set it manually unless inside an explicit `SetTenantId(...)` scope (R3).

### Permissions

6. **Every permission is a constant.** `*.Core.Shared/Authorization/AppPermissions.cs`:
   ```csharp
   public static class AppPermissions
   {
       public const string Pages_Books = "Pages.Books";
       public const string Pages_Books_Create = "Pages.Books.Create";
       public const string Pages_Books_Edit = "Pages.Books.Edit";
       public const string Pages_Books_Delete = "Pages.Books.Delete";
   }
   ```
7. **Permissions are registered in `AppAuthorizationProvider`.**
   ```csharp
   var books = pages.CreateChildPermission(AppPermissions.Pages_Books, L("Books"));
   books.CreateChildPermission(AppPermissions.Pages_Books_Create, L("CreateBooks"));
   books.CreateChildPermission(AppPermissions.Pages_Books_Edit, L("EditBooks"));
   books.CreateChildPermission(AppPermissions.Pages_Books_Delete, L("DeleteBooks"));
   ```
8. **Every AppService method has explicit authorization.** `[AbpAuthorize(AppPermissions.Pages_Books_Create)]` on each method. `[AbpAllowAnonymous]` is the explicit opt-out. NO method is "implicitly authorized" — Code Review rejects bare AppService methods without an explicit attribute.
9. **Default deny.** Anonymous endpoints are documented (typically only login, password reset, public registration). Every other endpoint requires authentication AND a permission check.
10. **Multiple permissions combine with OR by default.** To require BOTH, use multiple attributes stacked on the method.
11. **Programmatic permission checks for conditional logic.** `IPermissionChecker.IsGrantedAsync(AppPermissions.Pages_Books_Delete)` — but the method itself MUST still carry an `[AbpAuthorize]` attribute for the minimum permission.
12. **Roles are containers for permissions, not authorization checks themselves.** Code that does `if (user.IsInRole("Admin"))` is brittle. Use `IPermissionChecker` instead.
13. **Per-tenant permission grants vs role grants.** Default to **role-based** grants. Per-user grants are an exception (admin override).

### Features (multi-tenancy editions)

14. **Edition-gated features are declared in `AppFeatureProvider`.**
    ```csharp
    context.Create(AppFeatures.MaxUserCount, defaultValue: "10",
        displayName: L("MaximumUserCount"),
        inputType: new SingleLineStringInputType(new NumericValueValidator(1, 1000000)));
    ```
    Methods restricted by edition use `[RequiresFeature(AppFeatures.MaxUserCount)]` or `FeatureChecker.IsEnabledAsync(...)`.

### Authentication

15. **JWT is the default auth scheme for the SPA.** Configure in `appsettings.json` with the issuer, audience, and signing key (key from secret store, NEVER from `appsettings.json` in production).
16. **External login providers are configured per-environment.** Client IDs/secrets from environment / secret manager.
17. **Lockout policy is configured.** Failed-login lockout settings are documented in `appsettings.json` and reviewed in onboarding.

## Design guardrails

1. **Fail safe.** When in doubt, deny. A method without authorization metadata SHOULD fail closed.
2. **Single Responsibility (S):** A permission is one capability. Don't bundle "Books_ManageEverything" — split.

## Verification

- `rg "public.*Async.*Task.*\\(" aspnet-core/src/*.Application --type cs | rg -v "AbpAuthorize|AbpAllowAnonymous"` returns 0 hits.
- `rg "DisableFilter\\(AbpDataFilters\\." aspnet-core/src --type cs` — every match has a justification comment nearby.
- `rg "User\\.IsInRole\\(" aspnet-core/src --type cs` returns 0 hits.
- Permission constants in `AppPermissions.cs` match the registrations in `AppAuthorizationProvider` (reflection-based test possible).

## Companions

8FA-CS-04 (AppService auth attributes), 8FA-CS-06 (tenant filter on entities), 8FA-CS-08 (cross-cutting exceptions), 8FA-SEC-01, 8FA-SEC-02, 8FA-NG-06 (SPA-side auth + role guards).

## Owner persona

Senior Security Manager (auth model, permission taxonomy) + Senior Architect (tenant boundaries) + Senior Engineer (per-feature permission set).
