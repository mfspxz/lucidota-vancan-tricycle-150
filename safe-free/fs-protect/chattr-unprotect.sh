#!/bin/bash
set -euo pipefail

# chattr-unprotect.sh: Removes the immutable bit (-i) from build directories
# to allow authorized modification or movement to quarantine.
# Requires root privileges.

UNPROTECT_ROOT="${1:?Error: Please provide the root path to unprotect}"

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root" 
   exit 1
fi

echo "Unprotecting paths under ${UNPROTECT_ROOT}..."

find "${UNPROTECT_ROOT}" -type d -exec chattr -i {} +

echo "Protection removed successfully."
