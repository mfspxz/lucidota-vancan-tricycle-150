# Dirty Tree Allowlist

This document defines the files within the shared-target root that are permitted to be "dirty" (modified) without triggering a driver halt during the `resume-driver.sh` check.

## Current Status
NO ALLOWLIST — halt on any dirty file.

## Rules
1. The `SPARE-LIST.md` and `SPARE_LIST.json` are NEVER on the allowlist; they must be verified via signature and hash.
2. Any entry added here must include the absolute path and a technical justification.
3. The `resume-driver.sh` script treats any modification to a non-allowlisted file in the shared-target as a reason to FAIL the check.
