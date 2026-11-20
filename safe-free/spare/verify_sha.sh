#!/bin/bash
set -euo pipefail

# verify_sha.sh: Verifies the checksum of the SPARE_LIST.json
# Usage: ./verify_sha.sh <path-to-json> <path-to-sha256>

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <json-file> <sha256-file>"
    exit 1
fi

JSON_FILE="${1:?JSON file path required}"
SHA_FILE="${2:?SHA file path required}"

# Create a temporary directory to perform the check
# sha256sum -c expects the paths in the sha256 file to be relative to the current dir
# or absolute. To avoid modifying the original files, we use a temp dir.
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# Copy files to temp dir to ensure the checksum check matches the local filename
# as recorded in the .sha256 file (which usually contains just the filename)
cp "$JSON_FILE" "$TMP_DIR/"
cp "$SHA_FILE" "$TMP_DIR/"

# Extract the filename from the JSON path to handle cases where the 
# .sha256 file contains a specific filename.
BASE_JSON=$(basename "$JSON_FILE")
# We rewrite the sha file in the temp dir to point to the local copy
sed -i "s|.*|$BASE_JSON  $(cat "$SHA_FILE" | awk '{print $1}')|" "$TMP_DIR/check.sha256"

cd "$TMP_DIR"
if sha256sum -c check.sha256 > /dev/null 2>&1; then
    echo "SHA256 verification successful."
    exit 0
else
    echo "SHA256 verification failed: Checksum mismatch."
    exit 1
fi
