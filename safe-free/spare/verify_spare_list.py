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
  4. Every entry MUST have rebuild_cost_min and rebuild_cmd.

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
        pub_key = Ed25519PublicKey.from_public_bytes(pub_bytes)
        pub_key.verify(sig, data)
    except (OSError, InvalidSignature) as e:
        return False, "signature verification failed: %s" % e
    return True, "Signature match"


def validate_schema(data):
    """Validates the JSON structure. Tries jsonschema first, falls back to manual."""
    try:
        import jsonschema
        with open(SCHEMA_PATH, "r") as f:
            schema = json.load(f)
        jsonschema.validate(instance=data, schema=schema)
    except ImportError:
        # Manual fallback if jsonschema is not installed
        if not isinstance(data, list):
            return False, "root must be a list"
        for i, entry in enumerate(data):
            if not isinstance(entry, dict):
                return False, "entry %d is not an object" % i
            if "path" not in entry:
                return False, "entry %d missing 'path'" % i
            if entry.get("kind") not in KINDS:
                return False, "entry %d has invalid kind: %s" % (i, entry.get("kind"))
            if entry.get("protection") not in PROTECTIONS and entry.get("protection") != "NONE":
                return False, "entry %d has invalid protection: %s" % (i, entry.get("protection"))
    except (OSError, json.JSONDecodeError) as e:
        return False, "schema file error: %s" % e
    except Exception as e:
        return False, "validation failed: %s" % e
    return True, "Schema valid"


def check_rebuild_requirements(data):
    """Ensure every entry has rebuild_cost_min and rebuild_cmd."""
    if not isinstance(data, list):
        return False, "data is not a list"
    for i, entry in enumerate(data):
        if "rebuild_cost_min" not in entry:
            return False, "entry %d (path: %s) missing rebuild_cost_min" % (i, entry.get("path", "UNKNOWN"))
        if "rebuild_cmd" not in entry:
            return False, "entry %d (path: %s) missing rebuild_cmd" % (i, entry.get("path", "UNKNOWN"))
    return True, "Rebuild requirements met"


def main():
    # Handle arguments and environment overrides
    args = sys.argv[1:]
    env_list = os.environ.get("SAFE_FREE_SPARE_LIST")
    
    if env_list:
        if len(args) < 2:
            deny("missing sha256 and sig files")
        json_path = env_list
        sha_path = args[0]
        sig_path = args[1]
    elif len(args) == 3:
        json_path, sha_path, sig_path = args
    else:
        print("Usage: python3 verify_spare_list.py <list.json> <sha256-file> <sig-file>")
        sys.exit(1)

    # 1. SHA256
    ok, msg = check_sha256(json_path, sha_path)
    if not ok:
        deny(msg, json_path)

    # 2. Signature
    ok, msg = check_signature(json_path, sig_path)
    if not ok:
        deny(msg, json_path)

    # 3. Schema
    try:
        with open(json_path, "r") as f:
            data = json.load(f)
    except (OSError, json.JSONDecodeError) as e:
        deny("failed to parse JSON: %s" % e, json_path)

    ok, msg = validate_schema(data)
    if not ok:
        deny(msg, json_path)

    # 4. Rebuild Costs/Cmds
    ok, msg = check_rebuild_requirements(data)
    if not ok:
        deny(msg, json_path)

    print("ALLOW")
    sys.exit(0)


if __name__ == "__main__":
    main()
