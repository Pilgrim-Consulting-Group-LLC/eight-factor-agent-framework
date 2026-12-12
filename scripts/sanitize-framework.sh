#!/usr/bin/env bash
# Scrub org-specific paths, credentials, and infra hostnames from portable framework tree.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${1:-$ROOT/framework}"

if [[ ! -d "$TARGET" ]]; then
  echo "Target not found: $TARGET" >&2
  exit 1
fi

find "$TARGET" -type f \( -name '*.md' -o -name '*.sh' -o -name '*.mdc' -o -name '*.json' -o -name '*.yml' \) -print0 |
  xargs -0 perl -pi -e '
    s/123qwe/\$\{SMOKE_TEST_PASSWORD\}/g;
    s/8figure_dev_pass/\$\{DEV_DB_PASSWORD\}/g;
    s/3jNv7CaAz1xYJsL\.67ec76cdf8c2/\$\{TIDB_USER\}/g;
    s/gateway04\.us-east-1\.prod\.aws\.tidbcloud\.com/\$\{TIDB_HOST\}/g;
    s/1Me3lflP5PD6NvuR8dy-czXv_wUb7nqzR/\$\{GOOGLE_DRIVE_FOLDER_ID\}/g;
    s#/Users/kennpalm/[^\s`"]+#\$\{LOCAL_PROJECT_ROOT\}/#g;
    s/staging\.studiocommander\.app/\$\{STAGING_FRONTEND_HOST\}/g;
    s/dash-api\.studiocommander\.info/\$\{DASHBOARD_API_HOST\}/g;
    s/dash\.studiocommander\.info/\$\{DASHBOARD_FRONTEND_HOST\}/g;
    s/\.studiocommander\.(app|info)/.\$\{PRODUCT_DOMAIN\}/g;
  '

echo "Sanitized: $TARGET"