#!/usr/bin/env python3
"""Preflight for the Tithe decisions log and plan (DEC-094, DEC-096).

Checks docs/DECISIONS.md and docs/PLAN.md for structural faults and prints the
session's starting state. It reads; it never edits. Exit 1 when an error is
found, 0 otherwise.

usage: python3 scripts/os-preflight.py [--root PATH]
"""
import datetime
import os
import re
import subprocess
import sys

STATUSES = ("ACTIVE", "PENDING", "OPEN", "SUPERSEDED", "WITHDRAWN")
AREAS = {"UI", "copy", "brand", "architecture", "product"}
IMPL_STATES = ("approved", "implemented", "verified", "deferred", "blocked")
DEC = re.compile(r"DEC-\d{3}")
ROW = re.compile(r"^\| (DEC-\d{3}) \|")
CLAUDE_MD_MAX_LINES = 80
DONE_MAX = 10


def cells(line):
    return [c.strip() for c in line.strip().strip("|").split(" | ")]


def status_word(status):
    for word in STATUSES:
        if status.startswith(word):
            return word
    return None


def sections(text):
    """Map each '## ' heading to its lines."""
    out, current = {}, None
    for line in text.split("\n"):
        if line.startswith("## "):
            current = line[3:].strip()
            out[current] = []
        elif current is not None:
            out[current].append(line)
    return out


def superseded_refs(cell):
    """IDs a Supersedes cell names as replaced: clauses that begin with an ID."""
    refs = []
    for clause in re.split(r"[;,]", cell):
        clause = re.sub(r"^(narrows|Narrows)\s+", "", clause.strip())
        match = re.match(r"DEC-\d{3}", clause)
        if match:
            refs.append(match.group(0))
    return refs


def check(root):
    errors, warnings, info = [], [], {}
    err = lambda code, msg: errors.append("%s %s" % (code, msg))
    warn = lambda code, msg: warnings.append("%s %s" % (code, msg))

    dec_path = os.path.join(root, "docs", "DECISIONS.md")
    plan_path = os.path.join(root, "docs", "PLAN.md")
    for path in (dec_path, plan_path):
        if not os.path.isfile(path):
            err("E00", "missing file: %s" % os.path.relpath(path, root))
    if errors:
        return errors, warnings, info

    dec_sections = sections(open(dec_path).read())
    decisions = {}
    order = []
    for line in dec_sections.get("Decisions", []):
        match = ROW.match(line)
        if not match:
            continue
        dec_id = match.group(1)
        row = cells(line)
        order.append(dec_id)
        if dec_id in decisions:
            err("E01", "duplicate decision ID %s" % dec_id)
            continue
        if len(row) != 7:
            err("E07", "%s has %d cells, expected 7" % (dec_id, len(row)))
            continue
        decisions[dec_id] = dict(zip(
            ("id", "date", "area", "decision", "supersedes", "status", "source"), row))
    if not decisions:
        err("E00", "no decision rows found under '## Decisions'")
        return errors, warnings, info

    expected = ["DEC-%03d" % n for n in range(1, len(order) + 1)]
    if order != expected:
        first_bad = next((got for got, want in zip(order, expected) if got != want), order[-1])
        err("E02", "decision IDs are not one unbroken sequence from DEC-001 (first fault at %s)" % first_bad)

    counts = {word: 0 for word in STATUSES}
    for dec_id, row in decisions.items():
        word = status_word(row["status"])
        if word is None:
            err("E03", "%s has an invalid status: '%s'" % (dec_id, row["status"][:40]))
            continue
        counts[word] += 1
        row["word"] = word
        if word == "SUPERSEDED":
            successors = DEC.findall(row["status"].split("(")[0])
            if not successors:
                err("E04", "%s is SUPERSEDED but names no successor" % dec_id)
            for successor in successors:
                if successor not in decisions:
                    err("E04", "%s is superseded by %s, which does not exist" % (dec_id, successor))
        try:
            datetime.date.fromisoformat(row["date"])
        except ValueError:
            err("E06", "%s has an invalid date '%s'" % (dec_id, row["date"]))
        if row["area"] not in AREAS:
            err("E06", "%s has an unknown area '%s'" % (dec_id, row["area"]))
        for cell in ("decision", "supersedes", "status", "source"):
            for ref in DEC.findall(row[cell]):
                if ref not in decisions:
                    err("E08", "%s refers to %s, which does not exist" % (dec_id, ref))
    for dec_id, row in decisions.items():
        for ref in superseded_refs(row["supersedes"]):
            target = decisions.get(ref)
            if target and dec_id not in target["status"]:
                err("E05", "%s supersedes or narrows %s, but %s's status does not mention %s"
                    % (dec_id, ref, ref, dec_id))

    # Implementation state: every ACTIVE row is either registered or a rule of practice.
    impl_lines = dec_sections.get("Implementation state")
    impl, rules = {}, set()
    if impl_lines is None:
        err("E09", "no '## Implementation state' section")
    else:
        for line in impl_lines:
            if line.startswith("Rules of practice"):
                rules.update(DEC.findall(line))
            match = ROW.match(line)
            if not match:
                continue
            row = cells(line)
            if len(row) != 5:
                err("E12", "implementation row %s has %d cells, expected 5" % (match.group(1), len(row)))
                continue
            impl[row[0]] = dict(zip(("id", "state", "depends", "evidence", "verified_by"), row))
        impl_counts = {state: 0 for state in IMPL_STATES}
        for dec_id, row in impl.items():
            if dec_id not in decisions:
                err("E11", "implementation row %s has no decision" % dec_id)
                continue
            if decisions[dec_id].get("word") != "ACTIVE":
                err("E11", "implementation row %s points at a decision that is not ACTIVE" % dec_id)
            if row["state"] not in IMPL_STATES:
                err("E12", "%s has an invalid implementation state '%s'" % (dec_id, row["state"]))
                continue
            impl_counts[row["state"]] += 1
            if row["state"] == "verified" and row["verified_by"] in ("", "-", "—"):
                err("E13", "%s is 'verified' with nothing in 'Verified by'" % dec_id)
            for ref in DEC.findall(row["depends"]):
                if ref not in decisions:
                    err("E14", "%s depends on %s, which does not exist" % (dec_id, ref))
                elif decisions[ref].get("word") == "SUPERSEDED":
                    err("E14", "%s depends on %s, which is SUPERSEDED" % (dec_id, ref))
        for ref in rules:
            if ref not in decisions:
                err("E11", "rule of practice %s has no decision" % ref)
        for dec_id, row in decisions.items():
            if row.get("word") == "ACTIVE" and dec_id not in impl and dec_id not in rules:
                err("E10", "%s is ACTIVE but has no implementation state and is not listed as a rule of practice" % dec_id)
        info["impl_counts"] = impl_counts
        info["rules"] = len(rules)

    # The plan.
    plan_text = open(plan_path).read()
    plan = sections(plan_text)
    for name in ("Now", "Next", "Parked", "Done (last 10)"):
        if name not in plan:
            err("E23", "docs/PLAN.md has no '## %s' section" % name)
    now_items = [line for line in plan.get("Now", []) if line.startswith("- ")]
    if len(now_items) != 1:
        err("E20", "docs/PLAN.md '## Now' holds %d items, expected exactly 1" % len(now_items))
    info["now"] = now_items[0][2:].strip() if now_items else "(none)"
    done_items = [line for line in plan.get("Done (last 10)", []) if re.match(r"^\d+\. ", line)]
    if len(done_items) > DONE_MAX:
        err("E24", "docs/PLAN.md Done holds %d items, the limit is %d" % (len(done_items), DONE_MAX))
    for ref in sorted(set(DEC.findall(plan_text))):
        if ref not in decisions:
            err("E21", "docs/PLAN.md cites %s, which does not exist" % ref)
        elif decisions[ref].get("word") == "SUPERSEDED":
            err("E22", "docs/PLAN.md cites %s, which is SUPERSEDED" % ref)

    claude_md = os.path.join(root, "CLAUDE.md")
    if os.path.isfile(claude_md):
        lines = open(claude_md).read().count("\n")
        if lines > CLAUDE_MD_MAX_LINES:
            warn("W01", "CLAUDE.md is %d lines, the limit is %d" % (lines, CLAUDE_MD_MAX_LINES))
    else:
        warn("W02", "no CLAUDE.md at the root")

    info["total"] = len(decisions)
    info["counts"] = counts
    info["not_locked"] = [
        "%s (%s): %s" % (dec_id, row["word"], row["decision"][:70])
        for dec_id, row in decisions.items() if row.get("word") in ("PENDING", "OPEN")]
    return errors, warnings, info


def git(root, *args):
    try:
        return subprocess.run(("git", "-C", root) + args, capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def main(argv):
    root = os.getcwd()
    if "--root" in argv:
        root = argv[argv.index("--root") + 1]
    root = os.path.abspath(root)
    errors, warnings, info = check(root)

    branch = git(root, "rev-parse", "--abbrev-ref", "HEAD") or "n/a"
    head = git(root, "rev-parse", "--short", "HEAD") or "n/a"
    dirty = len([l for l in git(root, "status", "--short").split("\n") if l.strip()])
    print("Tithe preflight, %s" % datetime.date.today().isoformat())
    print("Branch: %s @ %s (%d uncommitted paths)" % (branch, head, dirty))
    if info:
        print("Now: %s" % info.get("now", "(unknown)")[:160])
        counts = info.get("counts", {})
        print("Decisions: %d rows. %s" % (info.get("total", 0), ", ".join(
            "%s %d" % (word, counts[word]) for word in STATUSES if counts.get(word))))
        if "impl_counts" in info:
            print("Implementation: %s; rules of practice %d" % (", ".join(
                "%s %d" % (state, n) for state, n in info["impl_counts"].items()), info["rules"]))
        for line in info.get("not_locked", []):
            print("Not locked: %s" % line)
    for line in warnings:
        print("WARNING %s" % line)
    for line in errors:
        print("ERROR %s" % line)
    print("RESULT: %s (%d errors, %d warnings)" % ("FAIL" if errors else "PASS", len(errors), len(warnings)))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
