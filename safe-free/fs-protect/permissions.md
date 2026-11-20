# Build Directory Protection

To protect critical build directories from being accidentally moved to quarantine or deleted by the `safe-free` toolset, we utilize the Linux immutable attribute (`chattr +i`).

## Logic
1. **Protection**: `bash safe-free/fs-protect/chattr-protect.sh <path>`
   - Sets the `+i` attribute.
   - Prevents deletion, renaming, or modification of the file/directory, even by root.
2. **Unprotection**: `bash safe-free/fs-protect/chattr-unprotect.sh <path>`
   - Sets the `-i` attribute.
   - Required before any `safe-free --quarantine` or `--hard-delete` operation can target this path.

## Constraints
- This requires `sudo` privileges.
- This is a filesystem-level lock that complements the `SPARE-LIST.json` logic.
- The `safe-free` wrapper will fail with "Operation not permitted" if it attempts to `mv` an immutable directory to the quarantine zone.
