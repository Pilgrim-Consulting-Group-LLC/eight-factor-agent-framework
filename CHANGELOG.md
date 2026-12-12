# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] - 2026-12-12

### Added

- `STACK.template.md` / auto `STACK.md` on install for stack-agnostic engineer and DBA personas.
- `qa-framework.sh`, `qa-target-repo.sh`, `detect-stack.sh` for adoption QA on any repo.
- Skills: **adoption-assessment**, **codebase-improvement-audit**; rule `framework-adoption.mdc`.
- `generate-catalog.sh`, `tests/test-install-validate.sh`, `overlays/_template/`, docs `qa-adoption.md` and `vendor-sync.md`.

### Changed

- **senior-engineer** and **senior-dba** rules/CONTEXT generalized for multi-stack use.
- CI runs full `qa-framework.sh`.

## [1.0.0] - 2026-12-12

### Added

- Initial public extract of portable 8FA Cursor framework from Studio Commander / Tigerrock Apps agent library.
- Personas: senior PM, architect, engineer, QA, security manager, DBA, initiative manager, vibe-coder, delivery workflows.
- Stack packs: security baseline, QA baseline, SOLID cross-stack, simplicity audit.
- Standards checks (Semgrep + 8FA UX markdown rules).
- Scripts: `bootstrap-extract`, `sanitize-framework`, `validate-framework`, `install-framework`.
- Studio Commander reference overlay (non-portable; review before use).
- Documentation for greenfield and brownfield adoption.