# Decisions for the founder — copy, brand and documentation audit, 2026-09-14

One entry per class-C conflict (conflicts.md) and per proposed member-facing string (copy-register.md, status `proposed`). Each entry: the question, the options, a recommendation. Nothing here has been applied; the code and the documents are unchanged. Citations are `file:line` at HEAD `6d39ab9`; `$DROP` is the design drop under `scratchpad/design-drop-2026-09-02b/design_handoff_tithe_app`.

Reading order: §1 is the product and brand law (fourteen rulings, D-1 to D-15 less the withdrawn D-8; each changes what a member reads or what the law says); §2 is the proposed strings (twenty-seven register rows across P-1 to P-15 plus two un-numbered fallbacks and one FD-28 sub-item, all already in code behind the flag or staged in plan 8; none is ruled); §3 is housekeeping rulings that unblock documentation fixes (D-16 to D-20).

D-8 (regenerate `habHold.png`) is withdrawn: the reference already shows the FD-5 line (conflicts.md CONF-20).

---

## §1 Rulings on copy and brand law

**D-1 · Quiz 1 gate (FD-54; CONF-1).** The prototype says "Choose any." with a one-chip gate; the shipped quiz requires 2 to 4 and the recommendation engine draws only from chosen categories, so one category gives a one-category proposal. Options: (a) one chip, as the copy says; (b) keep 2 to 4 and change the copy (a rewrite); (c) one chip, engine tops up from the unchosen categories. Recommend (a): the copy is final and plan 8's ruling H3 already follows it; register FD-54.

**D-2 · Schedule source label (P-13; CONF-5).** The live board renders "Calendar" where the node reads "Google Calendar" (`RedesignScheduleMapping.swift:175` vs `ScheduleScreen.swift:394`); the shipped data names no provider. Options: (a) "Calendar"; (b) name the provider when known ("Google Calendar"), else "Calendar"; (c) no source label. Recommend (a): the node's literal was a fixture value, and the app only ever syncs one provider.

**D-3 · Session setup rails (FD-34; CONF-8).** The router-only node draws "$10" to "$500"; the ruled cap is $200 (`TitheAmountPolicy.cap`). Options: (a) rails read the policy ($10 to $200) when the node is wired; (b) raise the cap (a money ruling). Recommend (a). Also stamp `06-session-loop.md §sessionSetup` superseded by the markup (it describes a terms design the prototype does not draw).

**D-4 · Clarity scope and lens chips (FD-53; CONF-6).** A September member on the flag reads an "AUGUST" chip beside an all-time figure and an inert "Sessions" lens (`ClarityScreen.swift:615-619`, live at `RedesignClarityTab.swift:151-152`). Options: (a) make the chips real (a Month scope drives the figure; the standard track's parameters already exist); (b) replace the literals with the live month and hide the lens; (c) drop both chips. Recommend (b) now, (a) as a later plan.

**D-5 · Link consent CTA (FD-12; CONF-7, counsel-adjacent).** The redesign renders "Link financial account" (`LinkConsentScreen.swift:348`); the counsel-locked string is "Link savings or brokerage account" (`CopyBank.swift:1824`). FD-27 hides brokerage at V1. Options: (a) frame string; (b) counsel string; (c) "Link savings account" (new, needs counsel). Recommend (a) with a counsel note, since the counsel string names a destination the app now hides; whichever wins, both pins must carry the same string.

**D-6 · Habits pill heights (CONF-18).** `WORTHY_HABITS.md:140` says primary 56 / secondary 48; `09-worthy-habits.md:23-27` says 58 / 44; the Habits markup draws 58 / 48; the code draws 58. Options: (a) 58 / 48 (the markup); (b) 58 / 44 (the reconciliation). Recommend (a); stamp both documents.

**D-7 · Proposal headline count (P-14; CONF-19).** The prototype fixes "Five habits, proposed."; the spec says the count follows the pace. Options: (a) approve "Four habits, proposed." and "Six habits, proposed."; (b) keep "Five habits, proposed." for every pace. Recommend (a): the pace row promises 4 / 5 / 6 habits one screen earlier.

**D-9 · Em dashes in editorial bodies (CONF-22).** Six em dashes in the shipped Community pieces (`Tithe/Resources/community-seed.json`); three reach the redesign feed card via the excerpt rule, all six reach the shipped reader. The law bans em dashes in UI copy. Options: (a) exempt long-form editorial bodies (FOUNDER-FEEDBACK already allows em dashes "only in long-form essays"); (b) re-punctuate the CMO set in `COMMUNITY-V1-CONTENT-DRAFT.md` and re-propagate to both JSONs. Recommend (a), recorded in `design-law.md` so audits stop raising it; the excerpt line on the card is arguably UI copy, so (a) could carry a rider: excerpts stop before an em dash.

**D-10 · design-law's own "window" examples (CONF-23).** `design-law.md:31` ("Set a window for what you want to keep.") and `:43` ("…to protect your window.") use the word the same file retires at `:7`; neither string exists in the prototype or the code. Options: (a) replace both with the prototype's strings, dated; (b) leave as historical examples with a note. Recommend (a).

**D-11 · Schedule tab accessible name (CONF-26).** The prototype's `aria-label` is "Calendar" around a visible "Schedule" (`Tithe Tabs.dc.html:788`; mirrored at `TitheTabBar.swift:148`), a WCAG 2.5.3 failure. Options: (a) rule the accessible name "Schedule" in the source and mirror it; (b) keep. Recommend (a); a designer source edit plus one Swift line.

**D-12 · Negated banned words (CONF-27).** "No reminders. No encouragement. No streaks." (`PermissionsScreen.swift:781`, prototype-final) and "Nothing is lost." (three screens) use banned-list words to negate them. Options: (a) allow negated mentions (record the rule in `design-law.md`; the audit's banned-word check gains the exemption); (b) rewrite four prototype-final strings. Recommend (a); `feedback.md:204` already calls the streaks line "sanctioned brand negation", but that file is working notes, not law (D-14).

**D-13 · Shipped Fitness-exit hint (CONF-28).** `FitnessExitDecisionView.swift:529` reads "Ends the session. Nothing is owed — your apps unlock now." to VoiceOver: an em dash and "owed", on a view that may survive C7 (FD-36 has no redesign draw). Options: (a) fold into FD-36's draw; (b) a one-line fix now, e.g. "Ends the session. Your apps unlock now." (new copy, yours to word). Recommend (b), since the view is live today.

**D-14 · Which drop documents are law (CONF-37).** `README.md:13` and `WORTHY_HABITS.md:4` call `feedback.md` binding law; `feedback.md:3` calls itself working notes. Options: (a) `design-law.md` + `07-DECISIONS.md` are law, `feedback.md` is history; (b) promote the rulings in `feedback.md` you want kept (e.g. `:204`) into `07-DECISIONS.md`. Recommend (a) with (b) for the streaks line if D-12 is (a).

**D-15 · Builds 25 and 26 (CONF-38).** STATUS.md says nothing has run on hardware since build 14; the QA findings for builds 25 and 26 say "founder-walked". Only you know. Options: (a) STATUS is right, correct the two findings files; (b) the findings are right, correct STATUS's gate 3 wording.

---

## §2 Proposed member-facing strings (register status `proposed`)

Each string is already in code behind the flag (or staged in plan 8 where noted). Approve verbatim, edit, or reject; a rejection reverts to the node's literal.

**P-1 · Review headline hour words** (`RedesignSessionLoopMapping.swift:55-57`; node draws only "Two hours. Reclaim them."). Proposed: "One hour", "Three hours", "Four hours", "Five hours", "Six hours", "Seven hours", "Eight hours", "Nine hours", "Ten hours", "Eleven hours", "Twelve hours" before ". Reclaim them."; non-whole durations fall back to the clock form. Recommend approve.

**P-2 · Shield session name from the clock** (`RedesignSessionLoopMapping.swift:48-51`; the markup's "Evening" is a literal). Proposed: "Morning", "Afternoon", "Evening", "Night" when the session did not come from a labelled schedule block. Recommend approve.

**P-3 · One-day form of the carry window** (`RedesignSessionLoopMapping.swift:43`). Proposed: "%d day remaining" beside the node's "%d days remaining". Recommend approve.

**P-4 · Future confirmation headline** (`RedesignSessionLoopMapping.swift:224`, FD-38). Node: "$25 to American Red Cross." Proposed for a Future exit: "$25 to <linked account>." with the path name as fallback ("$25 to Future."). Recommend approve.

**P-5 · Carried-days eyebrow** (`RedesignObligationMapping.swift:138-144`; node literal "Carried 10 days"). Proposed: "Carried N days" and the singular "Carried 1 day" (plan 6 report §8). Recommend approve.

**P-6 · Ledger status "Outstanding"** (`RedesignObligationMapping.swift:65`). A money record inside its window, unclaimed; the node's rows draw only Pending / Verified / Settled / On your word / Lapsed. Proposed: "Outstanding" (the shipped ledger's word). Recommend approve.

**P-7 · Fitness ledger words** (`RedesignObligationMapping.swift:60-62`). Proposed: "Settled" (also a completed cause donation), "Completed", "Carried". Recommend approve; "Carried" and "Settled" are the design's own vocabulary.

**P-8 · Ledger note** (`RedesignObligationMapping.swift:78-83`; node literal "Opened 2 hours ago"). Proposed: "Opened N hours ago" under 24 hours, else the short date "Aug 18". Recommend approve.

**Plan 6 fallbacks, un-numbered** (`RedesignObligationMapping.swift:71`, `:115`). "Closed" as the ledger word for a record that is not an obligation; "Checking" as the fulfill From-row fallback when the source account has no name (the shipped `putInstruction` naming). Recommend approve "Closed"; for "Checking" recommend the neutral "Linked account" instead, since a savings source would read wrong (new copy, yours to word).

**P-9 · Insight second line** (`RedesignClarityMapping.swift:121`). When the patterns engine gives one line, the sub-line is omitted rather than invented (Do-NOT #8); if a count exists, the prototype's "N of M …" pattern. Recommend approve the omission; the count form needs a live source before it is written.

**P-10 · Agenda day label** (`RedesignScheduleMapping.swift:210`). Proposed: full weekday name and day number, "Wednesday 12". Recommend approve.

**P-11 · Habits card count** (`ClarityScreen.swift:639` fixture "2 of 5 today"; generalised at `RedesignClarityMapping.swift:152`). Proposed grammar: "<marked> of <total> today". Recommend approve.

**P-12 · Audit card stamp** (`RedesignClarityMapping.swift:146`). Proposed: "Taken 12 July" from the audit's own completion date, day then month name. Recommend approve; the no-audit wording is FD-49 (a separate draw).

**P-13 · Schedule source label** "Calendar" — see D-2.

**P-14 · Proposal headline variants** "Four habits, proposed." / "Six habits, proposed." (plan 8, not yet in code) — see D-7.

**P-15 · Habit tenure** (plan 8, not yet in code). Proposed: absent at zero days, "1 day" at one, "n days" above (the node draws "12 days"). Recommend approve.

**FD-28 sub-item · Weekends coverage label** (`RedesignScheduleRowMapping.swift:99`). Proposed: "Sat–Sun" beside the frame's "Mon–Fri" and "Daily". Recommend approve (en dash, matching the frame's own).

**Shipped alert carried under the flag** (`RedesignPaywallFlow.swift:52-53`, FD-30): the system alert titled "something interrupted" with "OK" is the shipped `Screen13_Paywall.swift:126` alert reused; the prototype draws no error state. Options: keep the alert; draw an inline state (a designer draw). Recommend keep until FD-30 is drawn.

---

## §3 Housekeeping rulings that unblock document corrections

**D-16 · Retire or stamp the four older design authorities (CONF-36).** `TITHE-UI-SPEC-2026-08-11.md`, `SPEC-DELTA-REGISTER-2026-08-11.md` (its rulings stand), `CONTEXT.md`, `TITHE-UI-STANDARDS.md` each still claim to be the source of truth. Recommend one dated supersession line in each pointing at `design-law.md` + register §M; archive `TITHE-UI-STANDARDS.md` and `UI-2.1-*`.

**D-17 · Register tidy pass (CONF-13).** Move FD-34 to FD-53 above the Resolved heading, de-duplicate FD-1 to FD-9, add FD-54 to FD-56 (STATUS already cites FD-56). A docs-only commit; needs your nod because the register is founder-facing.

**D-18 · TITHE.md correction block (CONF-16, CONF-17, CONF-31, CONF-35).** Seven re-pointed citations, the Wellbeing paragraph rewritten to the shipped formula and the 2 / 7 / 14 lifecycle, the savings paragraph replaced, the NMI sentence labelled unsourced, a dated Redesign section, the stamp bumped. Exact text in document-inventory.md. Recommend approve as a docs-only commit; TITHE.md is canonical, so it should not be edited without your word.

**D-19 · Archive list (document-inventory.md).** Twenty-four `.planning/` root documents and the drop's `_export/`, `_export2/`, frozen viewers, `.bak` files and probe scripts are proposed for `archive/` (each with its reason). Recommend approve in one pass; nothing in the list is cited by STATUS.md as living except `DWOLLA-PRODUCTION-CHECKLIST.md` and `COMPREHENSIVE-ROADMAP-CHECKLIST.md`, whose pointers move with them.

**D-20 · One document, one authority.** The audit's purpose was that copy and brand decisions stop being made one at a time inside engineering plans. The mechanism that would do that: every new member-facing string lands in the register (`copy-register.csv`, kept in this folder and regenerated by the script in method.md) with a P-number before it reaches a live surface, and the plan template's "Copy is FINAL" constraint cites the register rather than the prototype line. Recommend adopting that as a standing rule in CLAUDE.md, dated.
