# Test: fetch-spare.sh Verification

This test ensures that `fetch-spare.sh` correctly verifies the SHA256 and signature of the spare list and rejects tampered files.

## Test Scenarios

1. **Successful Fetch**: Use a valid signed list. Expect `fetched and verified`.
2. **Tampered Content**: Modify `SPARE_LIST.json` without updating SHA/SIG. Expect `DENY`.
3. **Tampered SHA**: Modify `SPARE_LIST.json.sha256`. Expect `DENY`.
4. **Missing Signature**: Remove `.sig` file. Expect `DENY`.

## Execution Steps

```bash
# Setup test directory
mkdir -p /tmp/safe-free-test
cp /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json /tmp/safe-free-test/
cp /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json.sha256 /tmp/safe-free-test/
cp /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json.sig /tmp/safe-free-test/

# Scenario 1: Success
export SAFE_FREE_SPARE_LIST=/tmp/safe-free-test/SPARE_LIST.json
bash safe-free/dirty-tree/fetch-spare.sh

# Scenario 2: Tamper JSON
echo "tamper" >> /tmp/safe-free-test/SPARE_LIST.json
bash safe-free/dirty-tree/fetch-spare.sh

# Scenario 3: Tamper SHA (reset JSON first)
cp /home/hatch/workspace/organelle/factory/shared-target/SPARE_LIST.json /tmp/safe-free-test/
echo "badsha" > /tmp/safe-free-test/SPARE_LIST.json.sha256
bash safe-free/dirty-tree/fetch-spare.sh
```

## Test output (driver-appended)
