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

mkdir -p "$SNAPSHOT_BASE"

# Determine FS and perform snapshot
if btrfs filesystem show "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="btrfs"
    # Btrfs read-only snapshot
    btrfs subvolume snapshot -r "$ROOT_PATH" "$SNAPSHOT_PATH"
elif zfs list "$ROOT_PATH" >/dev/null 2>&1; then
    FS_TYPE="zfs"
    # ZFS snapshot logic: ZFS snapshots are not directories in the same way,
    # but for the purpose of this interface and the shared-target root,
    # we execute the zfs snapshot command.
    # Note: $ROOT_PATH for ZFS must be the dataset name.
    zfs snapshot "$ROOT_PATH@safe-free-${WINDOW_ID}"
    # For the driver/wrapper to have a path to track, we record the snapshot name
    SNAPSHOT_PATH="${ROOT_PATH}@safe-free-${WINDOW_ID}"
else
    FS_TYPE="cp-a"
    echo "NO CoW FS — using cp -a"
    cp -a "$ROOT_PATH" "$SNAPSHOT_PATH"
fi

# Verification: Snapshot must exist and be readable
# For ZFS, we check if the snapshot exists via zfs list
if [[ "$FS_TYPE" == "zfs" ]]; then
    if ! zfs list "$SNAPSHOT_PATH" >/dev/null 2>&1; then
        echo "ERROR: ZFS Snapshot $SNAPSHOT_PATH was not created." >&2
        exit 1
    fi
else
    if [[ ! -d "$SNAPSHOT_PATH" ]]; then
        echo "ERROR: Snapshot directory $SNAPSHOT_PATH was not created." >&2
        exit 1
    fi
    if [[ ! -r "$SNAPSHOT_PATH" ]]; then
        echo "ERROR: Snapshot $SNAPSHOT_PATH is not readable." >&2
        exit 1
    fi
fi

# Wire to ledger: Append SNAPSHOT entry (absolute tool path — the
# script must work from any CWD, not only the repo root).
python3 "$APPEND_LEDGER" \
    "$LEDGER_FILE" \
    "SNAPSHOT" \
    "$SNAPSHOT_PATH" \
    --reason "Snapshot window $WINDOW_ID" \
    --window-id "$WINDOW_ID"

echo "$SNAPSHOT_PATH"
echo "$FS_TYPE"
