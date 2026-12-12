# 8FA-UX-* Lint Stubs

> Status: **Stubs only.** Not wired into CI.
> Purpose: Authoring substrate for mechanical enforcement of UX-* rules. Each stub is a documented rule definition that can be implemented in Stylelint, ESLint, Semgrep, or a custom Angular linter.

These stubs are organized by tool. When a rule is implementable in multiple tools, the stub specifies the **preferred** tool and notes the alternative.

## Index

| ID | Rule | Tool (preferred) | Stub file |
|---|---|---|---|
| UX-01 | OnPush + standalone required | ESLint (Angular) | `8fa-ux-01-onpush-standalone.md` |
| UX-02 | Permission predicate on mutating elements | Semgrep | `8fa-ux-02-permission-required.md` |
| UX-03 | No template-driven forms | ESLint | `8fa-ux-03-no-template-forms.md` |
| UX-04 | Tokens-only styling (no literal colors/sizes) | Stylelint + Semgrep | `8fa-ux-04-tokens-only.md` |
| UX-06 | Spacing scale fidelity | Stylelint | `8fa-ux-06-spacing-scale.md` |
| UX-13 | Table primitive only (no raw `<table>`) | Custom Angular template lint | `8fa-ux-13-table-primitive.md` |
| UX-14 | Semantic tokens on status indicators | Semgrep | `8fa-ux-14-semantic-status.md` |
| UX-18 | Breakpoint mixins only (no raw @media) | Stylelint | `8fa-ux-18-breakpoint-mixins.md` |
| UX-20 | No native confirm/alert | ESLint | `8fa-ux-20-no-native-dialogs.md` |
| UX-21 | No string-literal routerLink | Custom Angular template lint | `8fa-ux-21-typed-routerlink.md` |
| UX-24 | No environment branching in components | ESLint | `8fa-ux-24-no-env-in-components.md` |

## CI integration plan (separate WU)

Wiring these into CI is a separate WU owned by DevOps. The plan:

1. Add the rules to project's `.stylelintrc.json` and `.eslintrc.json` (or modern equivalents).
2. Add Semgrep rules to `.cursor/standards-checks/rules/8fa-ux/`.
3. Update `.cursor/standards-checks/run.sh` to run the `8fa-ux` ruleset.
4. Add a CI gate after typecheck and before tests.
5. Author migration WUs for any pre-existing violations.

This WU should NOT land at the same time as the standards. Land standards first, give engineers two sprints to align, then turn on enforcement. Otherwise the first PR after standards-merge becomes a 200-file-touch nightmare.
