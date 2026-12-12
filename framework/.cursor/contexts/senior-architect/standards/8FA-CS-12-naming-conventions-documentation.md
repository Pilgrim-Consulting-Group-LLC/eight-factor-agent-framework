# 8FA-CS-12 — Naming, conventions, file organization, documentation

**Stack:** Standard .NET conventions + project-wide enforcement via analyzers + `.editorconfig`
**Evidence:** PascalCase types/methods, camelCase locals, file-per-type, XML docs on public APIs
**Enforcement:** `automated:roslyn` + `automated:dotnet-format` + `peer-review`

## Intent

Naming is the single highest-leverage AI-friendliness investment for any codebase. A consistent, predictable scheme means an AI agent can locate the right file from the symbol name alone, predict the namespace, and not waste tokens on guesswork.

## Rules

1. **Standard .NET capitalization.**
   - `PascalCase` — types (classes, interfaces, structs, enums, records), public/protected/internal members.
   - `camelCase` — parameters, locals, private fields prefixed with `_`.
   - `IPascalCase` — interfaces (`I` prefix is idiomatic .NET; keep it).
   - `TPascalCase` — generic type parameters (`T`, `TKey`, `TEntity`).
   - `SCREAMING_SNAKE_CASE` is NOT used for .NET constants — use `PascalCase`.
2. **One public type per file.** `BookAppService.cs` contains `BookAppService`. Nested private types are acceptable when tightly coupled to the outer type.
3. **File name matches the type name.** `BookAppService.cs` → `BookAppService`. `IBookAppService.cs` → `IBookAppService`.
4. **Folder structure mirrors namespace.** `MyProject.Application/Features/Books/BookAppService.cs` → `namespace MyProject.Application.Features.Books;`.
5. **Async methods end with `Async`.** `CreateAsync`, `GetAllAsync`. Enforced by analyzer `VSTHRD200`.
6. **DTO naming.**
   - `BookDto` — read-shape (output of `Get*`).
   - `CreateBookInput` — create input.
   - `UpdateBookInput` — update input.
   - `BookListInput` — paged-list input (derives from `PagedAndSortedResultRequestDto`).
   - `GetBookForEditOutput` — composite output for edit forms.
7. **Boolean members read as predicates.** `IsActive`, `HasPendingChanges`, `CanSubmit`. Avoid `Active` (ambiguous).
8. **Repository naming.** `IBookRepository` (interface in `Core/`), `BookRepository` (implementation in `EntityFrameworkCore/Repositories/`).
9. **Manager naming.** `BookManager` — the `Manager` suffix is the ABP convention for `DomainService` derivatives.
10. **Event naming.** `OrderSubmittedEventData` (past tense for what happened); `OrderSubmittedEventHandler` for the handler.
11. **Job naming.** `SendOrderConfirmationJob` + `SendOrderConfirmationArgs`.
12. **Permission constants.** `AppPermissions.Pages_Books_Create` — underscores in the C# identifier (readable as a path in code); dots in the string value (`"Pages.Books.Create"`).
13. **XML doc comments on public service / repository / manager methods.**
    ```csharp
    /// <summary>
    /// Submits an order for fulfillment. Throws BusinessException if not in Draft state.
    /// </summary>
    /// <param name="input">The submission input including the order ID.</param>
    /// <returns>The submitted order DTO.</returns>
    [AbpAuthorize(AppPermissions.Pages_Orders_Submit)]
    public async Task<OrderDto> SubmitAsync(SubmitOrderInput input) { … }
    ```
    XML docs flow into the OpenAPI document (8FA-CS-05 R5–R6) and become the SPA's TypeScript client docstrings.
14. **`var` when the inferred type is visually obvious** (RHS is `new T(...)`, a literal, or a method whose name carries the type). Otherwise, spell it out.
15. **File-scoped namespaces** in new code (`namespace MyProject.Application.Books;`).
16. **`using` directives sorted, system-first, at file top.** `.editorconfig` enforces.
17. **Comments explain *why*, not *what*.** A comment that restates the code is noise. A comment that explains the business reason is signal.
18. **No abbreviations except canonical ones.** `Configuration`, not `Cfg`. Canonical: `Id`, `Url`, `Api`, `Http`, `Dto`, `Vm`, `Ui`.

## Design guardrails

1. **Predictability over cleverness.** A file name an AI agent can predict from a class name is worth more than a clever scheme requiring explanation.

## Verification

- `dotnet format --verify-no-changes` exits 0.
- File-name + class-name parity (analyzer + reviewer check).
- XML doc comments present on every public method in `*.Application` and `*.Core` for repos / managers / AppServices.

## Companions

8FA-CS-13 (AI-friendliness), 8FA-NG-11 (parallel SPA naming), 8FA-CS-02 (analyzer enforcement).

## Owner persona

Senior Engineer + Senior Standards Process Engineer (analyzer rules).
