# Spare List Management

The Spare List is the source of truth for paths that must never be deleted. It is stored at `~/workspace/organelle/factory/shared-target/SPARE_LIST.json`.

## Adding a New Entry

To add a path to the protected spare list, follow these 5 steps exactly:

1. **Edit JSON**: Add the path to the `paths` array in `~/workspace/organelle/factory/shared-target/SPARE_LIST.json`.
2. **Recompute SHA256**: Generate a new checksum file for the updated JSON using `safe-free/spare/generate_sha.sh`.
3. **Re-sign**: Create a new cryptographic signature for the checksum file using the project's secure signing key.
4. **Append Ledger**: Record the addition in the delete ledger:
   `python3 safe-free/ledger/append_ledger.py ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl SPARE_LIST_ADD <path> --reason "Adding new spare path"`
5. **Verify**: Confirm the update is valid:
   `python3 safe-free/spare/verify_spare_list.py ~/workspace/organelle/factory/shared-target/SPARE_LIST.json ~/workspace/organelle/factory/shared-target/SPARE_LIST.sha256 ~/workspace/organelle/factory/shared-target/SPARE_LIST.sig`
