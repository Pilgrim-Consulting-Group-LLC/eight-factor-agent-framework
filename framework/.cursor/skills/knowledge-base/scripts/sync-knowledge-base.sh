#!/usr/bin/env bash
#
# Sync a team knowledge base from Google Drive
# folder into a local cache that lives OUTSIDE every repo's git tree.
#
# This script is OPT-IN: it downloads files. Only run it when the user has
# explicitly asked to sync/download the knowledge base.
#
# Tooling (venv) and the cache both live outside the repos so nothing is ever
# committed. The script can be copied verbatim into any of the four repos
# (new-day, new-day-api, staff-mobile-app, student-mobile-app); all paths are
# derived from the script's own location, so it works on any machine and in
# any workspace folder. The cache lands in the PARENT folder of the repo
# (i.e. the workspace folder that contains the repos).
#
# Usage:
#   .cursor/skills/knowledge-base/scripts/sync-knowledge-base.sh            # gdown (public folder)
#   .cursor/skills/knowledge-base/scripts/sync-knowledge-base.sh --rclone   # rclone copy (needs "gdrive" remote)

set -euo pipefail

FOLDER_ID="${GOOGLE_DRIVE_FOLDER_ID:-}"
REMOTE="${KNOWLEDGE_BASE_REMOTE:-gdrive}"
if [ -z "${FOLDER_ID}" ]; then
  echo "ERROR: set GOOGLE_DRIVE_FOLDER_ID before running sync." >&2
  exit 1
fi
FOLDER_URL="https://drive.google.com/drive/folders/${FOLDER_ID}"

# Resolve everything relative to this script so it works on any machine.
# The script lives at <repo>/.cursor/skills/knowledge-base/scripts/, so the
# repo root is four levels up, and the workspace folder is its parent.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../.." && pwd)"
WORKSPACE_DIR="$(dirname "${REPO_ROOT}")"

# Shared cache: sibling of the repos, outside every git tree.
DEST="${WORKSPACE_DIR}/knowledge-base"

# External tooling venv: also outside every repo so it is never committed.
TOOLING_DIR="${WORKSPACE_DIR}/.kb-tooling"
VENV_DIR="${TOOLING_DIR}/venv"

MODE="gdown"
if [ "${1:-}" = "--rclone" ]; then
  MODE="rclone"
fi

echo "==> Knowledge-base sync"
echo "    Mode:   ${MODE}"
echo "    Folder: ${FOLDER_URL}"
echo "    Dest:   ${DEST}"
echo

mkdir -p "${DEST}"

if [ "${MODE}" = "rclone" ]; then
  # On-demand authenticated copy via rclone. Requires a remote named "gdrive".
  if ! command -v rclone >/dev/null 2>&1; then
    echo "ERROR: rclone is not installed. Install with: brew install rclone" >&2
    exit 1
  fi
  if ! rclone listremotes 2>/dev/null | grep -q "^${REMOTE}:$"; then
    echo "ERROR: no rclone remote named \"${REMOTE}\" is configured." >&2
    echo "Run \"rclone config\" or set KNOWLEDGE_BASE_REMOTE, then re-run." >&2
    exit 1
  fi
  echo "==> Copying folder contents via rclone..."
  rclone copy "${REMOTE}:" "${DEST}" --drive-root-folder-id "${FOLDER_ID}" --progress
else
  # Default: gdown against the public folder ("anyone with the link can view").
  if [ ! -x "${VENV_DIR}/bin/gdown" ]; then
    echo "==> Installing gdown into venv at ${VENV_DIR}"
    mkdir -p "${TOOLING_DIR}"
    if [ ! -d "${VENV_DIR}" ]; then
      python3 -m venv "${VENV_DIR}"
    fi
    "${VENV_DIR}/bin/python" -m pip install --quiet --upgrade pip
    "${VENV_DIR}/bin/python" -m pip install --quiet gdown
  fi

  GDOWN="${VENV_DIR}/bin/gdown"

  echo "==> Downloading folder contents via gdown..."
  if ! "${GDOWN}" --folder "${FOLDER_URL}" -O "${DEST}"; then
    echo
    echo "ERROR: gdown could not download the folder." >&2
    echo "Most likely the folder is not publicly accessible." >&2
    echo "Fix one of the following, then re-run this script:" >&2
    echo "  1. In Google Drive, set the folder sharing to \"Anyone with the link can view\"." >&2
    echo "  2. Or configure an rclone \"gdrive\" remote and re-run with --rclone." >&2
    exit 1
  fi
fi

echo
echo "==> Sync complete."
echo "    Files are in: ${DEST}"
echo
echo "==> Contents:"
if command -v tree >/dev/null 2>&1; then
  tree -L 2 "${DEST}"
else
  ls -laR "${DEST}" | head -n 200
fi
