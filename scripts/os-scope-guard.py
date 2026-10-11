#!/usr/bin/env python3
"""Scope guard for one task contract (DEC-096). Warning only unless --strict.

Compares the files changed since the branch left its base with the contract's
allowed_paths and forbidden_paths. It reads; it never edits.

Exit codes: 0 in scope, or out of scope without --strict; 1 out of scope with
--strict; 2 the check could not run (bad base, not a repository, bad contract).
A sensitive path is always noted and never changes the exit code: the contract's
approval_reference is where the founder's word for it belongs.

usage: python3 scripts/os-scope-guard.py docs/tasks/TOS-001.md [--base REF] [--strict] [--root PATH]
"""
import argparse
import fnmatch
import os
import re
import subprocess
import sys

# The one list of paths that need the founder's word even when a contract allows them
# (CLAUDE.md stop list, DEC-042). The regression guard reads this list; keep it here only.
SENSITIVE = (
    "*.entitlements", "*project.pbxproj", "*Package.resolved", "*.storekit", "backend/*", "*firestore.rules",
    "*Plaid*", "*Donation*", "*Settlement*", "*Subscription*", "*Paywall*", "*Consequence*", "*Obligation*",
    "*Witness*", "*Dwolla*", "*LinkAccounts*", "*BankConnection*", "*AuthService*", "*EmailAuth*", "*SignIn*",
)
LIST_KEYS = {
    "source_decision_ids", "allowed_paths", "forbidden_paths", "acceptance_criteria", "required_reviewers",
    "required_tests", "design_frame_ids", "shared_component_impacts", "evidence", "blockers",
}
DEFAULT_BASE = "redesign-2026-09"


class CannotCheck(Exception):
    pass


def scalar(value):
    value = value.strip()
    if value and value[0] in "\"'":
        closing = value.find(value[0], 1)
        return value[1:closing] if closing > 0 else value[1:]
    return re.sub(r"\s+#.*$", "", value).strip()


def read_contract(path):
    """Read the first fenced yaml block: 'key: value', 'key: [a, b]', or 'key:' then '  - item' lines."""
    try:
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
    except OSError as problem:
        raise CannotCheck("cannot read the contract: %s" % problem)
    block = re.search(r"```yaml\n(.*?)\n```", text, re.S)
    if not block:
        raise CannotCheck("no ```yaml block in %s" % path)
    data, key = {}, None
    for line in block.group(1).split("\n"):
        if not line.strip() or line.strip().startswith("#"):
            continue
        item = re.match(r"^\s+-\s+(.*)$", line)
        if item and key in LIST_KEYS:
            data[key].append(scalar(item.group(1)))
            continue
        pair = re.match(r"^([a-z_]+):\s*(.*)$", line)
        if not pair:
            raise CannotCheck("cannot read contract line: '%s'" % line.strip()[:60])
        key, value = pair.group(1), pair.group(2).strip()
        if key in LIST_KEYS:
            inline = re.match(r"^\[(.*)\]\s*(#.*)?$", value)
            if inline:
                data[key] = [scalar(part) for part in inline.group(1).split(",") if part.strip()]
            else:
                data[key] = [scalar(value)] if scalar(value) else []
        else:
            data[key] = scalar(value)
    return data


def run_git(root, *args):
    try:
        result = subprocess.run(("git", "-C", root) + args, capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.SubprocessError) as problem:
        raise CannotCheck("git could not run: %s" % problem)
    if result.returncode != 0:
        raise CannotCheck("git %s failed: %s" % (" ".join(args[:2]), result.stderr.strip().split("\n")[0]))
    return result.stdout


def changed_files(root, base):
    """Paths changed since the branch left base, committed or not. Renames count as a delete and an add."""
    fork = run_git(root, "merge-base", base, "HEAD").strip()
    changes = {}
    for line in run_git(root, "diff", "--no-renames", "--name-status", fork, "HEAD").split("\n"):
        if line.strip():
            code, path = line.split("\t", 1)
            changes.setdefault(path, set()).add(code[0])
    for line in run_git(root, "status", "--porcelain", "--untracked-files=all", "--no-renames").split("\n"):
        if line.strip():
            code, path = line[:2], line[3:].strip('"')
            changes.setdefault(path, set()).update(code.replace(" ", "").replace("?", "A"))
    return changes


def matches(path, patterns):
    return any(fnmatch.fnmatch(path, pattern) for pattern in patterns)


def main(argv):
    parser = argparse.ArgumentParser(description="Compare changed files with a task contract. Warning only unless --strict.")
    parser.add_argument("contract")
    parser.add_argument("--base", default=DEFAULT_BASE)
    parser.add_argument("--root", default=os.getcwd())
    parser.add_argument("--strict", action="store_true")
    args = parser.parse_args(argv)
    root = os.path.abspath(args.root)
    try:
        contract = read_contract(args.contract)
        changes = changed_files(root, args.base)
    except CannotCheck as problem:
        print("Scope guard: %s" % problem)
        print("RESULT: NOT CHECKED")
        return 2

    allowed = contract.get("allowed_paths") or []
    forbidden = contract.get("forbidden_paths") or []
    files = sorted(changes)
    hit_forbidden = [f for f in files if matches(f, forbidden)]
    outside = [f for f in files if not matches(f, allowed) and f not in hit_forbidden]
    deleted = [f for f in files if "D" in changes[f]]
    sensitive = [f for f in files if matches(f, SENSITIVE)]

    print("Scope guard: task %s, %d changed paths since the branch left %s" % (contract.get("task_id", "?"), len(files), args.base))
    if not allowed:
        print("WARNING the contract lists no allowed_paths, so every change is outside scope")
    for f in hit_forbidden:
        print("WARNING FORBIDDEN path changed: %s" % f)
    for f in outside:
        print("WARNING OUTSIDE SCOPE: %s" % f)
    for f in deleted:
        print("NOTE deleted or moved away, needs the founder's word: %s" % f)
    for f in sensitive:
        print("NOTE sensitive path, needs the founder's word: %s" % f)
    problems = len(outside) + len(hit_forbidden)
    print("RESULT: %s (%d outside scope, %d deleted, %d sensitive)" % (
        "OUT OF SCOPE" if problems else "IN SCOPE", problems, len(deleted), len(sensitive)))
    return 1 if problems and args.strict else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
