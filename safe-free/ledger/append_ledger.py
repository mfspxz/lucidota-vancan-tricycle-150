#!/usr/bin/env python3
"""append_ledger.py — append one entry to the safe-free DELETE_LEDGER.jsonl.

Spec D (task 077 schema), canonical format (task 046): entry_hash =
sha256 over json.dumps(entry-minus-entry_hash, sort_keys=True,
separators=(',', ':')); the written line is json.dumps(entry,
sort_keys=True). seq = last seq + 1 (genesis 1). Appends with
os.O_APPEND only — no edit, no truncate, ever.

The wrapper's inline appends (ledger_append_quarantine /
ledger_append_hard_delete) and the task-070 test's inline RESTORE
append compute entry_hash identically; this tool MUST keep computing
it the same way or the chain breaks at the seam. The 071-095 gate
verifies the chain across the seam (append via this tool to a COPY
of the live ledger, verify the full chain).

Fail-closed: unknown action, missing --quarantine-id on
QUARANTINE/HARD_DELETE, malformed spare sha, corrupt last line, or
a missing spare list all exit nonzero WITHOUT appending.
"""
import argparse
import hashlib
import json
import os
import re
import sys
from datetime import datetime, timezone

ACTIONS = {
    "QUARANTINE", "HARD_DELETE", "SPARE_DENY", "SPARE_VERIFY_FAIL",
    "GAP_DECLARED", "SNAPSHOT", "REBUILD", "RESTORE",
    "SPARE_LIST_ADD", "SPARE_LIST_REMOVE", "SPARE_LIST_UPGRADE_V2",
}
GENESIS = "0" * 64
SHA_RE = re.compile(r"^[a-f0-9]{64}$")


def read_last(ledger_file):
    """Return (prev_hash, next_seq). Genesis when the file is missing
    or empty. Exits nonzero, loudly, when the last line is corrupt —
    fail-closed: no append on a broken chain."""
    if not os.path.exists(ledger_file) or os.path.getsize(ledger_file) == 0:
        return GENESIS, 1
    with open(ledger_file, "rb") as f:
        data = f.read()
    lines = [ln for ln in data.split(b"\n") if ln.strip()]
    if not lines:
        return GENESIS, 1
    try:
        last = json.loads(lines[-1].decode("utf-8"))
        prev = last["entry_hash"]
        seq = int(last["seq"]) + 1
    except (ValueError, KeyError, TypeError) as exc:
        print(f"LEDGER_CHAIN_BREAK: ledger {ledger_file} last line is corrupt, "
              f"DENY further deletes until manual review: {exc}", file=sys.stderr)
        sys.exit(1)
    if not isinstance(prev, str) or not SHA_RE.match(prev):
        print(f"LEDGER_CHAIN_BREAK: ledger {ledger_file} last entry_hash is "
              f"malformed, DENY further deletes until manual review", file=sys.stderr)
        sys.exit(1)
    return prev, seq


def spare_sha_for(ledger_file, given):
    """The spare-list sha for this entry: the --spare-list-sha flag
    when given, else the sha256 of the SPARE_LIST.json sitting next
    to the ledger file (ledger and spare list are siblings at the
    shared-target root). Missing both = fail-closed, no append."""
    if given:
        if not SHA_RE.match(given):
            print("DENY: --spare-list-sha must be 64 lowercase hex",
                  file=sys.stderr)
            sys.exit(1)
        return given
    sibling = os.path.join(os.path.dirname(os.path.abspath(ledger_file)),
                           "SPARE_LIST.json")
    if not os.path.exists(sibling):
        print(f"DENY: no --spare-list-sha given and no SPARE_LIST.json "
              f"next to {ledger_file}", file=sys.stderr)
        sys.exit(1)
    with open(sibling, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main():
    parser = argparse.ArgumentParser(
        description="Append one entry to the safe-free delete ledger.")
    parser.add_argument("ledger_file",
                        help="Path to DELETE_LEDGER.jsonl")
    parser.add_argument("action", help="One of: " + ", ".join(sorted(ACTIONS)))
    parser.add_argument("path", help="The target filesystem path")
    parser.add_argument("--reason", default="",
                        help="Justification for the action")
    parser.add_argument("--quarantine-id", default="",
                        help="Quarantine id (required for QUARANTINE and "
                             "HARD_DELETE)")
    parser.add_argument("--spare-list-sha", default="",
                        help="SHA256 of the spare list for this entry")
    
    args = parser.parse_args()

    if args.action not in ACTIONS:
        print(f"DENY: unknown action {args.action}", file=sys.stderr)
        sys.exit(1)

    if args.action in {"QUARANTINE", "HARD_DELETE"} and not args.quarantine_id:
        print(f"DENY: --quarantine-id required for {args.action}", file=sys.stderr)
        sys.exit(1)

    prev_hash, seq = read_last(args.ledger_file)
    spare_sha = spare_sha_for(args.ledger_file, args.spare_list_sha)

    entry = {
        "seq": seq,
        "prev_hash": prev_hash,
        "action": args.action,
        "path": args.path,
        "reason": args.reason,
        "quarantine_id": args.quarantine_id,
        "spare_list_sha": spare_sha,
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }

    # Compute entry_hash: sha256 over json.dumps(entry-minus-entry_hash, 
    # sort_keys=True, separators=(',', ':'))
    dump = json.dumps(entry, sort_keys=True, separators=(',', ':'))
    entry["entry_hash"] = hashlib.sha256(dump.encode("utf-8")).hexdigest()

    # Atomic append using O_APPEND
    try:
        with open(args.ledger_file, "a") as f:
            f.write(json.dumps(entry, sort_keys=True) + "\n")
    except IOError as exc:
        print(f"DENY: failed to write to ledger {args.ledger_file}: {exc}", 
              file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()
