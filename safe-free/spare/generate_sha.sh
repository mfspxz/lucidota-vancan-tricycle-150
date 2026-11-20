#!/bin/bash
set -euo pipefail

# The driver provides the shared-target root via environment or default
TARGET_ROOT="${SAFE_FREE_TARGET_ROOT:-/home/hatch/workspace/organelle/factory/shared-target}"
SPARE_LIST="${TARGET_ROOT}/SPARE_LIST.json"

if [[ ! -f "$SPARE_LIST" ]]; then
    echo "Error: SPARE_LIST.json not found at $SPARE_LIST" >&2
    exit 1
fi

sha256sum "$SPARE_LIST" > "${SPARE_LIST}.sha256"
