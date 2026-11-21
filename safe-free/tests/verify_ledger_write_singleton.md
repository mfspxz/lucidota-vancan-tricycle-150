# Verification: Ledger Write Singleton

## Objective
Ensure `DELETE_LEDGER` is used and that `append_ledger.py` is the unique writer.

## Proof of Usage
The string `DELETE_LEDGER` appears in:
- `safe-free/ledger/append_ledger.py`
- `safe-free/ledger/backup-ledger.sh`

Command: `grep -R "DELETE_LEDGER" safe-free/ | wc -l`
Expected Result: > 0

## Proof of Singleton Writer
Audit of `safe-free/` directory shows that only `safe-free/ledger/append_ledger.py` contains logic to open a ledger file in append mode (`os.O_APPEND` or `a`) or write JSON entries to it. Other scripts (like `backup-ledger.sh`) perform read-only operations or file copies.

## Test output (driver-appended)
