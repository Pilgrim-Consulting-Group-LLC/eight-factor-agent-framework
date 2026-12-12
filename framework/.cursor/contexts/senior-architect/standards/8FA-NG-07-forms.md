# 8FA-NG-07 — Forms (typed reactive forms, validation, error surfacing)

**Stack:** Angular Reactive Forms with strictly-typed `FormControl<T>`, `FormGroup`, optional Zod for cross-cutting validation
**Evidence:** `features/{slice}/components/*-form.component.ts`, `shared/ui/form-field/`
**Enforcement:** `automated:eslint` (FormsModule check, ngModel check) + `peer-review`

## Intent

Forms are where typed code most often degrades into `any`. Standardize the form layer so input shapes match submission shapes, validation errors surface predictably, and the component template is readable end-to-end.

## Rules

1. **Reactive forms only.** `FormsModule` (template-driven `[(ngModel)]`) is forbidden in new code. New forms use `ReactiveFormsModule` + standalone-component imports.
2. **Forms are strictly typed.**
   ```ts
   readonly form = new FormGroup({
     email: new FormControl<string>('', { nonNullable: true, validators: [Validators.required, Validators.email] }),
     subscribe: new FormControl<boolean>(false, { nonNullable: true }),
   });
   ```
   Every `FormControl<T>` declares its type explicitly. `nonNullable: true` is the default.
3. **`NonNullableFormBuilder` for ergonomic typed forms.** Use `inject(NonNullableFormBuilder)` (or `fb.nonNullable.group({ … })`) so `value` is `T`, not `T | null`.
4. **Validation lives in a `validators.ts` file per slice (or shared validators in `shared/util/`).** Inline arrow-function validators are acceptable for one-off cases; named exported validators are required for any validator used in ≥ 2 places.
5. **Custom validators return `ValidationErrors | null` with stable, typed keys.** The error object's keys are documented in a `ValidationErrorKey` union so error-message lookup is exhaustive.
6. **Error messages live in a centralized lookup.**
   ```ts
   const ERROR_MESSAGES: Record<ValidationErrorKey, (err: unknown) => string> = {
     required: () => 'This field is required',
     email: () => 'Enter a valid email',
     minlength: (e) => `Must be at least ${(e as { requiredLength: number }).requiredLength} characters`,
   };
   ```
   The shared `<app-form-field>` component reads errors off the control, looks up the message, and renders it. Component templates never hard-code validation error strings.
7. **Submission is typed.** A submit handler accepts `form.getRawValue()` (which has the precise type when `nonNullable: true`) and passes it to the API service. Never `form.value as MyDto` casts.
8. **Cross-field validation lives at the `FormGroup` level.** Validators that depend on multiple controls (e.g. `passwordsMatch`) are `FormGroup`-level validators, not custom logic in `subscribe()` callbacks.
9. **Async validation uses RxJS operators correctly.** `asyncValidators` debounce internally and use `take(1)`. Async validators that hit the network must respect a debounce window (~300 ms).
10. **Server-side errors are surfaced into the form.** When a submit fails with a `ValidationError` from the API, the component maps the typed error to `form.controls.<field>.setErrors({ server: '<message>' })`.
11. **Forms use OnPush + signal binding to value/status.** Convert `form.valueChanges` to a signal via `toSignal(form.valueChanges, { initialValue: form.getRawValue() })` so the template binds to a signal.
12. **Disabled state is declarative, not imperative.** A `submitDisabled = computed(() => this.form.invalid() || this.isSubmitting())` lives on the component, and the template binds `[disabled]="submitDisabled()"`.
13. **Forms are accessible.** Every `<input>` has an associated `<label for>` (or `aria-label`). The shared form-field component handles label association, error linkage via `aria-describedby`, and `aria-invalid`. See 8FA-NG-10.
14. **Optional: Zod-based form schemas for shared client/server validation.** When a project also has a Zod schema for the API contract, the form's validators can be derived from the same Zod schema so client-side and server-side validation rules are kept in sync.

## Design guardrails

1. **Single Responsibility (S):** A form component handles form state + submission. Business orchestration belongs in a slice service.
2. **Open/Closed (O):** New validators are new exported functions, not new branches inside existing ones.
3. **Liskov (L):** A form's submit shape matches the API DTO shape.

## Verification

- `rg "FormsModule" src/app` returns 0 hits in new code.
- `rg "form\\.value as " src/app` returns 0 hits.
- `rg "\\[\\(ngModel\\)\\]" src/app` returns 0 hits in new code.
- Form-field components render error messages from the shared lookup, not from inline strings (reviewer check).

## Companions

8FA-NG-03 (component design), 8FA-NG-08 (error handling), 8FA-NG-10 (a11y), 8FA-FE-16 (parallel React form patterns).

## Owner persona

Senior Engineer (form-by-form) + Senior Architect (shared form-field primitive + validator catalog).
