#!/usr/bin/env bash
# Build machine-readable skill catalog for discovery tools.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FRAMEWORK="$ROOT/framework/.cursor"
OUT="$ROOT/framework/catalog.json"
export FRAMEWORK OUT

python3 <<'PY'
import json, re, pathlib, os
root = pathlib.Path(os.environ["FRAMEWORK"])
skills = []
for path in sorted(root.rglob("SKILL.md")):
    rel = path.relative_to(root)
    text = path.read_text(encoding="utf-8", errors="replace")
    name = None
    desc = None
    if text.startswith("---"):
        m = re.search(r"^---\s*\n(.*?)\n---", text, re.S)
        if m:
            fm = m.group(1)
            nm = re.search(r"^name:\s*(.+)$", fm, re.M)
            dm = re.search(r"^description:\s*>?\s*\n((?:\s+.+\n?)+)", fm, re.M)
            if nm:
                name = nm.group(1).strip()
            if dm:
                desc = re.sub(r"\s+", " ", dm.group(1)).strip()
            else:
                dm2 = re.search(r"^description:\s*(.+)$", fm, re.M)
                if dm2:
                    desc = dm2.group(1).strip()
    if not name:
        hm = re.search(r"^# Skill:\s*(.+)$", text, re.M)
        if hm:
            name = re.sub(r"[^a-z0-9]+", "-", hm.group(1).lower()).strip("-")
    persona = None
    parts = rel.parts
    if "contexts" in parts:
        i = parts.index("contexts")
        if i + 1 < len(parts):
            persona = parts[i + 1]
    skills.append({
        "name": name or path.parent.name,
        "path": str(rel).replace("\\", "/"),
        "persona": persona,
        "description": desc or "",
    })
out = pathlib.Path(os.environ["OUT"])
out.write_text(json.dumps({"version": 1, "skill_count": len(skills), "skills": skills}, indent=2) + "\n")
print(f"Wrote {out} ({len(skills)} skills)")
PY