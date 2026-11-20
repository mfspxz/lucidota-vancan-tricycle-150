#!/usr/bin/env python3
"""nim-apply.py — apply NIM codegen output to the working tree, deterministically.

Input: a file holding the NIM chat output (JSON envelope with a `content`
field, or raw markdown). The model must emit one fenced block per file:

    ```rust filename=vancan/payout/payout.rs
    ...full new file content...
    ```

and mkdir blocks for directories:

    ```mkdir path=vancan/canner/
    ```

Rules:
- Only paths under the repo root (or the tricycle app dir, if given) are
  written. Absolute paths outside those roots and `..` are rejected.
- Writes are atomic: temp file in the same directory + os.replace.
  (Never open(w) directly on this filesystem.)
- Every mkdir gets a .gitkeep so git tracks the directory.
- Prints what it wrote. Exit 1 if no blocks found or a path is rejected.
"""
import json
import os
import re
import sys
import tempfile

BLOCK_RE = re.compile(
    r"```([A-Za-z0-9_+-]*)\s+filename=([^\s`]+)\s*\n(.*?)```",
    re.DOTALL,
)
MKDIR_RE = re.compile(r"```mkdir\s+path=([^\s`]+)\s*```", re.DOTALL)


def safe_join(root, path):
    if os.path.isabs(path):
        # Allow absolute paths only inside an allowed root.
        ap = os.path.realpath(path)
        if not ap.startswith(os.path.realpath(root) + os.sep):
            raise ValueError(f"absolute path outside repo root: {path}")
        return ap
    ap = os.path.realpath(os.path.join(root, path))
    if not ap.startswith(os.path.realpath(root) + os.sep):
        raise ValueError(f"path escapes repo root: {path}")
    return ap


def atomic_write(path, content):
    d = os.path.dirname(path)
    os.makedirs(d, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=d, prefix=".nim-apply-")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(content)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


def main():
    if len(sys.argv) < 2:
        print("usage: nim-apply.py <nim-output-file> [root] [extra-root]")
        return 1
    infile, root = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "."
    extra_root = sys.argv[3] if len(sys.argv) > 3 else None
    roots = [root] + ([extra_root] if extra_root else [])
    with open(infile, encoding="utf-8") as f:
        raw = f.read()
    try:
        text = json.loads(raw).get("content") or ""
    except (ValueError, AttributeError):
        text = raw
    if not text.strip():
        print("nim-apply: empty content")
        return 1
    wrote, made = [], []
    for _lang, fname, body in BLOCK_RE.findall(text):
        target = None
        for r in roots:
            try:
                target = safe_join(r, fname)
                break
            except ValueError:
                continue
        if target is None:
            print(f"nim-apply: rejected path: {fname}")
            return 1
        atomic_write(target, body if body.endswith("\n") else body + "\n")
        wrote.append(os.path.relpath(target, root))
    for dpath in MKDIR_RE.findall(text):
        target = None
        for r in roots:
            try:
                target = safe_join(r, dpath)
                break
            except ValueError:
                continue
        if target is None:
            print(f"nim-apply: rejected mkdir path: {dpath}")
            return 1
        os.makedirs(target, exist_ok=True)
        keep = os.path.join(target, ".gitkeep")
        if not os.path.exists(keep):
            atomic_write(keep, "")
        made.append(os.path.relpath(target, root))
    if not wrote and not made:
        print("nim-apply: no filename= or mkdir blocks found")
        return 1
    for w in wrote:
        print(f"wrote {w}")
    for m in made:
        print(f"mkdir {m}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
