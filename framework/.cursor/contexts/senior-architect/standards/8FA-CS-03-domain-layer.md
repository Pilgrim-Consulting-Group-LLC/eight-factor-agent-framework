# 8FA-CS-03 — Domain layer (entities, aggregates, domain services, value objects)

**Stack:** ABP entities (`Entity<TPrimaryKey>`, `FullAuditedEntity<T>`, `AggregateRoot<T>`), domain services (`IDomainService`), value objects, ABP domain events
**Evidence:** `*.Core/Features/{Feature}/` folders, entity classes, `*Manager.cs` domain services
**Enforcement:** `peer-review` + `automated:netarchtest` (Core assembly reference check) + `automated:roslyn` (public setter scan)

## Intent

The domain layer is where business rules live. ABP's classic stack provides a well-defined location for them (`*.Core`), and the n-layer dependency direction means **the domain depends on nothing**. Standardize how entities, aggregates, domain services, and value objects are shaped so the domain stays the testable, reason-about-able heart of the system.

## Rules

1. **Entities derive from the most specific ABP base class.** Pick from this hierarchy:
   - `FullAuditedEntity<TPrimaryKey>` — creation + modification + soft-delete audit (most domain entities).
   - `AuditedEntity<TPrimaryKey>` — creation + modification audit, no soft delete.
   - `CreationAuditedEntity<TPrimaryKey>` — creation audit only.
   - `Entity<TPrimaryKey>` — entities without audit needs (usually lookups).
   - `Entity` — `int` primary key (avoid for new code; prefer explicit `Entity<long>` or `Entity<Guid>`).
2. **Aggregate roots are explicit.** When a feature has an aggregate (`Order` containing `OrderLine` children), the root derives from `AggregateRoot<TPrimaryKey>`. Children are plain `Entity<TPrimaryKey>`. Only the root has a repository.
3. **Multi-tenancy markers are explicit.** Every domain entity implements one of: `IMustHaveTenant` (tenant required), `IMayHaveTenant` (host- or tenant-scoped), or neither (host-only). The choice is documented in a header comment.
4. **Soft delete is opt-in, opt-out is explicit.** Entities deriving from `FullAuditedEntity<T>` are soft-deleted by default. When you genuinely want hard-delete semantics, derive from `AuditedEntity<T>` instead.
5. **Entities have private setters and public methods for state changes.**
   ```csharp
   public class Order : FullAuditedEntity<long>, IMustHaveTenant
   {
       public int TenantId { get; set; }
       public OrderStatus Status { get; private set; }
       public Money Total { get; private set; } = Money.Zero;

       protected Order() { }  // EF Core needs a parameterless ctor

       public Order(int tenantId, IReadOnlyCollection<OrderLineInput> lines, Clock clock)
       {
           TenantId = tenantId;
           Status = OrderStatus.Draft;
           PlacedAt = clock.Now;
           foreach (var line in lines) AddLine(line);
       }

       public void Submit(Clock clock)
       {
           if (Status != OrderStatus.Draft)
               throw new BusinessException("Order.CannotSubmit", $"Order is in {Status} state.");
           Status = OrderStatus.Submitted;
           SubmittedAt = clock.Now;
       }
   }
   ```
   Public properties with public setters are allowed only for fields orthogonal to invariants (e.g. `Notes`).
6. **Business invariants live IN the entity, not in the AppService.** `order.Submit(...)` enforces "must be Draft to submit" — the AppService calls it. An AppService that manually checks status and sets it has stolen logic from the entity.
7. **Domain services (`*Manager`) own logic that spans multiple aggregates** or that genuinely needs collaborator access (other repos, infrastructure ports).
   ```csharp
   public class OrderManager : DomainService
   {
       private readonly IRepository<Customer, long> _customerRepo;
       private readonly IRepository<Inventory, long> _inventoryRepo;

       public OrderManager(IRepository<Customer, long> customerRepo, IRepository<Inventory, long> inventoryRepo)
       {
           _customerRepo = customerRepo;
           _inventoryRepo = inventoryRepo;
       }

       public async Task<Order> CreateAsync(CreateOrderRequest req, CancellationToken ct) { ... }
   }
   ```
   `*Manager` classes derive from `DomainService`, live in `Core/Features/{Feature}/`.
8. **Logic that fits inside ONE aggregate stays on the entity.** A manager is justified when: (a) two or more aggregates participate, OR (b) infrastructure access is needed (repository, clock, ID generator), OR (c) the operation has multiple distinct steps under a domain-meaningful name.
9. **Value objects for typed primitives.** `Money`, `EmailAddress`, `PhoneNumber`, `Address` are value objects (immutable, equality-by-value). They derive from ABP's `ValueObject` base:
   ```csharp
   public class Money : ValueObject
   {
       public decimal Amount { get; }
       public string Currency { get; }
       public Money(decimal amount, string currency) { Amount = amount; Currency = currency; }
       protected override IEnumerable<object> GetAtomicValues() { yield return Amount; yield return Currency; }
   }
   ```
   Persisted value objects are configured as EF Core owned entities (8FA-CS-06 R8).
10. **Domain events for cross-aggregate side effects.** When submitting an order should trigger notifications, the entity raises an event:
    ```csharp
    public void Submit(Clock clock)
    {
        // ... invariants ...
        Status = OrderStatus.Submitted;
        DomainEvents.Add(new OrderSubmittedEvent(Id, TenantId));
    }
    ```
    A handler in the appropriate feature subscribes. The AppService does NOT directly call notification services for cross-aggregate concerns.
11. **Repository interfaces live in `Core/`, implementations in `EntityFrameworkCore/`.** When a feature needs a non-default repository method, the interface is defined in `Core/Features/Orders/IOrderRepository.cs`. Most features use the default `IRepository<TEntity, TKey>`.
12. **Entity base class consistency within an aggregate.** All child entities use the same primary key type as the root (`long`, `Guid`, or `int`). Mixing types within an aggregate is a bug.
13. **No EF Core annotations on entities.** Configuration goes in EF `IEntityTypeConfiguration<T>` classes (8FA-CS-06 R3). Keep entities persistence-ignorant.
14. **Constants on the entity for limits.** `public const int MaxNameLength = 128;` — referenced by validation, EF configuration, and DTOs. One source of truth.
15. **Domain exceptions extend `BusinessException` or `UserFriendlyException`.** Don't throw plain `Exception` or `InvalidOperationException` from domain code that is meant to surface to the user.

## Design guardrails

1. **The domain depends on nothing.** No `using Microsoft.EntityFrameworkCore;`, no `using MyProject.EntityFrameworkCore;`, no MVC, no AutoMapper. `Core/` references only `Core.Shared`, ABP packages, and the BCL.
2. **Single Responsibility (S):** An entity owns its invariants; a manager owns cross-aggregate orchestration.
3. **Liskov (L):** Subclasses of an aggregate root must honor the parent's invariants.

## Verification

- Architecture test: `Core` assembly references **only** `Core.Shared`, `Abp.*`, and BCL:
  ```csharp
  Types.InAssembly(typeof(MyProjectCoreModule).Assembly)
      .Should().NotHaveDependencyOnAny("Microsoft.EntityFrameworkCore", "MyProject.EntityFrameworkCore", "AutoMapper");
  ```
- `rg "set\\s*;" aspnet-core/src/*.Core --type cs | rg -v "private set"` — every public setter is reviewed in PR.
- Every `*Manager` class derives from `DomainService` (reviewer check).
- Every entity has either `IMustHaveTenant`, `IMayHaveTenant`, or a documented host-only marker comment.

## Companions

8FA-CS-01 (project layout), 8FA-CS-04 (AppService consumes domain), 8FA-CS-06 (EF Core mapping), 8FA-CS-07 (multi-tenancy), 8FA-CS-08 (exceptions, events), 8FA-SOLID-01.

## Owner persona

Senior Architect (aggregate boundaries, cross-aggregate manager promotion) + Senior Engineer (within-entity invariants).
