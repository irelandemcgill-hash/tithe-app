---
name: consolidate
description: Consolidate stale Tithe planning sources. Classifies old plans, specs, briefs and prompt files, merges still-valid items into docs/DECISIONS.md or docs/PLAN.md with the source cited, and archives the rest with a SUPERSEDED banner, only after the founder approves the table. Also lists stale TODOs and dead code without editing them. Use when asked to clean up, consolidate or archive old docs, or invoked as /consolidate.
argument-hint: [folder or file list; default every planning source]
---

# consolidate: one source of truth, old sources archived

Scope: $ARGUMENTS (if empty: root `*.md` except `CLAUDE.md` and `TITHE.md`, `.planning/`,
`docs/` except the mod files).

Nothing is moved, merged or edited until the founder approves the table. Moving files is the
only thing this skill changes outside `docs/`; it never touches source code.

## 1. Classify (read-only)

Read `docs/DECISIONS.md` and `docs/PLAN.md` first. For each file in scope, read its title,
status lines and headings (the whole file when its status is unclear) and its last-changed
date. Give it exactly one class:

- **KEEP-LIVE**: still the working source for something. Say what.
- **KEEP-REFERENCE**: a record others cite (legal, counsel, runbooks, QA runsheets, the
  deploy ledger, research, the register, the copy register). Stays where it is.
- **MERGE-THEN-ARCHIVE**: superseded, but holds rulings or open tasks not yet in
  DECISIONS.md or PLAN.md. List each item with `file:line` and where it belongs.
- **ARCHIVE**: superseded or completed, nothing left to merge. Name what supersedes it.
- **UNSURE**: say what the founder would need to answer.

Be conservative: when in doubt, UNSURE. Counsel, legal, money path, deploy and App Review
files are KEEP-REFERENCE unless a later file of the same kind plainly replaces them. Only
list an item to merge if the file states it as a ruling or an open task; never infer one.
When using subagents, give each the relevant DECISIONS.md rows by ID and gist.

## 2. Show the table and stop

Write `docs/audits/stale-sources-YYYY-MM-DD.md`: counts by class, then per folder a table of
File | Last changed | Class | Why / superseded by | Items to merge. List every file that
live docs or scripts link to by path, since a move breaks the link. Show the founder the
counts, the items to merge and every UNSURE row. Wait for her approval, by class or by file.

## 3. Merge (approved rows only)

- A ruling goes into `docs/DECISIONS.md` as a new row with the source file and line cited,
  status `PENDING` unless the source quotes the founder's words, in which case `ACTIVE` with
  the quote. Never rewrite or delete an existing row.
- An open task goes into `docs/PLAN.md` under Next or Parked, with the source cited.
- If an item contradicts an ACTIVE row, do not merge it; ask "Lock this change or keep the
  existing decision?"

## 4. Archive (approved rows only)

- Move each approved file with `git mv` to `.planning/archive/<YYYY-MM-DD>/<original path>`.
- Add a first-line banner:
  `> SUPERSEDED <date> by <what>. Archived at <hash>. Do not act on this file.`
- Fix the links listed in step 2, or report them if the linking file is out of scope.
- Deleting a file is never part of this skill.

## 5. Stale code list (never edits code)

Write `docs/audits/stale-code-YYYY-MM-DD.md`: stale `TODO` / `FIXME` / `PLACEHOLDER` markers
with `file:line` and age, and dead-code candidates with the search that found no call site.
Mark anything in a money-path file as founder-gated. Edit none of it.

## 6. Checkpoint

Update `docs/PLAN.md`. Show `git status --short` and `git diff --stat`, and stop. Do not
commit unless asked.
