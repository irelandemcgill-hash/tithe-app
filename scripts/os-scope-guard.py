#!/usr/bin/env python3
"""Scope guard for one task contract (DEC-096). Warning only unless --strict.

Compares the files changed against a base with the contract's allowed_paths and
forbidden_paths. It reads; it never edits. Always exits 0 unless --strict is
given and something is outside scope.

usage: python3 scripts/os-scope-guard.py docs/tasks/TOS-001.md [--base REF] [--strict]
       [--root PATH] [--changed-list FILE]   (--changed-list replaces git, for tests)
"""
import fnmatch
import os
import re
import subprocess
import sys

# Paths that need the founder's word even when a contract allows them (CLAUDE.md stop list).
SENSITIVE = ("*.entitlements", "*project.pbxproj", "*Package.resolved", "backend/*", "*firestore.rules",
             "*Plaid*", "*Donation*", "*Settlement*", "*Subscription*", "*Consequence*", "*Witness*", "*Dwolla*")
DEFAULT_BASE = "redesign-2026-09"


def read_contract(path):
    """Read the first fenced yaml block: 'key: value', 'key: []', or 'key:' then '  - item' lines."""
    text = open(path).read()
    block = re.search(r"```yaml\n(.*?)\n```", text, re.S)
    if not block:
        raise ValueError("no ```yaml block in %s" % path)
    data, key = {}, None
    for line in block.group(1).split("\n"):
        if not line.strip() or line.strip().startswith("#"):
            continue
        item = re.match(r"^\s+-\s+(.*)$", line)
        if item and key:
            data.setdefault(key, [])
            if isinstance(data[key], list):
                data[key].append(item.group(1).strip().strip('"'))
            continue
        pair = re.match(r"^([a-z_]+):\s*(.*)$", line)
        if pair:
            key, value = pair.group(1), pair.group(2).strip()
            data[key] = [] if value in ("", "[]") else value.strip('"')
    return data


def changed_files(root, base):
    run = lambda *args: subprocess.run(("git", "-C", root) + args, capture_output=True, text=True).stdout
    files = set(l.strip() for l in run("diff", "--name-only", base, "HEAD").split("\n") if l.strip())
    for line in run("status", "--porcelain", "--untracked-files=all").split("\n"):
        if not line.strip():
            continue
        path = line[3:]
        if " -> " in path:
            old, path = path.split(" -> ", 1)
            files.add(old.strip('"'))
        files.add(path.strip('"'))
    return sorted(files)


def matches(path, patterns):
    return any(fnmatch.fnmatch(path, pattern) for pattern in patterns)


def main(argv):
    if not argv or argv[0].startswith("--"):
        print(__doc__)
        return 0
    contract_path = argv[0]
    option = lambda name, default: argv[argv.index(name) + 1] if name in argv else default
    root = os.path.abspath(option("--root", os.getcwd()))
    base = option("--base", DEFAULT_BASE)
    contract = read_contract(contract_path)
    allowed = contract.get("allowed_paths") or []
    forbidden = contract.get("forbidden_paths") or []
    listed = option("--changed-list", None)
    files = [l.strip() for l in open(listed) if l.strip()] if listed else changed_files(root, base)

    outside = [f for f in files if not matches(f, allowed)]
    hit_forbidden = [f for f in files if matches(f, forbidden)]
    sensitive = [f for f in files if matches(f, SENSITIVE)]

    print("Scope guard: task %s, %d changed paths against %s" % (contract.get("task_id", "?"), len(files), base))
    if not allowed:
        print("WARNING the contract lists no allowed_paths")
    for f in hit_forbidden:
        print("WARNING FORBIDDEN path changed: %s" % f)
    for f in outside:
        if f not in hit_forbidden:
            print("WARNING OUTSIDE SCOPE: %s" % f)
    for f in sensitive:
        print("NOTE sensitive path, needs the founder's word: %s" % f)
    problems = len(set(outside) | set(hit_forbidden))
    print("RESULT: %s (%d outside scope, %d sensitive)" % ("IN SCOPE" if not problems else "OUT OF SCOPE", problems, len(sensitive)))
    return 1 if problems and "--strict" in argv else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
