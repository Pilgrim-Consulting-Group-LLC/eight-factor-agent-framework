# Security policy

## Reporting

Email your security contact or open a **private** GitHub security advisory for this repository. Do not file public issues for credential leaks.

## Scope

- Contents of `framework/` must not contain production secrets, customer PII, or non-public infrastructure identifiers.
- `overlays/` may reference internal systems — treat overlays as confidential unless sanitized.

## Maintainer checklist before release

```bash
./scripts/sanitize-framework.sh framework/
./scripts/validate-framework.sh
rg -n 'password|api[_-]?key|BEGIN PRIVATE' framework/ || true
```

## Adoption

Teams installing this framework should:

- Keep `registers/projects.json` local and gitignored
- Set `GOOGLE_DRIVE_FOLDER_ID` via environment, not committed files
- Review overlays before publishing forks