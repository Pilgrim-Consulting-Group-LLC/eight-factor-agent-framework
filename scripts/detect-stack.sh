#!/usr/bin/env bash
# Emit a markdown stack summary for a target git repository.
set -euo pipefail
TARGET="${1:-.}"
cd "$TARGET"

section() { printf '\n## %s\n\n' "$1"; }
bullet() { printf -- '- %s\n' "$*"; }

printf '# Stack detection\n\nRoot: `%s`\n' "$(pwd)"

section "Languages / build"
for f in package.json pnpm-lock.yaml yarn.lock go.mod Cargo.toml *.sln Directory.Build.props pom.xml build.gradle pyproject.toml; do
  [[ -e $f ]] && bullet "found \`$f\`"
done

if [[ -f package.json ]]; then
  bullet "package name: $(node -p "require('./package.json').name" 2>/dev/null || echo unknown)"
  deps="$(node -p "Object.keys({...require('./package.json').dependencies,...require('./package.json').devDependencies}).join(', ')" 2>/dev/null || true)"
  for hint in react vue angular @angular/core next nuxt express fastify nestjs; do
    echo "$deps" | grep -qi "$hint" && bullet "likely uses \`$hint\`"
  done
fi

n_csproj=$(find . -name '*.csproj' -not -path './.git/*' 2>/dev/null | wc -l | tr -d ' ')
if [[ "$n_csproj" != "0" ]]; then
  bullet ".NET projects: $n_csproj csproj file(s)"
fi

section "CI"
for w in .github/workflows/*.{yml,yaml}; do
  [[ -f "$w" ]] && bullet "\`$w\`"
done

section "Existing AI configuration"
for p in .cursor AGENTS.md CLAUDE.md .cursorrules; do
  [[ -e "$p" ]] && bullet "\`$p\` present"
done
[[ -f .cursor/STACK.md ]] && bullet "\`.cursor/STACK.md\` configured" || bullet "\`.cursor/STACK.md\` missing (use STACK.template.md)"

section "Suggested 8FA packs"
bullet "security-baseline-web + qa-baseline (all web/backend repos)"
bullet "solid-cross-stack + simplicity-audit-pack (multi-module repos)"
if [[ -f package.json ]] && node -p "JSON.stringify(require('./package.json'))" 2>/dev/null | grep -qi '@angular/core'; then
  bullet "standards-checks 8fa-ux rules (Angular detected)"
else
  bullet "skip 8fa-ux Semgrep/docs unless frontend is Angular"
fi