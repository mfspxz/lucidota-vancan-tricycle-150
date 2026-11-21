import json
import sys
import hashlib
import subprocess
import os
from datetime import datetime

def get_file_hash(path):
    if not os.path.exists(path):
        return "LOST"
    sha256_hash = hashlib.sha256()
    with open(path, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def main():
    if len(sys.argv) < 7:
        print("Usage: record_provenance.py <output.json> <source-commit> <toolchain> <inputs-hash> <output-hash> <rebuild-cmd>")
        sys.exit(1)

    output_file = sys.argv[1]
    source_commit = sys.argv[2]
    toolchain = sys.argv[3]
    inputs_hash = sys.argv[4]
    output_hash = sys.argv[5]
    rebuild_cmd = sys.argv[6]

    provenance_data = {
        "timestamp": datetime.utcnow().isoformat(),
        "source_commit": source_commit,
        "toolchain": toolchain,
        "inputs_hash": inputs_hash,
        "output_hash": output_hash,
        "rebuild_cmd": rebuild_cmd
    }

    # Atomic write
    temp_file = output_file + ".tmp"
    with open(temp_file, "w") as f:
        json.dump(provenance_data, f, indent=2)
    os.rename(temp_file, output_file)

    # Append to ledger
    ledger_path = os.path.expanduser("~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl")
    try:
        subprocess.run([
            "python3", "safe-free/ledger/append_ledger.py",
            ledger_path, "REBUILD", output_file,
            "--reason", f"Provenance recorded for {source_commit}"
        ], check=True)
    except subprocess.CalledProcessError as e:
        print(f"Ledger append failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
