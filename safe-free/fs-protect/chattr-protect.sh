#!/bin/bash
set -euo pipefail

# Protects a directory/file from deletion/modification using chattr +i
# Requires root/sudo for chattr

TARGET_PATH="${1:?Error: Target path required}"

if [[ ! -e "$TARGET_PATH" ]]; then
    echo "Error: Path $TARGET_PATH does not exist."
    exit 1
fi

echo "Protecting $TARGET_PATH from deletion (setting +i)..."
sudo chattr +i "$TARGET_PATH"

echo "Path $TARGET_PATH is now immutable."
