# 8FA-UX Forms (UX-09..UX-12)

> Layer: Generic / domain-agnostic
> Owner: 8fa-senior-uiux
> Version: 1.0
> Bindings: see `.cursor/domains/<active>/ui/BINDINGS.md`

These rules govern the **field-level** characteristics of forms — labels, placeholders, validation, and naming. They sit on top of the hard constraints (UX-01..04) and the layout rules (UX-05..08).

---

## 8FA-UX-09 — Field labels

**Rule.** Every form field MUST have a **visible, persistent label**. The label MUST be associated with the input via `<label for="...">` or via a label-providing primitive (e.g. `<p-floatLabel>`).

**Required fields** MUST be visually marked. The mark is supplied by the active domain overlay (typically a token-colored asterisk to the right of the label text).

**Forbidden.**
- Placeholder-as-label (placeholder disappears on focus, fails screen-reader users, fails users with cognitive load).
- Hidden labels relying solely on `aria-label` for sighted users — `aria-label` is a fallback for icon-only buttons, not a substitute for a visible label.
- Required fields with no visible required indicator.

**Label text rules.**
- Sentence case (not Title Case, not ALL CAPS unless tokenized as a header style).
- User-language, not domain-language: "Campaign name" not "name", "Email address" not "email".
- No trailing colons unless the active domain's design language uses them consistently.
- Maximum length: 4 words. Longer labels indicate the field needs splitting or its purpose needs rethinking.

**Rationale.** A persistent label is the single largest contributor to form usability. Labels are read by screen readers, indexed by autocomplete, and serve as the visual anchor when a user returns to a partially-filled form.

**Mechanical enforcement.** A11y lint detects orphan inputs (no associated label). Custom rule detects fields with `required` validator but no visible required-indicator class.

**Bindings.**
- `required_indicator_class` — e.g. `.sc-required-mark`.
- `required_indicator_html` — the inline HTML snippet for the marker (e.g. `<span class="sc-required-mark" aria-hidden="true">*</span>`).

**Verification.** Every input has a visible label. Every required input has the required marker. No `aria-label`-only inputs except icon-only buttons.

---

## 8FA-UX-10 — Placeholders & helper text

**Rule.** Placeholders MUST add **value beyond the label**. A placeholder that paraphrases the label is forbidden (it is visual noise).

**When a placeholder is appropriate:**

- Demonstrating the expected format: `MM/DD/YYYY`, `+1 (555) 123-4567`, `name@example.com`.
- Showing a representative example of free-text input: `e.g. "Spring promotion for new students"`.
- Indicating optional vs. required-like distinction in conjunction with the label, never alone.

**When a placeholder is forbidden:**

- Repeating the label: label "Email", placeholder "Email" — strip the placeholder.
- Conveying constraints that should be in helper text: "Must be at least 8 characters" — that goes in helper text, not placeholder.
- As the only label.

**Helper text** (sub-label text describing constraints, examples, or context) is preferred to placeholders for any explanation that should remain visible during input. Helper text MUST be tokenized for color (typically a "subdued" token) and MUST be associated with the input via `aria-describedby`.

**Rationale.** Placeholders disappear on focus. Information that the user needs while typing must persist; that's helper text's job. Placeholders should be limited to format hints that are obvious-once-shown.

**Mechanical enforcement.** None (judgment). Reviewer-enforced via PR checklist item.

**Bindings.**
- `helper_text_class` — e.g. `.sc-helper-text`.
- `helper_text_color_token` — e.g. `var(--sc-text-subdued)`.

**Verification.** Reviewer reads each placeholder against its label: does the placeholder add information the label does not? If no, the placeholder is removed.

---

## 8FA-UX-11 — Validation message placement

**Rule.** Validation messages MUST appear **inline, immediately below the field** they refer to. Tooltips, banners, and form-level summaries are NOT substitutes — they may complement but never replace inline messages.

**Display rules:**

- Message appears when the field is **invalid AND (touched OR submitted)**. This avoids harassing users who haven't reached the field yet.
- Message text is constrained to a single short sentence. If the constraint is too complex for a sentence, it goes in helper text and the message is short ("Invalid format").
- Message is associated with the input via `aria-describedby` (or via the form primitive's a11y plumbing).
- Message uses the domain's `error_text_token` for color.

**Standard message catalog (generic — domain may extend):**

| Validator | Default message |
|---|---|
| `required` | "This field is required" |
| `email` | "Please enter a valid email address" |
| `min` / `minLength` | "Must be at least N" or "Must be at least N characters" |
| `max` / `maxLength` | "Must be no more than N" or "Must be no more than N characters" |
| `pattern` | Domain-specific (no generic default) |

**Forbidden.**
- Validation messages that appear before the user has interacted with the field.
- Validation messages rendered only as tooltips or hover-only.
- Messages with no `aria-describedby` linkage.
- Generic "Invalid input" messages when a specific message is available.

**Rationale.** Inline-below is the only placement that survives screen-reader linearization, RTL flips, and keyboard-only navigation. Banner-only validation is the failure mode that sends users to the wrong field.

**Mechanical enforcement.** Custom rule detects `Validators.required` (or equivalent) on a control that has no corresponding error template in the matching `<input>`'s sibling region. Imperfect (false positives possible), but catches the most common omission.

**Bindings.**
- `error_text_token` — e.g. `var(--sc-critical)`.
- `error_message_class` — e.g. `.sc-validation-error`.
- `validation_primitive` — e.g. `<p-message>` (PrimeNG) or domain-specific component.

**Verification.** Each validator on each control has a corresponding visible message in the template. Touch+submit semantics are correct (no premature error display).

---

## 8FA-UX-12 — Form-control naming fidelity

**Rule.** Form control names MUST match the **domain model field names** exactly, in the same case convention used by the model.

If the model field is `symonScore`, the form control is `symonScore`. Not `symonScoreInput`, not `score`, not `symon_score`.

**Forbidden.**
- Renaming controls for cosmetic reasons.
- Suffixing controls (`xField`, `xInput`, `xCtrl`).
- Mixing case conventions within a form (camelCase model + snake_case form controls).
- Using `any` to bypass typing problems in the form definition.

**Typed-form preference.** Where the active domain overlay specifies a `form_typed_helper`, prefer typed forms over untyped:

```ts
// Preferred (typed)
this.form = this.fb.nonNullable.group({
  firstName: ['', Validators.required],
  email: ['', [Validators.required, Validators.email]],
});

// Acceptable (untyped — only when typed pattern unavailable)
this.form = this.fb.group({
  firstName: ['', Validators.required],
});
```

**Rationale.** When form-control names diverge from model names, every read/write touchpoint becomes a translation surface. Translations leak. Typed forms catch the leaks at compile time.

**Mechanical enforcement.** Custom rule (advisory, low confidence): for files with both a model interface import and a `fb.group({...})`, warn if any form-control key does not appear in the imported interface. False positives possible (computed fields, etc.) — runs as warning only.

**Bindings.**
- `form_typed_helper` — present if the project has a typed-form factory.
- `models_root` — e.g. `src/app/core/models/`.

**Verification.** Form control keys grep cleanly against the model interface keys. No untyped escape hatches (`any`, `as any`, `// @ts-ignore`) in the form definition.
