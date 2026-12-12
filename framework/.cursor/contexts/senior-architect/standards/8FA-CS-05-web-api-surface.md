# 8FA-CS-05 — Web/API surface (controllers, dynamic Web API, OpenAPI, versioning)

**Stack:** ASP.NET Core controllers, ABP dynamic Web API (auto-controllers from AppServices), Swashbuckle/OpenAPI, NSwag client generation
**Evidence:** `*.Web.Host/Controllers/`, `*.Web.Core/Controllers/`, `Startup.cs` Swagger config, `nswag.json` (or equivalent)
**Enforcement:** `peer-review` + `automated:swagger-validation` (Swagger UI must list all methods) + `automated:roslyn`

## Intent

In ASP.NET Zero classic + Angular, the **AppService IS the API in most cases** — ABP's dynamic Web API exposes AppService methods as HTTP endpoints automatically, and NSwag generates the SPA-side typed client (8FA-NG-04). Standardize when to write an explicit controller vs let dynamic Web API do its job, and how the OpenAPI surface stays clean.

## Rules

1. **Default to dynamic Web API for AppService-backed endpoints.** Configure once in `Startup.cs`:
   ```csharp
   Configuration.Modules.AbpWebApi().DynamicApiControllerBuilder
       .ForAll<IApplicationService>(typeof(MyProjectApplicationModule).Assembly, "app")
       .Build();
   ```
   `IBookAppService.CreateAsync(input)` becomes `POST /api/services/app/Book/Create`. The SPA's NSwag client maps this 1:1.
2. **Write an explicit controller ONLY when:**
   - The endpoint serves a non-JSON payload (file upload/download, image, CSV).
   - The endpoint is a webhook receiver (raw body, signature validation, third-party-shaped).
   - The endpoint needs stable URL contracts distinct from the dynamic-AppService surface.
   - The endpoint integrates with a third-party that demands a specific URL/verb/header shape.
   Otherwise: write the AppService and let dynamic Web API handle it.
3. **Explicit controllers live in `Web.Host/Controllers/` or `Web.Core/Controllers/`.** They derive from `MyProjectControllerBase` (derives from `AbpController`) and carry routing attributes. Controllers are **thin** — they handle transport quirks (multipart, streaming) and delegate immediately to an AppService. Business logic in a controller is a smell.
4. **API versioning is explicit when needed.** For projects that need to maintain old contracts while evolving new ones, configure `Microsoft.AspNetCore.Mvc.Versioning`. Most internal-SPA-only projects DO NOT need versioning — adding it speculatively is over-engineering (8FA-SA-01).
5. **OpenAPI / Swagger is configured explicitly with metadata.**
   ```csharp
   services.AddSwaggerGen(c =>
   {
       c.SwaggerDoc("v1", new OpenApiInfo { Title = "MyProject API", Version = "v1" });
       c.IncludeXmlComments(Path.Combine(AppContext.BaseDirectory, "MyProject.Application.xml"));
       c.IncludeXmlComments(Path.Combine(AppContext.BaseDirectory, "MyProject.Web.Core.xml"));
       c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme { /* JWT setup */ });
       c.OperationFilter<AbpAuthorizeOperationFilter>();
       c.SchemaFilter<EnumSchemaFilter>();
   });
   ```
   XML doc generation is on for `Application` and `Application.Shared` (`<GenerateDocumentationFile>true</GenerateDocumentationFile>`).
6. **Every AppService method exposed via dynamic Web API SHOULD have an XML doc comment** with `<summary>` so the SPA's generated TypeScript client carries documentation.
7. **HTTP verb conventions.** ABP dynamic Web API maps by method name prefix (`Get*` → GET, `Create*` → POST, `Update*` → PUT, `Delete*` → DELETE). For explicit controllers: use `[HttpGet]` / `[HttpPost]` / `[HttpPut]` / `[HttpDelete]` as appropriate.
8. **Idempotency for non-GET writes.** When a write must be idempotent (the SPA may retry on network failure), the AppService accepts an `IdempotencyKey` (Guid) on the input DTO. Mirrors 8FA-NG-04 R8 and 8FA-INTEGRATIONS-01 server-side.
9. **CORS is configured explicitly per-environment.** Production allows the SPA origin only; development allows localhost. Wildcards (`*`) are forbidden in any non-development configuration.
10. **Response shape is consistent.** ABP wraps responses in the standard envelope:
    ```json
    { "result": { /* DTO */ }, "success": true, "error": null, "unAuthorizedRequest": false, "__abp": true }
    ```
    The SPA's NSwag client unwraps this automatically. Use `[DontWrapResult]` ONLY for genuine non-JSON payloads.
11. **Error responses carry typed error codes.** `BusinessException("Order.CannotSubmit")` produces a structured error envelope. Custom error codes are registered in `*.Core.Shared/AppErrorCodes.cs`.
12. **Rate limiting is opt-in per endpoint.** Use ASP.NET Core's `RateLimiter` middleware (8.0+) or a third-party package. Apply via `[EnableRateLimiting("policy-name")]`. Default policy on public endpoints; stricter policies on auth/login.
13. **No business logic in `Startup.cs` / `Program.cs`.** Routing setup, middleware ordering, DI registration only.

## Design guardrails

1. **Single Responsibility (S):** A controller handles transport. A controller method with > 5 lines is a smell.
2. **Open/Closed (O):** New endpoints are new AppService methods or new controllers — never branches inside existing methods.

## Verification

- Swagger UI at `/swagger` lists every AppService method with description and parameters.
- NSwag-generated TypeScript client compiles cleanly (8FA-NG-02 on the SPA side).
- `rg "DbContext|DbSet<" aspnet-core/src/*.Web.* --type cs` returns 0 hits.
- Every explicit controller method has explicit `[AbpAuthorize(...)]` or `[AbpAllowAnonymous]`.

## Companions

8FA-CS-04 (AppServices), 8FA-CS-07 (auth), 8FA-CS-08 (errors), 8FA-NG-04 (SPA API integration), 8FA-NG-06 (auth flow on the SPA side), 8FA-SA-01 (simplicity).

## Owner persona

Senior Architect (versioning, CORS, OpenAPI surface) + Senior Engineer (per-controller, per-method).
