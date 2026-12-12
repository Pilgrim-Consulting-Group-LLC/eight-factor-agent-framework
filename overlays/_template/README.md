# Team overlay template

Copy this directory to `overlays/<your-product>/` and add `.cursor/` content that must **not** live in the portable framework:

- Product-specific deploy runbooks
- Codegen / descriptor skills
- Branded UX guidelines
- Internal hostnames (use env placeholders in shared docs)

```bash
cp -R overlays/_template overlays/my-product
# Add rules, skills, contexts under overlays/my-product/.cursor/
./scripts/install-framework.sh --target /path/to/repo --overlay my-product
```

Keep secrets and customer data out of overlays you publish.