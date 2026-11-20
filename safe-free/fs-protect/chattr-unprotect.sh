#!/bin/bash
set -euo pipefail

# Removes protection from a directory/file using chattr -i
# Requires root/sudo for chattr

TARGET_PATH="${1:?Error: Target path required}"

if [[ ! -e "$TARGET_PATH" ]]; then
    echo "Error: Path $TARGET_PATH does not exist."
    exit 1
fi

echo "Removing protection from $TARGET_PATH (setting -i)..."
sudo chattr -i "$TARGET_PATH"

echo "Path $TARGET_PATH is now mutable."
