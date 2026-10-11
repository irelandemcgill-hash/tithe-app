# Stale sources audit, 2026-10-10

## Second pass 2026-10-10: every skimmed file read in full

On the founder's instruction ("Read the long files then confirm"), 181 files (60,894 lines) were
read end to end by 17 read-only readers: every ARCHIVE, MERGE-THEN-ARCHIVE, UNSURE and KEEP-LIVE
row, and the close-call KEEP-REFERENCE rows. **Where this section and the per-folder tables below
disagree, this section wins**; the tables are the first pass and their rows were not rewritten.
The readers' notes, batch by batch, are the appendix at the foot of this file. Reader findings are
asserted by the readers with file:line; the coordinator did not re-verify them. Nothing was moved.

### Counts after the second pass

| Class | First pass | Second pass |
|---|---|---|
| KEEP-LIVE | 18 | 18 |
| KEEP-REFERENCE | 162 | 179 |
| MERGE-THEN-ARCHIVE | 3 | 13 |
| ARCHIVE | 153 | 142 |
| UNSURE | 27 | 11 |

### Class changes (35)

**ARCHIVE to KEEP-REFERENCE (14): unsafe to archive. Money-path, counsel, App Review or code-cited records.**
`.planning/plans/2026-10-01-u2m4-handoff.md` (unbuilt gift-sheet task with code; a money-path ruling to confirm) ·
`plans/2026-09-30-step3-session-loop.md` (only definition of money-path proposals M1 to M9) ·
`plans/2026-10-01-philanthropy-coming-soon.md` (App Review question; the turn-on checklist) ·
`plans/2026-09-20-pre-release-fixes.md` (14 founder proposals, 12 money-path; rules deploy runbook) ·
`plans/2026-09-16-health-disclosure-correction.md` (legal-adjacent fix; cited from source) ·
`plans/2026-09-18-scheduled-blocks-are-sessions.md` (consequence terms; two founder rulings) ·
`proposals/2026-09-10-link-accounts-live-bridge.md` · `proposals/2026-09-12-paywall-live-bridge.md` ·
`redesign/part2-plan2-report.md` · `redesign/part2-plan3-report.md` · `redesign/part2-release-flag-report.md`
(their `*-task-reports/` folders follow) · `redesign/port-c3-engines-report.md` ·
`AppStoreMetadata.md` (the counsel pack cites it by line; only home of the SKU, age rating and encryption answers) ·
`design/02-TOKENS-2026-09-02-superseded.md` (144 code comments cite its section numbers).

**ARCHIVE to MERGE-THEN-ARCHIVE (5):** `plans/2026-09-28-step2-home-and-shell.md` ·
`redesign/part2-copy-cuts-report.md` · `features/starting-schedule.md` ·
`plans/2026-09-19-redesign-flag-release.md` · `plans/2026-09-20-fitness-start-and-health.md`.

**UNSURE to ARCHIVE (8):** `plans/2026-08-29-failure-states-and-funnel-plan.md` (all 8 tasks landed) ·
`plans/2026-09-17-shield-logo.md` (landed `41e682ac`) · `todos/pending/2026-05-25-comprehensive-ui-ux-audit-and-improvement.md` ·
`fork-prompts/03-cmo-strategy-chat.md` · `Tithe_CMO_Handoff_2026-04-12.md` (first note its App Store Connect Apple ID somewhere live) ·
`docs/Tithe Privacy Policy.md` (superseded by the live policy) · `docs/ui-audit-checklist.md` · `TITHE-UI-STANDARDS.md`.

**UNSURE to MERGE-THEN-ARCHIVE (6):** `plans/2026-09-21-ux-rulings-staged.md` ·
`plans/2026-09-20-clarity-chip-and-presence-caption.md` · `plans/2026-09-20-fd124-leftovers.md` ·
`docs/plans/TITHE_CALENDAR_PLAN.md` · `COMPREHENSIVE-ROADMAP-CHECKLIST.md` (45 boxes reconciled: 12 done,
24 superseded or dropped, 6 still open, 3 cannot tell) · `plans/2026-09-18-token-migration.md`
(its phases A2 onward are superseded by DEC-060; its Task A1 leftovers and sweep scripts pass to the new token plan).

**UNSURE to KEEP-REFERENCE (2):** `docs/APP_OVERVIEW.md` (needs a stale banner: about two thirds of its
checked claims are out of date, and seven rows below archive codebase maps on its strength; lean on `TITHE.md`) ·
`COMMUNITY-SPEC-2026-07-23.md`.

**MERGE-THEN-ARCHIVE to KEEP-REFERENCE (1):** `DECISIONS-2026-08-09-surface-lane.md` (code and the pre-ship checklist cite it).

**Class unchanged but wrong in the first pass:** `plans/2026-08-13-trial-notice.md` did not land (ruling G1 is unexecuted);
`plans/2026-08-31-audit-deltas.md` Task 3 was reverted at merge; `plans/2026-08-13-session-setup-terms.md`
"shipped" only on an unmerged branch; `redesign/must-fix-before-c7.md` has 10 open items, not 12.

### Still UNSURE (11): the founder's questions

1. `BRAND_STRATEGY.md`: do the serif wordmark, the lamb mark and the "financial wellness" positioning still stand, or is the whole brief retired?
2. `CONTEXT.md`: which of its 20 unindexed voice and never-do rules still bind? Those get decision rows; then it archives.
3. `TITHE-UI-SPEC-2026-08-11.md`: does it stay in force as the product-behaviour spec beneath the handoff, with its visual section marked superseded, or retire once its 20-plus standing rules are lifted into DECISIONS?
4. `design/02-TOKENS.md`: rewritten to the October values, or retired with its non-value rules lifted into DECISIONS?
5. `design/design-law.md` (not an archive candidate): does it stay the governing principle document, and is its Dynamic Type requirement amended to match the 100% cap (DEC-033)?
6. `SEASON-ONE-LETTERS-9-12-DRAFT.md`: approve, park or drop the four letters? It is their only copy.
7. `testflight-beta-invite.md`: was an invite ever sent from it; keep it as a starting point?
8. `IMAGE-SLOT-MAP.md` and 9. `SITE-DESIGN-DIRECTION.md`: for `tithe-website` to confirm both are replaced by `WEBSITE-BUILD-SPEC.md`.
10. `DESIGNER-NOTES-2026-08-31.md`: the file is empty. Delete?
11. `audit-intake/`: archive the whole folder or the mockups only?

Also hers, before anything GSD moves: is `/gsd:progress` still used? `ROADMAP.md`, `STATE.md` and `phases/` exist only for it.

### Before any archive move

- **Rehome the house verification standard first.** It lives in `plans/2026-08-12-design-implementation.md:27-28`,
  with additions in `plans/2026-08-13-audit-persistence.md:454-468` and `plans/2026-08-13-clarity-intention-and-record.md:19-29`.
  No other file states the gate-lock protocol in full.
- About 45 archive candidates are cited by path from Swift comments, tests or `scripts/ship-check-history.md`.
  The appendix names them per file. Moving them leaves dangling comment paths unless the comments are updated,
  which is a source edit and needs its own approval.
- Two unmerged branches hold the only copy of something: `staged/audit-client-fixes` (the A3 patch) and
  `staged/ux-rulings-2026-09-21` (`782ec43e`). Do not remove those worktrees on the strength of this table.

### What the full read found that no plan carries

`.planning/FOUNDER-OPEN-DECISIONS.md` has not been edited since 2026-09-21 and files FD-34 to FD-53 under "Resolved"
though they are open; about 100 of its rows still hold something open. `docs/PLAN.md` names almost none of it. The
appendix lists them; the ones that bear on money, App Review or truth:

- Held money-path items waiting on the founder's words: FD-6 give-instead routing, FD-139(b), FD-140(a) "settle survives a kill"
  (reviewed safe to convert), A3 (`beginSetup` guard), M9, must-fix 22 (a lapsed obligation reads outstanding), FD-121(c)
  (a 59-second window that can strip a new session's shields), the "Fitness exit produced a $10 Future record" report from her phone.
- App Review: the review notes are a draft, not sent (FD-131); FD-70 (Manage subscription, Privacy, Terms and Version rows);
  the App Store Connect faults read on 2026-09-24 (two subscription groups, version record 1.0, a "12-Month Commitment" plan switched on).
- Unexecuted rulings: G1 trial-ending notice; splash holds at least 1 second (addendum 24); FD-58 reminders default off
  (the code still registers on).
- Counsel: re-disclosure of the $200 cap; the "Verified" counsel notice; the unfiled written responses.
- An embargo question: the 2026-08-31 TestFlight embargo was lifted for one build only; builds 32 and 33 went up with no words recorded.
- Rulings on record that `docs/DECISIONS.md` does not index (candidates, each needs the founder's confirmation): the Community brand-law
  additions and killed list; FD-119 (a scheduled block is a session); FD-18 (VoiceOver confirms at once); the kill switch fails closed;
  United States only at launch; Habits stays; the destination-naming rule of addendum 36, which is in tension with DEC-011.

---


A classification of every old plan, spec, brief and prompt file, for the founder to approve which get archived. **Nothing was moved, edited, renamed or deleted to produce this.** This file is the only file created.

## Scope

- Worktree `/Users/irelandmcgill/Tithe-mods`, branch `mods/setup`, head `ef5a3ae8`. Files were enumerated with `git ls-files`, so untracked files are not in the tables.
- In scope: the repo root `*.md` (not `CLAUDE.md`, `TITHE.md`); `.planning/*.md` and `.planning/.continue-here.md`; `.planning/plans`, `specs`, `proposals`, `fork-prompts`, `redesign`, `design`, `features`, `todos`, `templates`, `copy`, `research`, `codebase`; `docs/*.md`, `docs/plans`, `docs/superpowers`, `docs/research`.
- One grouped row each, not classified per file: `.planning/phases`, `archive`, `intelligence`, `intelligence-briefs`, `risk`, `audits`, `audit-intake`, `brand`, `gtm`; `tithe-intelligence-briefs/`; `substack-drafts/`; `design_handoff_tithe_launch/`.
- Out of scope and untouched: `.claude/`, `Tithe/`, `backend/`, `docs/DECISIONS.md`, `docs/PLAN.md`, `docs/FRAME-MAP.md`, `docs/CLAUDE-REFERENCE.md`.

## Method

- Read first: `docs/DECISIONS.md` and `docs/PLAN.md`. The governing rows are DEC-017, DEC-021, DEC-026, DEC-041, DEC-043. DEC-049 and DEC-050 are PENDING and DEC-053 is OPEN, so none of the three is used as a rule here; where a file depends on them it is UNSURE.
- For every file in the per-file tables: the title, the first lines, and every line matching a status pattern (status, superseded, landed, converted, closed) were read by script, and the last-changed date is `git log -1 --format=%cs`. Files whose status was unclear were opened further. Long files were not read end to end.
- A plan is ARCHIVE only where its landing is recorded in `.planning/STATUS.md`, a register addendum, `.planning/.continue-here.md`, `.planning/FOUNDER-OPEN-DECISIONS.md`, or a commit that can be named. The citation is in the row.
- Anything touching counsel, legal, the money path, deploys or App Review is KEEP-REFERENCE unless a later file of the same kind plainly supersedes it.
- Citations are `file:line` as of `ef5a3ae8`. A bare `:n` refers to the row's own file. `STATUS.md`, `.continue-here.md`, `FOUNDER-OPEN-DECISIONS.md` and `SPEC-DELTA-REGISTER-2026-08-11.md` are under `.planning/`. Nothing under `.planning/archive/` is cited.
- "Items to merge" lists only what the file itself states as a ruling or an open task. Nothing is inferred, and no copy or decision is written here.

## What was not opened

- The contents of the grouped folders, the `.planning/redesign/` and `.planning/proposals/` subfolders, and `ecosystem-pass-1/` (counted and dated only).
- Every `.pdf` and every `.patch` (existence and counts only), and all pictures.
- Files named as a superseder but outside the per-file scope: `docs/FRAME-MAP.md`, `.planning/risk/COUNSEL-PACK/*`, `.planning/brand/app-store/*`, `backend/public/privacy/index.html`.
- Whether each staged money-path proposal was deployed. Conversion notes come from STATUS.md and the register, not from `backend/functions/DEPLOYED.md`.
- Seen in passing and not in the scope given: `.planning/imagery/`, `.planning/qa-artifacts/`, `.planning/review-shots/`, `.planning/testflight/`, `.planning/website/`, and the non-Markdown files in `docs/` (four PDFs, one `.docx`, `gtm-dashboard.html`). They are not classified.

## Counts by class

| Class | Files (per-file tables) | Grouped rows | Total |
|---|---|---|---|
| KEEP-LIVE | 15 | 3 | 18 |
| KEEP-REFERENCE | 125 | 37 | 162 |
| MERGE-THEN-ARCHIVE | 3 | 0 | 3 |
| ARCHIVE | 126 | 27 | 153 |
| UNSURE | 26 | 1 | 27 |
| **Total** | **295** | **68** | **363** |

Per-file rows cover 295 Markdown files. Also in scope and carried with their `.md`: 6 plan `.pdf` files (noted in the Why column) and 25 top-level proposal `.patch` files (counted in the Why column).

## Repo root (`*.md`, excluding `CLAUDE.md` and `TITHE.md`)

8 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `AppStoreMetadata.md` | 2026-09-19 | ARCHIVE | Own banner: "STALE, DO NOT SUBMIT (marked 2026-09-19)" (`AppStoreMetadata.md:1`). Superseded by the later file of the same kind it names, `.planning/brand/app-store/2026-09-19-category-benchmark-and-listing-proposals.md` (not opened). |  |
| `AUDIT_REPORT.md` | 2026-08-02 | KEEP-REFERENCE | Dated full audit of 2026-07-31, including the fund-transfer verification (money path). Calls itself current over the July report (`AUDIT_REPORT.md:5`). |  |
| `BRAND_STRATEGY.md` | 2026-07-09 | UNSURE | Brand brief built on the palette "charcoal / powder blue / cream" (`BRAND_STRATEGY.md:5`), which is the DEC-003 seed the founder withdrew; DEC-049 is PENDING. Founder: once the palette and type are confirmed, is this still the brief partners get, or is it archived? |  |
| `CONTEXT.md` | 2026-05-28 | UNSURE | Says it is "the source of truth for brand identity, voice, and design intent" (`CONTEXT.md:3`). `docs/DECISIONS.md` lists it under open conflicts 6 and 7, and DEC-001, 015, 024, 031, 032 each supersede a line of it. Founder: archive it, or keep it and mark it superseded in place? |  |
| `testflight-beta-invite.md` | 2026-05-28 | UNSURE | A Buttondown email draft for a closed beta ("Closed beta, late May", `testflight-beta-invite.md:5`). Founder: was it sent, and is the text still wanted? |  |
| `TITHE-INTELLIGENCE-BRIEF-2026-08-23.md` | 2026-09-09 | KEEP-REFERENCE | An intelligence brief sitting at the repo root. The canonical folder is `tithe-intelligence-briefs/` (`docs/CLAUDE-REFERENCE.md:217`), which has no 2026-08-23 file. A relocation question, not an archive one. |  |
| `TITHE_AUDIT_REPORT.md` | 2026-08-13 | KEEP-REFERENCE | Dated audit of 2026-07-02 with a correction banner that says the findings "are NOT edited, and must not be" (`TITHE_AUDIT_REPORT.md:3`). Money-path findings. |  |
| `Tithe_CMO_Handoff_2026-04-12.md` | 2026-04-22 | UNSURE | April handoff, "Status: Code complete. Pre-launch." (`Tithe_CMO_Handoff_2026-04-12.md:4`). No later file names itself as its replacement. Founder: does the CMO work still use any of it? |  |

## `.planning/` top level

76 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `.continue-here.md` | 2026-10-09 | KEEP-LIVE | The per-session handoff (`docs/CLAUDE-REFERENCE.md:24-25`). Latest stamp 2026-10-09 (`.planning/.continue-here.md:10`). |  |
| `AGENT-ROSTER.md` | 2026-07-20 | KEEP-LIVE | Agent roles and handoff routes (`docs/CLAUDE-REFERENCE.md:164`). Last updated 2026-07-20 (`AGENT-ROSTER.md:3`). |  |
| `app-store-listing-draft.md` | 2026-07-23 | KEEP-REFERENCE | App Store listing draft of 2026-07-23 (App Review material). Later files of the same kind exist under `.planning/brand/app-store/` (not opened); none was seen naming this one superseded. |  |
| `AUDIT-2026-08-06.md` | 2026-08-06 | KEEP-REFERENCE | Whole-product audit with the P0 money-path findings and the founder's "the Aug 10 date slips" note (`AUDIT-2026-08-06.md:7`). |  |
| `AUDIT-CLOSEOUT-FOUNDER-ACTIONS.md` | 2026-07-31 | KEEP-REFERENCE | Audit close-out of 2026-07-31 listing what needs "a decision, a lawyer, or a physical iPhone" (`:3`). Counsel-touching record. |  |
| `COMMUNITY-SPEC-2026-07-23.md` | 2026-07-23 | UNSURE | Calls itself "the canonical spec for the Community tab and circle layer" (`:4`). Launch ships the M0 placeholder instead (DEC-037). Founder: does this spec still govern the Community tab after launch? | Stated as adopted rulings and not in DECISIONS.md: §6 Brand Law Additions 1, 2, 3, 6, 7, 8 (`COMMUNITY-SPEC-2026-07-23.md:144-153`) → DECISIONS (items 4 and 5 are already DEC-007 and DEC-015). §4 "Killed, do not revive" list (`:116-126`) → DECISIONS. |
| `COMMUNITY-V1-CONTENT-DRAFT.md` | 2026-07-15 | KEEP-REFERENCE | The eight-piece Community content set with its compliance note (`:3`). Cited from `Tithe/Services/CommunityFeedService.swift` and `Tithe/Utilities/CopyBank.swift`. |  |
| `COMPREHENSIVE-ROADMAP-CHECKLIST.md` | 2026-07-07 | UNSURE | Own banner yields to STATUS.md: "trust STATUS.md on anything that conflicts" (`:3-6`). It still holds 45 unchecked boxes that were not reconciled one by one in this pass. Founder: reconcile the open boxes against `docs/PLAN.md` first, or archive as it stands? |  |
| `COUNSEL-ESCALATION-2026-08-02.md` | 2026-08-03 | ARCHIVE | Superseded by the later file of the same kind: `COUNSEL-ESCALATION-2026-08-07.md:3` ("Supersedes `COUNSEL-ESCALATION-2026-08-02.md`, which was drafted but never sent"). |  |
| `COUNSEL-ESCALATION-2026-08-07.md` | 2026-08-07 | KEEP-REFERENCE | Counsel escalation with the revised Q26; named by the counsel-clearance record (`DECISION-2026-08-07-counsel-clearance.md`). |  |
| `COUNSEL-HANDOFF.md` | 2026-07-31 | KEEP-REFERENCE | Banner says SUPERSEDED 2026-07-06 by `.planning/risk/COUNSEL-PACK/` (`:3`), but also "Kept for the historical question numbering (#1–#10) that other docs reference" (`:8`). Cited by `.claude/agents/tithe-payments-eng.md`. |  |
| `COUNSEL-PACKET-2026-08-24-witness-copy.md` | 2026-08-28 | KEEP-REFERENCE | Counsel packet, rev. 2 of 2026-08-28. |  |
| `COUNSEL-PACKET-investment-and-tos.md` | 2026-06-06 | KEEP-REFERENCE | Counsel packet of 2026-06-05. |  |
| `DECISION-2026-08-07-counsel-clearance.md` | 2026-08-07 | KEEP-REFERENCE | Counsel clearance record. Its provisional state is superseded by the 08-16 record, which says so (`DECISION-2026-08-16-counsel-cleared.md:3-4`); kept as the counsel trail. |  |
| `DECISION-2026-08-16-counsel-cleared.md` | 2026-08-16 | KEEP-REFERENCE | Final counsel clearance record. |  |
| `DECISIONS-2026-07-07.md` | 2026-08-13 | KEEP-REFERENCE | Decisions of record with a dated correction banner (`:3`); cited by DEC-020. Includes counsel, rail and money rulings (#7, #9, #23 to #25, #30). | Index candidates, each stated as a founder ruling and not in DECISIONS.md: #15 destination positioning, savings or brokerage (`DECISIONS-2026-07-07.md:98`); #22 fitness goal ranges (`:155`); #26 shield during an errand (`:201`) → DECISIONS. |
| `DECISIONS-2026-08-09-surface-lane.md` | 2026-08-12 | MERGE-THEN-ARCHIVE | Founder rulings R1 to R11 for the August surface lane. Several are overtaken: R3 is DEC-011; R5 "Take Your Tithe" was changed by register §T addendum 20 (`SPEC-DELTA-REGISTER-2026-08-11.md:806`); R6 is under DEC-050 (PENDING); R10a/R10b were put up for supersession by the step 2 tab bar (`STATUS.md:102`, ruling not checked). The rest are not indexed anywhere else. | R1 already-met exit screen (`DECISIONS-2026-08-09-surface-lane.md:8`) → DECISIONS. R2 carried fitness gaps are not "Owed" (`:17`) → DECISIONS. R7 member-set monthly standards, build the feature (`:68`) → DECISIONS, and PLAN if unbuilt. R8 `#1E1515` is the espresso anchor (`:76`) → DECISIONS as a source for open conflict 3. R9 all imagery is dynamic slots (`:126`) → DECISIONS. R11 no hamburger or drawer navigation (`:118`) → DECISIONS. |
| `DECISIONS-2026-08-16-witness-slice-2.md` | 2026-08-20 | KEEP-REFERENCE | Money-path consent rulings D1 and D2. Cited from `Tithe/Utilities/CopyBank.swift` and `TitheTests/WitnessConsentTests.swift`. |  |
| `DECISIONS-2026-09-28-handoff-rulings.md` | 2026-09-28 | KEEP-REFERENCE | The founder's ten rulings, entered as register §T addendum 29 (`SPEC-DELTA-REGISTER-2026-08-11.md:824`). The Source column of DEC-034 to DEC-039 points at it. |  |
| `DESIGN-COVERAGE-MATRIX-2026-08-31.md` | 2026-09-01 | ARCHIVE | Checklist of 99 prototype nodes for the August embargo. The prototype package is superseded by DEC-026; the reference frames are now `docs/FRAME-MAP.md`. Whether the embargo itself still stands was not checked. |  |
| `DESIGN-DEVIATIONS-FOR-DESIGNER.md` | 2026-07-31 | ARCHIVE | Deviations from the July "Focus Home" import. That design line is superseded by DEC-026. |  |
| `DESIGNER-NOTES-2026-08-31.md` | 2026-08-31 | UNSURE | The file is empty (0 lines). Founder: delete it, or was content meant to land here? |  |
| `DEVICE_TEST_CHECKLIST.md` | 2026-07-06 | KEEP-REFERENCE | Physical-device QA checklist. Cited by `.claude/agents/tithe-qa.md` and STATUS.md. |  |
| `DWOLLA-PRODUCTION-CHECKLIST.md` | 2026-07-06 | KEEP-REFERENCE | Money path. Dwolla was retired 2026-08-06 (`FOUNDER-OPEN-DECISIONS.md:37`); kept as the rail record. Cited by `.claude/agents/tithe-payments-eng.md`. |  |
| `ENGINEERING-METHOD.md` | 2026-09-09 | KEEP-LIVE | The standing method (`docs/CLAUDE-REFERENCE.md:33`). |  |
| `FINDING-2026-08-16-keychain-survives-deletion.md` | 2026-08-16 | KEEP-REFERENCE | Account-deletion and bank-data finding. Cited from `TitheTests/DeleteAccountKeychainPurgeTests.swift`. |  |
| `FOCUS-HOME-IMPL-SPEC.md` | 2026-08-13 | ARCHIVE | Implementation spec for the July "Focus Home" design, 2.1 lane. Superseded by DEC-026. |  |
| `FOUNDER-FEEDBACK.md` | 2026-10-10 | KEEP-LIVE | Founder working preferences, updated 2026-10-10 (`:5`). |  |
| `FOUNDER-OPEN-DECISIONS.md` | 2026-09-21 | KEEP-LIVE | The FD register. `docs/DECISIONS.md:17-18` names it as the home of the founder's FD numbers. |  |
| `FUTURE-PATH-SELF-TRANSFER.md` | 2026-07-22 | KEEP-REFERENCE | Money-path decision brief. Cited from six files under `Tithe/` and `TitheTests/`. |  |
| `GOOGLE-OAUTH-VERIFICATION-RUNBOOK.md` | 2026-07-10 | KEEP-REFERENCE | Runbook for the Google OAuth console steps. |  |
| `HABITS-FEATURE-HANDOFF.md` | 2026-08-31 | KEEP-REFERENCE | Product rationale for Worthy Habits. Says any session proposing removal "must cite THIS document" (`:167-168`). Its design authority is a file under `scratchpad/`, outside the repo (`:4-7`). | Index candidates stated as founder rulings: Habits stays in the product (`HABITS-FEATURE-HANDOFF.md:8`); the constraints that hold on any iteration (`:95-101`) → DECISIONS. |
| `IMAGE-SLOT-MAP.md` | 2026-07-31 | UNSURE | Slot map for the Webflow template site. The site moved to Canva (`WEBSITE-HANDOFF.md:1`). For the founder or the website agent: is it still needed? |  |
| `INVESTMENT-COPY-COMPLIANCE-REVIEW.md` | 2026-06-05 | KEEP-REFERENCE | Compliance review under counsel's verbal guidance. |  |
| `INVESTMENT-COPY-REWRITES.md` | 2026-06-05 | KEEP-REFERENCE | Draft that needs counsel review before any string ships (`:5`). |  |
| `LAUNCH-READINESS-AUDIT-2026-07-31.md` | 2026-07-31 | KEEP-REFERENCE | Dated launch-readiness audit covering the money path and paywall gating. |  |
| `LEGAL-URL-404-FINDING.md` | 2026-07-24 | KEEP-REFERENCE | Legal URL finding; records the policy and terms that went live 2026-07-24 (`:5-7`). |  |
| `LOGIC-AUDIT-2026-07-30.md` | 2026-07-31 | KEEP-REFERENCE | Dated logic audit with the money-path trace. |  |
| `PLAN-SELF-TRANSFER-ENGINE.md` | 2026-08-07 | KEEP-REFERENCE | Money-path engineering plan, cleared to build 2026-08-07 (`:9`). It sits outside `.planning/plans/` (DEC-043). |  |
| `PRE-SHIP-CHECKLIST.md` | 2026-09-20 | KEEP-LIVE | The human half of the ship gate. Cited by `scripts/ship-check.sh` and `backend/functions/DEPLOYED.md`. |  |
| `PRIVACY-POLICY-DRAFT-CLAUSES.md` | 2026-07-06 | ARCHIVE | Own banner: SUPERSEDED 2026-07-06, consolidated into `.planning/risk/COUNSEL-PACK/01-PRIVACY-POLICY-DRAFT.md` (`:3-4`; that file not opened). |  |
| `PROPOSAL-consequence-telemetry.md` | 2026-07-07 | KEEP-REFERENCE | Money-path proposal, converted 2026-07-07 (`:1,3`). Cited from `ConsequenceService.swift` and `ConsequenceTelemetry.swift`. |  |
| `QA-FINDINGS-BUILD14.md` | 2026-07-15 | KEEP-REFERENCE | QA findings record. |  |
| `QA-FINDINGS-BUILD25.md` | 2026-08-05 | KEEP-REFERENCE | QA findings record. `QA-RUNSHEET-BUILD26.md:3` supersedes it as a brief; kept as the record. |  |
| `QA-FINDINGS-BUILD26.md` | 2026-08-06 | KEEP-REFERENCE | QA findings record. |  |
| `QA-FINDINGS-BUILD29.md` | 2026-09-19 | KEEP-REFERENCE | Hardware QA findings with a dated correction (`:3`). Cited by `TITHE.md`. |  |
| `QA-RUNSHEET-BUILD14.md` | 2026-07-11 | KEEP-REFERENCE | QA runsheet. |  |
| `QA-RUNSHEET-BUILD21.md` | 2026-08-03 | KEEP-REFERENCE | QA runsheet. Build 21 was never installed (`QA-RUNSHEET-BUILD23.md:3`); kept as the record. |  |
| `QA-RUNSHEET-BUILD23.md` | 2026-08-03 | KEEP-REFERENCE | QA runsheet; superseded by 24 as a walk (`QA-RUNSHEET-BUILD24.md:3`). |  |
| `QA-RUNSHEET-BUILD24.md` | 2026-08-04 | KEEP-REFERENCE | QA runsheet. |  |
| `QA-RUNSHEET-BUILD26.md` | 2026-08-05 | KEEP-REFERENCE | QA runsheet. |  |
| `QA-RUNSHEET-BUILD27.md` | 2026-08-07 | KEEP-REFERENCE | QA runsheet. Cited from two seam tests under `TitheTests/Seams/`. |  |
| `QA-RUNSHEET-BUILD29.md` | 2026-09-24 | KEEP-REFERENCE | The latest hardware runsheet. Cited by `TITHE.md` and `backend/functions/PRODUCTION-CUTOVER.md`. |  |
| `RAIL-BAKE-OFF.md` | 2026-08-02 | KEEP-REFERENCE | Rail vendor diligence; money path. |  |
| `redesign-setdata-claims-check.md` | 2026-09-09 | KEEP-REFERENCE | Verification memo: the Settings data claims checked against code (`:4`), with verdicts. |  |
| `ROADMAP-AUG-1.md` | 2026-07-19 | MERGE-THEN-ARCHIVE | Working plan to an August 1 submission. That date slipped (`AUDIT-2026-08-06.md:7`), and what is next now lives in `docs/PLAN.md` (DEC-017). 18 boxes are still unchecked; most are dated July and overtaken. Three read as still open and are not in PLAN.md. | "Screenshot set" (`ROADMAP-AUG-1.md:64`) → PLAN. "ToS final + hosted" (`:60`) → PLAN. "Ratify: investments destination descoped to rail activation" (`:27`) → DECISIONS. |
| `ROADMAP.md` | 2026-05-28 | ARCHIVE | The GSD phase roadmap. GSD is retired as the working model (`STATE.md:5`); what is next is owned by `docs/PLAN.md` (DEC-017). It is kept reconciled "so `/gsd:progress` reads true" (`docs/CLAUDE-REFERENCE.md:29`), so that command is expected to read it at this path (not tested). |  |
| `SCREEN-FLOW-MAP-2026-08-26.md` | 2026-08-31 | ARCHIVE | Flow map extracted from the pre-redesign code at build 29 (`:3-4`). Release now ships the redesign (`STATUS.md:395`); the frame reference is `docs/FRAME-MAP.md` under DEC-026. |  |
| `SEASON-ONE-LETTERS-9-12-DRAFT.md` | 2026-07-23 | UNSURE | "Status: draft only. Awaiting founder review" (`:265`). Founder: approved, parked, or dropped? |  |
| `SELF-TRANSFER-DESIGNER-BRIEF.md` | 2026-08-06 | KEEP-REFERENCE | Money-path flow of record, "PARTIALLY SUPERSEDED" in four named places (`:3`). |  |
| `SITE-DESIGN-DIRECTION.md` | 2026-07-31 | UNSURE | Website direction notes of 2026-07-27. `WEBSITE-BUILD-SPEC.md` (2026-07-31) covers the same Duna study but does not name this file. For the founder or the website agent: superseded? |  |
| `SLICE-OPERATING-MODEL-2026-08-31.md` | 2026-08-31 | MERGE-THEN-ARCHIVE | Founder ruling on how slices run. Its Goal 1 points at the 2026-08-31 prototype, superseded by DEC-026, and at the August embargo. No live document links to it. The process rules below are stated as standing ("Every plan from this date forward carries this section", `:13-15`) and are not in DECISIONS.md. | Goal 2, the screen interrogation before a task review closes (`SLICE-OPERATING-MODEL-2026-08-31.md:28-43`) → DECISIONS. Missing screens protocol (`:45-56`) → DECISIONS. The standing reviewer: confirmed bugs are fixed in the slice (`:58-65`) → DECISIONS. Goal 1: copy and photos are iteration layers that never block a visual gate (`:17-23`) → DECISIONS. |
| `SPEC-2026-08-07-launch-readiness.md` | 2026-08-07 | KEEP-REFERENCE | The spec behind the ship gate (`PRE-SHIP-CHECKLIST.md:6`). |  |
| `SPEC-DELTA-REGISTER-2026-08-11.md` | 2026-10-09 | KEEP-LIVE | The register. Keeps the founder's verbatim words; not a candidate for archiving (DEC-017). |  |
| `STATE.md` | 2026-07-31 | ARCHIVE | The GSD state file. Its own status line: "GSD RETIRED AS WORKING MODEL" (`STATE.md:5`). Superseded by `.planning/STATUS.md` and `docs/PLAN.md` (DEC-017). It is kept reconciled "so `/gsd:progress` reads true" (`docs/CLAUDE-REFERENCE.md:29`), so that command is expected to read it at this path (not tested). |  |
| `STATUS.md` | 2026-10-09 | KEEP-LIVE | The dated launch log (DEC-017). |  |
| `TABS-SURFACES-RECON-2026-08-31.md` | 2026-08-31 | ARCHIVE | Recon that fed the 2026-08-31 tabs spec. Those lanes were folded into the redesign program (`STATUS.md:387`), and the design is now bound by DEC-026. |  |
| `TITHE-NORTH-STAR-VISION.md` | 2026-07-06 | KEEP-REFERENCE | "Source of ambition, not a spec" (`:4`). Cited by `TITHE.md` and three agent files. |  |
| `TITHE-UI-SPEC-2026-08-11.md` | 2026-08-13 | UNSURE | Founder-authored; says "This is the design source of truth" (`:3-5`). `docs/DECISIONS.md` open conflict 6 lists it among five documents with no ordering, and DEC-001 supersedes its line 1287. The register is its delta register. Founder: where does it rank against the handoff? |  |
| `TITHE-UI-STANDARDS.md` | 2026-07-31 | UNSURE | "Every Tithe screen is built against this. Not a reference, a gate." (`:3`), dated 2026-07-24, using the older colour roles (`:34`). No live document links to it. Founder: do the handoff non-negotiables (DEC-026 to DEC-028) replace it? |  |
| `TOS-INVESTMENT-DRAFT-CLAUSES.md` | 2026-06-05 | KEEP-REFERENCE | Terms draft for counsel, not published (`:4`). |  |
| `UI-2.1-DESIGN-DIRECTION.md` | 2026-07-31 | ARCHIVE | Design direction for the July 2.1 pass. Superseded by DEC-026; DEC-015 names its line 69 as superseded. |  |
| `UI-2.1-STAGING.md` | 2026-08-13 | ARCHIVE | Staging note for the 2.1 redesign lane (`:3`). Superseded by DEC-026. |  |
| `WEBSITE-BUILD-SPEC.md` | 2026-07-31 | KEEP-LIVE | The website build spec used by `.claude/agents/tithe-website.md` (DEC-047). |  |
| `WEBSITE-HANDOFF.md` | 2026-07-31 | KEEP-LIVE | Website context (`docs/CLAUDE-REFERENCE.md:256`); used by the `tithe-website` agent. |  |
| `YC-PRODUCT-FOUNDATION.md` | 2026-07-31 | KEEP-REFERENCE | Code-cited product foundation for the YC application. Cited by `TITHE.md`. |  |

## `.planning/plans/`

72 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `2026-08-07-gate-and-ci.md` | 2026-08-07 | ARCHIVE | Landed 2026-08-07 (`70134e51`, `3195202e`). Its outputs are live: `scripts/ship-check.sh`, `.github/workflows/ship-check.yml`, `.planning/PRE-SHIP-CHECKLIST.md`. The gate is in use at `.continue-here.md:719`. |  |
| `2026-08-12-design-implementation.md` | 2026-08-13 | KEEP-LIVE | Still named as the carrier of the house verification standard every plan inherits (`docs/CLAUDE-REFERENCE.md:313`). Its design content (the August "Tithe Tabs" comp) is superseded by DEC-026. | The verification standard it carries (gate lock, lane-private DerivedData, mutation verification, floor arithmetic) is cited only through this file → DECISIONS, so the plan can be archived later. |
| `2026-08-13-audit-persistence.md` | 2026-08-13 | ARCHIVE | Landed: merge `810d0707` (2026-08-13), ruling G2 (`SPEC-DELTA-REGISTER-2026-08-11.md:241`). |  |
| `2026-08-13-cap-doc-drift.md` | 2026-08-13 | ARCHIVE | A document-correction plan (task #52). The corrections it describes are present and dated 2026-08-13 (`DECISIONS-2026-07-07.md:3`, `TITHE_AUDIT_REPORT.md:3`). DEC-020 now carries the cap. |  |
| `2026-08-13-clarity-intention-and-record.md` | 2026-08-14 | ARCHIVE | Landed: "Clarity Slice 1, merged, +38 tests" (`.continue-here.md:735`). |  |
| `2026-08-13-delete-account-purge.md` | 2026-08-16 | KEEP-REFERENCE | Account deletion (App Review 5.1.1(v), member data). Landed: `529aa39f`; "Delete Account purge (task #42), merged" (`.continue-here.md:742`). |  |
| `2026-08-13-session-setup-terms.md` | 2026-08-13 | ARCHIVE | Tasks 3 to 7 superseded by `specs/2026-08-13-set-the-terms-design.md:4` ("Tasks 1 and 2 shipped and stand"); the set-terms lane was then retired (`.continue-here.md:682`, `2ca3850c`). |  |
| `2026-08-13-set-terms-slice-1-consent.md` | 2026-08-16 | ARCHIVE | The set-terms lane was retired (`.continue-here.md:682`, `2ca3850c`); the screen was rebuilt in the core-loop lane (`79798ccc`). |  |
| `2026-08-13-trial-notice.md` | 2026-08-13 | KEEP-REFERENCE | Trial-ending notice (StoreKit disclosure), ruling G1 (`SPEC-DELTA-REGISTER-2026-08-11.md:234`). No landing record was found for it by name. |  |
| `2026-08-13-typed-edit-idempotence.md` | 2026-08-13 | ARCHIVE | Landed: merge `79604fd6` (2026-08-13); `.continue-here.md:734`. |  |
| `2026-08-13-witness-slice-1-matching-rule.md` | 2026-08-16 | KEEP-REFERENCE | Money path. Landed: "Witness Slice 1, merged, +21 tests" (`.continue-here.md:739`). |  |
| `2026-08-16-witness-slice-2-consent-enablement.md` | 2026-08-16 | KEEP-REFERENCE | Money path. Merged 2026-08-17, `11c9968` (`.continue-here.md:752`). Cited from `backend/functions/__tests__/linkTokenRequest.test.js`. |  |
| `2026-08-17-witness-slice-3-pipe.md` | 2026-08-17 | KEEP-REFERENCE | Money path. "Witness Slices 1–5 are merged" (`STATUS.md:398`); deployed 2026-08-23 (`STATUS.md:396`). |  |
| `2026-08-22-witness-slice-4-settlement.md` | 2026-08-22 | KEEP-REFERENCE | Money path. Merged `9d7aefa` (`.continue-here.md:717`). |  |
| `2026-08-23-witness-slice-5-surfaces.md` | 2026-08-23 | KEEP-REFERENCE | Money path surfaces. Merged `bec7394` (`STATUS.md:387`). |  |
| `2026-08-29-core-loop-rebuild-plan.md` | 2026-08-29 | ARCHIVE | Landed: the core-loop rebuild merged `d248fec` on 2026-08-30 (`STATUS.md:387`). |  |
| `2026-08-29-failure-states-and-funnel-plan.md` | 2026-08-29 | UNSURE | The only landing note says "from git log, not verified here" (`.continue-here.md:710-711`). Founder or controller: did the whole slice land? |  |
| `2026-08-31-audit-deltas.md` | 2026-08-31 | ARCHIVE | Landed and recorded: "Aug 30 audit deltas, landed, routed, and deferred" (`SPEC-DELTA-REGISTER-2026-08-11.md:452-458`). |  |
| `2026-08-31-onboarding-redesign-plan.md` | 2026-08-31 | ARCHIVE | Superseded by the redesign program that began 2026-09-02; its non-visual parts were ported in integration Part 1 (`STATUS.md:387`, `6a37ed4f`). Onboarding is now governed by DEC-026 and DEC-036. |  |
| `2026-09-02-redesign-phase0.md` | 2026-09-02 | ARCHIVE | Closed: "all 100 prototype nodes are built" (`STATUS.md:387`); ledger at `.planning/redesign/progress.md:1`. The prototype it calibrates against is superseded by DEC-026. |  |
| `2026-09-07-redesign-integration-part1.md` | 2026-09-07 | ARCHIVE | Closed: "integration Part 1 ported the old lanes' non-visual work onto the mainline" (`STATUS.md:387`). |  |
| `2026-09-08-redesign-appselection-two-state.md` | 2026-09-08 | ARCHIVE | Closed: plan 1a listed under Done (`STATUS.md:406`); FD-19 (`FOUNDER-OPEN-DECISIONS.md:205`). |  |
| `2026-09-08-redesign-integration-part2-plan1-coldstart-onboarding.md` | 2026-09-08 | ARCHIVE | Closed: plan 1 listed under Done (`STATUS.md:406`). |  |
| `2026-09-09-redesign-permissions-node-completion.md` | 2026-09-09 | ARCHIVE | Closed: plan 1b listed under Done (`STATUS.md:406`). |  |
| `2026-09-10-redesign-branches.md` | 2026-09-10 | ARCHIVE | Closed: plan 2 listed under Done (`STATUS.md:406`). |  |
| `2026-09-12-redesign-convergence.md` | 2026-09-12 | ARCHIVE | Closed: plan 3 landed 2026-09-12 (`STATUS.md:385`, `:406`). |  |
| `2026-09-12-redesign-home.md` | 2026-09-12 | ARCHIVE | Closed: plan 4 ruled by the founder 2026-09-13 (`STATUS.md:406`); plans 1 through 8 on origin (`STATUS.md:361`). Home was rebuilt again in step 2. |  |
| `2026-09-12-redesign-session-loop.md` | 2026-09-13 | ARCHIVE | Closed: plans 1 through 8 on origin (`STATUS.md:361`). The session loop was rebuilt again in step 3 (`SPEC-DELTA-REGISTER-2026-08-11.md:926`). |  |
| `2026-09-13-redesign-fixes-17-19.md` | 2026-09-13 | ARCHIVE | Landed: must-fix 17 and 19 fixed, suite 2185 (`STATUS.md:375`). |  |
| `2026-09-13-redesign-obligation.md` | 2026-09-13 | ARCHIVE | Closed: "Plan 6 closed" (`.continue-here.md:591`). |  |
| `2026-09-13-redesign-other-tabs.md` | 2026-09-13 | ARCHIVE | Closed: plan 7 report and FD-45 to FD-53 registered (`STATUS.md:379`). |  |
| `2026-09-14-redesign-worthy-habits.md` | 2026-09-15 | ARCHIVE | Closed: plans 1 through 8 on origin (`STATUS.md:361`). |  |
| `2026-09-15-redesign-fix-plan-a.md` | 2026-09-15 | ARCHIVE | Closed: "fix plan A CLOSED" (`.continue-here.md:455`; `STATUS.md:373`). |  |
| `2026-09-16-copy-test-cuts.md` | 2026-09-16 | ARCHIVE | Cuts closed, rewrites deferred (`STATUS.md:369`). The open P-items it left are tracked in `FOUNDER-OPEN-DECISIONS.md` (`FOUNDER-OPEN-DECISIONS.md:111`), which stays live. |  |
| `2026-09-16-health-disclosure-correction.md` | 2026-09-16 | ARCHIVE | Landed: D-5 closed, P-37 shipping (`STATUS.md:367`; `FOUNDER-OPEN-DECISIONS.md:182`). |  |
| `2026-09-17-setup-flow-truth-fixes.md` | 2026-09-17 | ARCHIVE | Landed: "the setup-flow truth-fixes plan's four tasks are done" (`STATUS.md:365`). |  |
| `2026-09-17-shield-logo.md` | 2026-09-17 | UNSURE | A 12-line fix plan with no landing record found. `TitheTests/ShieldCopyTests.swift` cites it. Controller: did it land? |  |
| `2026-09-18-scheduled-blocks-are-sessions.md` | 2026-09-18 | ARCHIVE | Approved (`:7`) and closed, review fix wave included (`STATUS.md:353`, `:363`). |  |
| `2026-09-18-shield-way-out.md` | 2026-09-18 | ARCHIVE | Closed 2026-09-18 (`STATUS.md:363`); two of its tasks superseded by FD-119 (`2026-09-18-shield-way-out.md:482`). |  |
| `2026-09-18-token-migration.md` | 2026-09-18 | UNSURE | Approved, then "PAUSED after Task A1 … resumes after submission at A2" (`STATUS.md:361`). Since then the handoff tokens landed with a different ground (`SPEC-DELTA-REGISTER-2026-08-11.md:822`; `docs/DECISIONS.md` open conflict 3). Founder: resume at A2, or is this plan replaced by the handoff tokens? | If it resumes: "Token-migration plan PAUSED after Task A1, resumes after submission at A2" (`STATUS.md:361`) → PLAN (Parked). |
| `2026-09-19-redesign-flag-release.md` | 2026-09-19 | ARCHIVE | Closed: "the Release-flag plan is closed" (`STATUS.md:326`). |  |
| `2026-09-19-schedule-terms-d-b2.md` | 2026-09-19 | ARCHIVE | Approved (`SPEC-DELTA-REGISTER-2026-08-11.md:786`) and closed by `f93db7a` and `5960ede` (`FOUNDER-OPEN-DECISIONS.md:148`). |  |
| `2026-09-19-shield-line-p48.md` | 2026-09-19 | ARCHIVE | P-48 ruled final and run (`SPEC-DELTA-REGISTER-2026-08-11.md:766`); report at `.planning/redesign/p48-shield-line-report.md`. |  |
| `2026-09-19-signin-apple-only.md` | 2026-09-19 | ARCHIVE | Landed: `4093eaf` (`STATUS.md:336`; `SPEC-DELTA-REGISTER-2026-08-11.md:774`). Later reversed in part by DEC-035 (email sign-in ships). |  |
| `2026-09-20-clarity-chip-and-presence-caption.md` | 2026-09-19 | UNSURE | Both tasks are founder-gated (`:3-4`) and the plan was still waiting on its decisions at the last note (`.continue-here.md:2`). Founder: answer FD-53 and P-23, or drop the plan? | If kept: FD-53 and P-23 are waiting on the founder (`SPEC-DELTA-REGISTER-2026-08-11.md:792`) → PLAN. |
| `2026-09-20-fd124-leftovers.md` | 2026-09-20 | UNSURE | Tasks 3 and 4 landed (`STATUS.md:206-207`) and onboarding resume landed (`SPEC-DELTA-REGISTER-2026-08-11.md:800`); FD-130(a) is already Parked in PLAN.md. Whether its other tasks are open was not established. Controller: which tasks remain? |  |
| `2026-09-20-fitness-start-and-health.md` | 2026-09-20 | ARCHIVE | Landed on the founder's word "FD-103 a" (`SPEC-DELTA-REGISTER-2026-08-11.md:794`; `QA-RUNSHEET-BUILD29.md:367`). |  |
| `2026-09-20-pre-release-fixes.md` | 2026-09-20 | ARCHIVE | Closed: "the pre-release fixes plan is closed, reviewed and gated" (`STATUS.md:174`). |  |
| `2026-09-20-ux-audit-fix-wave-1.md` | 2026-09-20 | ARCHIVE | Landed: "fix wave 1, eleven usability fixes" (`STATUS.md:264`; `.continue-here.md:119`). |  |
| `2026-09-21-home-gift-card.md` | 2026-09-21 | ARCHIVE | Converted with P-64a, P-65a, P-66a (`SPEC-DELTA-REGISTER-2026-08-11.md:808`), then "superseded by her destination rule" (`STATUS.md:92`). |  |
| `2026-09-21-ux-rulings-staged.md` | 2026-09-21 | UNSURE | The two knob items were converted (`SPEC-DELTA-REGISTER-2026-08-11.md:808`, item 4). No conversion was found for the third, "stay focused returns home" (FD-35, `STATUS.md:156`). Founder: grant it, or drop it? |  |
| `2026-09-21-voiceover-fix-wave.md` | 2026-09-21 | ARCHIVE | Landed: "the VoiceOver fix wave LANDED" (`STATUS.md:158`; `SPEC-DELTA-REGISTER-2026-08-11.md:804`). |  |
| `2026-09-22-audit-client-fixes-staged.md` | 2026-09-22 | KEEP-REFERENCE | Carries the A2 and A3 money-path patches. P-68 and A2 converted (`SPEC-DELTA-REGISTER-2026-08-11.md:808`); A3 still held (`STATUS.md:138`). |  |
| `2026-09-23-app-icon-build-30.md` | 2026-09-23 | ARCHIVE | Landed: the new icon and build 30 (`STATUS.md:126`; `SPEC-DELTA-REGISTER-2026-08-11.md:812`). |  |
| `2026-09-23-community-placeholder.md` | 2026-09-23 | ARCHIVE | Landed: merge `33165f3d` (`SPEC-DELTA-REGISTER-2026-08-11.md:822`). DEC-037 carries the decision. |  |
| `2026-09-27-design-handoff-launch-plan.md` | 2026-09-28 | KEEP-LIVE | The approved launch plan ("approved. land all", `SPEC-DELTA-REGISTER-2026-08-11.md:822`). Build 32 carried its steps 1 to 3 only (`STATUS.md:13`). `docs/PLAN.md` does not name this plan. | State in PLAN.md where its remaining steps stand against the launch fidelity program (`STATUS.md:13`) → PLAN. |
| `2026-09-27-handoff-tokens.md` | 2026-09-27 | ARCHIVE | Landed: merge `5ba21680` (`SPEC-DELTA-REGISTER-2026-08-11.md:822`). |  |
| `2026-09-28-email-sign-in.md` | 2026-09-28 | ARCHIVE | Landed: merge `088fcffd` (`STATUS.md:94`). DEC-035 carries the decision. |  |
| `2026-09-28-step2-home-and-shell.md` | 2026-09-29 | ARCHIVE | Landed: merge `59a62eec` (`SPEC-DELTA-REGISTER-2026-08-11.md:896`); `docs/PLAN.md` Done item 10. |  |
| `2026-09-30-apple-token-revocation.md` | 2026-09-30 | KEEP-REFERENCE | App Review Guideline 5.1.1(v). Landed: merge `8044be9d` (`SPEC-DELTA-REGISTER-2026-08-11.md:1114`). |  |
| `2026-09-30-step3-picture-fixes.md` | 2026-09-30 | ARCHIVE | Landed inside step 3: merge `8f9b985d` (`SPEC-DELTA-REGISTER-2026-08-11.md:926`). |  |
| `2026-09-30-step3-session-loop.md` | 2026-09-30 | ARCHIVE | Landed: merge `8f9b985d` (`SPEC-DELTA-REGISTER-2026-08-11.md:926`); `docs/PLAN.md` Done item 9. A paired `.pdf` exists. |  |
| `2026-10-01-eng3-backend-fixes.md` | 2026-10-01 | KEEP-REFERENCE | Backend money path. Landed: merge `57cc2791` (`SPEC-DELTA-REGISTER-2026-08-11.md:1083`); "NOT DEPLOYED" at `STATUS.md:41`. |  |
| `2026-10-01-philanthropy-coming-soon.md` | 2026-10-01 | ARCHIVE | Landed: merge `c8f66ba3` (`STATUS.md:43`). DEC-040 carries the decision. |  |
| `2026-10-01-u2-m4-gift.md` | 2026-10-01 | KEEP-REFERENCE | M4 restores earn back and was read by the payments engineer (`SPEC-DELTA-REGISTER-2026-08-11.md:980`). Landing instruction "land u2 and m4" (`SPEC-DELTA-REGISTER-2026-08-11.md:1011`). |  |
| `2026-10-01-u2m4-handoff.md` | 2026-10-01 | ARCHIVE | Landed: merge `c7f4b31b` (`STATUS.md:43`); "No gated file" (`STATUS.md:54`). |  |
| `2026-10-03-c5-witness-results.md` | 2026-10-03 | KEEP-REFERENCE | Money path. Converted and landed: merge `a321f930` (`SPEC-DELTA-REGISTER-2026-08-11.md:1100`). A paired `.pdf` exists. |  |
| `2026-10-03-s1-pending-held-keeps-match.md` | 2026-10-03 | KEEP-REFERENCE | Money path, backend. Landed: merge `fc7dc7ec` (`STATUS.md:29`). A paired `.pdf` exists. |  |
| `2026-10-08-p184-p185-copy.md` | 2026-10-08 | ARCHIVE | Approved and landed (`SPEC-DELTA-REGISTER-2026-08-11.md:1127`); `docs/PLAN.md` Done item 3. A paired `.pdf` exists. |  |
| `2026-10-09-launch-fidelity-program.md` | 2026-10-09 | KEEP-LIVE | `docs/PLAN.md` Next item 1; status PROPOSED (`:5`). A paired `.pdf` exists. |  |
| `2026-10-09-the-opening-01-05.md` | 2026-10-09 | ARCHIVE | Landed: merge `96409e75` (`SPEC-DELTA-REGISTER-2026-08-11.md:1144`); `docs/PLAN.md` Done item 2. DEC-036 carries the decision. A paired `.pdf` exists. |  |
| `_GAP-AUDIT-TEMPLATE.md` | 2026-09-09 | KEEP-LIVE | The required preface of every plan (DEC-043; `docs/CLAUDE-REFERENCE.md`). |  |

## `.planning/specs/`

15 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `2026-08-13-clarity-intention-and-record-design.md` | 2026-08-14 | ARCHIVE | Built and merged (`.continue-here.md:735`). |  |
| `2026-08-13-delete-account-purge-design.md` | 2026-08-16 | KEEP-REFERENCE | Account deletion design, founder-approved (`:3`). Legal and App Review material. |  |
| `2026-08-13-set-the-terms-design.md` | 2026-08-16 | ARCHIVE | The set-terms lane was retired (`.continue-here.md:682`, `2ca3850c`). |  |
| `2026-08-13-witness-design.md` | 2026-08-16 | KEEP-REFERENCE | Money path (Ruling H). Cited from `backend/functions/index.js`. |  |
| `2026-08-16-witness-slice-2-consent-enablement.md` | 2026-08-16 | KEEP-REFERENCE | Money path. Cited from `backend/functions/__tests__/linkTokenRequest.test.js`. |  |
| `2026-08-17-witness-slice-3-pipe.md` | 2026-08-17 | KEEP-REFERENCE | Money path. |  |
| `2026-08-22-witness-slice-4-settlement-design.md` | 2026-08-22 | KEEP-REFERENCE | Money path; counsel sees the commitment wording (`:3-4`). |  |
| `2026-08-23-witness-slice-5-surfaces-design.md` | 2026-08-23 | KEEP-REFERENCE | Money path surfaces. |  |
| `2026-08-29-core-loop-rebuild-design.md` | 2026-08-29 | ARCHIVE | Built and merged `d248fec` (`STATUS.md:387`). |  |
| `2026-08-31-onboarding-redesign-design.md` | 2026-08-31 | ARCHIVE | Its rulings OB-1 to OB-4 are in the register (`SPEC-DELTA-REGISTER-2026-08-11.md:423`). The slice was folded into the redesign program (`STATUS.md:387`); onboarding is now governed by DEC-026 and DEC-036. |  |
| `2026-08-31-tabs-surfaces-redesign-design.md` | 2026-08-31 | ARCHIVE | Spec for the August embargo slice; folded into the redesign program (`STATUS.md:387`) and superseded as design by DEC-026. |  |
| `2026-08-31-worthy-habits-design.md` | 2026-08-31 | ARCHIVE | Superseded by redesign plan 8, which is closed (`STATUS.md:361`). The product rationale stays in `HABITS-FEATURE-HANDOFF.md`. |  |
| `google-calendar-integration.md` | 2026-06-04 | KEEP-REFERENCE | Epic spec for the same integration. Cited from `Tithe/Services/GoogleCalendarService.swift`. |  |
| `google-calendar-PHASE1-PLAN.md` | 2026-06-05 | KEEP-REFERENCE | Build plan for a shipped integration that touches OAuth and a deploy. Cited from `Tithe/Services/GoogleCalendarService.swift`. |  |
| `google-oauth-verification-assets.md` | 2026-06-04 | KEEP-REFERENCE | Drafts for the Google OAuth verification submission. |  |

## `.planning/proposals/` (top-level `.md`; `.patch` files counted in the Why column)

23 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `2026-09-10-fitness-debt-lifecycle-amendment.md` | 2026-09-10 | KEEP-REFERENCE | Money path. Converted under FD-22 (`FOUNDER-OPEN-DECISIONS.md:195`; `14a9256c`). 3 `.patch` files. |  |
| `2026-09-10-link-accounts-live-bridge.md` | 2026-09-18 | ARCHIVE | Own banner: "SUPERSEDED BY THE 2026-09-19 REBASE" (`:1`). Superseded by the later file of the same kind, `2026-09-19-live-bridges-rebased.md`. 1 `.patch` file. |  |
| `2026-09-12-paywall-live-bridge.md` | 2026-09-18 | ARCHIVE | Own banner: "SUPERSEDED BY THE 2026-09-19 REBASE" (`:1`). Superseded by `2026-09-19-live-bridges-rebased.md`. 1 `.patch` file. |  |
| `2026-09-13-fitness-debt-give-instead.md` | 2026-09-13 | KEEP-REFERENCE | Money path. Status line: NOT APPLIED (`:3`). Still a staged proposal at `STATUS.md:406`. No `.patch` file. |  |
| `2026-09-14-habits-shield-hold.md` | 2026-09-15 | KEEP-REFERENCE | Session engine and schema. Status line: NOT APPLIED (`:3`). "converts only with FD-17's V5 migration" (`STATUS.md:406`). No `.patch` file. |  |
| `2026-09-19-attest-after-window.md` | 2026-09-19 | KEEP-REFERENCE | Money path. FD-123(b), ruled "FD-123 a yes, b yes, c yes" (`SPEC-DELTA-REGISTER-2026-08-11.md:770`). 1 `.patch` file. |  |
| `2026-09-19-drop-plaid-identity.md` | 2026-09-19 | KEEP-REFERENCE | Money path (Plaid). Grant "convert drop Identity" (`SPEC-DELTA-REGISTER-2026-08-11.md:786`). 1 `.patch` file. |  |
| `2026-09-19-kill-switch-redesign.md` | 2026-09-19 | KEEP-REFERENCE | Money path. Ruled (`SPEC-DELTA-REGISTER-2026-08-11.md:788`); "the savings kill switch is converted" (`STATUS.md:293`). 1 `.patch` file. |  |
| `2026-09-19-live-bridges-rebased.md` | 2026-09-18 | KEEP-REFERENCE | Money path (Plaid link, StoreKit). Link v3 converted `8957178`, paywall on the live bridge `63e8232` (`STATUS.md:398`). 3 `.patch` files. |  |
| `2026-09-19-settings-relink-witness.md` | 2026-09-18 | KEEP-REFERENCE | Money path. Converted 2026-09-19 per `2026-09-19-drop-plaid-identity.md:84`. 1 `.patch` file. |  |
| `2026-09-19-witness-all-obligations.md` | 2026-09-19 | KEEP-REFERENCE | Money path. FD-123(c) (`SPEC-DELTA-REGISTER-2026-08-11.md:770`). Cited from `backend/functions/__tests__/witnessCheck.test.js`. 1 `.patch` file. |  |
| `2026-09-19-witness-same-day.md` | 2026-09-19 | KEEP-REFERENCE | Money path. FD-123(a), converted `b82c614` (`STATUS.md:396`). 1 `.patch` file. |  |
| `2026-09-20-community-totals-cap.md` | 2026-09-20 | KEEP-REFERENCE | Backend. Grant "convert totals cap" (`SPEC-DELTA-REGISTER-2026-08-11.md:798`). Cited from a backend test. 2 `.patch` files. |  |
| `2026-09-20-fitness-break-count.md` | 2026-09-20 | KEEP-REFERENCE | Session engine and a digest-pinned file. Staged, the founder's to convert (`FOUNDER-OPEN-DECISIONS.md:168`); no conversion found. 1 `.patch` file. |  |
| `2026-09-20-fitness-first-break-is-not-a-repeat.md` | 2026-09-20 | KEEP-REFERENCE | Same family (`FOUNDER-OPEN-DECISIONS.md:168`). Status line: NOT APPLIED (`:3`). No conversion found. 2 `.patch` files. |  |
| `2026-09-20-fitness-first-break-words-only.md` | 2026-09-20 | KEEP-REFERENCE | Same family. Status line: NOT APPLIED (`:3`). No conversion found. 1 `.patch` file. |  |
| `2026-09-20-fitness-settle-survives-a-kill.md` | 2026-09-20 | KEEP-REFERENCE | Settlement. Still held: "convert settle survives a kill" (`STATUS.md:138`). 1 `.patch` file. |  |
| `2026-09-20-invite-keys-server-managed.md` | 2026-09-20 | KEEP-REFERENCE | Backend. Grant "convert invite keys" (`SPEC-DELTA-REGISTER-2026-08-11.md:798`). 1 `.patch` file. |  |
| `2026-09-20-witness-refresh-cooldown.md` | 2026-09-20 | KEEP-REFERENCE | Money path (billed Plaid refresh). Grant "convert witness cooldown" (`SPEC-DELTA-REGISTER-2026-08-11.md:798`). 1 `.patch` file. |  |
| `2026-09-21-home-gift-card-copy.md` | 2026-09-21 | ARCHIVE | Copy proposal. P-64a, P-65a, P-66a went final (`SPEC-DELTA-REGISTER-2026-08-11.md:808`) and the branch was later superseded (`STATUS.md:92`). Final strings live in the copy register (DEC-021). No `.patch` file. |  |
| `2026-09-23-community-coming-soon.md` | 2026-09-23 | ARCHIVE | Copy proposal. P-69 to P-72 went final (`SPEC-DELTA-REGISTER-2026-08-11.md:816`); DEC-037 carries the decision. No `.patch` file. |  |
| `2026-09-day10-session-service.md` | 2026-09-07 | KEEP-REFERENCE | Money path. Converted with the 2 / 7 / 14 lifecycle under FD-22 (`STATUS.md:407`). 1 `.patch` file. |  |
| `2026-09-fitness-single-unit.md` | 2026-09-07 | KEEP-REFERENCE | Money path. Adopted under FD-23 (`FOUNDER-OPEN-DECISIONS.md:194`). 1 `.patch` file. |  |

## `.planning/fork-prompts/`

3 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `01-backend-cloud-functions.md` | 2026-05-28 | ARCHIVE | One-off prompt for a forked session during Phase A. The forks were merged (`4bc8b789`, 2026-05-28, "update HANDOFF after Phase A ship + fork merges"). |  |
| `02-copy-cleanup-c3-c4.md` | 2026-05-28 | ARCHIVE | One-off prompt for a forked session; same merge record (`4bc8b789`). |  |
| `03-cmo-strategy-chat.md` | 2026-05-28 | UNSURE | A prompt to paste into a separate Claude chat for GTM strategy. No record of its use was found. Founder: used and done, or still wanted? |  |

## `.planning/redesign/` (top-level `.md`)

43 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `2026-09-07-integration-design.md` | 2026-09-07 | KEEP-REFERENCE | The integration spec (approach C, FD-17; `:3`). `STATUS.md:406` still names it for the open remainder of that gate (Settings, C7). |  |
| `attribution-register.md` | 2026-09-07 | ARCHIVE | Pixel-gate attributions against the prototype frames. The prototype is superseded by DEC-026. |  |
| `copy-divergence-from-prototype.md` | 2026-09-21 | KEEP-REFERENCE | The lane's record of copy that departs from the prototype (opened under FD-85, `:3`). Cited from `Tithe/Screens/Redesign/PermissionsScreen.swift`, STATUS.md and the FD register. |  |
| `coverage-matrix.md` | 2026-09-07 | ARCHIVE | Coverage of the 99 prototype nodes as of `ed2ab50` (`:3`). The prototype is superseded by DEC-026; frames are now `docs/FRAME-MAP.md`. |  |
| `fix-round-re-review.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. |  |
| `fix-round-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. Two tests cite it. |  |
| `glyph-a11y-round-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. One test cites it. |  |
| `integration-part1-review.md` | 2026-09-07 | ARCHIVE | Review of integration Part 1, which is closed (`STATUS.md:387`). |  |
| `integration-recon.md` | 2026-09-07 | ARCHIVE | Reconnaissance for the integration, which ran (`STATUS.md:387`). `RedesignHomeMapping.swift` cites it. |  |
| `must-fix-before-c7.md` | 2026-09-19 | KEEP-LIVE | An open tracked list: "the 12 still-open must-fix items" (`STATUS.md:406`). Cited from `Tithe/TitheApp.swift`. | "C7 (flag removal) is deferred past submission" (`must-fix-before-c7.md:10-11`) and the 12 open must-fix items (`STATUS.md:406`) → PLAN (Parked). PLAN.md has only the dead-code line today. |
| `nav-geometry-round-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. |  |
| `p48-shield-line-report.md` | 2026-09-19 | ARCHIVE | Task report for P-48, ruled and run (`SPEC-DELTA-REGISTER-2026-08-11.md:766`). |  |
| `part2-copy-cuts-report.md` | 2026-09-16 | ARCHIVE | Report of the copy test cuts, closed (`STATUS.md:369`). |  |
| `part2-entry-notes.md` | 2026-09-07 | ARCHIVE | Decisions taken in the Part 1 fix dispatch; Part 1 and Part 2 plans 1 to 8 are closed (`STATUS.md:361`). `Tithe/Screens/Home/HomeView.swift` cites it. |  |
| `part2-fixplanA-report.md` | 2026-09-16 | ARCHIVE | Report of fix plan A, closed (`.continue-here.md:455`; `STATUS.md:373`). |  |
| `part2-live-walks-2026-09-13.md` | 2026-09-13 | ARCHIVE | Record of the 2026-09-13 simulator walks; its four defects were fixed (`STATUS.md:375`). |  |
| `part2-plan1-founder-questions.md` | 2026-09-09 | KEEP-REFERENCE | Founder questions from plan 1. `must-fix-before-c7.md:7-8` sends readers here for full context. Not read in full. |  |
| `part2-plan1-report.md` | 2026-09-08 | ARCHIVE | Plan 1 closed (`STATUS.md:406`). `must-fix-before-c7.md:7-8` cites it. |  |
| `part2-plan1a-report.md` | 2026-09-08 | ARCHIVE | Plan 1a closed (`STATUS.md:406`). |  |
| `part2-plan1b-report.md` | 2026-09-09 | ARCHIVE | Plan 1b closed (`STATUS.md:406`). |  |
| `part2-plan2-report.md` | 2026-09-10 | ARCHIVE | Plan 2 closed (`STATUS.md:406`). |  |
| `part2-plan3-report.md` | 2026-09-12 | ARCHIVE | Plan 3 closed (`STATUS.md:406`). |  |
| `part2-plan4-report.md` | 2026-09-12 | ARCHIVE | Plan 4 closed; ruled by the founder 2026-09-13 (`STATUS.md:406`). |  |
| `part2-plan4-review-packet.md` | 2026-09-12 | ARCHIVE | Founder review packet for plan 4, since ruled (`STATUS.md:406`). |  |
| `part2-plan5-report.md` | 2026-09-13 | ARCHIVE | Plan 5 closed; plans 1 through 8 on origin (`STATUS.md:361`). |  |
| `part2-plan5-review-packet.md` | 2026-09-13 | ARCHIVE | Founder review packet for plan 5; plans 1 through 8 on origin (`STATUS.md:361`). |  |
| `part2-plan6-report.md` | 2026-09-13 | ARCHIVE | Plan 6 closed (`.continue-here.md:591`). |  |
| `part2-plan7-report.md` | 2026-09-14 | ARCHIVE | Plan 7 closed (`STATUS.md:379`). |  |
| `part2-plan8-report.md` | 2026-09-15 | ARCHIVE | Plan 8 closed; plans 1 through 8 on origin (`STATUS.md:361`). |  |
| `part2-release-flag-report.md` | 2026-09-19 | ARCHIVE | Own title: "closed 2026-09-19" (`:1`); `STATUS.md:326`. |  |
| `part2-scheduled-blocks-report.md` | 2026-09-18 | ARCHIVE | Own title: "closed 2026-09-18" (`:1`); `STATUS.md:363`. |  |
| `part2-setup-flow-fixes-report.md` | 2026-09-18 | ARCHIVE | Own title: "closed 2026-09-18" (`:1`); `STATUS.md:365`. |  |
| `part2-shield-way-out-report.md` | 2026-09-18 | ARCHIVE | Own title: "closed 2026-09-18 in part, superseded in part by FD-119" (`:1`). |  |
| `phase10-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. |  |
| `phase9a-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. One test cites it. |  |
| `phase9b-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. `HabitsScreens.swift` and one test cite it. |  |
| `polish-round-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. `TitheHoldButton.swift` cites it. |  |
| `port-c1-habits-report.md` | 2026-09-07 | KEEP-REFERENCE | Report of the habits engine port with the inert Schema V5. Enabling Schema V5 is still the founder's (`STATUS.md:407`), and schema migrations are founder-gated. |  |
| `port-c2-community-report.md` | 2026-09-07 | KEEP-REFERENCE | Report of the Firestore rules port. The rules are "not deployed" (`STATUS.md:396`); deploy material. |  |
| `port-c3-engines-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. One test cites it. |  |
| `progress.md` | 2026-09-12 | ARCHIVE | Ledger of the phase 0 plan (`:1`), which is closed (`STATUS.md:387`). |  |
| `registration-round-report.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. |  |
| `whole-branch-review.md` | 2026-09-07 | ARCHIVE | Closed round of the 2026-09 redesign build, last changed 2026-09-07; that build is recorded complete (`STATUS.md:387`) and its prototype reference is superseded by DEC-026. |  |

## `.planning/design/`

5 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `02-TOKENS-2026-09-02-superseded.md` | 2026-09-18 | ARCHIVE | Superseded by `02-TOKENS.md` (2026-09-18), as its file name says. `docs/CLAUDE-REFERENCE.md` links to it. |  |
| `02-TOKENS.md` | 2026-09-18 | UNSURE | "Status: Canonical working draft" (`:3`). The palette is PENDING under DEC-049 and its ground `#1E1515` (`:134`) is open conflict 3. Many files under `Tithe/` cite it. Founder: after DEC-049, is this rewritten or archived? |  |
| `2026-09-17-fd-111-home-flow-brief.md` | 2026-09-18 | ARCHIVE | FD-111 was ruled 2026-09-18, all six decisions (`FOUNDER-OPEN-DECISIONS.md:128`), and Home was then built in step 2 (`SPEC-DELTA-REGISTER-2026-08-11.md:896`). |  |
| `design-law-2026-08-superseded.md` | 2026-09-18 | ARCHIVE | Superseded by `design-law.md` (2026-09-18), as its file name says. `docs/CLAUDE-REFERENCE.md` links to it. |  |
| `design-law.md` | 2026-09-18 | UNSURE | "Status: Canonical working draft" (`:3`). One of the five documents in open conflict 6; DEC-010 supersedes its line 84; FD-115 against it is still open (`FOUNDER-OPEN-DECISIONS.md:138`). Founder: where does it rank against the handoff? |  |

## `.planning/features/`, `todos/`, `templates/`, `copy/`

6 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `copy/inventory.md` | 2026-05-29 | ARCHIVE | Calls itself the copy "source of truth as of `1846f4a`" (`:3`), dated 2026-05-29. Superseded by the copy register (DEC-021). |  |
| `features/settlement.md` | 2026-05-29 | KEEP-REFERENCE | Settlement feature note from 2026-05-29, "Status: Building" (`:3`). Money path, Dwolla era. |  |
| `features/starting-schedule.md` | 2026-05-29 | ARCHIVE | "Status: Planned" (`:3`), since built: the starting schedule is wired live (`STATUS.md:385`). |  |
| `features/ui-ux-audit-polish.md` | 2026-06-02 | ARCHIVE | Own status: "COMPLETE (2026-06-02)" (`:71`). |  |
| `templates/DISCOVERY.md` | 2026-05-17 | ARCHIVE | Phase template for the GSD tracker, which is retired (`STATE.md:5`). Plans now open with `_GAP-AUDIT-TEMPLATE.md` (DEC-043). |  |
| `todos/pending/2026-05-25-comprehensive-ui-ux-audit-and-improvement.md` | 2026-05-25 | UNSURE | A pending todo from the retired GSD flow. Audits ran afterwards (`bd1e020b`, 2026-05-28; `features/ui-ux-audit-polish.md:71`) but nothing marks this todo closed. Founder: close it? |  |

## `.planning/research/`

18 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `2026-09-15-loved-products/ecosystem-rubric.md` | 2026-09-15 | KEEP-REFERENCE | Research rubric, 2026-09-15. |  |
| `2026-09-15-loved-products/gap-analysis.md` | 2026-09-15 | KEEP-REFERENCE | Gap analysis, 2026-09-15. |  |
| `2026-09-15-loved-products/law-amendments.md` | 2026-09-15 | KEEP-REFERENCE | Re-examination of four laws, registered as FD-67 (`:4`). Cited from `TithePillButton.swift`, one test, STATUS.md and the FD register. |  |
| `2026-09-15-loved-products/psychology.md` | 2026-09-15 | KEEP-REFERENCE | Evidence review, 2026-09-15. |  |
| `2026-09-15-loved-products/tier1-category.md` | 2026-09-15 | KEEP-REFERENCE | Category research, 2026-09-15. |  |
| `2026-09-15-loved-products/tier2-adjacent.md` | 2026-09-15 | KEEP-REFERENCE | Adjacent-app research, 2026-09-15. |  |
| `2026-09-15-loved-products/tier3-brands.md` | 2026-09-15 | KEEP-REFERENCE | Brand research, 2026-09-15. |  |
| `ARCHITECTURE.md` | 2026-04-01 | KEEP-REFERENCE | Architecture research for the v2.0 milestone, 2026-04-01. |  |
| `COMPETITIVE-INTELLIGENCE-BRIEF.md` | 2026-07-06 | KEEP-REFERENCE | Competitive synthesis, 2026-07-06. |  |
| `COMPETITIVE-LANDSCAPE.md` | 2026-07-06 | KEEP-REFERENCE | Competitor research, 2026-07-06. Cited by `.claude/agents/tithe-growth.md`. |  |
| `CONSUMER-BEHAVIOR.md` | 2026-07-06 | KEEP-REFERENCE | Behaviour research, 2026-07-06. Cited by two agent files and `Tithe/Services/OnboardingStore.swift`. |  |
| `dwolla-integration-roadmap.md` | 2026-05-07 | KEEP-REFERENCE | Dwolla roadmap, 2026-05-07. Money path; the rail is retired (`FOUNDER-OPEN-DECISIONS.md:37`) and this is its record. |  |
| `FEATURES.md` | 2026-04-01 | KEEP-REFERENCE | Feature landscape research, 2026-04-01. |  |
| `NET-NEW-OPPORTUNITIES.md` | 2026-07-06 | KEEP-REFERENCE | Opportunity memo, 2026-07-06. Cited by `.claude/agents/tithe-growth.md`. |  |
| `PITFALLS.md` | 2026-04-01 | KEEP-REFERENCE | Domain pitfalls research, 2026-04-01. |  |
| `savings-redirect-research.md` | 2026-05-07 | KEEP-REFERENCE | Platform research for the savings redirect, 2026-05-07. Money path. |  |
| `STACK.md` | 2026-04-01 | KEEP-REFERENCE | Stack research, 2026-04-01. |  |
| `SUMMARY.md` | 2026-04-01 | KEEP-REFERENCE | Research summary, 2026-04-01. |  |

## `.planning/codebase/`

7 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `ARCHITECTURE.md` | 2026-05-28 | ARCHIVE | GSD codebase map from 2026-05-27, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `CONCERNS.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `CONVENTIONS.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `INTEGRATIONS.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `STACK.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `STRUCTURE.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |
| `TESTING.md` | 2026-03-22 | ARCHIVE | GSD codebase map from 2026-03-22, written before most of the app existed. It still says "No tests exist" (`:5`); the floor is 3099 (`STATUS.md:5`). Superseded by `TITHE.md` (the canonical product definition) and `docs/APP_OVERVIEW.md` (verified 2026-07-31). |  |

## `docs/` top level

11 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `APP_OVERVIEW.md` | 2026-08-13 | UNSURE | Engineer onboarding document, "verified against source on 2026-07-31" (`:4`), so it predates the redesign that Release now ships (`STATUS.md:395`). Nothing replaces it. Founder: refresh it, or archive it and rely on `TITHE.md`? |  |
| `plaid-architecture-summary.md` | 2026-05-11 | KEEP-REFERENCE | Prepared for the Plaid production review (`:3`). |  |
| `plaid-production-security-questionnaire.md` | 2026-05-13 | KEEP-REFERENCE | Plaid production access questionnaire responses. |  |
| `Tithe Privacy Policy.md` | 2026-05-13 | UNSURE | "Production Draft", effective date "[TBD]", last updated May 11, 2026 (`:3-4`). A later policy went live on 2026-07-24 (`.planning/LEGAL-URL-404-FINDING.md:5-7`; `backend/public/privacy/index.html`, not opened). Founder: is the May draft kept as the record of what Plaid was sent? |  |
| `tithe-competitive-defense-playbook.md` | 2026-05-28 | KEEP-REFERENCE | Strategy document, 2026-05. |  |
| `tithe-gtm-execution-playbook.md` | 2026-05-28 | KEEP-REFERENCE | Go-to-market playbook; its status line still says launch "targeting late July 2026" (`:5`). Business record, not an engineering plan. |  |
| `tithe-investor-overview-CRITICAL-REVIEW-v2.md` | 2026-05-28 | KEEP-REFERENCE | Review of the investor overview, 2026-05-25. |  |
| `tithe-investor-overview-CRITICAL-REVIEW.md` | 2026-05-28 | KEEP-REFERENCE | First review of the investor overview, 2026-05-25. v2 exists beside it and does not mark this one superseded. |  |
| `tithe-investor-overview.md` | 2026-07-06 | KEEP-REFERENCE | Investor overview. |  |
| `ui-audit-checklist.md` | 2026-05-28 | UNSURE | "Screen-level quality gate" from 2026-05 (`:3`) with 34 unchecked rule boxes, written before DEC-024 to DEC-032. No live document links to it. Founder: retire it in favour of the DEC rows? |  |
| `ui-reference-analysis.md` | 2026-05-28 | KEEP-REFERENCE | Analysis of reference apps; research. |  |

## `docs/plans/`, `docs/superpowers/`, `docs/research/`

8 files.

| File | Last changed | Class | Why / superseded by | Items to merge (file:line → DECISIONS or PLAN) |
|---|---|---|---|---|
| `plans/TITHE_CALENDAR_PLAN.md` | 2026-08-13 | UNSURE | Adoption plan of 2026-08-02 built on the Structured research. It sits outside `.planning/plans/` (DEC-043) and STATUS.md does not mention it. Founder: is any tier of it still wanted (then PLAN, Parked), or is it research? |  |
| `research/2026-08-27-attention-class-positioning-brief.md` | 2026-09-09 | KEEP-REFERENCE | Positioning brief; research. |  |
| `research/2026-08-27-attention-class-research-memo.md` | 2026-09-09 | KEEP-REFERENCE | Evidence base for the brief (`:5`). |  |
| `research/STRUCTURED_RESEARCH.md` | 2026-08-05 | KEEP-REFERENCE | Research report on Structured, 2026-08-02. |  |
| `superpowers/design-docs/2026-05-27-margot-audit-report.md` | 2026-05-28 | KEEP-REFERENCE | Dated brand-alignment audit. |  |
| `superpowers/design-docs/2026-05-27-tithe-product-thesis.md` | 2026-05-28 | KEEP-REFERENCE | Product thesis from the 2026-05-27 office-hours session. |  |
| `superpowers/plans/2026-05-27-agent-system-implementation.md` | 2026-05-27 | ARCHIVE | Implemented the same day: `42ae89a0` (2026-05-27, "feat: implement three-tier agent system for Tithe iOS"). |  |
| `superpowers/specs/2026-05-27-agent-system-design.md` | 2026-05-27 | ARCHIVE | "Status: Draft" (`:4`); implemented by `42ae89a0`. The current roster is `.planning/AGENT-ROSTER.md`. |  |

## `.planning/redesign/` subfolders (grouped; contents not opened)

28 folders, 211 tracked files. Each holds the task reports, ledgers or captures of one plan or fix in the table above.

| Folder | Tracked files | Last changed | Class | Why / superseded by |
|---|---|---|---|---|
| `d-b2-schedule-terms/` | 3 | 2026-09-19 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `fd124-leftovers/` | 2 | 2026-09-20 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `fix-17-19-task-reports/` | 4 | 2026-09-13 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `kill-switch/` | 4 | 2026-09-19 | KEEP-REFERENCE | Capture evidence for the kill-switch conversion (money path). Not opened. |
| `p49-lapsed-line/` | 2 | 2026-09-19 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `part1-task-reports/` | 11 | 2026-09-07 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-fixplanA-task-reports/` | 23 | 2026-09-16 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan1-task-reports/` | 7 | 2026-09-08 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan1a-task-reports/` | 6 | 2026-09-08 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan1b-task-reports/` | 9 | 2026-09-09 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan2-task-reports/` | 16 | 2026-09-10 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan3-task-reports/` | 3 | 2026-09-12 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan4-task-reports/` | 1 | 2026-09-12 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan5-task-reports/` | 1 | 2026-09-13 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan6-task-reports/` | 5 | 2026-09-13 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan7-task-reports/` | 6 | 2026-09-14 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-plan8-task-reports/` | 6 | 2026-09-15 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-release-flag-task-reports/` | 5 | 2026-09-19 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-scheduled-blocks-task-reports/` | 8 | 2026-09-18 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-setup-flow-fixes-task-reports/` | 6 | 2026-09-18 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `part2-shield-way-out-task-reports/` | 6 | 2026-09-18 | ARCHIVE | Task reports and ledger of a closed plan; travels with its parent report above. Not opened. |
| `paywall-store-unreachable/` | 5 | 2026-09-20 | KEEP-REFERENCE | Captures and notes for a StoreKit failure state. Not opened. |
| `philanthropy-truth/` | 11 | 2026-09-20 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `release-day-wave/` | 7 | 2026-09-19 | KEEP-REFERENCE | Report, an OAuth-return investigation and link and paywall captures (Plaid, StoreKit). Not opened. |
| `release-flag-walk/` | 31 | 2026-09-20 | ARCHIVE | Captures and manifest of the Release-flag walk; the plan is closed (`STATUS.md:326`). `STATUS.md:395` cites `release-flag-walk/MANIFEST.md` by path. Not opened. |
| `signin-apple-only/` | 7 | 2026-09-19 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `signin-auth-states/` | 6 | 2026-09-19 | ARCHIVE | Notes and before/after captures for a landed fix; travels with the plan it belongs to. Not opened. |
| `walks-2026-09-13/` | 10 | 2026-09-13 | ARCHIVE | Captures for `part2-live-walks-2026-09-13.md`; travels with it. Not opened. |

## `.planning/proposals/` subfolders (grouped; contents not opened)

27 folders, 560 tracked files, almost all pictures. STATUS.md and the register cite these folders by path as the pictures the founder approved from (for example `SPEC-DELTA-REGISTER-2026-08-11.md:1133`), and the register is never archived, so they stay.

| Folder | Tracked files | `.md` | `.patch` | Last changed | Class | Why |
|---|---|---|---|---|---|---|
| `2026-09-10-fitness-debt-lifecycle-reports/` | 8 | 7 | 0 | 2026-09-10 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-10-link-accounts-live-bridge-reports/` | 3 | 3 | 0 | 2026-09-11 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-paywall-one-product/` | 5 | 1 | 0 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-paywall-open-decisions/` | 14 | 2 | 0 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-paywall-terms-links/` | 10 | 3 | 1 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-ux-audit-group-2/` | 12 | 1 | 0 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-ux-audit-group-3/` | 12 | 1 | 0 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-20-ux-audit-wave-1/` | 3 | 1 | 0 | 2026-09-20 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-21-home-gift-card-captures/` | 2 | 0 | 0 | 2026-09-21 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-21-ux-rulings/` | 4 | 2 | 0 | 2026-09-22 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-22-audit-client-fixes/` | 4 | 1 | 0 | 2026-09-22 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-22-u10-rebase/` | 3 | 1 | 0 | 2026-09-22 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-23-app-icon/` | 3 | 1 | 0 | 2026-09-23 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-23-community-placeholder/` | 7 | 1 | 0 | 2026-09-23 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-27-handoff-tokens/` | 18 | 1 | 0 | 2026-09-27 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-28-email-sign-in/` | 13 | 1 | 0 | 2026-09-28 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-28-step2-home-and-shell/` | 116 | 2 | 0 | 2026-09-29 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-29-h2-days-left/` | 4 | 0 | 0 | 2026-09-29 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-29-ios18-tab-shell/` | 9 | 1 | 0 | 2026-09-30 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-29-step2-visuals/` | 27 | 1 | 0 | 2026-09-29 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-30-apple-revoke/` | 2 | 0 | 0 | 2026-09-30 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-09-30-step3/` | 165 | 2 | 0 | 2026-10-01 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-10-01-philanthropy-coming-soon/` | 27 | 1 | 0 | 2026-10-02 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-10-01-u2-m4/` | 32 | 1 | 0 | 2026-10-01 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-10-01-u2m4-handoff/` | 32 | 2 | 0 | 2026-10-02 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-10-08-copy/` | 7 | 1 | 0 | 2026-10-09 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |
| `2026-10-09-opening/` | 18 | 1 | 0 | 2026-10-09 | KEEP-REFERENCE | Approval pictures and review notes for the plan of the same name. Not opened. |

## `.planning/research/2026-09-15-loved-products/ecosystem-pass-1/` (grouped; not opened)

| Folder | Tracked files | Last changed | Class | Why / superseded by |
|---|---|---|---|---|
| `ecosystem-pass-1/` | 16 | 2026-09-15 | KEEP-REFERENCE | Research pass over the ten app surfaces (scorecards, verifiers, report). Its findings fed fix plan A (`STATUS.md:373`). Not opened. |

## Grouped folders (one row each, not classified per file)

| Folder | Tracked files | Last changed | Class | Why / superseded by |
|---|---|---|---|---|
| `.planning/phases/` | 154 | 2026-07-07 | ARCHIVE | The retired GSD phase tracker (`STATE.md:5`). Not opened. It is kept reconciled "so `/gsd:progress` reads true" (`docs/CLAUDE-REFERENCE.md:29`), so that command is expected to read it at this path (not tested). |
| `.planning/archive/` | 52 | 2026-08-16 | ARCHIVE | Already archived. No move. Never cited (DEC-041). |
| `.planning/intelligence/` | 13 | 2026-09-09 | KEEP-REFERENCE | Intelligence briefs in the prior location (`docs/CLAUDE-REFERENCE.md:217`). Not opened. |
| `.planning/intelligence-briefs/` | 29 | 2026-07-16 | KEEP-REFERENCE | Older intelligence briefs, June and July. Not opened. |
| `tithe-intelligence-briefs/` | 15 | 2026-09-09 | KEEP-LIVE | The canonical location for briefs (`docs/CLAUDE-REFERENCE.md:217`). Not opened. |
| `.planning/risk/` | 13 | 2026-08-13 | KEEP-REFERENCE | The counsel pack and rail contingency memos. Counsel and money path. Not opened. |
| `.planning/audits/` | 69 | 2026-10-09 | KEEP-LIVE | Holds the live copy register CSV (DEC-021) and the September audits STATUS.md cites. Not opened. |
| `.planning/audit-intake/` | 81 | 2026-07-07 | UNSURE | `mockups-png/` (37 files) is superseded by DEC-026. The rest (`mockups/`, `design-assets/` and five spec and inventory files) was not opened. Founder: archive the whole intake, or only the mockups? |
| `.planning/brand/` | 18 | 2026-09-22 | KEEP-REFERENCE | App Store listing drafts and review notes (App Review material), essays, landing and social copy. Not opened. |
| `.planning/gtm/` | 4 | 2026-07-09 | KEEP-REFERENCE | Pricing scenarios, launch runbook, monetisation log, Dwolla options memo. Not opened. |
| `substack-drafts/` | 3 | 2026-09-09 | KEEP-REFERENCE | Essay drafts. Not opened. |
| `design_handoff_tithe_launch/` | 316 | 2026-09-28 | KEEP-LIVE | The binding design spec for launch (DEC-026). Keep. |

## Proposed archive move

This is a proposal only. Nothing below has been done.

1. Move every ARCHIVE file, and every MERGE-THEN-ARCHIVE file once its items are merged, to `.planning/archive/2026-10-10/`, keeping the subpath. For example `.planning/plans/2026-09-28-step2-home-and-shell.md` becomes `.planning/archive/2026-10-10/.planning/plans/2026-09-28-step2-home-and-shell.md`, and `docs/superpowers/specs/…` becomes `.planning/archive/2026-10-10/docs/superpowers/specs/…`.
2. Give each moved file this first line, with the superseder taken from its row above and the hash of the commit that makes the move:
   `> SUPERSEDED 2026-10-10 by <what>. Archived at <hash>. Do not act on this file.`
3. A plan's paired `.pdf` moves with its `.md`. The two superseded proposals move with their one `.patch` each. A `.planning/redesign/` subfolder classed ARCHIVE moves with its parent report.
4. MERGE-THEN-ARCHIVE files move only after their listed items are in `docs/DECISIONS.md` (through `/lock`, on the founder's confirmation) or `docs/PLAN.md`. Until then they stay where they are.
5. KEEP-LIVE, KEEP-REFERENCE and UNSURE files do not move. `.planning/archive/` itself does not move. The copy register CSV and the register are never candidates (DEC-021, DEC-017).
6. The move is one commit on its own branch, made by the founder's word, not by an agent's reading (DEC-044).

### Files whose move would break a path reference

Found by searching for each file name in `CLAUDE.md`, `TITHE.md`, `docs/CLAUDE-REFERENCE.md`, `docs/DECISIONS.md`, `docs/PLAN.md`, `docs/FRAME-MAP.md`, `.claude/`, `scripts/`, `.github/`, `Tithe/`, `TitheTests/`, `backend/` and `design_handoff_tithe_launch/`. References from code are comments or test notes, so a move breaks the pointer, not the build; that was not compiled or tested here. The untracked files new on this branch (`CLAUDE.md`, `.claude/commands/`, `.claude/skills/`, `.claude/agents/regression-guard.md`, `docs/COMPONENTS.md`, `docs/FRAME-MAP.md`) were searched as well and reference none of the files below. Six references are shown per file at most. The search matches the file name with its extension, so a reference that names a plan without `.md` is not caught, and references into the `.planning/redesign/` subfolders were not searched.

| ARCHIVE or MERGE-THEN-ARCHIVE file | Referenced from |
|---|---|
| `.planning/DECISIONS-2026-08-09-surface-lane.md` | Tithe/Design/TitheTabsTheme.swift, TitheTests/RedirectOrderTests.swift |
| `.planning/UI-2.1-DESIGN-DIRECTION.md` | docs/DECISIONS.md |
| `.planning/copy/inventory.md` | Tithe/Utilities/CopyBank.swift |
| `.planning/design/02-TOKENS-2026-09-02-superseded.md` | docs/CLAUDE-REFERENCE.md |
| `.planning/design/design-law-2026-08-superseded.md` | docs/CLAUDE-REFERENCE.md |
| `.planning/features/starting-schedule.md` | Tithe/Screens/Schedules/StartingScheduleFlowView.swift, Tithe/Utilities/CopyBank.swift |
| `.planning/plans/2026-09-10-redesign-branches.md` | TitheTests/BranchesPinTests.swift, TitheTests/NodePairIdentityPinTests.swift |
| `.planning/plans/2026-09-15-redesign-fix-plan-a.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-16-copy-test-cuts.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-16-health-disclosure-correction.md` | Tithe/Screens/Redesign/PermissionsScreen.swift, TitheTests/OnboardingFinalScreensPinTests.swift, scripts/ship-check-history.md |
| `.planning/plans/2026-09-17-setup-flow-truth-fixes.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-18-shield-way-out.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-20-pre-release-fixes.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-20-ux-audit-fix-wave-1.md` | scripts/ship-check-history.md |
| `.planning/plans/2026-09-21-home-gift-card.md` | TitheTests/HomeCopyPinTests.swift, TitheTests/RedesignHomeMappingTests.swift |
| `.planning/plans/2026-09-28-email-sign-in.md` | Tithe/Screens/Auth/EmailAuthSheet.swift, Tithe/Services/EmailAuthRegister.swift |
| `.planning/plans/2026-10-09-the-opening-01-05.md` | Tithe/Screens/Redesign/HowItWorksScreen.swift, Tithe/Screens/Redesign/ManifestoScreen.swift, TitheTests/OnboardingStatementBeatsPinTests.swift |
| `.planning/redesign/fix-round-report.md` | TitheTests/HoldControlAccessibilityTests.swift, TitheTests/TabBarDynamicTypePinTests.swift |
| `.planning/redesign/glyph-a11y-round-report.md` | TitheTests/NavChromeGeometryPinTests.swift |
| `.planning/redesign/integration-recon.md` | Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift |
| `.planning/redesign/part2-entry-notes.md` | Tithe/Screens/Home/HomeView.swift |
| `.planning/redesign/part2-fixplanA-report.md` | scripts/ship-check-history.md |
| `.planning/redesign/phase9a-report.md` | TitheTests/WorthyHabitsPinTests.swift |
| `.planning/redesign/phase9b-report.md` | Tithe/Screens/Redesign/HabitsScreens.swift, TitheTests/WorthyHabitsPinTests.swift |
| `.planning/redesign/polish-round-report.md` | Tithe/Components/Redesign/TitheHoldButton.swift |
| `.planning/redesign/port-c3-engines-report.md` | TitheTests/AuditResultStoreTests.swift |
| `.planning/specs/2026-08-29-core-loop-rebuild-design.md` | Tithe/Screens/CommitPathsView.swift, Tithe/Screens/CommitReviewView.swift, TitheTests/CoreLoopPhaseTests.swift |
| `AppStoreMetadata.md` | Tithe/Services/SubscriptionService.swift, design_handoff_tithe_launch/atlas/atlas-v2-text.md, design_handoff_tithe_launch/atlas/boards/tree-0-before-install-notes.html |

Also, by tool rather than by text link: `.planning/ROADMAP.md`, `.planning/STATE.md` and `.planning/phases/` are kept reconciled "so `/gsd:progress` reads true" (`docs/CLAUDE-REFERENCE.md:29`). Moving them is expected to break that command; this was not tested.

Referenced only from the live logs (`STATUS.md`, `.continue-here.md`, the register, `FOUNDER-OPEN-DECISIONS.md`, `FOUNDER-FEEDBACK.md`), which cite plans and reports by path as history: 37 more ARCHIVE files. Those logs are dated records and would keep pointing at the old path; the banner and the `2026-10-10/` subpath make the new location findable. The register in particular cites many plans by path and must not be edited to follow them.

---

## Appendix: second-pass reader notes, by batch

Compact notes as received from the 17 readers. Paths under `.planning/plans/` unless a folder is named. "FOD" is `.planning/FOUNDER-OPEN-DECISIONS.md`.

## Batch 12 (4/4 read in full, 3920 lines)
- 2026-10-01-u2-m4-gift.md: KEEP-REFERENCE confirmed (money path; landed merge 08e08fb9, addenda 51/53/54/56).
  Merge: money rules under delegation (U2 End now = .interrupted, no strike, nothing charged; goal met after iOS ended app counts) :5,:140,:64 -> DECISIONS (optional index, addenda 45/51). C-6 Home gift note "within 7 days" never enforced (:50,:1558; CopyBank.swift:1917-1918) -> PLAN.
  Open, hers: C-2, C-3, C-7 money-rule questions (:1553-1559); O-2 add SessionService/FitnessConsequenceService to MoneyPathDigestPinTests (:213); OccurrenceEvaluator proposal (:1514); device checks C-5, O-3, O-5; R-U2-1..4, R-M4-1 agent decisions unconfirmed (:279-285). Not verified: copy-register rows for P-150, P-151, P-165 not found.
- 2026-10-01-u2m4-handoff.md: ARCHIVE -> KEEP-REFERENCE. T6 gift sheet unbuilt with code (:1474-1595); R-H5 money-path ruling to confirm (:246).
  Merge -> PLAN: T6 deferred until Philanthropy on (Parked); R-H5 + C-10 (founder-gated); held strings P-175, P-180, P-181; device checks (:765-770); P-178/P-179 FINAL words but unbuilt.
  Open: C-9 (E7 "Apps stay shielded" when restore failed, :52); O-1 P-172 ships, no register row found; O-2 "one sentence per line" not in CLAUDE.md (:1640); O-3, O-4, O-6; R-E7-1/2, R-E8c-1/2, R-U2-5 unconfirmed.
- 2026-10-08-p184-p185-copy.md: ARCHIVE confirmed (merge 39f9e2dc, addendum 66). Note: G6 watch dimmed Begin at 40% vs 55% floor (DEC-028), carried for her (:28) -> PLAN one line.
- 2026-10-09-launch-fidelity-program.md: KEEP-LIVE confirmed. Not in PLAN: D-2 lapsed headline words; FD-95; D-5 counsel for 31; D-6 savingsEnabled live value not checked; D-7 splash; A4 probable crash "View my history"; A5 third paywall; B8 "unlock" at PermissionsScreen.swift:958 (DEC-046); Task 2.3 audit not run; Wave 1 proposal folder .planning/proposals/2026-10-09-entitlement/ does not exist in worktree (not staged as diff).

## Batch 11 (4/4, 2256 lines)
- 2026-09-28-step2-home-and-shell.md: ARCHIVE -> MERGE-THEN-ARCHIVE (soft). Landed merge 59a62eec, addendum 38.
  Merge: destination naming rule (account name on record; cause name; "your financial future"; never hard-code "Future"/"your savings") :77-79, register :892 -> DECISIONS. Durations read "1h 27m" never "1:27" :39,:141 -> DECISIONS. D2 SF Symbols light for launch, Lucide in first update :163 -> PLAN Parked. staged/home-gift-card superseded, not to land :27 -> PLAN Parked.
  Open: hard-coded destination strings remain (PathConcreteScreen.swift:59, LedgerView.swift:821, CopyBank.swift:487; liveness not verified).
- 2026-09-30-step3-picture-fixes.md: ARCHIVE confirmed. Note: two carried defects HomeView.swift:957-959 and SessionService.swift:348 (gated) with no later record (:33).
- 2026-09-30-step3-session-loop.md: ARCHIVE -> KEEP-REFERENCE. Only definition of money-path proposals M1-M9 (:275-285); register :910 refers by number.
  Merge -> PLAN Parked: M3 (Live Activity through earn back, first update), M7 (FD-140a settle survives a kill, first update), M5 (B8 Give instead, out of launch), Q7 S7 "Keep this shape?" dropped for launch (:79). PLAN open ruling: M9 kill during Every.org handoff writes no record (:285). DECISIONS optional: U7 no queue; "Your Tithe" capital T; "Lapsed" stays; E4 "Given, on your word." (:24-28).
  Note: DECISIONS open conflict 5 stale: she gave 2026-10-03 (register :910), also passed.
- 2026-10-01-philanthropy-coming-soon.md: ARCHIVE -> KEEP-REFERENCE (App Review 3.2.1(vi), consequence engine doors, turn-on checklist).
  Merge -> PLAN: O-4 App Review notes on Philanthropy coming soon while Every.org code in binary (:1105); C-6 listing/site may describe Philanthropy as available (:1097, route tithe-website). DECISIONS optional note on DEC-040: turn-on is one line + app update + App Review look (:389,:399).
  Open: O-6 silent refusal of scheduled start (:1107); O-8 Fitness is the only live path, confirm for submission (:1109).

## Batch 13 (13/13, 4294 lines)
- plans/2026-10-09-the-opening-01-05.md: ARCHIVE confirmed (merge 96409e75, addendum 70). Cited by path from ManifestoScreen.swift header + 2 other code files; has paired pdf.
- plans/_GAP-AUDIT-TEMPLATE.md: KEEP-LIVE confirmed. Note: cites prototype nodes (:50) and 02-TOKENS.md (:60), stale vs DEC-026.
- proposals/2026-09-10-link-accounts-live-bridge.md: ARCHIVE -> KEEP-REFERENCE (money path; own banner says rulings/design/carried items still stand :6-8; rebased file omits sequences, rationale, FD-12, FD-25).
  Merge: founder ruling "Go with option 1, savings-only at V1, cut it." (:17-23; FD-26/FD-27) -> DECISIONS. Brokerage flip is a founder decision (:261-266; LinkAccountsPolicy.swift:16 brokerageEnabled=false) -> PLAN Parked. config/launch.savingsEnabled flip at cutover (:267-270) founder action -> PLAN.
- proposals/2026-09-12-paywall-live-bridge.md: ARCHIVE -> KEEP-REFERENCE (close call; StoreKit handler mapping :45-49). FD-30 store-unreachable state row still open.
- proposals/2026-09-21-home-gift-card-copy.md: ARCHIVE confirmed. Note: copy register lists P-64a, P-66a final (csv:932,934) while code calls both unlanded (HomeScreen.swift:1348,1394).
- proposals/2026-09-23-community-coming-soon.md: ARCHIVE confirmed. Open: App Store link replaces site link in share text when it exists (:33; changes final P-72); App Review 2.1 placeholder risk (:21-23) -> PLAN submission items.
- redesign/2026-09-07-integration-design.md: KEEP-REFERENCE confirmed (only definition of C6 hardware QA, C7 flag removal). Merge -> PLAN: C7 deferred, Settings 6 nodes post-launch, C6 hardware walk never run; Schema V5 enable still off (HabitsService.swift:125).
- redesign/attribution-register.md, coverage-matrix.md, fix-round-re-review.md, fix-round-report.md, glyph-a11y-round-report.md, integration-part1-review.md: ARCHIVE confirmed (all six).
  Path caveats: tests cite fix-round-report.md (HoldControlAccessibilityTests.swift:26, TabBarDynamicTypePinTests.swift:26) and glyph-a11y-round-report.md (NavChromeGeometryPinTests.swift:103).
  Open/not seen closed: Schedule tab accessible name "Calendar" (WCAG 2.5.3; P-13 proposed, no ruling found) glyph-a11y :343-350; FD-13 charityPicker CTA; "Your Data" storage claims unverified (coverage-matrix :114; founder+counsel); sharedMoments Firestore rules not deployed (part1-review :481-486); Schema V5 enable.
  DECISIONS candidate: FD-18 VoiceOver dwell option 1 (fix-round-re-review :469-479; FOUNDER-OPEN-DECISIONS.md:197).

## Batch 14 (11/11, 3888 lines) — all under .planning/redesign/
- integration-recon.md: ARCHIVE confirmed. Cited by RedesignHomeMapping.swift:17. Merge -> PLAN Parked: Schema V5 landing is a founder-approval item (:449-450).
- must-fix-before-c7.md: KEEP-LIVE confirmed. STALE inside: items 7 and 9 (link + paywall live bridges) converted 2026-09-19 (register :764; commits 8957178d, 63e8232c); item 12 FD-34 superseded by FD-104. True open count 10, not 12: items 4 (revoked gate no redesign variant), 6 (on-device app pick), 8 (intake in shipped chrome, FD-28), 12, 13 (shield no hide affordance FD-35), 14 (fitness exit variants FD-36/FD-109), 15 (no in-app money terminal FD-37), 16 (conseqConfirm FD-38), 21 (wellbeing refresh race), 22 (lapsed money obligation reads outstanding; money path, no proposal filed). None in PLAN -> PLAN Parked + "C7 deferred past submission" (:10-11). File needs dated correction for 7, 9, 12.
- nav-geometry-round-report.md: ARCHIVE confirmed.
- p48-shield-line-report.md: ARCHIVE confirmed.
- part2-copy-cuts-report.md: ARCHIVE -> MERGE-THEN-ARCHIVE. Task 4 deferred (:6-7); three findings "in nobody's queue" (:93-108).
  Merge -> PLAN: copy-test rows 25, 26 (duplicate "reclaimed all time" tile, ClarityScreen.swift:805); row 30 Clarity insight line needs ruling, no P-number (:102); D-2/D-4 no pin fails when a Copy literal has no register row (:209,:211) = enforcement gap under DEC-021; Clarity one-option controls (:401-406).
  Open: P-29..P-33, P-35, P-36, P-23, P-24 still PROPOSED; FD-86.
- part2-entry-notes.md: ARCHIVE confirmed. Cited by HomeView.swift:239.
- part2-fixplanA-report.md: ARCHIVE confirmed (close call). Cited by scripts/ship-check-history.md:2021. Merge -> PLAN: repeat identical refusal silent; .lifecycleInProgress silent refusal needs P-item (:157-161,:184-186; session engine, founder-gated); A14 one line device QA for OS shield (:408-411). Open: FD-83, FD-84, P-28, P-25, FD-73, FD-80 PROPOSED.
- part2-live-walks-2026-09-13.md: ARCHIVE confirmed. Open not seen closed: W6 commitReview "SHIELDED 0 apps" (:87-90).
- part2-plan1-founder-questions.md: KEEP-REFERENCE confirmed. STILL OPEN with no FD row -> DECISIONS OPEN / PLAN: Q5 fork node has no back path (:123-140); Q6 gateScreenTime "Not now" is a no-op (:142-164); Q8 revoked gate (must-fix 4); Q9 empty platform pick (:206-225).
- part2-plan1-report.md: ARCHIVE confirmed. Cited by must-fix-before-c7.md:7-8. Merge -> PLAN: audit save timing divergence (force-quit on .noted saves nothing) "founder item" (:49-58).
- part2-plan1a-report.md: ARCHIVE confirmed. Cited by must-fix-before-c7.md:80. Merge: unruled founder decision "should cleared-in-picker clear the saved selection?" (:270-275; register :703-706; stale shield set) -> DECISIONS OPEN; four picker sites without includeEntireCategory (:280-291) -> PLAN.

## Batch 06 (9/9, 3668 lines) — .planning/plans/
- 2026-08-29-failure-states-and-funnel-plan.md: UNSURE -> ARCHIVE. All 8 tasks landed 2026-08-29 (cd2e062e, 62fc2935, 0fb7aab1, 99d38a9d, e59c0c6f, 3e99bd5c, 9b9bb483, floor 1ce30746), ancestors of HEAD. Risk note: holds privacy rationale (Firebase Analytics rejected since policy promises no analytics, :14-16). Open: webhook relink prompt UI (:58-59).
- 2026-08-31-audit-deltas.md: ARCHIVE confirmed, reason corrected: Task 3 reverted at merge 32ec537a (CopyBank.swift:2290 "Continue session"); register :484 stale. Merge optional -> DECISIONS: "strike task 4 entirely, i do want the habits feature included." (:107-108). Open: R-V2-2 counsel notice now "Verified" ships (ObPendingScreen.swift:164) not verified cleared.
- 2026-08-31-onboarding-redesign-plan.md: ARCHIVE confirmed.
- 2026-09-02-redesign-phase0.md: ARCHIVE confirmed.
- 2026-09-07-redesign-integration-part1.md: ARCHIVE confirmed. Open: Schema V5 enable (:17) -> PLAN Parked. (Says Firestore community rules deployed by founder 2026-09-22, STATUS.md:144 — contradicts batch 13 "not deployed"; STATUS :144 is the later record.)
- 2026-09-08-redesign-appselection-two-state.md: ARCHIVE confirmed. Open: on-device pick; FD-21 follow-up picker sites (AuditDetailView.swift:220, SessionSetupView.swift:82, SetupFlowView.swift:112,258, ScheduleEditorView.swift:15, RedesignSetupFlow.swift:41).
- 2026-09-08-redesign-integration-part2-plan1-coldstart-onboarding.md: ARCHIVE confirmed.
- 2026-09-09-redesign-permissions-node-completion.md: ARCHIVE confirmed. Open: G14 permissions copy contradiction / FD-10 (counsel-adjacent) still under Open.
- 2026-09-10-redesign-branches.md: ARCHIVE confirmed. Cited by BranchesPinTests, NodePairIdentityPinTests. Open in FOUNDER-OPEN-DECISIONS.md:20-26, in neither DECISIONS nor PLAN: FD-10, FD-12 (linkConsent CTA, counsel), FD-13 (charityPicker CTA), FD-24 (which five causes), FD-25 (linkComplete commitment act, counsel + money path); FD-27 Investments reopened 2026-09-17.

## Batch 07 (6/6, 2508 lines) — .planning/plans/, all ARCHIVE confirmed
- 2026-09-12-redesign-convergence.md, 2026-09-12-redesign-home.md, 2026-09-12-redesign-session-loop.md (word row as "landed and superseded": hard-stop review packet never recorded as ruled, STATUS.md:406), 2026-09-13-redesign-fixes-17-19.md, 2026-09-13-redesign-obligation.md, 2026-09-13-redesign-other-tabs.md.
- Merge -> PLAN Parked: FD-6 Give instead deferred, B8 out of launch (register :910).
- Still open, in neither PLAN nor DECISIONS (FOUNDER-OPEN-DECISIONS.md rows): FD-30 store-unreachable paywall (:41); FD-35 "stay focused returns home" staged 782ec43e held for her word (register :808); FD-37, FD-38 (+FD-73); FD-39..FD-42 (:52-55); FD-43 (:50); FD-45..FD-52 (:56-63; 50-52 probably moot under DEC-037); must-fix 21, 22; FD-104 deferred past launch (register :755); copy still proposed: P-1, P-2, P-5..P-13, "Sat–Sun"; G15 homeActiveBound waits on Schema V5.
- Housekeeping: FD-28..FD-53 filed under "Resolved" heading though FD-34..53 are OPEN (FOUNDER-OPEN-DECISIONS.md:28-35).

## Batch 15 (16/16, 3880 lines) — .planning/redesign/ reports
- CHANGES ARCHIVE -> KEEP-REFERENCE: part2-plan2-report.md (Plaid link bridge parity record, ruling B4 counsel-adjacent :216-223); part2-plan3-report.md (StoreKit bridge gate check :120-125; weaker case); part2-release-flag-report.md (Release flag flip e5e2b66 + founder verbatim conversion grants :27-38 + deploy state). Their *-task-reports/ folders follow the parent.
- ARCHIVE confirmed (13): part2-plan1b-report, part2-plan4-report, part2-plan4-review-packet, part2-plan5-report (caution), part2-plan5-review-packet (caution: session-loop packet never recorded as ruled; ask founder if overtaken), part2-plan6-report (borderline), part2-plan7-report (FOD:57 points at this file as only home of P-13 text: copy P-13 into register/FOD or repoint before archiving), part2-plan8-report, part2-scheduled-blocks-report (borderline), part2-setup-flow-fixes-report, part2-shield-way-out-report, phase10-report, phase9a-report (cited by WorthyHabitsPinTests.swift).
- Open, money path / consequence, not in PLAN: FD-6 give routing (unapplied); must-fix 22; whether WitnessRule.swift joins digest pin and "Confirm on my word" placement (FOD:152); FD-56 two founder questions (shield hold: End now from a hold carries money consequence? Live Activity?) (plan8 :322-330); FD-12, FD-25.
- Open founder decisions, no closing record found: D-B3, D-B4, D-S4 (should essential apps Messages/Phone be shieldable; hardware defect F-26) (FOD:140,148); FD-120 (13 findings); FD-13, FD-24, FD-28, FD-30, FD-37..42, FD-45..53, FD-55, FD-74, FD-78, FD-79; copy awaiting her word: P-5..P-8, P-13, P-14, P-15 (P-14/15 landed in code 2026-09-15 without her word, FOD:79).
- Live shipped defect: PatternsEngine.mostReliableWeekday nondeterministic on a tie (Tithe/Services/PatternsEngine.swift:104-111; plan7 :450-458) -> PLAN.
- DECISIONS candidates (founder rulings in FOD/register, not indexed): FD-119 "a scheduled block IS a session"; REDESIGN_ENABLED on in Release (B-reduced).
- Standing rule to keep live: never run suite with CODE_SIGNING_ALLOWED=NO (phase9a :230-237).
- Corrections: Firestore functions deployed by founder 2026-09-22 (DEPLOYED.md:168-174); savingsEnabled = true set by founder, verified live (STATUS.md:144) — answers fidelity D-6 "not-yet-checked" partly.

## Batch 16 (14/14 + port-c1, port-c2; 4348 + 465 lines)
- CHANGE: redesign/port-c3-engines-report.md ARCHIVE -> KEEP-REFERENCE (money-adjacent port record; cited by AuditResultStoreTests.swift).
- CHANGE: todos/pending/2026-05-25-comprehensive-ui-ux-audit-and-improvement.md UNSURE -> ARCHIVE (passes 2-5 recorded: bd1e020b, features/ui-ux-audit-polish.md:71; pass 1 unproven but overtaken by redesign). STATE.md:153-156 still lists it pending.
- ARCHIVE confirmed: redesign/phase9b-report.md (cited by HabitsScreens.swift, WorthyHabitsPinTests), polish-round-report.md (cited by TitheHoldButton.swift), progress.md (caution: only ledger of phases 0-8), registration-round-report.md, whole-branch-review.md; specs/2026-08-13-clarity-intention-and-record-design.md, 2026-08-13-set-the-terms-design.md, 2026-08-29-core-loop-rebuild-design.md (cited by CommitPathsView, CommitReviewView, CoreLoopPhaseTests), 2026-08-31-onboarding-redesign-design.md, 2026-08-31-tabs-surfaces-redesign-design.md (close call; §6 only prose of shared-moment trust & safety), 2026-08-31-worthy-habits-design.md (audit row cites STATUS.md:361 wrongly; use part2-plan8-report / FOD:81); templates/DISCOVERY.md.
- KEEP-REFERENCE confirmed: redesign/port-c1-habits-report.md, port-c2-community-report.md. Reconcile: DEPLOYED.md:177-180 records firestore:rules deploy 2026-09-22 vs STATUS.md:396,407 "community rules not deployed".
- QUESTION FOR FOUNDER (recorded nowhere reliable, never built): "The stake is re-affirmed every time. Founder ruling." (specs/2026-08-13-set-the-terms-design.md:48-50; flagged unverified .continue-here.md:859-861). Does it stand for FD-104?
- DECISIONS candidates (in register/FOD, not indexed): FD-18 assistive confirm immediate (exception to DEC-031 900ms) FOD:197; K.1 Clarity is self-knowledge layer not a mirror (register :564); K.4 export honesty + custom habit text never renders to anyone but author, 60-char cap (register :567); K.10 gate invariant = visual-system fidelity, native behaviour outranks literal CSS (register :573); FD-5 ten-minute hold max (register :655-656); CL-3 commitUnlock three-gate exit chain and CL-5 the dial with time-left framing (only in core-loop spec :42-53 + code); K.8/K.9 Community trust & safety (when Community leaves M0); CL-10 photography via ImagerySlot.
- Open, not in PLAN: FD-1 Lapsed vs Unresolved; commitReview AX5 scrim decision (polish-round :238-248); setData storage claims "1 FALSE, 3 PARTLY TRUE; counsel flags" (.planning/redesign-setdata-claims-check.md) copy correction not verified; M-10 six files over 800 lines; Clarity deferred table incl. audit expansion gated on compliance (clarity spec :249-256).

## Batch 01 (2/2, 1131 lines) — the two live logs
- .planning/FOUNDER-OPEN-DECISIONS.md (FOD): KEEP-LIVE confirmed. STALE since 2026-09-21 (last FD-142); misfiled (FD-34..53 OPEN under "Resolved"; FD-1..9 in Open table but resolved :206-213). ~100 rows with something open not in PLAN/DECISIONS. Must not be archived.
  Top open (money path / App Review / truth first), FOD line refs: FD-6 give-instead routing (:16); FD-139(b) first-break fix held (:168); FD-140 (a) settle survives a kill SAFE TO CONVERT, (b) first break words only (:169); FD-35 can't reach Home while session runs (:46; staged 782ec43e not landed); FD-128 (a) Confirm on my word on Philanthropy after day 7, (b) four defects in Philanthropy hand-off, (d) Review Notes send reviewer to paths binary can't serve (:157); FD-127(3) tithe://donation-complete no nonce, not staged (:156); FD-129 (c) "within 7 days" on gift with no deadline, (d),(e),(g),(h) (:158); FD-130 residual sign-out during session / second Apple Account sheds obligation (:159); FD-138 U-13 hold label P-62 + obligation never claimed stays outstanding forever (:167); FD-123 WitnessRule digest pin + Confirm on my word on lapsed screen (:152); FD-122 Plaid tier, PNC/Navy Federal (:151); FD-27 link screen offers "Investments" though ruled out (:38); D-B3/D-B4/D-S4 (:148); FD-121 (b)-(e) 59-second window strips new session shields with money attached (:150); FD-120 13 findings (:149); FD-108/134 Watch/calendar/scheduled starts begin Fitness sessions unasked (:163); FD-131 (b)-(d) App Review notes DRAFT not sent, two hard stops a reviewer can hit (:160); FD-142 (b),(c) manifest over-declares Fitness, age questionnaire, export compliance (:171); FD-60; FD-56; FD-36; FD-109; FD-37; FD-38; FD-73; FD-39..42; FD-70 Manage subscription/Privacy/Terms/Version rows on Profile root = App Review requirement (:90); FD-71 eight conversion pushes (:91); FD-25+FD-76; FD-12; FD-24; FD-53; P-23; FD-115 (a),(c),(d),(e); FD-104; FD-89 rewrite audit questions (:133); FD-85/88 P-29..P-33, P-35, P-36.
  ~59 more rows open (list in agent report). Closed later though FOD reads open: FD-141, FD-131(a), FD-142(a), FD-137, FD-138 U-12, FD-130(b) opt 1, FD-98 icon, FD-86, FD-30 (by FD-135), FD-122(b).
  DECISIONS candidates in FOD not indexed: FD-22 fitness debt 2/7/14 (:195), FD-23 single-unit fitness (:194), FD-26 witness-model link (:37), FD-119 (:147), FD-111 six Home rulings (:128), FD-18 (:197), FD-21 includeEntireCategory (:203), P-48/P-44 shield lines.
- .planning/.continue-here.md (CH): KEEP-LIVE confirmed. Front matter stale (:2-8); newest notes appended at bottom out of order (:915-917); :143 down is history.
  Open not in PLAN: "Fitness exit charged $10" report unresolved (two explanations; walk step S25) + paths step re-asks path and commits on one tap + Home offers no Start while transfer pending = money-path rulings for her (:17,:19); splash ruled addendum 24 hold >=1s with subtle movement, not landed (:23); App Store Connect specifics: two subscription groups vs one, US only at launch, subs lack Review screenshot, version record 1.0 vs build 2.0, Support/Marketing URL, keywords "productivity/focus/timer" her call (:15); iOS 17 runtime word owed (:15); when integration lands on main (:828-829); worktrees removable on her word (:12,:37).
  Standing rules only here, not in DECISIONS: full gated-file list (:89), never take a project file written by the xcodeproj gem (:96), flag-site count rule (:97), no #if in PaywallScreen.swift (:98), subagent brief rules (:99).
- Seven named plans: failure-states landed (see batch 06). shield-logo: landed commit 41e682ac (UNSURE -> ARCHIVE candidate; not seen on hardware). token-migration 09-18: paused after A1, phases B-D look superseded by handoff tokens + new PLAN item (founder to confirm). clarity-chip-and-presence-caption: NOT landed; FD-53, P-23 open. fd124-leftovers: Tasks 2,3,4 landed (30e48d7, 3a5759d6, 4d3c6dcc); Task 1 P-51 "Four questions" NOT landed; FD-124(h) "invests" open. ux-rulings-staged: 782ec43e "stay focused returns home" built, staged, NOT landed, held for her word. trial-notice (G1, register :234): no landing record, no TrialNotice type in code; do not ARCHIVE.

## Batch 05 (16/16, 5214 lines)
- features/settlement.md: KEEP-REFERENCE confirmed. Merge -> DECISIONS: "Locked decisions (Ireland)": collection stance B, no notification, no auto-charge, no nagging; only-fulfill, no self-forgiveness, NO dismiss button (:21-29). (not verified vs witness model). Its copy uses "ledger".
- features/starting-schedule.md: ARCHIVE -> MERGE-THEN-ARCHIVE. Merge -> PLAN Parked: founder scope decision "Both phases committed" incl. Phase 2 DeviceActivityReport mirror, never built (:45-47).
- features/ui-ux-audit-polish.md: ARCHIVE confirmed.
- fork-prompts/01-backend-cloud-functions.md: ARCHIVE confirmed (106211ef). fork-prompts/02-copy-cleanup-c3-c4.md: ARCHIVE confirmed (cc3e1597, fb7513b1).
- fork-prompts/03-cmo-strategy-chat.md: UNSURE -> ARCHIVE (indirect use record 8bae48a9; GTM output lives outside repo).
- plans/2026-08-07-gate-and-ci.md: ARCHIVE confirmed. Open: P0-5 backend deploy drift has no automated check (PRE-SHIP-CHECKLIST.md:14-16) -> PLAN.
- plans/2026-08-12-design-implementation.md: KEEP-LIVE confirmed for ONE line: house verification standard at :27-28 (gate lock, lane-private TITHE_DD, mutation verification, floor rules, simulator discipline). Additions in 2026-08-13-audit-persistence.md:454-468 and 2026-08-13-clarity-intention-and-record.md:19-29. REHOME all three together (docs file), then this plan can ARCHIVE. Internal inconsistency at :27 about tithe-shipcheck DerivedData.
- plans/2026-08-13-audit-persistence.md: ARCHIVE confirmed (merge 810d0707) once standard additions rehomed.
- plans/2026-08-13-cap-doc-drift.md: ARCHIVE confirmed. Open -> PLAN founder items: counsel re-disclosure of the $200 cap (#56); counsel files still say $10-$100 (COUNSEL-ESCALATION-2026-08-02.md:45, -08-07.md:74, COUNSEL-PACK/05:39,96).
- plans/2026-08-13-clarity-intention-and-record.md: ARCHIVE confirmed, partial landing: Task 7 capture card reverted 4758caf1 ("hold the card until the capture screen exists"); reconciler never wired; IntentionStore/ScheduledOccurrenceStore dormant -> PLAN Parked (Clarity capture screen #61) + stale-code list.
- plans/2026-08-13-session-setup-terms.md: ARCHIVE confirmed (correct row: "Tasks 1 and 2 shipped" only on unmerged set-terms branch). Open -> PLAN: sub-floor legacy stakes e.g. $5 (#55) (:669).
- plans/2026-08-13-set-terms-slice-1-consent.md: ARCHIVE confirmed; same unverified "stake re-affirmed" ruling question.
- plans/2026-08-13-trial-notice.md: KEEP-REFERENCE, NOT LANDED. G1 ruling unexecuted (register :234-240): -> PLAN with question "is G1 still wanted under redesigned Home and two-paywall model?" Old one-shot upsell still in code (HomeView.swift:2227-2234).
- plans/2026-08-13-typed-edit-idempotence.md: ARCHIVE confirmed. plans/2026-08-29-core-loop-rebuild-plan.md: ARCHIVE confirmed.

## Batch 10 (11/11, 3720 lines) — .planning/plans/
- 2026-09-20-pre-release-fixes.md: ARCHIVE -> KEEP-REFERENCE (14-item founder proposal list, 12 money-path/backend :1494-1560; rules deploy runbook :1396-1404; cited by ship-check-history.md:2384). Hunt #8, #14, #25, #26 recorded only here + audits/2026-09-20-silent-failure-hunt.md. P-items still needing numbers: Community unreadable headline, unregistered-block notice, StoreKit member message (:1555-1560).
- 2026-09-20-ux-audit-fix-wave-1.md: ARCHIVE confirmed. 2026-09-21-home-gift-card.md: ARCHIVE confirmed (cited by HomeCopyPinTests, RedesignHomeMappingTests). 2026-09-21-voiceover-fix-wave.md: ARCHIVE confirmed. 2026-09-23-app-icon-build-30.md, 2026-09-23-community-placeholder.md, 2026-09-27-handoff-tokens.md: ARCHIVE confirmed. 2026-09-28-email-sign-in.md: ARCHIVE confirmed (cited by EmailAuthSheet.swift, EmailAuthRegister.swift; not verified: Firestore profile write on create, sheet on device, real-project sign-in).
- 2026-09-21-ux-rulings-staged.md: UNSURE -> MERGE-THEN-ARCHIVE. R2 landed; R1/FD-35 superseded by step 3 S5 swipe-down (RedesignShieldFlow.swift:19-25) and E1 bypass fixed (HomeView.swift:505-509); R3 "audit after sign-up" investigated, recommended against, never ruled -> PLAN Parked (or founder drop). FOD:46 FD-35 row needs dated correction.
- 2026-09-22-audit-client-fixes-staged.md: KEEP-REFERENCE confirmed, do not archive. A3 (SessionService.beginSetup guard during earn-back lock) STILL HELD, patch exists only on branch staged/audit-client-fixes (ea5acd9c) -> PLAN held money-path item. Also: Home offers "Start reclaiming" during earn-back lock (founder decision).
- 2026-09-27-design-handoff-launch-plan.md: KEEP-LIVE confirmed. Steps: 1 tokens landed; 2 Home+shell landed (Profile tab still SettingsView); 3 session loop landed; 4 onboarding PARTLY (01-05, 09, email; 10-39 older grammar); 5 Schedule+Clarity NOT landed; 6 Settings NOT; 7 system surfaces NOT. NOT covered by fidelity program or PLAN: all of step 5 items (D1 add/edit/day tap, D2, D3, D4 dead Try again, L1 sums, K1, K6p, K9 :297-306); step 7 G0 splash hold, G5 "Not now" does nothing, X1/X2/X3/X6 wording, X7 notifications say "focus session" (:328-337), R6, R7; counsel copy: T12 dialog claims Tithe can debit (:313), G6 "membership suspended overstates" (:329); FD-89 "Other apps". -> PLAN.
- Open: G9 hold controls activate at once under VoiceOver (no 900ms dwell) "named open founder decision" (voiceover plan :24) — conflicts with batch 16 saying FD-18 ruled option 1; reconcile (FOD:197 says ruled).

## Batch 02 (2/2, 1631 lines)
- .planning/STATUS.md: KEEP-LIVE confirmed. :355-486 stale and unmarked. 40 open items not in PLAN; highest: revocation proof walk + App Review note line (:5,:17,:21); phone checks (:17,:62); held strings P-175/180/181; ENG-3 leftovers + 4 unconverted proposals (register :1088); P2-2/P2-3 witness (register :1097); money rulings C-2, C-3, C-7 (:70); Fitness exit produced $10 Future record on her phone, cause not separated (:116,:118); staged A3 + R1; held FD-140(a), FD-139(b), FD-6 (:138); ASC faults incl. a "12-Month Commitment" plan switched on, version record 1.0 vs build 2.0 (:114); a separate LAUNCH BOARD page is the live tracker (:130) — PLAN doesn't mention it; email sign-in unverified (:94); iOS 17 runtime unrun (:84); nothing pushed (:3,:5); witnessLaunchDate not bumped (:396,:410); 27 unchecked PRE-SHIP-CHECKLIST items; ~/Tithe 48 backend files missing "the founder decides" (:160).
- .planning/SPEC-DELTA-REGISTER-2026-08-11.md: KEEP-LIVE confirmed, never archive. Integrity: :452 heading clobbered ("ug 30 audit deltas"); addendum 54 twice.
  Corrections to DECISIONS: open conflict 4 (tab names) IS ruled: A6 Home and Settings (register :17,:33). Open conflict 5: last date was 2026-10-03 (register :910), also passed.
  Standing rulings not indexed (top): A4 reclaimed time = actual shielded elapsed incl. partial (:15); H "Tithe never initiates a transfer, never transmits funds, never holds funds, never instructs a financial institution" (:362-383); I.2 "Verified" must ship with one-line counsel notice (:499-508) — Verified shipped, notice not recorded; addendum 36/37 destination naming "account name on record… Never hard-code 'Future' or 'your savings'" (:892,:894) — TENSION with DEC-011 (founder question); durations "1h 27m"; addendum 45 "Lapsed" stays on ledger rows, "Your Tithe" capital T (:910); addendum 48 refusal line must not say "due" (:917-921); addendum 24 splash >=1s with subtle movement, unlanded (:814); addendum 2/11/12 Future ships at launch, savingsEnabled kill switch honoured (:764,:788,:790); addendum 5/8 witness calendar-day match one day grace (:770,:776); addendum 23 app icon #A8C8E6 on #2A1D1D (:812); digest pin membership (:762,:788,:1092); D16 10-minute heads-up; D19 calendar sessions start at event time; F2 slider is the amount control.
- EMBARGO QUESTION: 2026-08-31 TestFlight embargo "standing", lifted for one build (30) only (register :810,:812); builds 32, 33 uploaded with no embargo words. Founder: lifted for good, or each build needs its own words? No DEC row.

## Batch 09 (7/7, 3431 lines) — .planning/plans/
- 2026-09-19-redesign-flag-release.md: ARCHIVE -> MERGE-THEN-ARCHIVE (one line). Merge -> PLAN open rulings: D-R4 starting-schedule row label can read "Mornings" over an afternoon block (:602; register :782; RedesignScheduleRowMapping.swift:28).
- 2026-09-19-schedule-terms-d-b2.md: ARCHIVE confirmed (f93db7a, 5960ede). 2026-09-19-shield-line-p48.md: ARCHIVE confirmed (48d2a89; FOD:150 cites nonexistent commit cbf7584). 2026-09-19-signin-apple-only.md: ARCHIVE confirmed (4093eaf; premise reversed by DEC-035; its pin still forbids TextField in SignInScreen.swift, OnboardingFinalScreensPinTests.swift:90-97).
- 2026-09-20-clarity-chip-and-presence-caption.md: UNSURE -> MERGE-THEN-ARCHIVE. Merge -> PLAN open rulings: "FD-53: confirm close?" (chips already removed 2026-09-16, commit 7766dbc; register-only edit :375-384). PLAN Parked: P-23 option A "reclaiming this week" or B "practicing this week" — needed only when Community feed returns (:217-226).
- 2026-09-20-fd124-leftovers.md: UNSURE -> MERGE-THEN-ARCHIVE. Tasks 2,3,4 landed. Merge -> PLAN open rulings: P-51 audit intro "Four questions" -> option A "Three questions about where your attention already goes." or B (:684-709; code AuditIntroScreen.swift:69; fidelity row B4); FD-124(h) Future card "invests": keep or P-52/53/54 (:741-754; OnboardingContentBlocks.swift:40). Parked: Decision 4 launch-config log (:756-764).
- 2026-09-20-fitness-start-and-health.md: ARCHIVE -> MERGE-THEN-ARCHIVE (one line). Merge -> PLAN (money/engine gate): Decision 3: scheduled Fitness block, Watch start, calendar auto-start begin a session with no verified Health read; a Fitness debt "can only lapse, never settle" (:873-894,:63); recommendation convert after submission as staged proposal.

## Batch 08 (9/9, 3230 lines) — .planning/plans/
- 2026-09-14-redesign-worthy-habits.md, 2026-09-15-redesign-fix-plan-a.md, 2026-09-16-copy-test-cuts.md (optional merge -> PLAN Parked: Task 4 rewrites deferred), 2026-09-17-setup-flow-truth-fixes.md, 2026-09-18-shield-way-out.md (travels with scheduled-blocks plan): ARCHIVE confirmed.
- 2026-09-16-health-disclosure-correction.md: ARCHIVE -> KEEP-REFERENCE (founder-ruled legal-adjacent overclaim fix; cited by PermissionsScreen.swift:100, OnboardingFinalScreensPinTests.swift:184). Open: P-37 shipping but still "proposed" (one character) FOD:182.
- 2026-09-17-shield-logo.md: UNSURE -> ARCHIVE (landed 41e682ac; cited by ShieldCopyTests.swift:357). Stale: QA-FINDINGS-BUILD29.md:130-134 F-14 and FOD:116 still say broken.
- 2026-09-18-scheduled-blocks-are-sessions.md: ARCHIVE -> KEEP-REFERENCE (or MERGE-THEN-ARCHIVE after locking). Merge -> DECISIONS: FD-119 "a scheduled block is a session" + early exit on "standing terms" (founder verbatim :5,:350). Open: D-B3, D-B4, D-B5; FD-121(c) 59-second window can strip a NEW session's shields with money attached (FOD:150) — put in front of founder.
- 2026-09-18-token-migration.md: UNSURE stays, narrowed. Paused after A1 (register :751). A2..C4 cannot run: contradicted by DEC-049/054/055/027/001/057/048. Question: "Do you withdraw the 2026-09-18 token plan so it can be archived, with the new token plan inheriting its sweep scripts and A1 leftovers?" IMPORTANT for new token plan: A1 left pins enforcing overturned values (bone #F1F1EB, ladder 0.66/0.58/0.76) at TitheTests/RedesignTokenPinTests.swift:631-662; A1 semantic names live at TitheDesignSystem.swift:518-521,551-570 — PLAN item 5 "nothing migrated" understates. Sweep tooling reusable (scripts/capture-sweep.sh). DECISIONS: 09-18 ruling "bone = #F1F1EB, drop ivory, ground #1E1515, bodyLarge 20pt" should appear as superseded entry (DEC-049/054 Supersedes cells don't list it).
- Cross: leftovers routed to "plan 9" (Settings), which is cut for launch (register :754): G21 Settings "Worthy habits" row, fix plan A residuals, FD-86, setup-flow chevron — no owner.

## Batch 17 (11/11, 3387 lines) — root + docs/
- AppStoreMetadata.md: ARCHIVE -> KEEP-REFERENCE (counsel pack cites it by line as canonical: COUNSEL-PACK/03:4,41…; LISTING.md:5,242; SubscriptionService.swift:80). Only home of SKU tithe-ios-v1 (:13), age rating 17+ (:24), encryption table (:166-175), 4.10 / 3.2.1(viii) responses (:255-261).
- BRAND_STRATEGY.md: UNSURE stays. Palette/ground/UI type/destinations contradicted by DEC-049/001/054/011. Question: "Do the serif wordmark, the lamb mark and the 'financial wellness' positioning (:5) still stand (lock them, then archive), or is the whole brief retired?"
- CONTEXT.md: UNSURE stays (MERGE-THEN-ARCHIVE after answer). 16 rules contradicted by ACTIVE rows. 20 unindexed voice/never-do rules (Margot north star :16-22; "The app notices. It does not coach." :28; no feature lists :38; ownership/declaration language :41-42; quiet-conviction headers :43; "Redirect" in system language, "Bail-out" never :62; no loading spinners :198; no coach marks :200; no nav chrome in onboarding :202; haptics table :216-223; all strings in CopyBank :255-259 …). Question: "Which of the 20 still bind (those get /lock rows)?" Cited by PaywallView.swift:12. "This is the hour it profits you." still ships (PermissionsScreen.swift) -> DEC-051 site.
- Tithe_CMO_Handoff_2026-04-12.md: UNSURE -> ARCHIVE. Note first: only home of App Store Connect Apple ID 6760127743 (:147; not verified).
- docs/APP_OVERVIEW.md: UNSURE -> KEEP-REFERENCE with stale banner (2/3 of spot-checked claims stale: Dwolla rail, 168 files vs 340, Apple-only auth, DashboardView, no charity picker). Seven audit rows (stale-sources :387-393) archive codebase maps citing it as successor — lean on TITHE.md instead. Question: refresh it (PLAN item) or mark stale in place?
- docs/Tithe Privacy Policy.md: UNSURE -> ARCHIVE (superseded by live backend/public/privacy/index.html, effective 2026-07-24; draft names Dwolla + personal gmail). Note beside plaid questionnaire (part of Plaid production pack d7a5e6d1).
- docs/plans/TITHE_CALENDAR_PLAN.md: UNSURE -> MERGE-THEN-ARCHIVE. Merge -> PLAN: FD-58 reminders default false approved 2026-09-15 but NotificationService.swift:111 still registers true (verify, plan); A1 remainder: ScheduleService.swift:124-125 still writes dead App Group keys (stale code); Parked or drop (her call): A3 deferred-block notice, A5 one-off dated sessions, A6 intentions inbox, C2 cycle-aware planning.
- docs/superpowers/plans/2026-05-27-agent-system-implementation.md, docs/superpowers/specs/2026-05-27-agent-system-design.md: ARCHIVE confirmed. Tooling gaps: voice linter has no emoji pattern, no DEC-008/046 words, still flags bold vs DEC-024; hooks are absolute paths into ~/Tithe.
- docs/ui-audit-checklist.md: UNSURE -> ARCHIVE (contradicted/covered by DEC rows; a11y items not indexed: selected traits, hints, hidden decoratives :64-70 — optional question).
- testflight-beta-invite.md: UNSURE stays. Question: "Was a beta invite ever sent from this text; keep as a starting point? If no to both, ARCHIVE."

## Batch 04 (23/23, 6471 lines)
- CHANGES: .planning/TITHE-UI-STANDARDS.md UNSURE -> ARCHIVE (agent-synthesized, contradicted by DEC-055/054/001/048/032/033/027/025; audit D-16 recommended archive, no ruling found). .planning/design/02-TOKENS-2026-09-02-superseded.md ARCHIVE -> KEEP-REFERENCE (144 code comment lines in 45 Swift files cite its §numbers; CLAUDE-REFERENCE.md:57,74).
- SLICE-OPERATING-MODEL-2026-08-31.md: MERGE-THEN-ARCHIVE confirmed. Merge -> DECISIONS (founder ruling :3-15): copy and photos are iteration layers that never block a visual gate (:17-23); Screen Interrogation per screen before task review closes (:28-43); missing screens protocol, "Never guess at novel design authorship" (:45-56); confirmed bugs fixed in the slice, never deferred (:58-63); standing clause every plan carries it (:13-15); shared scaffolds over bespoke layouts (:24-26); WIRING-FLAG format (:41-43).
- STATE.md: ARCHIVE confirmed, caveat GSD commands (CLAUDE-REFERENCE.md:28-29,167,187) read/write it. Merge -> PLAN founder item: email/password MFA policy gap (:87) now that DEC-035 ships email sign-in.
- TABS-SURFACES-RECON-2026-08-31.md: ARCHIVE confirmed (J.1-J.4 in register :553-556). Note: achStatusColor still green/red LedgerView.swift:879-887; J.4 real JSON export post-submission not in PLAN.
- TITHE-UI-SPEC-2026-08-11.md: UNSURE stays (founder's). Visual + flow sections contradicted; 20+ standing behaviour rules unindexed (several money path: never say money "reached" Future before Plaid verifies :595-606,:1036-1039; HealthKit law: Fitness tithe never arms when Health unobservable :268-273; Home state precedence :852-865; partial session counts as reclaimed :123-124; carried never drawn as red debt :569-575; only remaining gap carries :998-1012; at most one insight :754-783; Gate 0 :197-200; onboarding law no stake before onboarding completes :395-402). Question: "Does this spec stay in force as the product-behaviour spec beneath the handoff and DECISIONS, with §20 Visual System, §19.6 and vocabulary marked superseded, or is it retired once the standing rules are lifted into DECISIONS?"
- UI-2.1-DESIGN-DIRECTION.md: ARCHIVE confirmed. UI-2.1-STAGING.md: ARCHIVE confirmed (evidence for tab names: July lock said Settings -> Profile :153; later spec + register A6 say Settings).
- WEBSITE-BUILD-SPEC.md, WEBSITE-HANDOFF.md: KEEP-LIVE confirmed. Route to tithe-website: site uses SAVINGS/FITNESS/GIVING vs DEC-011; "Step away early" in /join copy (HANDOFF :129) vs DEC-051; open founder site decisions (HANDOFF :137-142): Community wording, Worthy Habits public name, three unsourced stats ($71B, 23MIN, 730DAYS) source or cut, stale CTA headline -> PLAN founder items. IMAGE-SLOT-MAP.md safe to archive once Webflow asset download confirmed; SITE-DESIGN-DIRECTION Duna half executed in BUILD-SPEC.
- app-store-listing-draft.md: KEEP-REFERENCE confirmed.
- codebase/ARCHITECTURE, CONCERNS, CONVENTIONS, INTEGRATIONS, STACK, STRUCTURE, TESTING: ARCHIVE confirmed (7).
- copy/inventory.md: ARCHIVE confirmed (cited by CopyBank.swift:6,625).
- design/02-TOKENS.md: UNSURE stays, narrowed. Nearly every value contradicted by DEC-049/054/055/027/057/001/033; 20 non-value rules unindexed (three token layers; colour never the only indicator; "Futura is metadata, not personality"; NeueHaasDisplay-Mediu intentional; tabular digits; 44x44 tappable; no global y tokens; one Primary per decision surface; "End early should not become Critical by default" :698-702; decision integrity: hierarchy may not manipulate a Member toward Tithe's preferred outcome :741-754; migration: extend only TitheDesignSystem.swift :83,:936-981 — CONFLICTS with approved new TitheTokens.swift file). Question: "Is 02-TOKENS.md rewritten to the October values, or retired with its non-value rules lifted into DECISIONS?"
- design/2026-09-17-fd-111-home-flow-brief.md: ARCHIVE confirmed. design/design-law-2026-08-superseded.md: ARCHIVE confirmed (cited CLAUDE-REFERENCE.md:74; FitnessConfigCopyTests.swift:123 quotes it).
- design/design-law.md: UNSURE, leaning KEEP-LIVE; do not archive. Only contradiction: Dynamic Type requirement (:512,:530-532) vs DEC-033 100% cap. Own precedence clause :613 "Design Law governs the principle and the most recent canonical implementation specification governs the execution" (answers open conflict 6 partly). 20 standing rules unindexed. Question: "Does Design Law stay the governing principle document (per its :613), and is its Dynamic Type requirement amended to match the 100% cap?"
- Cross: FD-116 (bone #F1F1EB, drop ivory, ground #1E1515, bodyLarge 20) overtaken by DEC-049/054 on 3 of 4 points; DECISIONS doesn't record ivory/bodyLarge reversals as superseding FD-116. Audit D-16 (retire four older design authorities) no ruling.

## Batch 03 (23/23, 3917 lines) — .planning/ top level
- CHANGES: COMMUNITY-SPEC-2026-07-23.md UNSURE -> KEEP-REFERENCE (ratified founder record; question stays as OPEN: does it govern Community after launch?). COMPREHENSIVE-ROADMAP-CHECKLIST.md UNSURE -> MERGE-THEN-ARCHIVE (45 boxes reconciled: 12 done, 24 superseded/dropped, 6 still open, 3 cannot tell). DECISIONS-2026-08-09-surface-lane.md MERGE-THEN-ARCHIVE -> KEEP-REFERENCE (code cites it: TitheTabsTheme.swift, RedirectOrderTests, CopyBank.swift:36,422, PRE-SHIP-CHECKLIST.md:91).
- Checklist still open, not in PLAN: hardware walk on a device (:45,:204-205); App Store screenshots (:218); GCal two-way sync V1.1 deferral (:67). Cannot tell: symbol asset (:60), Q22 Plaid security note counsel sign-off (:61), GCal Limited Use clause live (:201).
- ROADMAP-AUG-1.md: MERGE-THEN-ARCHIVE confirmed. Still open: ToS final + hosted (:60), screenshot set (:64), full device pass (:76). ROADMAP.md (GSD): ARCHIVE, 23 boxes none real; not actually reconciled (:6,:329); question: is /gsd:progress still used?
- DECISIONS-2026-07-07.md: KEEP-REFERENCE confirmed. Standing, not indexed -> DECISIONS: #2 App Store rating prompt kept (:23); #13 method "Change" is a gated wizard (:93); #22 fitness goal ranges steps 8,000-30,000, minutes 30-180 (:155); #24 Plaid Transactions on, KYC and ACH debit authorization stripped (:177); #26 shield during an errand: member-assisted exemption (:201; build state not verified); #30 kill switch FAILS CLOSED, "a money path must require deliberate enablement"; do not claim "offered only to US residents" until territories restricted (:240,:260); #1 schema migrations founder-gated (:20). PLAN Parked: #19 Community aggregate module "DO NOT DROP" (:134). CONFLICT for founder: #15 destination is savings OR brokerage, never savings-only (:98-106) vs FD-27 savings-only at V1 (FOD:38).
- DECISIONS-2026-08-09-surface-lane: standing, not indexed: R1 (:8; example wording "nothing owed" collides with DEC-046), R2 (:17), R7 member-set monthly standards (:68; built on legacy Settings only), R9 dynamic imagery slots (:126; not in redesign screens), R11 no hamburger/drawer (:118). R5 Home CTA "Take Your Tithe" (CopyBank.swift:445; live use not verified). R10a/b superseded by D1 (register :892). R8 superseded by DEC-049.
- COMMUNITY-SPEC: -> DECISIONS: §6 additions 1,2,3,6,7,8 (:144-153): no in-app share-to-circle; circle sees now and next never before; session outcomes visible only to the member; presence is a state never a metric; any session may be practiced invisibly; departures are silent. §4 Killed list (:118-126): letters to the editor, friends-as-feed, 36-hour presence trail, share-to-circle, contact-list sync. Operational: do not announce Season One schedule until remaining four essays banked (:27-28).
- ENGINEERING-METHOD.md: KEEP-LIVE. -> DECISIONS: rule-gated types hard-stop even under blanket grants: schema migrations, money path, production deploys, App Store copy holds (:49) (extends DEC-042).
- FOUNDER-FEEDBACK.md: KEEP-LIVE. -> DECISIONS: "United States only at launch" (:92); full-screen gate stays up until Screen Time access restored (:94,:44); named money-path file list (:99-105) wider than DEC-042.
- HABITS-FEATURE-HANDOFF.md: KEEP-REFERENCE. -> DECISIONS: Habits stays (:8-9); constraints attested only, no streaks/urgency/nagging, counts never fold into verified numbers (:99-102); custom habit text never renders to anyone but its author (:141-146).
- KEEP-LIVE confirmed: AGENT-ROSTER.md (stale: lists Dwolla checklist, omits tithe-website/imagery), PRE-SHIP-CHECKLIST.md (needs dated corrections: "Both color schemes render" :70-89 vs DEC-001; R10a tile check :91-103; "Webflow is canonical" :130; garbled imagery item :136-158). KEEP-REFERENCE confirmed: AUDIT-CLOSEOUT-FOUNDER-ACTIONS.md (open: "Choose where your money redirects when focus breaks." still at Screen9B_LinkAccounts.swift:134), COMMUNITY-V1-CONTENT-DRAFT.md, COUNSEL-HANDOFF.md.
- ARCHIVE confirmed: COUNSEL-ESCALATION-2026-08-02.md (never sent), DESIGN-COVERAGE-MATRIX-2026-08-31.md, DESIGN-DEVIATIONS-FOR-DESIGNER.md, FOCUS-HOME-IMPL-SPEC.md, PRIVACY-POLICY-DRAFT-CLAUSES.md (COUNSEL-HANDOFF.md:62,82 point at it), SCREEN-FLOW-MAP-2026-08-26.md (money-path carry-forward: replacement link screen must keep .error handling, :315; not verified on redesign link screens).
- UNSURE stays: IMAGE-SLOT-MAP.md and SITE-DESIGN-DIRECTION.md (tithe-website to confirm superseded by WEBSITE-BUILD-SPEC), SEASON-ONE-LETTERS-9-12-DRAFT.md (only copy of four unpublished essays; approve, park or drop; dayAnchor choice :72-79).
- First-pass row corrections: R6 already indexed via DEC-054; R5 not changed by addendum 20 (that was exit fork "Take My Tithe", ShieldPhaseScreens.swift:181); R10a/b ruled superseded (register :892).

