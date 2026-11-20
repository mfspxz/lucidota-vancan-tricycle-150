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

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
SCHEMA_PATH = os.path.join(SCRIPT_DIR, "SPARE_LIST.schema.json")
DEFAULT_PUBKEY = os.path.expanduser("~/workspace/proof-ledger/WSIG_PUBKEY")

PROTECTIONS = {"NEVER_FREE", "QUARANTINE_ONLY"}
CLASSES = {"LOW", "HIGH", "NEVER"}
KINDS = {"build_output", "rebuild_path", "live_bench", "bench", "source"}
ENTRY_FIELDS = {
    "path", "kind", "protection", "rebuild_cost_min", "rebuild_cost_class",
    "rebuild_cmd", "rebuild_inputs_hash", "output_hash", "owner", "notes",
}


def deny(reason):
    # Task 023 hooks SPARE_VERIFY_FAIL logging here.
    print("DENY: %s" % reason)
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
    for i, e in enumerate(entries):
        if not isinstance(e, dict):
            return False, "entry %d is not an object" % i
        missing = ENTRY_FIELDS - set(e)
        if missing:
            return False, "entry %d missing fields: %s" % (i, ",".join(sorted(missing)))
        if e["protection"] not in PROTECTIONS:
            return False, "entry %d protection %r not in v2 enum" % (i, e["protection"])
        if e["rebuild_cost_class"] not in CLASSES:
            return False, "entry %d class %r not in enum" % (i, e["rebuild_cost_class"])
        if e["kind"] not in KINDS:
            return False, "entry %d kind %r not in enum" % (i, e["kind"])
        if not isinstance(e["rebuild_cost_min"], int) or isinstance(e["rebuild_cost_min"], bool):
            return False, "entry %d rebuild_cost_min is not an integer" % i
        if e["rebuild_cost_class"] == "NEVER" and e["rebuild_cost_min"] != 9999:
            return False, "entry %d class NEVER but cost is not 9999" % i
    return True, "schema valid (manual)"


def check_schema(json_path):
    try:
        with open(json_path, "r") as f:
            data = json.load(f)
    except (OSError, ValueError) as e:
        return False, "cannot parse list JSON: %s" % e
    try:
        import jsonschema
    except ImportError:
        return validate_manual(data)
    try:
        with open(SCHEMA_PATH, "r") as f:
            schema = json.load(f)
    except (OSError, ValueError) as e:
        return False, "cannot load schema %s: %s" % (SCHEMA_PATH, e)
    try:
        jsonschema.validate(data, schema)
    except jsonschema.ValidationError as e:
        return False, "schema validation failed: %s" % e.message
    return True, "schema valid"


def main():
    if len(sys.argv) != 4:
        print("Usage: verify_spare_list.py <list.json> <sha256-file> <sig-file>")
        sys.exit(1)
    json_path = os.environ.get("SAFE_FREE_SPARE_LIST") or sys.argv[1]
    sha_path = sys.argv[2]
    sig_path = sys.argv[3]

    ok, msg = check_sha256(json_path, sha_path)
    if not ok:
        deny(msg)
    ok, msg = check_signature(json_path, sig_path)
    if not ok:
        deny(msg)
    ok, msg = check_schema(json_path)
    if not ok:
        deny(msg)
    print("ALLOW: spare list verified (sha + signature + schema)")
    sys.exit(0)


if __name__ == "__main__":
    main()
