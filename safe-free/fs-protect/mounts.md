# Mount-level Protection

## Overview
For higher-security environments, build directories can be mounted as Read-Only (RO). This provides a kernel-level guarantee that no writes can occur.

## Implementation Strategy
1. Use Btrfs snapshots for the build output.
2. Mount the snapshot as a read-only subvolume:
   `mount -o ro /dev/mapper/vg-btrfs /home/hatch/workspace/organelle/factory/shared-target/build-output`

## Comparison: chattr vs RO Mount
| Feature | chattr +i | RO Mount |
| :--- | :--- | :--- |
| Scope | Per file/dir | Per mount point |
| Root Bypass | Requires `chattr -i` | Requires `mount -o rw` |
| Performance | No overhead | No overhead |
| Granularity | High | Low |

## Test output (driver-appended)
