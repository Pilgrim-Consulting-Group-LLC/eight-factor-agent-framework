# Contributing

Thank you for improving the 8FA framework.

## Workflow

1. Fork and branch from `main` (`feat/...` or `fix/...`).
2. Run `./scripts/validate-framework.sh` before opening a PR.
3. If you add content from a product repo, run `./scripts/sanitize-framework.sh` and confirm no banned patterns remain.
4. Update [CHANGELOG.md](CHANGELOG.md) under **Unreleased** for user-visible changes.

## Content guidelines

- Portable skills belong in `framework/.cursor`; employer-specific deploy/UX steps belong in `overlays/`.
- Use env placeholders (`${VAR}`) instead of hosts, passwords, or personal filesystem paths.
- Each new skill needs `name` and `description` in YAML frontmatter.

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).