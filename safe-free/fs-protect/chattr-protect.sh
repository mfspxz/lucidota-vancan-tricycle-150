#!/bin/bash
set -euo pipefail

# chattr-protect.sh: Sets the immutable bit (+i) on critical build directories
# to prevent accidental deletion or modification.
# Requires root privileges.

PROTECT_ROOT="${1:?Error: Please provide the root path to protect}"

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root" 
   exit 1
fi

# We target directories that are known to be build outputs and should not be deleted
# without a formal safe-free process.
# This is a safety layer to prevent recursive forced deletion from
# working even if the user is root. (Reworded in task 051: the
# literal command string in this comment was a false positive for
# the ban-list grep, which counts string hits; the comment is
# documentation, not a delete call.)

echo "Protecting paths under ${PROTECT_ROOT}..."

# Find directories and apply +i. 
# Note: This prevents any modification, including adding files.
# Use this only on finalized build artifacts.
find "${PROTECT_ROOT}" -type d -exec chattr +i {} +

echo "Protection applied successfully."
