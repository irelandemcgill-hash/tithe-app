### Task 4: Suite, floor, report, carried items

**Files:**
- Modify: `scripts/ship-check.sh:74`, `scripts/ship-check-history.md`, `.planning/redesign/must-fix-before-c7.md` (items 1, 2, 3, 5 marked done with commit SHAs; items 4, 6 remain), `.planning/redesign/part2-plan1-founder-questions.md` (item on permissions: link the report)
- Create: `.planning/redesign/part2-plan1b-report.md`

- [ ] **Step 1: Full suite, floor, ship check**

One FOREGROUND full-suite run; `MIN_IOS_TESTS` set to the exact total; history line (lane `tithe-redesign-p2a`); `TITHE_SIM=tithe-p2a-sim bash scripts/ship-check.sh` → exit 0.
```bash
git commit -m "chore(gate): bump iOS test floor 1915 -> <N> (Part 2 plan 1b pins, +<N-1915>)

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

- [ ] **Step 2: Report**

`.planning/redesign/part2-plan1b-report.md`: (1) outcome; (2) the five-node table (node · route · seeded args · cmp · compare.mjs % · tier · pass/fail) plus the two extra captures; (3) the live walk with evidence paths; (4) the Gap Audit's G-items each marked resolved (with file:line) or carried (with owner): G14 copy contradiction and the prototype's three denied lines versus the settled ones (founder), G15 divergence (register wins), G16, G17, the `02-onboarding.md` wording; (5) the designer-file edits with backups and the four reference shasums; (6) rulings PR-1 to PR-4 verbatim; (7) commits. Prose without em dashes, exclamation points, emoji outside fenced blocks.
```bash
git commit -m "docs(redesign): Part 2 plan 1b report (permissions node completed); must-fix list updated

Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>"
```

---

## Self-review

**Gap coverage.** G2, G4, G5, G6, G7, G8, G9, G18 → Tasks 2 and 3. G12, G13 → Tasks 1 and 2. G14, G15, G16, G17 → carried with owners in the audit and the report. G1, G3, G10, G11 need nothing.

**Placeholder scan.** Every code step carries the code. The one conditional instruction (constructor fallback for `state` in the prototype component) names both branches. The denied-line strings are not retyped anywhere: the real route reads them through the shipped function, the fixture route through one fixture constant that is the prototype's own line.

**Type consistency.** `PermissionsStep`, `PermissionsScreenState`, `PermissionsChecklistRow`, `PermissionOutcome`, `RedesignPermissionsBridge.request(_:) -> PermissionOutcome`, `RedesignPermissionsFlowModel.tapPrimary() -> Bool`, `skip()`, `back()`, `OnboardingSeed.permissions(arguments:)` are named identically in Tasks 2, 3 and the tests. `PermissionsScreen.next/previous` are the only sequence rule; the model and the router both use them.

**Founder items surfaced with this plan.** PR-4 (designer-file edit for four reference nodes) needs a yes. G14 (which permission strings are final) is a decision, not a task; the plan builds the mechanism either way and the strings can be swapped in one file.
