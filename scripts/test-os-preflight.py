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
LOG, PLAN = "docs/DECISIONS.md", "docs/PLAN.md"


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as handle:
        handle.write(text)


def git(root, *args):
    subprocess.run(("git", "-C", root, "-c", "user.name=test", "-c", "user.email=test@example.com") + args,
                   check=True, capture_output=True, text=True)


class PreflightTests(unittest.TestCase):
    def setUp(self):
        self.root = tempfile.mkdtemp()
        for rel in (LOG, PLAN, "CLAUDE.md"):
            write(os.path.join(self.root, rel), read(os.path.join(REPO, rel)))

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_preflight(self):
        result = subprocess.run([sys.executable, PREFLIGHT, "--root", self.root], capture_output=True, text=True)
        return result.returncode, result.stdout + result.stderr

    def mutate(self, rel, change):
        path = os.path.join(self.root, rel)
        text = read(path)
        mutated = change(text)
        self.assertNotEqual(text, mutated, "the mutation changed nothing")
        write(path, mutated)

    def row(self, text, dec_id, section="## Decisions"):
        begin = text.index("\n| %s |" % dec_id, text.index(section)) + 1
        return text[begin:text.index("\n", begin) + 1]

    def edit_row(self, dec_id, change, section="## Decisions"):
        self.mutate(LOG, lambda t: t.replace(self.row(t, dec_id, section), change(self.row(t, dec_id, section)), 1))

    def set_cell(self, dec_id, index, value, section="## Decisions"):
        def change(row):
            parts = row.rstrip("\n").rstrip("|").rstrip().split(" | ")
            parts[index] = value
            return " | ".join(parts) + " |\n"
        self.edit_row(dec_id, change, section)

    def assert_fails_with(self, code):
        status, out = self.run_preflight()
        self.assertEqual(status, 1, out)
        self.assertIn("ERROR %s " % code, out)

    def assert_warns_with(self, code):
        status, out = self.run_preflight()
        self.assertIn("WARNING %s " % code, out)

    # The real files.
    def test_the_real_files_pass(self):
        status, out = self.run_preflight()
        self.assertEqual(status, 0, out)
        self.assertIn("RESULT: PASS", out)

    # The decisions table.
    def test_missing_log_fails(self):
        os.remove(os.path.join(self.root, LOG))
        self.assert_fails_with("E00")

    def test_duplicate_id_fails(self):
        self.edit_row("DEC-020", lambda row: row * 2)
        self.assert_fails_with("E01")

    def test_gap_in_ids_fails(self):
        self.edit_row("DEC-020", lambda row: "")
        self.assert_fails_with("E02")

    def test_invalid_status_fails(self):
        self.set_cell("DEC-020", 5, "DONE")
        self.assert_fails_with("E03")

    def test_status_word_must_be_whole(self):
        self.set_cell("DEC-020", 5, "ACTIVEX")
        self.assert_fails_with("E03")

    def test_withdrawn_is_not_a_status(self):
        self.set_cell("DEC-020", 5, "WITHDRAWN 2026-10-11")
        self.assert_fails_with("E03")

    def test_superseded_by_itself_fails(self):
        self.set_cell("DEC-014", 5, "SUPERSEDED by DEC-014")
        self.assert_fails_with("E04")

    def test_superseding_row_not_acknowledged_fails(self):
        self.set_cell("DEC-014", 5, "ACTIVE")
        self.assert_fails_with("E05")

    def test_invalid_area_fails(self):
        self.set_cell("DEC-020", 2, "finance")
        self.assert_fails_with("E06")

    def test_invalid_date_fails(self):
        self.set_cell("DEC-020", 1, "13 August")
        self.assert_fails_with("E06")

    def test_row_with_a_missing_cell_fails(self):
        self.edit_row("DEC-020", lambda row: " | ".join(row.split(" | ")[:-1]) + " |\n")
        self.assert_fails_with("E07")

    def test_reference_to_a_missing_decision_fails(self):
        self.set_cell("DEC-020", 5, "ACTIVE. See DEC-999")
        self.assert_fails_with("E08")

    def test_four_digit_id_fails(self):
        self.set_cell("DEC-020", 5, "ACTIVE. See DEC-1000")
        self.assert_fails_with("E08")

    def test_malformed_appended_row_fails(self):
        self.mutate(LOG, lambda t: t.replace("\n## Implementation state", "| Dec-999 | x |\n\n## Implementation state", 1))
        self.assert_fails_with("E15")

    def test_leaning_on_a_superseded_row_fails(self):
        self.set_cell("DEC-020", 5, "ACTIVE. Waits on DEC-002 before it moves; depends on DEC-002")
        self.assert_fails_with("E16")

    def test_wrong_claim_about_another_row_fails(self):
        self.set_cell("DEC-020", 5, "ACTIVE. DEC-049 is PENDING")
        self.assert_fails_with("E17")

    def test_history_after_was_is_not_checked(self):
        self.set_cell("DEC-020", 5, "ACTIVE. Was: PENDING while DEC-049 is PENDING and it waits on DEC-002")
        status, out = self.run_preflight()
        self.assertEqual(status, 0, out)

    # The implementation table.
    def test_missing_implementation_section_fails(self):
        self.mutate(LOG, lambda t: t.replace("## Implementation state", "## Something else", 1))
        self.assert_fails_with("E09")

    def test_active_row_without_implementation_state_fails(self):
        self.edit_row("DEC-020", lambda row: "", "## Implementation state")
        self.assert_fails_with("E10")

    def test_implementation_row_for_a_superseded_decision_fails(self):
        self.edit_row("DEC-020", lambda row: row + row.replace("DEC-020", "DEC-002"), "## Implementation state")
        self.assert_fails_with("E11")

    def test_invalid_implementation_state_fails(self):
        self.set_cell("DEC-020", 1, "shipped", "## Implementation state")
        self.assert_fails_with("E12")

    def test_implemented_without_evidence_fails(self):
        self.set_cell("DEC-020", 3, "—", "## Implementation state")
        self.assert_fails_with("E13")

    def test_verified_without_a_verifier_fails(self):
        self.set_cell("DEC-020", 1, "verified", "## Implementation state")
        self.assert_fails_with("E13")

    def test_dependency_on_a_superseded_row_fails(self):
        self.set_cell("DEC-020", 2, "DEC-002", "## Implementation state")
        self.assert_fails_with("E14")

    def test_dependency_cycle_fails(self):
        self.set_cell("DEC-020", 2, "DEC-058", "## Implementation state")
        self.set_cell("DEC-058", 2, "DEC-020", "## Implementation state")
        self.assert_fails_with("E14")

    def test_duplicate_implementation_row_fails(self):
        self.edit_row("DEC-020", lambda row: row * 2, "## Implementation state")
        self.assert_fails_with("E18")

    def test_rule_of_practice_also_in_the_table_fails(self):
        self.mutate(LOG, lambda t: t.replace("Rules of practice, with nothing to build: ",
                                             "Rules of practice, with nothing to build: DEC-020, ", 1))
        self.assert_fails_with("E18")

    def test_implemented_ahead_of_its_dependency_warns(self):
        self.set_cell("DEC-020", 2, "DEC-058", "## Implementation state")
        self.assert_warns_with("W03")

    def test_evidence_path_missing_from_the_tree_warns(self):
        self.set_cell("DEC-020", 3, "`docs/no-such-file.md`", "## Implementation state")
        self.assert_warns_with("W05")

    # The plan.
    def test_two_now_items_fail(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Next", "- A second item.\n\n## Next", 1))
        self.assert_fails_with("E20")

    def test_second_now_item_written_as_a_number_fails(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Next", "1. A second item.\n\n## Next", 1))
        self.assert_fails_with("E20")

    def test_plan_citing_a_missing_decision_fails(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Parked", "- See DEC-999.\n\n## Parked", 1))
        self.assert_fails_with("E21")

    def test_plan_citing_a_superseded_decision_fails(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Parked", "- See DEC-002.\n\n## Parked", 1))
        self.assert_fails_with("E22")

    def test_plan_range_spanning_a_superseded_decision_fails(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Parked", "- See DEC-001 to DEC-003.\n\n## Parked", 1))
        self.assert_fails_with("E22")

    def test_done_may_cite_a_superseded_decision(self):
        self.mutate(PLAN, lambda t: t.rstrip("\n") + " See DEC-002.\n")
        status, out = self.run_preflight()
        self.assertEqual(status, 0, out)

    def test_second_now_section_fails(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Parked", "\n## Now\n\n- Another.\n\n## Parked", 1))
        self.assert_fails_with("E23")

    def test_more_than_ten_done_items_fail(self):
        self.mutate(PLAN, lambda t: t.rstrip("\n") + "\n11. One too many.\n")
        self.assert_fails_with("E24")

    def test_now_item_citing_a_pending_row_warns(self):
        self.mutate(PLAN, lambda t: t.replace("\n## Next", "  It leans on DEC-083.\n\n## Next", 1))
        self.assert_warns_with("W04")

    # History.
    def commit_copies(self):
        git(self.root, "init", "-q")
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "base")

    def test_rewriting_a_decision_fails(self):
        self.commit_copies()
        self.edit_row("DEC-020", lambda row: row.replace("$200", "$500", 1))
        self.assert_fails_with("E30")

    def test_removing_the_last_decision_fails(self):
        self.commit_copies()
        last = [line for line in read(os.path.join(self.root, LOG)).split("\n") if line.startswith("| DEC-")]
        last_id = last[-1].split(" | ")[0].lstrip("| ")
        self.mutate(LOG, lambda t: "\n".join(l for l in t.split("\n") if not l.startswith("| %s |" % last_id)))
        self.assert_fails_with("E30")

    def test_changing_only_a_status_is_allowed(self):
        self.commit_copies()
        self.set_cell("DEC-020", 5, "ACTIVE. Checked again today")
        status, out = self.run_preflight()
        self.assertEqual(status, 0, out)
        self.assertIn("rows unchanged since HEAD", out)


class ScopeGuardTests(unittest.TestCase):
    CONTRACT = ("# test\n\n```yaml\ntask_id: TOS-TEST\nallowed_paths:\n  - docs/*\n  - scripts/os-*.py  # the scripts\n"
                "forbidden_paths:\n  - 'Tithe/*'  # app code\n```\n")

    def setUp(self):
        self.root = tempfile.mkdtemp()
        git(self.root, "init", "-q")
        for rel in ("docs/PLAN.md", "Tithe/TitheApp.swift", "Tithe/Old.swift", "README.md"):
            write(os.path.join(self.root, rel), "base\n")
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "base")
        git(self.root, "branch", "base")
        self.contract = os.path.join(tempfile.mkdtemp(dir=self.root), "TOS-TEST.md")
        write(self.contract, self.CONTRACT)
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "contract")
        git(self.root, "branch", "-f", "base")

    def tearDown(self):
        shutil.rmtree(self.root)

    def run_guard(self, *extra, contract=None, base="base"):
        result = subprocess.run([sys.executable, GUARD, contract or self.contract, "--root", self.root, "--base", base]
                                + list(extra), capture_output=True, text=True)
        return result.returncode, result.stdout + result.stderr

    def change(self, rel, text="changed\n"):
        write(os.path.join(self.root, rel), text)

    def test_changes_inside_scope_pass(self):
        self.change("docs/PLAN.md")
        self.change("scripts/os-new.py")
        status, out = self.run_guard("--strict")
        self.assertEqual(status, 0, out)
        self.assertIn("RESULT: IN SCOPE", out)

    def test_out_of_scope_change_warns_and_does_not_block(self):
        self.change("README.md")
        status, out = self.run_guard()
        self.assertEqual(status, 0, out)
        self.assertIn("WARNING OUTSIDE SCOPE: README.md", out)

    def test_out_of_scope_change_blocks_when_strict(self):
        self.change("README.md")
        status, out = self.run_guard("--strict")
        self.assertEqual(status, 1, out)

    def test_forbidden_change_is_named_even_with_a_comment_and_quotes_in_the_contract(self):
        self.change("Tithe/TitheApp.swift")
        status, out = self.run_guard("--strict")
        self.assertEqual(status, 1, out)
        self.assertIn("WARNING FORBIDDEN path changed: Tithe/TitheApp.swift", out)

    def test_committed_changes_are_seen(self):
        self.change("README.md")
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "work")
        status, out = self.run_guard("--strict")
        self.assertEqual(status, 1, out)
        self.assertIn("OUTSIDE SCOPE: README.md", out)

    def test_a_file_moved_out_of_a_forbidden_folder_is_caught(self):
        git(self.root, "mv", "Tithe/Old.swift", "docs/Old.swift")
        git(self.root, "commit", "-q", "-m", "move")
        status, out = self.run_guard("--strict")
        self.assertEqual(status, 1, out)
        self.assertIn("FORBIDDEN path changed: Tithe/Old.swift", out)
        self.assertIn("NOTE deleted or moved away", out)

    def test_inline_list_is_read_as_a_list(self):
        contract = os.path.join(os.path.dirname(self.contract), "inline.md")
        write(contract, "```yaml\ntask_id: T\nallowed_paths: [docs/*]\nforbidden_paths: []\n```\n")
        self.change("Tithe/TitheApp.swift")
        status, out = self.run_guard("--strict", contract=contract)
        self.assertEqual(status, 1, out)
        self.assertIn("OUTSIDE SCOPE: Tithe/TitheApp.swift", out)

    def test_scalar_where_a_list_belongs_is_read_as_one_item(self):
        contract = os.path.join(os.path.dirname(self.contract), "scalar.md")
        write(contract, "```yaml\ntask_id: T\nallowed_paths: docs/*\n```\n")
        self.change("Tithe/TitheApp.swift")
        status, out = self.run_guard("--strict", contract=contract)
        self.assertEqual(status, 1, out)

    def test_bad_base_is_not_reported_as_in_scope(self):
        status, out = self.run_guard(base="no-such-ref")
        self.assertEqual(status, 2, out)
        self.assertIn("RESULT: NOT CHECKED", out)
        self.assertNotIn("IN SCOPE", out)

    def test_outside_a_repository_is_not_reported_as_in_scope(self):
        elsewhere = tempfile.mkdtemp()
        try:
            result = subprocess.run([sys.executable, GUARD, self.contract, "--root", elsewhere], capture_output=True, text=True)
            self.assertEqual(result.returncode, 2, result.stdout)
        finally:
            shutil.rmtree(elsewhere)

    def test_sensitive_path_is_noted_even_when_allowed(self):
        contract = os.path.join(os.path.dirname(self.contract), "sensitive.md")
        write(contract, "```yaml\ntask_id: T\nallowed_paths:\n  - Tithe/*\n  - Tithe-SK.storekit\n```\n")
        self.change("Tithe/Services/AuthService.swift")
        self.change("Tithe-SK.storekit")
        status, out = self.run_guard("--strict", contract=contract)
        self.assertIn("NOTE sensitive path, needs the founder's word: Tithe/Services/AuthService.swift", out)
        self.assertIn("NOTE sensitive path, needs the founder's word: Tithe-SK.storekit", out)

    def test_the_real_contract_parses(self):
        result = subprocess.run([sys.executable, GUARD, os.path.join(REPO, "docs/tasks/TOS-001.md"), "--root", REPO],
                                capture_output=True, text=True)
        self.assertIn(result.returncode, (0, 1), result.stdout + result.stderr)
        self.assertIn("task TOS-001", result.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=1)
