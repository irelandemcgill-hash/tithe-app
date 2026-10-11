#!/usr/bin/env python3
"""Preflight for the Tithe decisions log and plan (DEC-094, DEC-096).

Checks docs/DECISIONS.md and docs/PLAN.md for structural faults and prints the
session's starting state. It reads; it never edits. Exit 1 when an error is
found, 0 otherwise.

What it cannot do: judge whether two ACTIVE decisions contradict each other in
meaning, or detect a decision rewritten in a commit older than --against.

usage: python3 scripts/os-preflight.py [--root PATH] [--against GIT_REF]
"""
import argparse
import datetime
import os
import re
import subprocess
import sys

AREAS = {"UI", "copy", "brand", "architecture", "product"}
IMPL_STATES = ("approved", "implemented", "verified", "deferred", "blocked")
STATUS = re.compile(r"^(ACTIVE|PENDING|OPEN)(?![A-Za-z])|^(SUPERSEDED) by DEC-\d{3}(?!\d)")
DEC = re.compile(r"DEC-\d{3}(?!\d)")
BAD_DEC = re.compile(r"DEC-\d{4,}|DEC-\d{1,2}(?!\d)")
ROW = re.compile(r"^\| (DEC-\d{3}) \|")
RANGE = re.compile(r"DEC-(\d{3}) to DEC-(\d{3})(?!\d)")
CLAIM = re.compile(r"(DEC-\d{3}) (?:is|stays|remains) (ACTIVE|PENDING|OPEN)(?![A-Za-z])")
LEANS = re.compile(r"(?:waits?|depends|blocked) on (DEC-\d{3})(?!\d)")
ITEM = re.compile(r"^(- |\* |\d+\. )")
EMPTY = {"", "-", "—", "–", "tbd", "none", "n/a"}
LOCAL_PATH = re.compile(r"`((?:docs|scripts|\.planning|\.claude|design_handoff_tithe_launch)/[^`]*)`")
DECISION_CELLS = ("id", "date", "area", "decision", "supersedes", "status", "source")
FIXED_CELLS = ("date", "area", "decision", "supersedes", "source")
CLAUDE_MD_MAX_LINES = 80
DONE_MAX = 10


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def cells(line):
    text = line.strip()
    text = text[1:] if text.startswith("|") else text
    text = text[:-1] if text.endswith("|") else text
    return [cell.strip() for cell in text.split(" | ")]


def sections(text):
    """Map each '## ' heading to its lines; also return headings used twice."""
    out, repeated, current = {}, [], None
    for line in text.split("\n"):
        if line.startswith("## "):
            current = line[3:].strip()
            if current in out:
                repeated.append(current)
            out.setdefault(current, [])
        elif current is not None:
            out[current].append(line)
    return out, repeated


def table_rows(lines, width, where, err):
    """Yield the cells of every data row; report any table line that is not a clean row."""
    for line in lines:
        if not line.lstrip().startswith("|"):
            continue
        if line.startswith("| ID |") or re.match(r"^\|[-| ]+\|?$", line.strip()):
            continue
        if not ROW.match(line):
            err("E15", "malformed row in %s: '%s'" % (where, line.strip()[:50]))
            continue
        row = cells(line)
        if len(row) != width:
            err("E07", "%s in %s has %d cells, expected %d" % (row[0], where, len(row), width))
            continue
        yield row


def status_word(status):
    match = STATUS.match(status)
    return (match.group(1) or match.group(2)) if match else None


def current(status):
    """The live part of a status cell: history after 'Was:' is kept for the record, not checked."""
    return status.split(" Was: ")[0]


def parse_decisions(text, err):
    parts, repeated = sections(text)
    decisions, order = {}, []
    for row in table_rows(parts.get("Decisions", []), 7, "Decisions", err):
        order.append(row[0])
        if row[0] in decisions:
            err("E01", "duplicate decision ID %s" % row[0])
            continue
        decisions[row[0]] = dict(zip(DECISION_CELLS, row))
    return parts, repeated, decisions, order


def expand_refs(text):
    refs = set(DEC.findall(text))
    for low, high in RANGE.findall(text):
        refs.update("DEC-%03d" % n for n in range(int(low), int(high) + 1))
    return refs


def git_show(root, ref, rel):
    try:
        result = subprocess.run(["git", "-C", root, "show", "%s:%s" % (ref, rel)],
                                capture_output=True, text=True, timeout=20)
    except (OSError, subprocess.SubprocessError):
        return None
    return result.stdout if result.returncode == 0 else None


def check(root, against="HEAD"):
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

    dec_text = read(dec_path)
    dec_sections, repeated, decisions, order = parse_decisions(dec_text, err)
    for name in repeated:
        err("E23", "docs/DECISIONS.md has more than one '## %s' section" % name)
    if not decisions:
        err("E00", "no decision rows found under '## Decisions'")
        return errors, warnings, info
    for bad in sorted(set(BAD_DEC.findall(dec_text))):
        err("E08", "malformed decision ID '%s' in docs/DECISIONS.md" % bad)

    expected = ["DEC-%03d" % n for n in range(1, len(order) + 1)]
    if order != expected:
        first_bad = next((got for got, want in zip(order, expected) if got != want), order[-1])
        err("E02", "decision IDs are not one unbroken sequence from DEC-001 (first fault at %s)" % first_bad)

    counts = {}
    for dec_id, row in decisions.items():
        row["word"] = status_word(row["status"])
        if row["word"] is None:
            err("E03", "%s has an invalid status: '%s'" % (dec_id, row["status"][:40]))
            continue
        counts[row["word"]] = counts.get(row["word"], 0) + 1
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
    word = lambda dec_id: decisions.get(dec_id, {}).get("word")

    for dec_id, row in decisions.items():
        if row["word"] == "SUPERSEDED":
            successor = DEC.search(row["status"]).group(0)
            if successor == dec_id or successor not in decisions:
                err("E04", "%s is SUPERSEDED but its successor %s is not a real, different row" % (dec_id, successor))
        for ref in set(DEC.findall(row["supersedes"])) - {dec_id}:
            if ref in decisions and dec_id not in decisions[ref]["status"]:
                err("E05", "%s names %s under Supersedes, but %s's status does not mention %s"
                    % (dec_id, ref, ref, dec_id))
        live = current(row["status"])
        if row["word"] in ("ACTIVE", "PENDING", "OPEN"):
            for ref in LEANS.findall(live):
                if word(ref) == "SUPERSEDED":
                    err("E16", "%s still waits or depends on %s, which is SUPERSEDED" % (dec_id, ref))
        for ref, claimed in CLAIM.findall(live):
            if ref in decisions and word(ref) != claimed:
                err("E17", "%s says %s is %s, but it is %s" % (dec_id, ref, claimed, word(ref)))

    # Implementation state: every ACTIVE row is registered there, or listed as a rule of practice.
    impl_lines = dec_sections.get("Implementation state")
    if impl_lines is None:
        err("E09", "no '## Implementation state' section")
    else:
        impl, rules = {}, set()
        for line in impl_lines:
            if line.startswith("Rules of practice"):
                rules.update(DEC.findall(line))
        for row in table_rows(impl_lines, 5, "Implementation state", err):
            if row[0] in impl:
                err("E18", "implementation state lists %s twice" % row[0])
            impl[row[0]] = dict(zip(("id", "state", "depends", "evidence", "verified_by"), row))
        impl_counts = {state: 0 for state in IMPL_STATES}
        for dec_id in sorted(rules):
            if word(dec_id) != "ACTIVE":
                err("E11", "rule of practice %s is not an ACTIVE decision" % dec_id)
            if dec_id in impl:
                err("E18", "%s is listed both as a rule of practice and in the table" % dec_id)
        for dec_id, row in impl.items():
            if word(dec_id) != "ACTIVE":
                err("E11", "implementation row %s does not point at an ACTIVE decision" % dec_id)
                continue
            if row["state"] not in IMPL_STATES:
                err("E12", "%s has an invalid implementation state '%s'" % (dec_id, row["state"]))
                continue
            impl_counts[row["state"]] += 1
            if row["state"] in ("implemented", "verified") and row["evidence"].lower() in EMPTY:
                err("E13", "%s is '%s' with nothing under Evidence" % (dec_id, row["state"]))
            if row["state"] == "verified" and row["verified_by"].lower() in EMPTY:
                err("E13", "%s is 'verified' with nothing under Verified by" % dec_id)
            for ref in DEC.findall(row["depends"]):
                if ref not in decisions:
                    err("E14", "%s depends on %s, which does not exist" % (dec_id, ref))
                elif word(ref) == "SUPERSEDED":
                    err("E14", "%s depends on %s, which is SUPERSEDED" % (dec_id, ref))
                elif row["state"] in ("implemented", "verified") and impl.get(ref, {}).get("state") in ("approved", "blocked"):
                    warn("W03", "%s is %s but depends on %s, which is only %s"
                         % (dec_id, row["state"], ref, impl[ref]["state"]))
            for cell in ("evidence", "verified_by"):
                for path in LOCAL_PATH.findall(row[cell]):
                    path = re.sub(r":[\d,\- ]+$", "", path)
                    if not os.path.exists(os.path.join(root, path)):
                        warn("W05", "%s cites `%s`, which is not in the tree" % (dec_id, path))

        def reaches(start, target, seen):
            for ref in DEC.findall(impl.get(start, {}).get("depends", "")):
                if ref == target or (ref not in seen and reaches(ref, target, seen | {ref})):
                    return True
            return False
        for dec_id in impl:
            if reaches(dec_id, dec_id, {dec_id}):
                err("E14", "%s depends on itself through a cycle" % dec_id)
        for dec_id, row in decisions.items():
            if row["word"] == "ACTIVE" and dec_id not in impl and dec_id not in rules:
                err("E10", "%s is ACTIVE but has no implementation state and is not a rule of practice" % dec_id)
        info["impl_counts"] = impl_counts
        info["rules"] = len(rules)

    # History: no decision may be removed, and only its Status cell may change.
    old_text = git_show(root, against, "docs/DECISIONS.md")
    if old_text is None:
        info["history"] = "not checked (no docs/DECISIONS.md at %s)" % against
    else:
        _, _, old, _ = parse_decisions(old_text, lambda code, msg: None)
        for dec_id, old_row in old.items():
            if dec_id not in decisions:
                err("E30", "%s was in the log at %s and is gone" % (dec_id, against))
                continue
            for cell in FIXED_CELLS:
                if decisions[dec_id][cell] != old_row[cell]:
                    err("E30", "%s: the %s cell was rewritten since %s (only Status may change)" % (dec_id, cell, against))
        info["history"] = "%d rows unchanged since %s" % (len(old), against)

    # The plan. Done is history; Now, Next and Parked must cite live decisions only.
    plan, plan_repeated = sections(read(plan_path))
    for name in plan_repeated:
        err("E23", "docs/PLAN.md has more than one '## %s' section" % name)
    for name in ("Now", "Next", "Parked", "Done (last 10)"):
        if name not in plan:
            err("E23", "docs/PLAN.md has no '## %s' section" % name)
    now_lines = plan.get("Now", [])
    now_items = [line for line in now_lines if ITEM.match(line)]
    if len(now_items) != 1:
        err("E20", "docs/PLAN.md '## Now' holds %d items, expected exactly 1" % len(now_items))
    info["now"] = ITEM.sub("", now_items[0]).strip() if now_items else "(none)"
    if len([line for line in plan.get("Done (last 10)", []) if re.match(r"^\d+\. ", line)]) > DONE_MAX:
        err("E24", "docs/PLAN.md Done holds more than %d items" % DONE_MAX)
    for name in ("Now", "Next", "Parked"):
        for ref in sorted(expand_refs("\n".join(plan.get(name, [])))):
            if ref not in decisions:
                err("E21", "docs/PLAN.md %s cites %s, which does not exist" % (name, ref))
            elif word(ref) == "SUPERSEDED":
                err("E22", "docs/PLAN.md %s cites %s, which is SUPERSEDED" % (name, ref))
            elif name == "Now" and word(ref) in ("PENDING", "OPEN"):
                warn("W04", "the Now item cites %s, which is %s and cannot be built on" % (ref, word(ref)))

    claude_md = os.path.join(root, "CLAUDE.md")
    if not os.path.isfile(claude_md):
        warn("W02", "no CLAUDE.md at the root")
    elif read(claude_md).count("\n") > CLAUDE_MD_MAX_LINES:
        warn("W01", "CLAUDE.md is over %d lines" % CLAUDE_MD_MAX_LINES)

    info["total"] = len(decisions)
    info["counts"] = counts
    info["not_locked"] = ["%s (%s): %s" % (dec_id, row["word"], row["decision"][:70])
                          for dec_id, row in decisions.items() if row["word"] in ("PENDING", "OPEN")]
    return errors, warnings, info


def git(root, *args):
    try:
        return subprocess.run(("git", "-C", root) + args, capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def main(argv):
    parser = argparse.ArgumentParser(description="Check the Tithe decisions log and plan.")
    parser.add_argument("--root", default=os.getcwd(), help="repository root (default: current directory)")
    parser.add_argument("--against", default="HEAD", help="git ref the log's history is compared with (default: HEAD)")
    args = parser.parse_args(argv)
    root = os.path.abspath(args.root)
    errors, warnings, info = check(root, args.against)

    dirty = len([line for line in git(root, "status", "--short").split("\n") if line.strip()])
    print("Tithe preflight, %s" % datetime.date.today().isoformat())
    print("Branch: %s @ %s (%d uncommitted paths)" % (
        git(root, "rev-parse", "--abbrev-ref", "HEAD") or "n/a", git(root, "rev-parse", "--short", "HEAD") or "n/a", dirty))
    if info:
        print("Now: %s" % info.get("now", "(unknown)")[:160])
        counts = info.get("counts", {})
        print("Decisions: %d rows. %s" % (info.get("total", 0), ", ".join(
            "%s %d" % (name, counts[name]) for name in ("ACTIVE", "PENDING", "OPEN", "SUPERSEDED") if counts.get(name))))
        if "impl_counts" in info:
            print("Implementation: %s; rules of practice %d" % (", ".join(
                "%s %d" % (state, n) for state, n in info["impl_counts"].items()), info["rules"]))
        if "history" in info:
            print("History: %s" % info["history"])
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
