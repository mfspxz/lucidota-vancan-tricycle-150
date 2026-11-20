#!/usr/bin/env python3
"""verify_spare_list.py — fail-closed verifier for the signed spare list (Spec A).

Usage: python3 verify_spare_list.py <list.json> <sha256-file> <sig-file>
Prints ALLOW or DENY + reason. Exit 0 = ALLOW, 1 = DENY.
Env override: SAFE_FREE_SPARE_LIST replaces the <list.json> argument.
Pubkey: ~/workspace/proof-ledger/WSIG_PUBKEY (override: WSIG_PUBKEY env var).

Checks, in order (fail-closed, no fallback past a failure):
  1. sha256 of the list matches the .sha256 file
  2. Ed25519 signature verifies (pl wsign format: wsig1:<keyid>:<hex sig>,
     signed over the raw file bytes) against the published public key
  3. list validates against SPARE_LIST.schema.json (jsonschema; manual
     fallback if jsonschema is unavailable — same rules, no silent pass)

Any failure -> DENY. No delete logic lives in this file.
"""
import hashlib
import json
import os
import sys
import subprocess

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
SCHEMA_PATH = os.path.join(SCRIPT_DIR, "SPARE_LIST.schema.json")
DEFAULT_PUBKEY = os.path.expanduser("~/workspace/proof-ledger/WSIG_PUBKEY")
LEDGER_PATH = "/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl"

PROTECTIONS = {"NEVER_FREE", "QUARANTINE_ONLY"}
CLASSES = {"LOW", "HIGH", "NEVER"}
KINDS = {"build_output", "rebuild_path", "live_bench", "bench", "source"}
ENTRY_FIELDS = {
    "path", "kind", "protection", "rebuild_cost_min", "rebuild_cost_class",
    "rebuild_cmd", "rebuild_inputs_hash", "output_hash", "owner", "notes",
}


def deny(reason, list_path=None):
    """Prints DENY and logs SPARE_VERIFY_FAIL to ledger if path is provided."""
    print("DENY: %s" % reason)
    if list_path:
        try:
            # Interface: python3 safe-free/ledger/append_ledger.py <ledger-file> <ACTION> <path> [--reason R]
            ledger_script = os.path.join(SCRIPT_DIR, "..", "ledger", "append_ledger.py")
            subprocess.run([
                sys.executable, ledger_script,
                LEDGER_PATH, "SPARE_VERIFY_FAIL", list_path,
                "--reason", reason
            ], check=False, capture_output=True)
        except Exception:
            pass # Do not let ledger failure mask the DENY
    sys.exit(1)


def check_sha256(json_path, sha_path):
    try:
        with open(sha_path, "r") as f:
            expected = f.read().strip().split()[0]
    except (OSError, IndexError) as e:
        return False, "cannot read sha256 file: %s" % e
    try:
        h = hashlib.sha256()
        with open(json_path, "rb") as f:
            for block in iter(lambda: f.read(65536), b""):
                h.update(block)
    except OSError as e:
        return False, "cannot read list file: %s" % e
    if h.hexdigest() != expected:
        return False, "SHA256 mismatch: expected %s, got %s" % (expected, h.hexdigest())
    return True, "SHA256 match"


def check_signature(json_path, sig_path):
    try:
        with open(sig_path, "r") as f:
            sig_text = f.read().strip()
    except OSError as e:
        return False, "cannot read sig file: %s" % e
    parts = sig_text.split(":")
    if len(parts) != 3 or parts[0] != "wsig1":
        return False, "sig file is not wsig1 format"
    try:
        sig = bytes.fromhex(parts[2])
    except ValueError:
        return False, "sig is not valid hex"
    if len(sig) != 64:
        return False, "sig is not 64 bytes"
    pubkey_path = os.environ.get("WSIG_PUBKEY", DEFAULT_PUBKEY)
    try:
        with open(pubkey_path, "r") as f:
            pub_bytes = bytes.fromhex(f.read().strip())
    except (OSError, ValueError) as e:
        return False, "cannot load public key %s: %s" % (pubkey_path, e)
    try:
        from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
        from cryptography.exceptions import InvalidSignature
    except ImportError:
        return False, "cryptography module unavailable — cannot verify signature"
    try:
        with open(json_path, "rb") as f:
            data = f.read()
        Ed25519PublicKey.from_public_bytes(pub_bytes).verify(sig, data)
    except InvalidSignature:
        return False, "signature does not match list bytes"
    except (OSError, ValueError) as e:
        return False, "signature verification error: %s" % e
    return True, "signature valid"


def validate_manual(data):
    """Same rules as SPARE_LIST.schema.json, used only if jsonschema is missing."""
    if not isinstance(data, dict):
        return False, "root is not a JSON object"
    if data.get("schema_version") != 2:
        return False, "schema_version is not 2"
    entries = data.get("entries")
    if not isinstance(entries, list):
        return False, "entries is not a list"
    for i, entry in enumerate(entries):
        if not isinstance(entry, dict):
            return False, "entry %d is not an object" % i
        if "path" not in entry:
            return False, "entry %d missing path" % i
        if entry.get("protection") not in PROTECTIONS:
            return False, "entry %d has invalid protection" % i
        if entry.get("kind") not in KINDS:
            return False, "entry %d has invalid kind" % i
        if entry.get("rebuild_cost_class") not in CLASSES:
            return False, "entry %d has invalid rebuild_cost_class" % i
    return True, "manual validation pass"


def main():
    # Handle env override for testing
    list_arg = os.environ.get("SAFE_FREE_SPARE_LIST")
    if not list_arg:
        if len(sys.argv) < 4:
            print("Usage: %s <list.json> <sha256-file> <sig-file>" % sys.argv[0])
            sys.exit(1)
        list_arg = sys.argv[1]
    
    sha_path = sys.argv[2] if len(sys.argv) > 2 else None
    sig_path = sys.argv[3] if len(sys.argv) > 3 else None

    if not all([list_arg, sha_path, sig_path]):
        print("Error: Missing required file paths")
        sys.exit(1)

    # 1. SHA256 check
    ok, msg = check_sha256(list_arg, sha_path)
    if not ok:
        deny(msg, list_arg)

    # 2. Signature check
    ok, msg = check_signature(list_arg, sig_path)
    if not ok:
        deny(msg, list_arg)

    # 3. Schema check
    try:
        with open(list_arg, "r") as f:
            data = json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        deny("JSON parse error: %s" % e, list_arg)

    try:
        import jsonschema
        with open(SCHEMA_PATH, "r") as f:
            schema = json.load(f)
        jsonschema.validate(instance=data, schema=schema)
    except ImportError:
        # Fallback to manual validation if jsonschema is missing
        ok, msg = validate_manual(data)
        if not ok:
            deny(msg, list_arg)
    except (OSError, json.JSONDecodeError) as e:
        deny("Schema file error: %s" % e, list_arg)
    except jsonschema.ValidationError as e:
        deny("Schema validation failed: %s" % e.message, list_arg)

    print("ALLOW")
    sys.exit(0)


if __name__ == "__main__":
    main()
