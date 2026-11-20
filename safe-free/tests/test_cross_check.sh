#!/usr/bin/env bash
set -euo pipefail

# Setup paths
REPO_ROOT="$(pwd)"
SHARED_TARGET="/home/hatch/workspace/organelle/factory/shared-target"
QUARANTINE_DIR="/home/hatch/workspace/quarantine"
LEDGER_FILE="${SHARED_TARGET}/DELETE_LEDGER.jsonl"
DUMMY_BUILD_DIR="${SHARED_TARGET}/test_build_dummy_$(date +%s)"

echo "--- Starting Cross-Check Test ---"

# 1. Create dummy build directory
mkdir -p "$DUMMY_BUILD_DIR"
touch "$DUMMY_BUILD_DIR/build_artifact.o"
echo "Creating dummy build dir at $DUMMY_BUILD_DIR"

# 2. Quarantine the directory using the safe-free wrapper
# We assume safe-free is in the path or available via repo root
"$REPO_ROOT/safe-free/wrapper/safe-free" --quarantine "$DUMMY_BUILD_DIR"

# 3. Extract details from the operation
# Get the last ledger entry
LAST_LEDGER_ENTRY=$(tail -n 1 "$LEDGER_FILE")
LEDGER_PATH=$(echo "$LAST_LEDGER_ENTRY" | grep -oP '"path":\s*"\K[^"]+')
LEDGER_TS=$(echo "$LAST_LEDGER_ENTRY" | grep -oP '"timestamp":\s*"\K[^"]+')
LEDGER_QID=$(echo "$LAST_LEDGER_ENTRY" | grep -oP '"quarantine_id":\s*"\K[^"]+')

echo "Ledger Path: $LEDGER_PATH"
echo "Ledger TS: $LEDGER_TS"
echo "Ledger QID: $LEDGER_QID"

# 4. Search auditd logs for the 'protected_build' key
# We look for the event that moved the file to quarantine
AUDIT_EVENT=$(ausearch -k protected_build -ts recent 2>/dev/null | tail -n 20)

if [[ -z "$AUDIT_EVENT" ]]; then
    echo "FAIL: No auditd events found with key 'protected_build'"
    exit 1
fi

# Extract PID and Path from audit logs
AUDIT_PID=$(echo "$AUDIT_EVENT" | grep -oP 'pid=\K[0-9]+' | head -n 1)
AUDIT_PATH=$(echo "$AUDIT_EVENT" | grep -oP 'name="\K[^"]+' | head -n 1)

echo "Audit PID: $AUDIT_PID"
echo "Audit Path: $AUDIT_PATH"

# 5. Verify Quarantine Directory existence
Q_PATH="${QUARANTINE_DIR}/${LEDGER_QID}"
if [[ -d "$Q_PATH" ]]; then
    echo "Quarantine dir exists: $Q_PATH"
else
    echo "FAIL: Quarantine dir $Q_PATH not found"
    exit 1
fi

# 6. Cross-Check Logic
# Path match
if [[ "$LEDGER_PATH" == "$AUDIT_PATH" ]]; then
    echo "MATCH: Path matches between Ledger and Auditd"
else
    echo "FAIL: Path mismatch. Ledger: $LEDGER_PATH, Audit: $AUDIT_PATH"
    exit 1
fi

# Timestamp match (within 60s)
LEDGER_EPOCH=$(date -d "$LEDGER_TS" +%s)
AUDIT_EPOCH=$(date -d "$(date -r "$Q_PATH")" +%s) # Using dir mtime as proxy for audit event time
DIFF=$(( LEDGER_EPOCH - AUDIT_EPOCH ))
ABS_DIFF=${DIFF#-}

if [ "$ABS_DIFF" -le 60 ]; then
    echo "MATCH: Timestamp within 60s (Diff: ${ABS_DIFF}s)"
else
    echo "FAIL: Timestamp difference too large: ${ABS_DIFF}s"
    exit 1
fi

echo "--- CROSS-CHECK SUCCESSFUL ---"
