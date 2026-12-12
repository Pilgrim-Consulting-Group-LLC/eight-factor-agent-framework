# Studio Commander overlay (reference)

**Not portable.** Contains deploy runbooks, generator/descriptor skills, and UX rules tied to Studio Commander / Tigerrock infrastructure.

Before use:

1. Replace hostnames, namespaces, and local paths with your environment.
2. Run `./scripts/sanitize-framework.sh` on this overlay if exporting outside your org.
3. Install with:

```bash
./scripts/install-framework.sh --target /path/to/repo --overlay studio-commander
```

Do not merge this overlay into the public portable `framework/` tree without review.