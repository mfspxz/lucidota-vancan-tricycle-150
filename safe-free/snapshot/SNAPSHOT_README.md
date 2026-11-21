# Snapshot Management

This directory contains tools for creating and restoring snapshots of the `shared-target` root to ensure data recoverability before any quarantine or hard-delete operations.

## Overview

Snapshots are required by the `safe-free` wrapper. A snapshot of the target root must have been taken within the last 24 hours before `--quarantine` or `--hard-delete` actions are permitted.

## Commands

### 1. Create a Snapshot
Creates a point-in-time copy of the target root.
```bash
bash safe-free/snapshot/snapshot.sh --window-id <id> [--root <path>]
```
- `--window-id`: A unique identifier for the snapshot window.
- `--root`: Optional. Defaults to `~/workspace/organelle/factory/shared-target`.
- **Behavior**: Detects the filesystem (ZFS, Btrfs, or generic) and uses the most efficient method (`zfs snapshot`, `btrfs subvolume snapshot`, or `cp -a`). Appends a `SNAPSHOT` entry to the ledger.

### 2. List Snapshots
Lists all existing snapshots and their timestamps.
```bash
bash safe-free/snapshot/list-snapshots.sh
```

### 3. Restore from Snapshot
Restores the target root to the state of a specific snapshot.
```bash
bash safe-free/snapshot/restore-from-snapshot.sh <snapshot-path> <target-root>
```
- `<snapshot-path>`: The path to the snapshot to restore from.
- `<target-root>`: The destination path to be restored.
- **Behavior**: Performs the restoration based on the snapshot type (e.g., `zfs rollback`, `btrfs subvolume snapshot <snap> <restore>`, or `cp -a`) and appends a `RESTORE` entry to the ledger.

## Storage Location
Snapshots are stored in: `~/workspace/snapshots/<window-id>`
