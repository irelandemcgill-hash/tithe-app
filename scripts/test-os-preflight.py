#!/usr/bin/env python3
"""Tests for os-preflight.py and os-scope-guard.py.

House style: the real files must pass, and each deliberate mutation of them must
fail with its own error code. Run: python3 scripts/test-os-preflight.py
"""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
PREFLIGHT = os.path.join(HERE, "os-preflight.py")
GUARD = os.path.join(HERE, "os-scope-guard.py")


class PreflightTests(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        os.makedirs(os.path.join(self.root, "docs"))
        for rel in ("docs/DECISIONS.md", "docs/PLAN.md", "CLAUDE.md"):
            shutil.copy(os.path.join(REPO, rel), os.path.join(self.root, rel))

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_preflight(self):
        result = subprocess.run([sys.executable, PREFLIGHT, "--root", self.root], capture_output=True, text=True)
        return result.returncode, result.stdout

    def mutate(self, rel, change):
        path = os.path.join(self.root, rel)
        text = open(path).read()
        mutated = change(text)
        self.assertNotEqual(text, mutated, "the mutation changed nothing")
        open(path, "w").write(mutated)

    def row(self, text, dec_id, section="## Decisions"):
        start = text.index(section)
        begin = text.index("| %s |" % dec_id, start)
        return text[begin:text.index("\n", begin) + 1]

    def assert_fails_with(self, code):
        status, out = self.run_preflight()
        self.assertEqual(status, 1, out)
        self.assertIn("ERROR %s " % code, out)

    def test_the_real_files_pass(self):
        status, out = self.run_preflight()
        self.assertEqual(status, 0, out)
        self.assertIn("RESULT: PASS", out)

    def test_duplicate_id_fails(self):
        self.mutate("docs/DECISIONS.md", lambda t: t.replace(self.row(t, "DEC-020"), self.row(t, "DEC-020") * 2, 1))
        self.assert_fails_with("E01")

    def test_gap_in_ids_fails(self):
        self.mutate("docs/DECISIONS.md", lambda t: t.replace(self.row(t, "DEC-020"), "", 1))
        self.assert_fails_with("E02")

    def test_invalid_status_fails(self):
        self.mutate("docs/DECISIONS.md",
                    lambda t: t.replace(self.row(t, "DEC-020"), self.row(t, "DEC-020").replace("| ACTIVE", "| DONE", 1), 1))
        self.assert_fails_with("E03")

    def test_superseded_with_no_real_successor_fails(self):
        self.mutate("docs/DECISIONS.md", lambda t: t.replace("SUPERSEDED by DEC-013", "SUPERSEDED by DEC-999", 1))
        self.assert_fails_with("E04")

    def test_superseding_row_not_acknowledged_fails(self):
        self.mutate("docs/DECISIONS.md", lambda t: t.replace("SUPERSEDED by DEC-013", "ACTIVE", 1))
        self.assert_fails_with("E05")

    def test_active_row_without_implementation_state_fails(self):
        self.mutate("docs/DECISIONS.md",
                    lambda t: t.replace(self.row(t, "DEC-020", "## Implementation state"), "", 1))
        self.assert_fails_with("E10")

    def test_verified_without_evidence_of_verification_fails(self):
        def change(text):
            row = self.row(text, "DEC-020", "## Implementation state")
            cells = row.rstrip("\n").split(" | ")
            cells[1], cells[4] = "verified", "— |"
            return text.replace(row, " | ".join(cells) + "\n", 1)
        self.mutate("docs/DECISIONS.md", change)
        self.assert_fails_with("E13")

    def test_two_now_items_fail(self):
        self.mutate("docs/PLAN.md", lambda t: t.replace("\n## Next", "- A second item.\n\n## Next", 1))
        self.assert_fails_with("E20")

    def test_plan_citing_a_missing_decision_fails(self):
        self.mutate("docs/PLAN.md", lambda t: t.replace("\n## Parked", "- See DEC-999.\n\n## Parked", 1))
        self.assert_fails_with("E21")

    def test_plan_citing_a_superseded_decision_fails(self):
        self.mutate("docs/PLAN.md", lambda t: t.replace("\n## Parked", "- See DEC-002.\n\n## Parked", 1))
        self.assert_fails_with("E22")


class ScopeGuardTests(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        self.contract = os.path.join(self.root, "TOS-TEST.md")
        open(self.contract, "w").write(
            "# test\n\n```yaml\ntask_id: TOS-TEST\nallowed_paths:\n  - docs/*\n  - scripts/os-*.py\n"
            "forbidden_paths:\n  - Tithe/*\n```\n")
        self.changed = os.path.join(self.root, "changed.txt")

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_guard(self, files, *extra):
        open(self.changed, "w").write("\n".join(files) + "\n")
        result = subprocess.run([sys.executable, GUARD, self.contract, "--changed-list", self.changed] + list(extra),
                                capture_output=True, text=True)
        return result.returncode, result.stdout

    def test_changes_inside_scope_pass(self):
        status, out = self.run_guard(["docs/PLAN.md", "scripts/os-preflight.py"])
        self.assertEqual(status, 0, out)
        self.assertIn("RESULT: IN SCOPE", out)

    def test_out_of_scope_change_warns_and_does_not_block(self):
        status, out = self.run_guard(["docs/PLAN.md", "README.md"])
        self.assertEqual(status, 0, out)
        self.assertIn("WARNING OUTSIDE SCOPE: README.md", out)

    def test_forbidden_change_is_named_and_strict_blocks(self):
        status, out = self.run_guard(["Tithe/TitheApp.swift"], "--strict")
        self.assertEqual(status, 1, out)
        self.assertIn("WARNING FORBIDDEN path changed: Tithe/TitheApp.swift", out)

    def test_sensitive_path_is_noted_even_when_allowed(self):
        open(self.contract, "w").write(
            "```yaml\ntask_id: TOS-TEST\nallowed_paths:\n  - backend/*\nforbidden_paths: []\n```\n")
        status, out = self.run_guard(["backend/firestore.rules"])
        self.assertEqual(status, 0, out)
        self.assertIn("NOTE sensitive path", out)


if __name__ == "__main__":
    unittest.main(verbosity=1)
