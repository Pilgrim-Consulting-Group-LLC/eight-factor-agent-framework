# 8FA-FE-16 — Forms (react-hook-form + Zod canonical pattern)

**Stack:** `react-hook-form` + `@hookform/resolvers/zod` + Zod (`src/client/`, `src/shared/`)
**Evidence:** `src/client/components/ui/form.tsx`, `src/shared/schemas/`

## Intent

Forms are mentioned in 8FA-FE-03 R8 as a one-liner. They deserve their own shard because the codebase has many hand-rolled forms and the refactor will rewrite them all. Cursor needs a single canonical pattern to follow consistently — one that works with the existing tRPC mutation shape, surfaces both client-side and server-side validation inline, and is accessible by default.

## Rules

1. **Schema lives in `src/shared/schemas/{slice}.ts`** — usable by both the client form and the server tRPC procedure. The server-side procedure imports the same schema; client-side validation is strictly a UX shortcut.

2. **Canonical form component shape:**
   ```tsx
   import { useForm } from 'react-hook-form';
   import { zodResolver } from '@hookform/resolvers/zod';
   import { z } from 'zod';

   const schema = z.object({
     name: z.string().min(1, 'Name is required'),
     email: z.string().email('Enter a valid email'),
   });
   type FormValues = z.infer<typeof schema>;

   export function CreateClientForm() {
     const form = useForm<FormValues>({
       resolver: zodResolver(schema),
       defaultValues: { name: '', email: '' },
     });
     const createMut = useCreateClient(); // slice mutation hook
     const onSubmit = form.handleSubmit((values) => createMut.mutate(values));

     return (
       <Form {...form}>
         <form onSubmit={onSubmit} className="space-y-4">
           <FormField control={form.control} name="name" render={({ field }) => (
             <FormItem>
               <FormLabel>Name</FormLabel>
               <FormControl><Input {...field} /></FormControl>
               <FormMessage />
             </FormItem>
           )} />
           <FormField control={form.control} name="email" render={({ field }) => (
             <FormItem>
               <FormLabel>Email</FormLabel>
               <FormControl><Input type="email" {...field} /></FormControl>
               <FormMessage />
             </FormItem>
           )} />
           <Button type="submit" disabled={createMut.isPending}>Save</Button>
         </form>
       </Form>
     );
   }
   ```

3. **Server-error mapping.** When a tRPC mutation returns a validation error, map it back into the form via `form.setError(field, { message })` so server-side validation surfaces inline. The slice mutation hook exposes a helper: `applyServerErrors(form, trpcError)`.

4. **Submit-button disabled state:** `disabled={form.formState.isSubmitting || mutation.isPending}`. Optionally also `!form.formState.isDirty` when the form tracks dirty state.

5. **Default values are explicit and typed.** No `undefined` initial values for controlled inputs (causes React's "controlled-to-uncontrolled" warning). Every field in `defaultValues` maps to a field in the schema.

6. **No `<form>` without `onSubmit`.** Forms always submit on Enter; controls without submit semantics use a non-form `<div>`.

7. **Long forms are split into sections via `<fieldset><legend>`.** This is an accessibility requirement (8FA-FE-06) and also a natural decomposition point.

8. **Client-side validation is UX only; the server schema is the truth.** Never weaken the server schema to match client behavior.

9. **React 19 form primitives (`useActionState`, `useFormStatus`) are NOT the canonical path** for this codebase. They are optimized for server actions in RSC contexts. This is a Vite SPA with tRPC mutations. Standardizing on react-hook-form + Zod gives one consistent pattern across all forms — which matters more for AI-assisted refactors than picking the newest API. If a future architectural shift moves the app toward server actions, revisit this rule. Until then: react-hook-form + Zod, full stop.

## Verification

- `rg "useState.*<string>" src/client/features | grep -i "form\|input"` returns 0 hits (no hand-rolled form state remaining after refactor).
- `rg "useForm\\(" src/client | wc -l` matches `rg "zodResolver" src/client | wc -l` (every form uses Zod validation).
- Every form submit button has `disabled={..isPending}` — `rg "type=\"submit\"" src/client | rg -v "disabled"` returns 0 hits.
- Every `<form>` has `onSubmit` — `rg "<form[^>]*>" src/client | rg -v "onSubmit"` returns 0 hits.

## Companions

8FA-FE-03 (form primitives — `<Form>`, `<FormField>`, `<FormItem>`), 8FA-FE-06 (form a11y — `aria-describedby`, `aria-invalid`), 8FA-TRPC-01 (server-side Zod validation on procedures), 8FA-FE-07 (testing form validation).

## Owner persona

Senior Architect (canonical pattern) + Senior Engineer (per-form implementation).
