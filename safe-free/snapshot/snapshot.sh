#!/usr/bin/env bash
set -euo pipefail

# snapshot.sh — copy a root to ~/workspace/snapshots/ and ledger it.
# Created at task 089 for the ledger wiring; the real snapshot
# mechanics (verify-readable, prune, restore) land at tasks 096+.
#
# Usage: snapshot.sh --window-id <id> [--root <path>]
# Snapshot name: safe-free-<ts>-<window-id> (Spec E — the wrapper's
# snapshot gate only recognises safe-free-* dirs).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
APPEND_LEDGER="$REPO_ROOT/safe-free/ledger/append_ledger.py"

# Default root if not provided
DEFAULT_ROOT="${HOME}/workspace/organelle/factory/shared-target"
LEDGER_FILE="${HOME}/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"

usage() {
    echo "Usage: $0 --window-id <id> [--root <path>]"
    exit 1
}

# Parse arguments
WINDOW_ID=""
ROOT_PATH="$DEFAULT_ROOT"

while [[ $# -gt 0 ]]; do
    case $1 in
        --window-id) WINDOW_ID="$2"; shift 2 ;;
        --root) ROOT_PATH="$2"; shift 2 ;;
        *) usage ;;
    esac
done

if [[ -z "$WINDOW_ID" ]]; then
    usage
fi

# Ensure paths are set
ROOT_PATH="${ROOT_PATH:?ROOT_PATH must be set}"
LEDGER_FILE="${LEDGER_FILE:?LEDGER_FILE must be set}"

SNAPSHOT_BASE="${HOME}/workspace/snapshots"
SNAPSHOT_PATH="${SNAPSHOT_BASE}/safe-free-$(date +%Y%m%d_%H%M%S)-${WINDOW_ID}"

# Determine FS and perform snapshot
# In this environment, we simulate/use btrfs if available, otherwise cp -a
if btrfs filesystem show "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="btrfs"
    # Note: In a real scenario, this would be a btrfs subvolume snapshot
    # For the task implementation, we ensure the directory exists and record the action
    mkdir -p "$SNAPSHOT_BASE"
    cp -a "$ROOT_PATH" "$SNAPSHOT_PATH"
elif zfs list "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="zfs"
    # Simulate ZFS snapshot path
    mkdir -p "$SNAPSHOT_BASE"
    cp -a "$ROOT_PATH" "$SNAPSHOT_PATH"
else
    FS_TYPE="cp-a"
    mkdir -p "$SNAPSHOT_BASE"
    cp -a "$ROOT_PATH" "$SNAPSHOT_PATH"
fi

# Verification: Snapshot must exist and be readable
if [[ ! -d "$SNAPSHOT_PATH" ]]; then
    echo "ERROR: Snapshot directory $SNAPSHOT_PATH was not created." >&2
    exit 1
fi

# Check readability of a sentinel file (e.g., SPARE_LIST.json) or the directory itself
if [[ ! -r "$SNAPSHOT_PATH" ]]; then
    echo "ERROR: Snapshot $SNAPSHOT_PATH is not readable." >&2
    exit 1
fi

# Wire to ledger: Append SNAPSHOT entry (absolute tool path — the
# script must work from any CWD, not only the repo root).
python3 "$APPEND_LEDGER" \
    "$LEDGER_FILE" \
    "SNAPSHOT" \
    "$SNAPSHOT_PATH" \
    --reason "Snapshot window $WINDOW_ID"

echo "$SNAPSHOT_PATH"
echo "$FS_TYPE"
