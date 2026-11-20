# Signing Key Location

## Security Policy
The private signing keys used to authorize `SPARE-LIST.json` and its associated signatures MUST NEVER be committed to the version control system (Git). 

## Key Storage
The keys are stored outside the repository root to prevent accidental leakage and to ensure a separation of concerns between the codebase and the trust anchor.

**Current Key Path:**
`/home/hatch/.safe-free/keys/spare-list-signing-key.pem`

## Rotation Procedure
If a key is ever accidentally committed to the repository or suspected of compromise:
1. Generate a new key pair outside the repository.
2. Re-sign the current `SPARE-LIST.json`.
3. Update the ledger with a `SPARE_LIST_UPGRADE_V2` or a specific rotation entry.
4. Revoke the compromised key.
5. Log the rotation event in `SAFE_FREE_INCIDENT.md`.

## Verification
The `safe-free/spare/verify_spare_list.py` script uses the corresponding public key to verify signatures. The public key may be distributed via the trusted toolchain or stored in a read-only configuration directory on the target machine.
