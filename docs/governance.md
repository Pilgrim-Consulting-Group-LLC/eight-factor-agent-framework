# Maintenance and governance

## Versioning

- Semantic versioning on **git tags** (`v1.0.0`). Tag notes in [CHANGELOG.md](../CHANGELOG.md).
- Breaking changes: persona renames, removed skills, or rule globs that change default behavior → **major** bump.

## Releases

1. Run `./scripts/validate-framework.sh`
2. Run `./scripts/sanitize-framework.sh` on `framework/` before tagging
3. Update CHANGELOG
4. Publish GitHub release with asset checksum of `framework/.cursor` tarball (optional)

## Contributions

See [CONTRIBUTING.md](../CONTRIBUTING.md). PRs must pass CI validation workflow.

## Deprecation

Mark skills with a top-level `> **Deprecated:** use X instead` notice for one minor release, then remove on next major.

## Security

Report issues per [SECURITY.md](../SECURITY.md). Never commit customer data, production URLs, or credentials into `framework/` — use overlays or env placeholders.