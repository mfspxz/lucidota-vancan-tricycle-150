# Build Directory Protection (chattr)

## Overview
To prevent accidental deletion of build directories (even by root), we utilize the Linux `chattr` (change attribute) utility. Setting the `+i` (immutable) attribute ensures that the file or directory cannot be modified, deleted, renamed, or linked to.

## Usage
- **Protect**: `sudo bash safe-free/fs-protect/chattr-protect.sh /path/to/build/dir`
- **Unprotect**: `sudo bash safe-free/fs-protect/chattr-unprotect.sh /path/to/build/dir`

## Safety Rules
1. **Quarantine First**: No directory should be `unprotected` unless it is immediately followed by a `mv` to `~/workspace/quarantine/` as per the safe-free protocol.
2. **Verification**: Always verify the attribute with `lsattr -d /path/to/dir`.
3. **Scope**: Only apply to finalized build outputs. Do not apply to active source trees or volatile logs.

## Test output (driver-appended)
