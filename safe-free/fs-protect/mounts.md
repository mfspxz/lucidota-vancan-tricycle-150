# Mount-level Protection

## Overview
For higher-security environments, build directories can be mounted as Read-Only (RO). This provides a kernel-level guarantee that no writes can occur.

## Implementation Strategy
1. Use Btrfs snapshots for the build output.
2. Mount the snapshot as a read-only subvolume:
   `mount -o ro /dev/mapper/vg-btrfs /home/hatch/workspace/organelle/factory/shared-target/build-output`

## Live Bench Protection (Bind Mounts)
During "freeing windows" (when `safe-free` is active), specific live bench directories can be protected using read-only bind mounts to prevent accidental modification or deletion of active build artifacts.

### Mounting for Protection
To protect a directory, bind mount it to itself as read-only:
```bash
sudo mount --bind -o ro /home/hatch/workspace/organelle/factory/shared-target/bench-dir /home/hatch/workspace/organelle/factory/shared-target/bench-dir
```

### Unmounting for Maintenance
To return the directory to read-write mode:
```bash
sudo umount -l /home/hatch/workspace/organelle/factory/shared-target/bench-dir
```

### Ledger Integration
Every mount/unmount action during a freeing window must be recorded in the ledger to maintain provenance.

- **Mount Action**:
  `python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl QUARANTINE /home/hatch/workspace/organelle/factory/shared-target/bench-dir --reason "RO bind mount for protection"`
- **Unmount Action**:
  `python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl RESTORE /home/hatch/workspace/organelle/factory/shared-target/bench-dir --reason "Unmounted RO bind mount"`

## Comparison: chattr vs RO Mount
| Feature | chattr +i | RO Mount |
| :--- | :--- | :--- |
| Scope | Per file/dir | Per mount point |
| Root Bypass | Requires `chattr -i` | Requires `mount -o rw` |
| Performance | No overhead | No overhead |
| Granularity | High | Low |

## Test output (driver-appended)
