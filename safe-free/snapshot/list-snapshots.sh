#!/usr/bin/env bash
set -euo pipefail

# list-snapshots.sh: Lists snapshots in the snapshot directory
# Sorted by newest first, showing date and size.

SNAPSHOT_ROOT="${HOME}/workspace/snapshots"

if [[ ! -d "${SNAPSHOT_ROOT}" ]]; then
    echo "Snapshot directory ${SNAPSHOT_ROOT} does not exist."
    exit 0
fi

echo "Listing snapshots in ${SNAPSHOT_ROOT} (Newest First):"
echo "--------------------------------------------------------------------------------"
printf "%-30s %-20s %-10s\n" "SNAPSHOT_NAME" "DATE" "SIZE"
echo "--------------------------------------------------------------------------------"

# Use find to get directories, sort by modification time (newest first)
# then use du for size and date command for human-readable time.
find "${SNAPSHOT_ROOT}" -maxdepth 1 -mindepth 1 -type d -printf "%T@ %p\n" | \
sort -rn | \
while read -r timestamp path; do
    name=$(basename "${path}")
    date_str=$(date -d "@${timestamp}" "+%Y-%m-%d %H:%M:%S")
    size_str=$(du -sh "${path}" | cut -f1)
    printf "%-30s %-20s %-10s\n" "${name}" "${date_str}" "${size_str}"
done
