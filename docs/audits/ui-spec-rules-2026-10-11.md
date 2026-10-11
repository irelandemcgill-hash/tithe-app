# UI spec rules: extraction and reconciliation, 2026-10-11

Founder ruling DEC-108, steps 1, 2 and 4 of 6. This file extracts every behavioural rule from
`.planning/TITHE-UI-SPEC-2026-08-11.md` and reconciles each one against the decisions in force.
It transfers nothing into `docs/DECISIONS.md`, moves nothing and approves nothing. It is an
audit, not an authority (DEC-094). No file other than this one was created or changed.

As of branch `mods/setup` at `f98b7ae4`, 2026-10-11. The branch head moved from `45f89d84`
while this audit was being written: two commits from another session added an Implementation
state table to `docs/DECISIONS.md`, edited the status notes of 22 rows and rewrote parts of
`docs/PLAN.md`. The Decision cell of every row those commits changed was compared and is the
same; no file under `Tithe/` or `backend/` changed, so the code line numbers hold.

## 1. Scope, method, counts

### Scope

- In: every statement of what the product does or must not do: navigation, gates and their
  order, interactions, states and their precedence, edge cases, what a number means, what is
  shown or hidden and when, permissions, recovery, notifications, companion surfaces, data.
- Out: pure visual values (hex, sizes, spacing). They appear once per section, as one row
  "Visual values, superseded as a set".
- Example strings in the spec are treated as copy. A string is final only through the copy
  register (DEC-021), so none is lifted here and none is invented.
- Rules: only rows of `docs/DECISIONS.md` whose Status starts with ACTIVE. PENDING, OPEN and
  SUPERSEDED rows are not rules; where one is relevant it is named as such.

### What was read

| File | Lines | How |
|---|---|---|
| `.planning/TITHE-UI-SPEC-2026-08-11.md` | 1,526 | End to end, in six consecutive chunks (1-240, 240-489, 490-739, 740-999, 1000-1269, 1264-1526). Not by pattern. |
| `docs/DECISIONS.md` | 293 (108 decision rows) | Every decision row in full (read at 181 lines, before the head moved). The diff to the current head was then read; the new Implementation state table was sampled, not read in full. |
| `docs/PLAN.md` | 100 | In full at 93 lines; the diff to the current head was then read. |
| `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` (REG) | 1,145 | In full. |
| `.planning/FOUNDER-OPEN-DECISIONS.md` (FOD) | 214 | By pattern search, plus about 70 lines read (1-47, 121, 138, 147 and 195-213 in full; 125 in part). Not end to end. |
| `.planning/design/design-law.md` (LAW) | 613 | In full. |
| `design_handoff_tithe_launch/Playbook.md` (PB), `Design Rules.md` (DR), `README.md` (RM), `Findings.md` (FND), `CLAUDE.md.handoff`, `START HERE.md` | 82, 56, 127, 98, 33, 14 | In full. |
| `docs/FRAME-MAP.md`, `docs/handoffs/2026-10-11.md`, `CLAUDE.md` | 197, 48, 72 | In full. |
| Code under `Tithe/`, `TitheWidgets/`, `backend/` | 16 files | Only the lines cited. Nothing was built or run. |

### How to read the tables

- **Spec line(s)** are lines of `.planning/TITHE-UI-SPEC-2026-08-11.md`. The first reference in
  each cell carries the file name; the rest are the same file.
- **Class** is exactly one of four.
  - ALREADY APPROVED: an ACTIVE row states the rule in its own words. The row is named.
  - SUPERSEDED: an ACTIVE row replaces the rule. The row is named.
  - CONFLICTING: an ACTIVE row says otherwise in part, or two readings are possible. The
    conflict is stated.
  - NEVER EXPLICITLY APPROVED: no ACTIVE row states the rule. The cell then says which of
    four things is true, and more than one can be:
    - "By reference": the rule is restated in words in the design law (kept as "the
      principle document" by DEC-089) or in the handoff's Playbook, Design Rules or README
      ("the binding design spec" under DEC-026). That is not a row. Whether it counts is
      card U-01.
    - "On record elsewhere, not in the log": the register or the founder decisions file
      records a founder ruling on the point. It is cited by file and line and is still listed
      here as never approved in the log. Several of these later rulings differ from the spec.
    - "Handoff frame only": the handoff has a frame for the surface, named in its inventory,
      but its words do not state the rule. No frame was opened for this audit.
    - "No record found (grep)": none of these.
- **Founder-gated** is yes for any rule that touches money, settlement, consequences,
  shielding, permissions or recovery (DEC-042, DEC-082). Nothing in this file approves an
  implementation.
- **Code claims** cite `file:line` (DEC-041). "Verified" means the line was opened, or shown by
  a search, in this session. "Not checked" means it was not.
- Abbreviations: REG, FOD, LAW, PB, DR, RM, FND are the files named in the table above.
  `REG:794` is line 794 of the register.

### Counts

| Class | Rules | Of which founder-gated |
|---|---|---|
| ALREADY APPROVED | 73 | 15 |
| SUPERSEDED | 27 | 1 |
| CONFLICTING | 15 | 6 |
| NEVER EXPLICITLY APPROVED | 103 | 56 |
| **Total** | **218** | **78** |

The 103 rules never explicitly approved break down as:

| Standing outside the log | Rules |
|---|---|
| Restated by reference (design law or handoff) and also on record in REG or FOD | 24 |
| Restated by reference only | 24 |
| On record in REG or FOD, not restated by reference | 32 |
| A handoff frame only | 11 |
| No record found | 12 |

Cards: 25. They cover 116 rules (every never-approved rule and 13 of the 15 conflicting ones).
The other 2 conflicting rules are settled by the ACTIVE row and need no card (section 3).

### Six things found on the way

1. **The handoff folder carries a digest of this spec.** `design_handoff_tithe_launch/Design Rules.md`
   opens "binding design rules (from UI Flow & Product Design Specification, build 28, Aug
   2026)" (DR:1). Retiring the spec does not retire that file, and DEC-026 binds the folder.
   Card U-01.
2. **Later founder rulings have overtaken parts of the spec without reaching the log.** The
   clearest are Fitness (the 2 / 7 / 14 lifecycle, FOD:195), the Future attestation window
   (REG:770, REG:776), schedules on standing terms (REG:768) and Home near a scheduled block
   (REG:732-735). Cards U-02, U-05, U-12, U-19.
3. **Two ACTIVE rows pull against the spec.** DEC-092 gives the Screen Time gate a real exit,
   where the spec, her 30 September answer and today's code keep it up until access returns
   (U-07). DEC-081 sets the Health guard for three Fitness start routes to convert only after
   submission, where the spec calls the guard a law (U-04).
4. **Four safety rules have no row of their own.** The Home order of states, Gate 0, the
   onboarding law and the Watch rule. The code implements each, with the gaps noted in the
   cards (U-06, U-08, U-09).
5. **One number disagrees.** The spec's calories floor is 350; the code runs 100, under a
   comment that says the founder may veto it (`Tithe/Services/OnboardingStore.swift:55-59`,
   verified). DEC-090 rules steps and minutes only. Card U-13.
6. **Two names collide.** "The three questions" is the spec's test for any surface (lines
   1487-1507) and also DEC-022's test for copy. "Store unavailable" is the spec's Gate 0 (the
   local database) and also DEC-087's strings (the App Store). The spec also breaks its own
   hard rule: its examples at lines 712 to 715 use the middle dot.

## 2. Rules by spec section

### Header (lines 1 to 10)

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-001 | The spec is the design source of truth and wins over shipped copy, prior comments and earlier rulings. | `TITHE-UI-SPEC-2026-08-11.md:4-7` | SUPERSEDED | DEC-108 (retired as an authority; its Supersedes cell names this line), DEC-094. | no |
| S-002 | Tithe is iPhone-first, with Apple Watch, widget, Live Activity and Screen Time shield companions. | `TITHE-UI-SPEC-2026-08-11.md:9-10` | NEVER EXPLICITLY APPROVED | No row states the platform scope. By reference: RM:4 and RM:34 (the package specifies the Live Activity, widgets, shield card and watch among its system surfaces). Card U-21. | no |

### 1. What Tithe Is

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-003 | Attention has inherent value that screens normally extract; Tithe lets a member redirect that value somewhere they chose in advance. | `TITHE-UI-SPEC-2026-08-11.md:17-18` | ALREADY APPROVED | DEC-063 (attention is the asset; hierarchy attention, time, value), DEC-103 (the mechanism line). Brand positioning, kept by DEC-089. | no |
| S-004 | The three are Future (finances), Fitness (physical goals) and Philanthropy (a cause). | `TITHE-UI-SPEC-2026-08-11.md:20-22`, `:100-102` | ALREADY APPROVED | DEC-011, DEC-068. | no |
| S-005 | The three are called "paths". | `TITHE-UI-SPEC-2026-08-11.md:24`, `:43-48` | SUPERSEDED | DEC-068 (they are "destinations"). LAW:59-61 had left the umbrella word open. | no |
| S-006 | The three are peers; none is a better, more serious or more valuable use of attention. | `TITHE-UI-SPEC-2026-08-11.md:24`, `:43`, `:1513` | ALREADY APPROVED | DEC-011 ("equal peers"). | no |
| S-007 | A member shields distracting apps for a timed session; if the full session runs, the time was theirs. | `TITHE-UI-SPEC-2026-08-11.md:27-28` | ALREADY APPROVED | DEC-090 (reclaimed time is actual shielded time; a scheduled block is a session), DEC-102 (a session is how the product organizes the protection). | yes |
| S-008 | If the member exits early, the Tithe they committed is redirected. | `TITHE-UI-SPEC-2026-08-11.md:29` | ALREADY APPROVED | DEC-062 ("End early" is the member's action; "Redirect" is what happens to the Tithe's value), DEC-066. The spec's word "exits" is not product language (DEC-008). | yes |
| S-009 | Future: the member transfers real money themselves. | `TITHE-UI-SPEC-2026-08-11.md:31` | ALREADY APPROVED | DEC-090 (Tithe never initiates, transmits or holds a transfer), DEC-018. | yes |
| S-010 | Future: the money lands in the member's own savings. | `TITHE-UI-SPEC-2026-08-11.md:31` | SUPERSEDED | DEC-078 (savings and brokerage). | yes |
| S-011 | Fitness: a real movement goal must be completed, or the remaining requirement carries forward. | `TITHE-UI-SPEC-2026-08-11.md:32` | NEVER EXPLICITLY APPROVED | DEC-062 names the mechanism "Earn back"; no row states the carry rule. On record elsewhere, not in the log: FOD:195 (FD-22, the 2 / 7 / 14 lifecycle), REG:553 (J.1). Card U-05. | yes |
| S-012 | Philanthropy: real money is donated to a charity. | `TITHE-UI-SPEC-2026-08-11.md:33` | NEVER EXPLICITLY APPROVED | Dormant at launch (DEC-040, DEC-105); no row states the mechanic. On record elsewhere, not in the log: REG:1005-1009 (addendum 55). Card U-14. | yes |
| S-013 | Tithe does not keep the member's money. | `TITHE-UI-SPEC-2026-08-11.md:35` | ALREADY APPROVED | DEC-018. | yes |

### 2. Product Laws

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-014 | Whenever all three appear, the order is Future, Fitness, Philanthropy. | `TITHE-UI-SPEC-2026-08-11.md:44-46`, `:335`, `:689-691`, `:1101`, `:1513` | ALREADY APPROVED | DEC-011, DEC-068. | no |
| S-015 | The three are never reordered by usage, value, popularity or visual composition. | `TITHE-UI-SPEC-2026-08-11.md:48` | ALREADY APPROVED | DEC-011 ("always in that order"). | no |
| S-016 | No path frames its consequence as punishment. | `TITHE-UI-SPEC-2026-08-11.md:49` | ALREADY APPROVED | DEC-008 ("punishment" banned), DEC-070 (no guilt or punitive framing). | no |
| S-017 | Acknowledge the act; never judge the person. | `TITHE-UI-SPEC-2026-08-11.md:52` | ALREADY APPROVED | DEC-023. | no |
| S-018 | The accumulating record carries the emotional weight; Tithe notices, it does not cheer and does not scold. | `TITHE-UI-SPEC-2026-08-11.md:53-55` | ALREADY APPROVED | DEC-023. | no |
| S-019 | Partial progress is stated as delivered value ("7,000 of 10,000 steps delivered.", not "You only completed 7,000 steps."). | `TITHE-UI-SPEC-2026-08-11.md:57-65` | ALREADY APPROVED | DEC-023 (the voice), DEC-090 (partial counts, stated there for time). The example string is copy and goes through the register (DEC-021). | no |
| S-020 | Every session terminal gets the same quiet audio and haptic cue; completion is not celebrated more strongly than a carried obligation. | `TITHE-UI-SPEC-2026-08-11.md:66`, `:1051-1052`, `:1526` | NEVER EXPLICITLY APPROVED | DEC-023 bans celebration; no row states the parity of the cue. By reference: LAW:388-416, DR:21. On record elsewhere, not in the log: REG:12 (A1, ratified). Code: not checked. Card U-17. | no |
| S-021 | No number appears unless Tithe can truthfully compute it from available data. | `TITHE-UI-SPEC-2026-08-11.md:69`, `:1495-1496` | NEVER EXPLICITLY APPROVED | DEC-029 names three cases only (zero-value destinations, invented averages, cached values shown as live); the general rule is in no row. By reference: LAW:128-136, DR:24. Card U-01. | no |
| S-022 | Tithe never fabricates standards, savings, lifetime figures, monthly figures or behavioural conclusions. | `TITHE-UI-SPEC-2026-08-11.md:71-77`, `:1525` | NEVER EXPLICITLY APPROVED | DEC-029 covers averages only (see S-023). By reference: LAW:155-166, DR:24. Card U-01. | no |
| S-023 | Tithe never fabricates an average or shows a zero-value destination (no "$0 Philanthropy" for a member who never chose it); absence is preferable to false completeness. | `TITHE-UI-SPEC-2026-08-11.md:73`, `:78-83`, `:1524` | ALREADY APPROVED | DEC-029. | no |

### 3. Core Vocabulary

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-024 | Terminology is used consistently across product, notifications, companion surfaces and support copy. | `TITHE-UI-SPEC-2026-08-11.md:89` | NEVER EXPLICITLY APPROVED | No row states it. By reference: LAW:15. Card U-01. | no |
| S-025 | The person using Tithe is the "Member". | `TITHE-UI-SPEC-2026-08-11.md:93` | NEVER EXPLICITLY APPROVED | Rows use the word; none rules it. By reference: LAW:17-19, DR:13. On record elsewhere, not in the log: FOD:212 (FD-8, "A member" as the fallback name). Card U-01. | no |
| S-026 | Committed money or movement is the "Tithe". | `TITHE-UI-SPEC-2026-08-11.md:94` | ALREADY APPROVED | DEC-020, DEC-062, DEC-066 (final strings use "Tithe" for money and for movement). LAW:21-25 adds that the Tithe is the value, never the duration. | no |
| S-027 | The timed protected period is a "Session" or a "window", depending on surface. | `TITHE-UI-SPEC-2026-08-11.md:95` | SUPERSEDED | DEC-046 ("window" banned), DEC-102 ("session" only in functional UI), DEC-063 ("your time" in brand copy). | no |
| S-028 | Apps made inaccessible are "Shielded". | `TITHE-UI-SPEC-2026-08-11.md:96` | NEVER EXPLICITLY APPROVED | Rows use the word (DEC-048, DEC-080, DEC-090) and DEC-087's final string says "app protections"; none rules it. On record elsewhere, not in the log: FOD:138 (FD-115(a), open): the design law says the term "remains under review" (LAW:65-69). Code ships it: `Tithe/Screens/Redesign/ScheduleScreen.swift:520` (verified by grep). Card U-16. | no |
| S-029 | Completed or protected time is "Reclaimed", the canonical word for time already returned to the member. | `TITHE-UI-SPEC-2026-08-11.md:97`, `:116-121`, `:1514` | ALREADY APPROVED | DEC-090 (reclaimed time), DEC-069 ("Start reclaiming"). | no |
| S-030 | The remaining Fitness obligation is "Carried": the obligation stays open and moves forward. | `TITHE-UI-SPEC-2026-08-11.md:98`, `:126-132`, `:1515` | CONFLICTING | Two readings. DEC-062 names the Fitness mechanism "Earn back" and DEC-077 speaks of a locked earn-back; no row says whether "Carried" stays as the word for the open state. By reference: LAW:41-43, PB:32; the handoff draws E7 Earn back and E8 Carried as separate frames (RM:28). Code ships "Carried": `Tithe/Screens/Redesign/ConsequenceScreens.swift:194` (verified by grep). Card U-16. | no |
| S-031 | A fulfilled obligation is "Settled". | `TITHE-UI-SPEC-2026-08-11.md:99`, `:134-135` | NEVER EXPLICITLY APPROVED | DEC-090 says "unsettled obligations"; no row rules the word. By reference: LAW:45-47, PB:33. Card U-16. | no |
| S-032 | Settled states visually recede and are never celebratory ("a closed chapter", not "a win"). | `TITHE-UI-SPEC-2026-08-11.md:136-142`, `:1283-1284`, `:1516` | ALREADY APPROVED | DEC-023 (no celebration). The receding look is the handoff's (PB:33, under DEC-026 and DEC-049). | no |
| S-033 | Language to avoid: failure, winning, losing, fines, guilt. | `TITHE-UI-SPEC-2026-08-11.md:104-108`, `:110`, `:113` | ALREADY APPROVED | DEC-046. | no |
| S-034 | Language to avoid: punishment, discipline scores. | `TITHE-UI-SPEC-2026-08-11.md:109`, `:112` | ALREADY APPROVED | DEC-008. | no |
| S-035 | Language to avoid: streak preservation. | `TITHE-UI-SPEC-2026-08-11.md:111` | ALREADY APPROVED | DEC-019, DEC-046, DEC-007. | no |
| S-036 | "Owed" is avoided on the Fitness path. | `TITHE-UI-SPEC-2026-08-11.md:114` | ALREADY APPROVED | DEC-046 (wider: "owed" is banned everywhere). | no |
| S-037 | Reclaimed stays true for a session that ended before its end time (a two-hour session ended at 1h 13m is 1h 13m reclaimed); delivered value is never erased. | `TITHE-UI-SPEC-2026-08-11.md:123-124` | ALREADY APPROVED | DEC-090. | no |

### 4. Core Product Loop

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-038 | The loop: choose apps and duration, Begin, apps are shielded and the clock begins; either the clock completes (session recorded, time reclaimed) or the member exits early, confirms, and the Tithe goes to Future, Fitness or Philanthropy. | `TITHE-UI-SPEC-2026-08-11.md:148-166` | NEVER EXPLICITLY APPROVED | Rows state pieces (DEC-062, DEC-066 for gates 2 and 3, DEC-067 for the first gate, DEC-031 for the hold); none states the loop. By reference: RM:4 (the overview states the loop in one sentence), RM:102 (the session state model). Card U-01. | yes |
| S-039 | Ending early always passes through a confirmation. | `TITHE-UI-SPEC-2026-08-11.md:160`, `:972` | ALREADY APPROVED | DEC-031 (hold-to-confirm, 900ms), DEC-066 (gate 2 "Hold to end session"), DEC-067 (the first gate). | yes |
| S-040 | Future: the member moves the committed amount between their own accounts, in their own banking app. | `TITHE-UI-SPEC-2026-08-11.md:169`, `:1028` | ALREADY APPROVED | DEC-090, DEC-018. | yes |
| S-041 | Future: the member returns to Tithe, enters the amount from memory, deliberately attests, and regains access. | `TITHE-UI-SPEC-2026-08-11.md:170`, `:1030-1033` | NEVER EXPLICITLY APPROVED | No row. DEC-082 owes a brief on "Confirm on my word" (C18); nothing approved. On record elsewhere, not in the log: REG:770 and REG:776 (addenda 5 and 8: the member may confirm on their word once the 7-day window has passed; no cap on attestations), REG:892 (addendum 36, D4). "From memory" has no hit in REG or FOD (grep). Card U-02. | yes |
| S-042 | Future: Tithe verifies the transfer after the fact, through Plaid transaction data. | `TITHE-UI-SPEC-2026-08-11.md:171`, `:1034` | NEVER EXPLICITLY APPROVED | DEC-090 states only that Tithe never initiates, transmits or holds; the verification half is in no row. On record elsewhere, not in the log: REG:362-374 (ruling H, verbatim). Code: `backend/functions/linkTokenRequest.js:40-41` (verified by grep: the link token asks for auth, and transactions where supported). Card U-02. | yes |
| S-043 | Fitness: at early exit the member sees their live progress first ("6,400 of 10,000 steps"). | `TITHE-UI-SPEC-2026-08-11.md:174`, `:987-990` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: E6 Fitness decision (RM:28), not opened. Card U-05. | yes |
| S-044 | Fitness: the member chooses between two peer options, "Move to unlock now" and "Carry the gap forward". | `TITHE-UI-SPEC-2026-08-11.md:175-179`, `:992-998` | CONFLICTING | DEC-046 bans "unlock" (the first label); DEC-092 says the Fitness exit variants are still to be finalized; DEC-062 names the mechanism "Earn back". Handoff frame only: E6, E7, E8 (RM:28), not opened. On record elsewhere, not in the log: REG:553 (J.1: a two-card deck, "Carry it forward" and "Keep reclaiming"), REG:910 (addendum 45: M1 and M2 converted), FOD:47 (FD-36). Card U-05. | yes |
| S-045 | Fitness: if the member chooses movement now, apps stay shielded until the full requirement is met; progress refreshes from Health; unlock is automatic once the goal is reached. | `TITHE-UI-SPEC-2026-08-11.md:181`, `:994-996` | NEVER EXPLICITLY APPROVED | DEC-077 presupposes a locked earn-back; no row states the lock or its limit. On record elsewhere, not in the log: FOD:195 (FD-22: earn-back runs 48 hours from the most recent break), REG:943-945 and REG:980-991 (addenda 51, 53, 54: a goal met after iOS ended the app counts as met), REG:1038 (with no goal readable the member's only way out is to wait for the end time). Card U-05. | yes |
| S-046 | Fitness: if the member carries, only the remaining gap carries, split across days (3,600 remaining becomes 1,800 steps a day for 2 days); the whole original goal is never carried again. | `TITHE-UI-SPEC-2026-08-11.md:182`, `:998-1003` | NEVER EXPLICITLY APPROVED | No row. On record elsewhere, not in the log: FOD:195 (FD-22: carried from day 3, alert and settle deck at day 7, ceiling at day 14), REG:914 (P-135 "%@ a day for the next %@ days."), FND:50. Card U-05. | yes |
| S-047 | Philanthropy: the committed amount is shown, the member completes the donation through Every.org, returns through the deep link, and apps unlock. | `TITHE-UI-SPEC-2026-08-11.md:185-188`, `:1043` | NEVER EXPLICITLY APPROVED | Dormant at launch (DEC-040, DEC-105); no row. Code: `Tithe/Services/DonationService.swift:81` (verified by grep: the every.org URL). On record elsewhere, not in the log: REG:902 (addendum 41, item 6). Card U-14. | yes |
| S-048 | Philanthropy: the obligation enters the Ledger and settles there; prior unsettled donations may also be fulfilled from the Ledger. | `TITHE-UI-SPEC-2026-08-11.md:189`, `:1044-1045` | NEVER EXPLICITLY APPROVED | Dormant at launch (DEC-105). DEC-081 touches the edges (the 7 day gift deadline is to be enforced; "Give instead" stays deferred). "Ledger" is banned as an in-app word (DEC-008). On record elsewhere, not in the log: REG:956 (addendum 51, the gift line), REG:1036. Card U-14. | yes |

### 5. App Skeleton

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-049 | Tithe is a sequence of full-screen gates before the tab bar, in this order: store unavailable, onboarding, authentication, subscription, app proper. | `TITHE-UI-SPEC-2026-08-11.md:195-215` | NEVER EXPLICITLY APPROVED | Rows name single gates (DEC-034, DEC-035, DEC-036); none states the order. Handoff frame only: G0 to G6 (RM:34), not opened; the inventory does not give an order. Code runs this order: `Tithe/TitheApp.swift:623-676` (verified). Card U-08. | yes |
| S-050 | Gate 0: when the local database cannot open, a store-unavailable screen blocks everything, because a commitment must never run if it cannot be reliably recorded; the screen says so plainly, without technical overload. | `TITHE-UI-SPEC-2026-08-11.md:197-202` | NEVER EXPLICITLY APPROVED | No row. DEC-091 narrows fail-closed ("financial failures should prevent new obligations"; "a universal fail-closed rule is too broad") without naming this gate. Handoff frame only: G1 Storage (RM:34), not opened. Code: `Tithe/TitheApp.swift:623-630` (verified); a watch start is refused in that state, `Tithe/TitheApp.swift:341-344` (verified). Not the same thing as DEC-087's "store" strings, which are about the App Store. Card U-08. | yes |
| S-051 | Gate 1: onboarding is shown on first run and again after account deletion. | `TITHE-UI-SPEC-2026-08-11.md:204-205` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). Code: onboarding shows whenever it is not complete, `Tithe/TitheApp.swift:631` (verified); the after-deletion half was not checked. Card U-08. | no |
| S-052 | Gate 2: sign-in is Sign in with Apple only; email and password appear in designs only as proposed. | `TITHE-UI-SPEC-2026-08-11.md:207-210`, `:324-325` | SUPERSEDED | DEC-035 (email sign-in ships at launch, with a password). | no |
| S-053 | Gate 3: a trial and subscription gate stands between sign-in and the app. | `TITHE-UI-SPEC-2026-08-11.md:212-213` | ALREADY APPROVED | DEC-034 (two paywalls: 36 in onboarding, G3 for lapsed members), DEC-072. Code: `Tithe/TitheApp.swift:654-673` (verified). | yes |
| S-054 | Gate 4: five primary tabs, labelled Home, Schedule, Clarity, Community, Settings (Home is the former Dashboard). | `TITHE-UI-SPEC-2026-08-11.md:215-220`, `:1425` | ALREADY APPROVED | DEC-061. | no |
| S-055 | The reauthorization gate is full-screen and undismissable whenever required Screen Time access is lost. | `TITHE-UI-SPEC-2026-08-11.md:222-223` | CONFLICTING | DEC-092 gives the Screen Time gate's "Not now" a real exit and orders the revoked-member gate redesigned. On record elsewhere, not in the log: REG:906 (addendum 43: the gate "should stay up until restored"). Code: the cover cannot be dismissed, `Tithe/TitheApp.swift:856-864` (verified), "Not now" does nothing, `:888` (verified), and the gate no longer covers every loss of access (`:857-861`, verified comment: the other cases are Home state H1). Card U-07. | yes |
| S-056 | The gate's recovery state changes by cause (permission declined, restricted device, Apple Account issue, unknown authorization state), explains what is happening and gives the right next action. | `TITHE-UI-SPEC-2026-08-11.md:225-231` | NEVER EXPLICITLY APPROVED | DEC-092 orders the redesign; no row lists the causes. No record found (grep). Code: not checked. Card U-07. | yes |
| S-057 | A Founding Member Acknowledgment is shown full-screen, once, to the early cohort, as a sanctioned warmer brand moment. | `TITHE-UI-SPEC-2026-08-11.md:233-234` | NEVER EXPLICITLY APPROVED | No row. No hit for "founding" in REG, FOD, the design law or the handoff documents (grep). No Swift file under `Tithe/` contains "founding" (verified by grep, case-insensitive). DEC-023 says no celebration. Card U-18. | no |

### 6. Permission System

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-058 | Every permission has an intentional priming screen and, where applicable, an honest denial and recovery state. | `TITHE-UI-SPEC-2026-08-11.md:240` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:420-435; frames 23 to 26 (RM:24). Card U-15. | yes |
| S-059 | Screen Time is the core shielding mechanic; without it the app is gated, and the copy says exactly what is missing and what to do. | `TITHE-UI-SPEC-2026-08-11.md:244-248` | NEVER EXPLICITLY APPROVED | See S-055. No row states the rule. Card U-07. | yes |
| S-060 | The line "Without access, there's nothing to hold." is redesigned before launch, because "hold" is no longer product language. | `TITHE-UI-SPEC-2026-08-11.md:250-253` | ALREADY APPROVED | DEC-008 ("hold" banned as a mechanism verb). REG:27 (B2) and REG:533 record the removal as done. | no |
| S-061 | Recommended replacement: "Tithe needs Screen Time access to protect your window." | `TITHE-UI-SPEC-2026-08-11.md:255-256` | SUPERSEDED | DEC-046 ("window" banned); DR:7 strikes the line; final copy lives in the register (DEC-021). | no |
| S-062 | The gate's actions vary by cause: Open Settings or Try again. | `TITHE-UI-SPEC-2026-08-11.md:258-259` | NEVER EXPLICITLY APPROVED | No row. Code: the gate's primary action opens Settings, `Tithe/TitheApp.swift:883-887` (verified). Card U-07. | yes |
| S-063 | A "continue without blocking" option appears only if the product truly supports a meaningful non-shielded mode. | `TITHE-UI-SPEC-2026-08-11.md:261` | NEVER EXPLICITLY APPROVED | No row; DEC-092's real exit for "Not now" bears on it. On record elsewhere, not in the log: REG:35 (B10: "product question REOPENED", founder decision needed). Card U-07. | yes |
| S-064 | HealthKit law: a Fitness Tithe never arms when Tithe cannot observe the required Health data; a member is never placed behind a movement requirement the product cannot verify. | `TITHE-UI-SPEC-2026-08-11.md:268-270` | CONFLICTING | DEC-081 converts the Health-read guard for scheduled, Watch and calendar starts only after submission, so by the log those three routes are not guarded at launch. On record elsewhere, not in the log: REG:794 (addendum 14: Health is asked before a Fitness session starts and a decline starts nothing; the scheduled, Watch and calendar routes were not granted), FOD:163. Code: a start by hand on Fitness without a verified Health read stops at a Health gate (`Tithe/Screens/SessionSetupView.swift:183-192`, verified); the other three routes were not checked. Card U-04. | yes |
| S-065 | If Health is unavailable, Fitness cannot be selected for an armed session. | `TITHE-UI-SPEC-2026-08-11.md:272-273` | CONFLICTING | Same conflict as S-064: DEC-081. Card U-04. | yes |
| S-066 | Settings shows Health's state: connected, denied, never asked, what Tithe reads, why, and a Settings recovery action. | `TITHE-UI-SPEC-2026-08-11.md:275-281`, `:1201-1208` | NEVER EXPLICITLY APPROVED | No row; frames U4 and U6 are first-update (DEC-039). By reference: LAW:437-449. On record elsewhere, not in the log: REG:1033 (HealthKit does not reveal whether read access was denied, so "denied" cannot be told from a failed read; asserted there from Apple's documents, not re-checked here). Card U-20. | yes |
| S-067 | Notifications carry session-related events and reminders. | `TITHE-UI-SPEC-2026-08-11.md:285-286` | ALREADY APPROVED | DEC-084 (reminders stay on by default; one conversion push, at trial end). | no |
| S-068 | If notifications are unavailable the product degrades quietly; notifications never gate the app. | `TITHE-UI-SPEC-2026-08-11.md:288-289` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:433. Card U-15. | yes |
| S-069 | Calendar access serves scheduled and meeting-aware sessions; if unavailable, calendar-based automation is disabled and Settings shows the connection state truthfully, with honest disconnect language. | `TITHE-UI-SPEC-2026-08-11.md:293-297`, `:1164-1165` | NEVER EXPLICITLY APPROVED | No row; DEC-092 freezes two-way calendar sync. Handoff frame only: D3 Calendar access off (RM:30), not opened. On record elsewhere, not in the log: REG:150-159 (D19: calendar sessions start at the event time), FOD:24 (FD-9). Card U-15. | yes |
| S-070 | The bank connection serves Future verification only: Tithe observes the transaction-level data needed to verify member-initiated transfers. | `TITHE-UI-SPEC-2026-08-11.md:301-302` | NEVER EXPLICITLY APPROVED | See S-042. On record elsewhere, not in the log: REG:362-374, REG:396-400 (the destination-side, minimal-history position, "not yet ruled"). Card U-02. | yes |
| S-071 | Tithe does not move the money. | `TITHE-UI-SPEC-2026-08-11.md:302`, `:1218` | ALREADY APPROVED | DEC-090, DEC-018. | yes |
| S-072 | If the bank connection is unavailable, Future setup cannot complete. | `TITHE-UI-SPEC-2026-08-11.md:304-305` | NEVER EXPLICITLY APPROVED | No row; DEC-105 makes Future live, subject to the money items in DEC-082. On record elsewhere, not in the log: REG:894 (addendum 37, D7: what the transfer sheet reads with nothing linked), FND:51. Card U-15. | yes |

### 7. Onboarding

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-073 | Onboarding runs about 14 primary screens, in this order: Thesis, Problem, Sign in, Tagline, Intent, How it works, Redirect, Path made concrete, The Deal, Screen Time priming, App selection, Amount, Link accounts, HealthKit priming, Fitness configuration, Notification priming, Paywall, Completion. | `TITHE-UI-SPEC-2026-08-11.md:311-393` | SUPERSEDED | DEC-036 (opens on 01 to 05, then 09; Thesis, Problem and Tagline are out), DEC-038 (37, 38 and 39 follow the paywall), DEC-035, DEC-026 (the handoff's 39 onboarding frames, RM:24, where sign-in is frame 22). | no |
| S-074 | Step 5, Intent: ask what the member wants back. | `TITHE-UI-SPEC-2026-08-11.md:330-331` | SUPERSEDED | DEC-026 (not among the handoff's 39 onboarding frames, RM:24). REG:1133 notes the `.intent` case stays in code, unreached. | no |
| S-075 | Step 5B, How it works: the mechanic is explained in three steps. | `TITHE-UI-SPEC-2026-08-11.md:333-334` | ALREADY APPROVED | DEC-013 (SET / PROTECT / REDIRECT), DEC-036. | no |
| S-076 | Step 6, Redirect: the central choice is three peer cards. | `TITHE-UI-SPEC-2026-08-11.md:337-338` | CONFLICTING | In part. DEC-011 keeps the three as peers in name and order, but DEC-040 and DEC-105 make Philanthropy "coming soon" at launch, so two can be chosen; DEC-092 adds a back path to this screen. No card: the ACTIVE rows settle launch. | no |
| S-077 | The three Redirect lines ("Your attention goes somewhere it compounds.", "...into the body you're building.", "...somewhere that outlasts the moment.") set the tonal register for the rest of the product. | `TITHE-UI-SPEC-2026-08-11.md:340-349`, `:1077-1078` | SUPERSEDED | DEC-021 (a string is final only through the copy register), DEC-023 (the voice). DEC-078 keeps the word "invests" on the Future card. Grep: none of the three lines is in the copy register; each has source hits (not opened). | no |
| S-078 | Steps 6B and 6C: the chosen mechanism is made concrete and the commitment is made explicit before any permission or money configuration. | `TITHE-UI-SPEC-2026-08-11.md:351-355` | NEVER EXPLICITLY APPROVED | No row states the ordering. By reference: RM:24 (frames 11 to 13 and 14 to 16 come before 22 to 35), LAW:112-122. Card U-01. | yes |
| S-079 | Step 7, Screen Time priming: explain why access is needed, then trigger Apple's permission surface. | `TITHE-UI-SPEC-2026-08-11.md:357-358` | NEVER EXPLICITLY APPROVED | No row; DEC-092 (the gate's "Not now" gets a real exit) is adjacent. By reference: LAW:422-431; frame 23 (RM:24). Card U-15. | yes |
| S-080 | Step 8, App selection uses Apple's native Family Activity picker, in onboarding and again in session setup. | `TITHE-UI-SPEC-2026-08-11.md:360-361`, `:949-950` | NEVER EXPLICITLY APPROVED | No row states it. DEC-092 adds that clearing the picker clears the saved selection only when confirmed; DEC-080 protects essential apps. On record elsewhere, not in the log: REG:676-699 and FOD:203-205 (FD-19 to FD-21: a two-state screen; categories include apps installed later). Card U-10. | yes |
| S-081 | Step 9, Amount asks "What's it worth?". | `TITHE-UI-SPEC-2026-08-11.md:363-364` | SUPERSEDED | DEC-021; the handoff's frame 28 is "Set your Tithe" (RM:24, DEC-026). FOD:209 (FD-4) records that headline as standing. | no |
| S-082 | The Tithe amount runs from $10 to $200. | `TITHE-UI-SPEC-2026-08-11.md:366` | ALREADY APPROVED | DEC-020. | yes |
| S-083 | `TitheAmountPolicy` is the single authority for the bounds; neither number is written as a literal anywhere else. | `TITHE-UI-SPEC-2026-08-11.md:366-368` | NEVER EXPLICITLY APPROVED | DEC-020 cites the policy as its source but does not state the single-authority rule. On record elsewhere, not in the log: REG:280-284, REG:301-304 (the second hard-coded clamp that prompted it). Code: `Tithe/Services/OnboardingStore.swift:25-27` (verified). Card U-13. | yes |
| S-084 | Step 9B, Link accounts appears for Future only and uses Plaid linking. | `TITHE-UI-SPEC-2026-08-11.md:370-371` | NEVER EXPLICITLY APPROVED | No row states it; DEC-071 sends the link consent text to counsel; DEC-078 widens the destination. Handoff frame only: 29 to 32 (RM:24), not opened. On record elsewhere, not in the log: FOD:37 (FD-26). Card U-15. | yes |
| S-085 | Step 10, HealthKit priming appears for Fitness only. | `TITHE-UI-SPEC-2026-08-11.md:373-374` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: 25 Apple Health (RM:24) and S1h, the Health variant of session setup (RM:28), not opened. On record elsewhere, not in the log: REG:794 (Health is asked before a Fitness session starts, wherever Fitness is chosen), FOD:125 (FD-108). Card U-04. | yes |
| S-086 | Fitness supports four goal types: steps, active calories, exercise minutes, logged workouts. | `TITHE-UI-SPEC-2026-08-11.md:376-381` | ALREADY APPROVED | DEC-030 (native units only: steps, calories, minutes, workouts). | yes |
| S-087 | Fitness floors: 8,000 steps and 30 exercise minutes. | `TITHE-UI-SPEC-2026-08-11.md:383-384` | ALREADY APPROVED | DEC-090 (steps 8,000 to 30,000; minutes 30 to 180). Code: `Tithe/Services/OnboardingStore.swift:51-54` (verified). | yes |
| S-088 | Fitness floors: 350 active calories and 1 workout. | `TITHE-UI-SPEC-2026-08-11.md:383-384` | NEVER EXPLICITLY APPROVED | DEC-090 names steps and minutes only. No record found for 350 (grep). Code differs on calories: floor 100 and cap 1,500; workouts 1 to 5, commented "recommended defaults, founder may veto" (`Tithe/Services/OnboardingStore.swift:55-59`, verified). Card U-13. | yes |
| S-089 | Step 12, Notification priming: a contextual explanation before the system prompt. | `TITHE-UI-SPEC-2026-08-11.md:386-387` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:422-431; frame 24 (RM:24). On record elsewhere, not in the log: REG:82-89 and REG:104-110 (D6, D15: the reminders promise and its cut). Card U-15. | yes |
| S-090 | Step 13, the paywall starts the trial. | `TITHE-UI-SPEC-2026-08-11.md:389-390` | ALREADY APPROVED | DEC-034 (paywall 36 in onboarding), DEC-084 (the trial and its one push). | yes |
| S-091 | Step 14, Completion is the one sanctioned celebratory onboarding moment. | `TITHE-UI-SPEC-2026-08-11.md:392-393` | CONFLICTING | DEC-023 says no celebration; DEC-038 keeps frame 39 Enter as drawn; DEC-069 makes "Take Your Tithe" the final onboarding action; DEC-022 exempts onboarding from the copy critique only. docs/FRAME-MAP.md maps 39 to a view named `CelebrationScreen` (not opened). Card U-18. | no |
| S-092 | Onboarding ends at the tab bar straight after the paywall and the completion screen. | `TITHE-UI-SPEC-2026-08-11.md:389-393` | SUPERSEDED | DEC-038 (37 A few questions and 38 Your schedule come between the paywall and 39 Enter). | no |
| S-093 | Onboarding law: before onboarding is complete the member has agreed to no stake, so neither the Watch nor Calendar can begin a valid session, stale data cannot imply a commitment, and no session artifacts appear. | `TITHE-UI-SPEC-2026-08-11.md:395-402` | NEVER EXPLICITLY APPROVED | No row; DEC-077 states the adjacent principle (every entry point must refuse an ineligible start). No record found in REG or FOD (grep). Code enforces it: `Tithe/Services/SessionService.swift:317-320` and `:701-706`, `Tithe/Services/BlockedApps.swift:99-100` (all verified). Card U-09. | yes |

Also in this section, extracted elsewhere: the order line (335) is S-014; sign-in (324-325) is S-052.

### 8. Tab 1 — Home

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-094 | Home is the reflective and operational heart: it answers what matters now, what attention has returned, and whether anything is still open. | `TITHE-UI-SPEC-2026-08-11.md:408-414` | NEVER EXPLICITLY APPROVED | No row. By reference, in different words: LAW:314-320 ("What is happening now? What has accumulated? What is relevant next?"). On record elsewhere, not in the log: REG:739 (a third wording, from the FD-111 ruling), FOD:138 (FD-115(d), open: the two differ when a block is 15 minutes away). Card U-19. | no |
| S-095 | Home is both the doorway into a new session and the highest-level reflection of accumulated value; it never becomes a table of contents for every feature. | `TITHE-UI-SPEC-2026-08-11.md:416-420`, `:1517` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:346-348, DR:35-44. Card U-19. | no |
| S-096 | Home surfaces something only when it is operational now, material accumulated value, or one genuinely useful insight; everything else lives elsewhere in the app. | `TITHE-UI-SPEC-2026-08-11.md:422-431` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:336-340. Card U-19. | no |
| S-097 | NOW, RECORD and CONTEXT set Home's information priority and are never visible labels. | `TITHE-UI-SPEC-2026-08-11.md:433-446` | NEVER EXPLICITLY APPROVED | No row. By reference: DR:36. Card U-19. | no |
| S-098 | Every line of copy must communicate state, enable action, explain terms or show value; a line the member would understand the component without is removed. | `TITHE-UI-SPEC-2026-08-11.md:450-457`, `:1522` | SUPERSEDED | DEC-022 (the three-question test is now the gate for copy). LAW:237 and DR:27 carry near-identical wording. | no |
| S-099 | Relationships are shown by type hierarchy, spacing, boundaries, surface and alignment, never by punctuation-heavy metadata strings. | `TITHE-UI-SPEC-2026-08-11.md:459-467`, `:1331`, `:1356-1357` | ALREADY APPROVED | DEC-027 (separation is surface tone and spacing), DEC-024. | no |
| S-100 | Hard rule: no middle-dot separator anywhere in the UI. | `TITHE-UI-SPEC-2026-08-11.md:469-470`, `:1358`, `:1523` | ALREADY APPROVED | DEC-027. (The spec's own examples at lines 712 to 715 use the middle dot.) | no |
| S-101 | No eyebrow by default; one appears only when it states something that cannot otherwise be inferred ("TRANSFER PENDING" yes, "SHIELD ACTIVE" no). | `TITHE-UI-SPEC-2026-08-11.md:472-482`, `:597` | ALREADY APPROVED | DEC-022 (a line must tell the member something the interface does not), DEC-054 (the eyebrow is a defined style). PB:43 and LAW:296-300 say the same. | no |
| S-102 | Empty modules disappear unless the empty state itself teaches or enables something useful; Home is never filled with zeroes for symmetry. | `TITHE-UI-SPEC-2026-08-11.md:484-486` | ALREADY APPROVED | DEC-029. The "unless it teaches or enables" exception is not in the row; PB:58 gives every empty state one primary action. | no |
| S-103 | With no session running, the top of Home is the primary entry into session setup, and its button opens setup. | `TITHE-UI-SPEC-2026-08-11.md:490`, `:498`, `:938` | ALREADY APPROVED | DEC-069 (Home's button when nothing is running), DEC-077 (it is the start entry and returns after a locked earn-back resolves). | no |
| S-104 | Idle Home copy: "Your time is still yours." / "Set a window for what you want to keep." / button "Set the terms". | `TITHE-UI-SPEC-2026-08-11.md:494-496`, `:1395-1398` | SUPERSEDED | DEC-069 (the button is "Start reclaiming"), DEC-046 ("window"), DEC-021. DR:6 strikes the sub line. REG:735 limits a headline to the true zero-state; the code draws a headline on idle Home, as the handoff's H11 does (`Tithe/Screens/Redesign/HomeIdleScreen.swift:13-15`, verified). | no |
| S-105 | Home carries no "View schedule" link, because the Schedule tab is always in the bar. | `TITHE-UI-SPEC-2026-08-11.md:500` | NEVER EXPLICITLY APPROVED | No row. By reference: DR:38. Card U-19. | no |
| S-106 | There is no permanent "Next Session" module; an upcoming session surfaces only when relevant, and its timing grows more prominent when it is imminent. | `TITHE-UI-SPEC-2026-08-11.md:504-519` | NEVER EXPLICITLY APPROVED | No row. By reference: RM:26 (H4 Starting soon and H8 Upcoming are states). On record elsewhere, not in the log: REG:732 (FD-111: Home turns "imminent" 15 minutes before a block; before that the Next row stays visible and secondary; the button becomes "Start early"), REG:898 (P-116 "Upcoming"). Code: the Upcoming card is absent without a scheduled session (`Tithe/Screens/Redesign/HomeIdleScreen.swift:21`, verified). Card U-19. | no |
| S-107 | An upcoming or active session shows a compact terms component (apps shielded; the Tithe and where it goes if ended early) with a "View terms" action. | `TITHE-UI-SPEC-2026-08-11.md:512-517`, `:531-535`, `:1455-1466` | NEVER EXPLICITLY APPROVED | No row. By reference: DR:39. On record elsewhere, not in the log: REG:786 (addendum 10: the per-block "to ... if it ends early" line is withdrawn for scheduled blocks), FND:28. Card U-19. | no |
| S-108 | An active session outranks reflective information on Home, and the interface becomes calmer, not more engaging. | `TITHE-UI-SPEC-2026-08-11.md:523-524`, `:1518` | NEVER EXPLICITLY APPROVED | No row (DEC-015 covers the session screen, not Home). By reference: LAW:376-380, RM:26. Code: `Tithe/Screens/Home/HomeStateResolver.swift:61` (verified). Card U-06. | yes |
| S-109 | No prominent Home button during an active session; the member has already made the decision. | `TITHE-UI-SPEC-2026-08-11.md:537` | ALREADY APPROVED | DEC-032. | no |
| S-110 | Tithe never creates another reason to remain in the app during a session. | `TITHE-UI-SPEC-2026-08-11.md:537` | ALREADY APPROVED | DEC-007 (no engagement bait), DEC-015. | no |
| S-111 | Home distinguishes "there is nothing open" from "Tithe cannot currently determine whether something is open". | `TITHE-UI-SPEC-2026-08-11.md:541-547` | ALREADY APPROVED | DEC-029. | no |
| S-112 | With nothing outstanding there is no permanent reassurance widget; silence is enough. | `TITHE-UI-SPEC-2026-08-11.md:549-550` | ALREADY APPROVED | DEC-029 (empty modules disappear). | no |
| S-113 | When history cannot be read, Home says so explicitly, offers recovery where available, and never presents missing data as an empty ledger or as "0h reclaimed", nor silently removes modules so the account looks new. | `TITHE-UI-SPEC-2026-08-11.md:552-557`, `:813-822` | ALREADY APPROVED | DEC-029; DEC-092 (the record's empty and unreadable states are to be designed). The example string is copy (DEC-021); by grep it is in the copy register (2 rows, not opened). | no |
| S-114 | A carried Fitness requirement is operationally relevant: it sits high on Home, before reflective statistics, without displacing a critical system failure. | `TITHE-UI-SPEC-2026-08-11.md:561`, `:865` | NEVER EXPLICITLY APPROVED | DEC-077 covers only a locked earn-back (Home leads with continuing it). By reference: RM:26 (H11 Carried, H12 Carried alert), DR:37. Code: carried standing is a section of the page, not a page state (`Tithe/Screens/Home/HomeStateResolver.swift:19-22`, verified), drawn directly under the start button and above the record (`Tithe/Screens/Redesign/HomeIdleScreen.swift:15-17`, verified). Card U-06. | yes |
| S-115 | The carried component is calm: never red debt, an overdue bill, an alert badge or failure; carried is a state, not a judgment. | `TITHE-UI-SPEC-2026-08-11.md:569-575`, `:1280-1281` | CONFLICTING | In part. DEC-048 draws the earn-back track in red (as the shield accent, and never as "a money or warning colour"), and the handoff has a state named "Carried alert" (RM:26); DEC-070 and DEC-007 support the rest. By reference: LAW:396-398. No card: DEC-048 rules the colour; the day-7 alert belongs to U-05. | no |
| S-116 | If the member must complete a transfer, that becomes the primary Home action and outranks the accumulated record. | `TITHE-UI-SPEC-2026-08-11.md:579`, `:593`, `:1472-1483` | NEVER EXPLICITLY APPROVED | No row. DEC-090 bounds it (no nagging, no auto-charge, no dismiss); DEC-082 owes a proposal on a lapsed obligation that reads as outstanding. By reference: RM:26 (H2, H2b). On record elsewhere, not in the log: REG:892 (addendum 36: "Home stays Home, the transfer is a card, and B4 opens as a sheet"), FOD:42 (FD-31). Card U-06. | yes |
| S-117 | The time reclaimed from that session may appear beneath the outstanding transfer. | `TITHE-UI-SPEC-2026-08-11.md:588-591` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: H2 Complete transfer (RM:26), not opened. Card U-19. | no |
| S-118 | A pending transfer shows a "TRANSFER PENDING" status, the amount as "on its way", a promise to update once it is verified, and an optional "View details". | `TITHE-UI-SPEC-2026-08-11.md:597-604` | NEVER EXPLICITLY APPROVED | No ACTIVE row; DEC-083 is PENDING and is not a rule. By reference: DR:30 ("TRANSFER PENDING yes"), PB:34 (pending at 70%); frame H6 On its way (RM:26). On record elsewhere, not in the log: FND:30 (the H6 copy claims two business days; the code checks once per foreground for seven days). Card U-03. | yes |
| S-119 | Tithe never says money "reached" its destination until Plaid verification supports the claim. | `TITHE-UI-SPEC-2026-08-11.md:606` | NEVER EXPLICITLY APPROVED | No row states it; DEC-086 records only that the "Verified" wording "was cleared" by counsel. By reference: LAW:149-153, DR:24. On record elsewhere, not in the log: REG:491-508 (I.2), REG:892 (D4: "reached %@" with "Settled" only when matched; "moved to %@" with "On your word" when attested). The code comment agrees: `Tithe/Screens/Redesign/HomeScreen.swift:1087` (verified by grep). Card U-03. | yes |
| S-120 | A settled transfer reads as reached and verified, then recedes into history. | `TITHE-UI-SPEC-2026-08-11.md:610-616` | NEVER EXPLICITLY APPROVED | No row. By reference: PB:33, RM:26 (H7 Settled). On record elsewhere, not in the log: FND:32 (H7 does not distinguish attested from verified; the record does). Card U-03. | yes |
| S-121 | Settled states use no green success treatment and no celebratory motion. | `TITHE-UI-SPEC-2026-08-11.md:617` | ALREADY APPROVED | DEC-023, DEC-049 (state is told by opacity; the palette has no green), DEC-031. | no |
| S-122 | Reclaimed time this month is the dominant persistent Home metric. | `TITHE-UI-SPEC-2026-08-11.md:621-626`, `:1519` | NEVER EXPLICITLY APPROVED | DEC-028 allows one display number per screen but does not name Home's. By reference: LAW:350-354, DR:40. On record elsewhere, not in the log: REG:734 ("The monthly total persists"). Code: the record card is the first module under the start button (`Tithe/Screens/Redesign/HomeIdleScreen.swift:18`, verified). Card U-19. | no |
| S-123 | The metric carries no extra heading (such as "Your Return") unless usability testing shows context is missing. | `TITHE-UI-SPEC-2026-08-11.md:628-632` | ALREADY APPROVED | DEC-022. | no |
| S-124 | A month comparison appears only when valid sessions exist in both months. | `TITHE-UI-SPEC-2026-08-11.md:635` | NEVER EXPLICITLY APPROVED | No row. By reference: PB:76, RM:104. On record elsewhere, not in the log: REG:13 (A2), REG:892 (P-108, "on every record card when both months have data"). Code comment agrees (`Tithe/Screens/Redesign/HomeIdleScreen.swift:18-19`, verified). Card U-01. | no |
| S-125 | The comparison names the month and takes one of three forms ("+8h 12m from July", "Same as July", "3h 08m less than July"). | `TITHE-UI-SPEC-2026-08-11.md:637-642` | SUPERSEDED | DEC-021 (copy lives in the register). REG:13 (A2) is where the three forms were ratified. | no |
| S-126 | No red downward state: the comparison is information, not a grade. | `TITHE-UI-SPEC-2026-08-11.md:644` | ALREADY APPROVED | DEC-048 (red is never a warning colour), DEC-023. PB:76 adds "no arrow, no colour". | no |
| S-127 | Reclaimed time is the actual elapsed time the member's selected apps were successfully shielded inside a valid session; a partial session still counts. | `TITHE-UI-SPEC-2026-08-11.md:648-655` | ALREADY APPROVED | DEC-090. REG:15 (A4) left the force-quit and shield-revoked edges for the implementation to define; REG:943 rules one of them (time not shielded is not counted). | yes |
| S-128 | That one definition holds across Home, Clarity, history, notifications, recaps and companion surfaces. | `TITHE-UI-SPEC-2026-08-11.md:657-663` | ALREADY APPROVED | DEC-090 (one definition; the list of surfaces is not in the row; REG:15 carries it). | no |
| S-129 | No monthly standard is rendered unless the product stores a real member-defined one; it is never fabricated for a design. | `TITHE-UI-SPEC-2026-08-11.md:667`, `:679` | ALREADY APPROVED | DEC-029, DEC-092 (member-set monthly standards are frozen for this release). | no |
| S-130 | If a monthly standard exists it sits below reclaimed time ("42 / 60 hours", a progress indicator, hours remaining), visually subordinate, never in a heavy card. | `TITHE-UI-SPEC-2026-08-11.md:669-677` | NEVER EXPLICITLY APPROVED | Deferred: the feature is frozen by DEC-092. By reference: DR:41; frames T10, T10r (RM:32). On record elsewhere, not in the log: REG:16 (A5), FOD:43 (FD-32: the monthly standard retires from Home under the redesign). Card U-14. | no |
| S-131 | The section "WHERE IT REDIRECTS" stays labelled, because the heading explains how otherwise unlike metrics relate. | `TITHE-UI-SPEC-2026-08-11.md:683-686` | NEVER EXPLICITLY APPROVED | No row. By reference: DR:42. On record elsewhere, not in the log: FOD:43 (FD-32, 13 September 2026: the redirect tiles retire from Home), since overtaken by the handoff. Code builds the module again, absent with no records (`Tithe/Screens/Redesign/HomeIdleScreen.swift:18-20`, verified); FND:34 predates that build. "Where it redirects" is also the name of session frame S2 (RM:28). Card U-19. | no |
| S-132 | Only destinations the member has actually used are shown. | `TITHE-UI-SPEC-2026-08-11.md:688`, `:726`, `:1520` | ALREADY APPROVED | DEC-029. | no |
| S-133 | Pending and verified amounts stay distinguishable ("$200 verified", "$25 pending"). | `TITHE-UI-SPEC-2026-08-11.md:701-705` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:149-153, DR:42, PB:32-34. On record elsewhere, not in the log: REG:43-44 (C3, C4). Card U-03. | yes |
| S-134 | Fitness stays in its native unit and is never converted into dollars or an artificial score. | `TITHE-UI-SPEC-2026-08-11.md:708-717`, `:1520` | ALREADY APPROVED | DEC-030. | no |
| S-135 | Unlike Fitness metrics are never summed into one invented number. | `TITHE-UI-SPEC-2026-08-11.md:718` | ALREADY APPROVED | DEC-030 (native units only), DEC-029. The no-summing clause is implied by the rows, not written; LAW:580-590 writes it. | no |
| S-136 | Redirect cards use component hierarchy, may carry a timeframe, let the next card show at the edge when they scroll, and are never forced three-up into a cramped layout. | `TITHE-UI-SPEC-2026-08-11.md:699`, `:730-752` | SUPERSEDED | DEC-026, DEC-097 (layout is the handoff's). | no |
| S-137 | Home shows at most one insight, never separate weekly recap, audit, habit, stats, method and Ledger summary modules all at once. | `TITHE-UI-SPEC-2026-08-11.md:756-766`, `:1521` | NEVER EXPLICITLY APPROVED | No row. By reference: DR:43, LAW:342-348. On record elsewhere, not in the log: FOD:43 (FD-32: the insight retires from Home), since overtaken by the handoff; REG:42 (C2). Code draws one insight line, absent when there is none (`Tithe/Screens/Redesign/HomeIdleScreen.swift:20`, `Tithe/Screens/Redesign/RedesignHomeContent.swift:168-171`, verified). Card U-19. | no |
| S-138 | Tapping the insight routes to Clarity. | `TITHE-UI-SPEC-2026-08-11.md:774` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). Card U-19. | no |
| S-139 | With too little data for a meaningful conclusion, no insight module is drawn and no placeholder takes its place. | `TITHE-UI-SPEC-2026-08-11.md:781-783` | ALREADY APPROVED | DEC-029 (empty modules disappear; no invented averages). | no |
| S-140 | No permanent Home card states the member's current path; the method shows only where relevant (session setup, an open obligation, the accumulated record). | `TITHE-UI-SPEC-2026-08-11.md:787-797` | NEVER EXPLICITLY APPROVED | No row. By reference, in general terms: LAW:336-340 ("Home is not a fixed collection of modules"). On record elsewhere, not in the log: REG:31 (B6). Card U-19. | no |
| S-141 | Settings owns persistent configuration. | `TITHE-UI-SPEC-2026-08-11.md:799` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). PB:70 gives Settings a "Your Tithe" group, which is where configuration sits in the handoff. Card U-20. | no |
| S-142 | A new member never sees a wall of zeros; metric modules appear only once they contain something real. | `TITHE-UI-SPEC-2026-08-11.md:803`, `:811` | ALREADY APPROVED | DEC-029. | no |
| S-143 | Before history exists Home says "Your first session starts the count." with the button "Set the terms". | `TITHE-UI-SPEC-2026-08-11.md:805-809` | SUPERSEDED | DEC-069 (the button), DEC-021. REG:892 (D5) records the line reworded as P-76; REG:735 gives the zero-state headline. | no |
| S-144 | Photography is never wallpaper under dense utility content; Home runs in three acts (editorial image, solid surface, reflective surface). | `TITHE-UI-SPEC-2026-08-11.md:826-841` | SUPERSEDED | DEC-026, DEC-097 (PB:53-54 now sets where a photograph may run full-bleed). | no |
| S-145 | Imagery evokes the life attention returns to, never productivity tropes (generic laptops, Pomodoro imagery, "digital detox" iconography, phone prohibition signs, productivity desk clichés). | `TITHE-UI-SPEC-2026-08-11.md:843-850` | NEVER EXPLICITLY APPROVED | DEC-071 rules where the photographs come from, not what they show. By reference: LAW:538-551, PB:55. Card U-01. | no |
| S-146 | Home state precedence: 1 critical Screen Time or shield failure, 2 outstanding action requiring the member, 3 active session, 4 starting-soon session, 5 newly reclaimed session state, 6 transfer verification state, 7 relevant upcoming session, 8 default session entry. | `TITHE-UI-SPEC-2026-08-11.md:854-863` | NEVER EXPLICITLY APPROVED | No row; DEC-077 adds one rule (a locked earn-back hides Start). By reference: RM:26, DR:37. On record elsewhere, not in the log: FOD:138 (FD-115(f): it "now lives only in code"). Code follows it with three departures, `Tithe/Screens/Home/HomeStateResolver.swift:50-70` (verified): an outstanding obligation does not displace a running session (`:52-57`); unreadable ranks between pending and settled (`:64-67`); pending and settled are ranked apart, with an empty state just above idle (`:64-69`). Card U-06. | yes |
| S-147 | Home is built from eight reusable components (Hero, Metric, Terms, Standing, Destination, Insight, Repair, Status), not one fixed-height dashboard template. | `TITHE-UI-SPEC-2026-08-11.md:869-895` | SUPERSEDED | DEC-026, DEC-097. docs/COMPONENTS.md is the current component map (not opened). | no |
| S-148 | Visual values, superseded as a set: Home's type roles and levels, and Home's spacing. | `TITHE-UI-SPEC-2026-08-11.md:897-932` | SUPERSEDED | DEC-054, DEC-055, DEC-024, DEC-027. | no |
| S-149 | Example strings name where the money lands with the fixed words "Future" and "Philanthropy" ("$25 Future if ended early", "ready for Future", "on its way to Future", "reached Future"). | `TITHE-UI-SPEC-2026-08-11.md:514-515`, `:533`, `:583-584`, `:600-601`, `:612-613`, `:694-697`, `:721-724`, `:791-797`, `:956` | SUPERSEDED | DEC-068 (where the Tithe lands is named from the record, never the literal "Future"), DEC-104. REG:892 and REG:894 (D6) hold the founder's rule in her words. | no |

Also in this section, extracted elsewhere: the order line (689-691) is S-014; "Carried" and "Settled" as words are S-030 and S-031.

### 9. Session Setup

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-150 | Session setup requires a duration and at least one shielded app; Begin is enabled only when both are set. | `TITHE-UI-SPEC-2026-08-11.md:940-944` | NEVER EXPLICITLY APPROVED | No row; DEC-092 bears on the picker. On record elsewhere, not in the log: REG:794 (addendum 14, FD-103 option (a): "Start reclaiming" stays enabled, and a tap with no apps chosen opens the app picker), FND:39. Code follows the later ruling: a start tap with no apps opens the picker (`Tithe/Screens/SessionSetupView.swift:183-192`, verified). Card U-10. | yes |
| S-151 | Duration presets are 15, 25, 45 and 60 minutes, plus a custom wheel. | `TITHE-UI-SPEC-2026-08-11.md:946-947` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: S1 Terms (RM:28), not opened; PB:62 describes a different control there (the value and a slider pinned as a header, rows beneath). On record elsewhere, not in the log: FOD:121 (FD-104: the terms screen is to be rethought as a walked sequence). Code: not checked (a pattern search of `Tithe/Screens/SessionSetupView.swift` found no preset list; not conclusive). Card U-10. | no |
| S-152 | The selected Tithe is shown before Begin, so the member knows the consequence before committing. | `TITHE-UI-SPEC-2026-08-11.md:952-958` | NEVER EXPLICITLY APPROVED | No ACTIVE row states it. DEC-091 makes copy about financial consent a release blocker; DEC-083 (PENDING, not a rule) prefers persistent terms with contextual confirmation. By reference, in general terms: LAW:112-122 ("clarity rises with consequence"); frame S3 Review (RM:28). Card U-10. | yes |

Also in this section, extracted elsewhere: setup opens from Home (938), S-103; the native picker (949-950), S-080; the example at line 956, S-149.

### 10. Active Session

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-153 | The active session is a full-screen immersive surface, always dark. | `TITHE-UI-SPEC-2026-08-11.md:964` | ALREADY APPROVED | DEC-001 (the whole app is dark only). The full-screen look is the handoff's S5 (DEC-026). | no |
| S-154 | The active session shows the countdown, the Tithe, the selected path and one route out. | `TITHE-UI-SPEC-2026-08-11.md:966-970` | NEVER EXPLICITLY APPROVED | DEC-015 keeps the session screen bare but lists no content. Handoff frame only: S5 Shield (RM:28), not opened. On record elsewhere, not in the log: REG:917 (addendum 48, item 1: "End early" and the stake's destination stay visible on every phone). Card U-11. | yes |
| S-155 | The primary escape is "End early". | `TITHE-UI-SPEC-2026-08-11.md:972` | ALREADY APPROVED | DEC-062. | yes |
| S-156 | The timer survives backgrounding, force quit and the lock screen. | `TITHE-UI-SPEC-2026-08-11.md:974-977` | NEVER EXPLICITLY APPROVED | No row. DEC-082 owes a brief on "settle survives a kill" (C1); nothing approved. On record elsewhere, not in the log: REG:802, FOD:169 (FD-140(a)), FND:98, REG:910 (M4: restoring earn back after a force quit, converted). Card U-11. | yes |
| S-157 | Companion surfaces stay synchronized where technically supported. | `TITHE-UI-SPEC-2026-08-11.md:979` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). FND:95 lists one known lag on the watch. Card U-21. | no |

Also in this section, extracted elsewhere: ending early always confirms (972), S-039.

### 11. Early Exit

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-158 | If the requirement is already met ("12,000 of 10,000 steps"), nothing carries forward, the member gets one action ("Unlock my apps"), and no decision screen is shown. | `TITHE-UI-SPEC-2026-08-11.md:1005-1012` | NEVER EXPLICITLY APPROVED | No row; the label uses "unlock", banned by DEC-046. Handoff frame only: E8b Settled (RM:28), not opened. On record elsewhere, not in the log: REG:14 (A3: "no false decision screen"), FOD:195 (R10: a carried debt closes once the Health total covers the gap). Card U-05. | yes |
| S-159 | A factual line such as "Third early exit this week." may sit below the decision area, as context, not judgment. | `TITHE-UI-SPEC-2026-08-11.md:1014-1018` | NEVER EXPLICITLY APPROVED | No row; the example uses "exit", banned in-app by DEC-008. On record elsewhere, not in the log: REG:14 (A3), REG:802 (addendum 18: the weekly Fitness break is still counted at the exit gate, and given back when the member reverses with "Keep reclaiming"). Card U-05. | yes |
| S-160 | "Continue session" always remains available as the way back. | `TITHE-UI-SPEC-2026-08-11.md:1020-1021` | NEVER EXPLICITLY APPROVED | No row; DEC-091 says members are never left trapped without a recovery mechanism (said there of shield failures). On record elsewhere, not in the log: REG:484 (the label became "Keep reclaiming"), FOD:208 (FD-3: no extra escape hatch; "Keep reclaiming" is the return route), REG:1038 (one frame has no way out until the end time). Card U-05. | yes |
| S-161 | If Health is unavailable at early exit, no movement lock is armed and the exit resolves as a plain early exit. | `TITHE-UI-SPEC-2026-08-11.md:1023-1024` | NEVER EXPLICITLY APPROVED | No row; the spec does not define "plain early exit". On record elsewhere, not in the log: REG:918 (addendum 48, item 2: an early exit whose Health reading could not be verified routes to frame E9), REG:951 (P-164: "...your apps are open again. Nothing is carried."). Card U-04. | yes |
| S-162 | The design distinguishes attested from verified and never implies verification prematurely. | `TITHE-UI-SPEC-2026-08-11.md:1036-1039` | NEVER EXPLICITLY APPROVED | No row states it; DEC-086 records that the "Verified" wording "was cleared" by counsel. By reference: LAW:149-153, DR:24, PB:32-34. On record elsewhere, not in the log: REG:43 (C3), REG:892 (D4). Card U-03. | yes |

Also in this section, extracted elsewhere: Fitness (987-1003) is S-043, S-044, S-045, S-046; Future (1028-1034) is S-040, S-041, S-042; Philanthropy (1043-1045) is S-047, S-048.

### 12. Session Terminal

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-163 | Full completion names the reclaimed duration ("2h reclaimed", optionally under "Complete."), whichever tests as clearer without duplicated meaning. | `TITHE-UI-SPEC-2026-08-11.md:1054-1064` | SUPERSEDED | DEC-021 (copy lives in the register), DEC-015 (the completion screen stays bare), DEC-026 (frame S6 Reclaimed). REG:30 (B5). | no |
| S-164 | Fitness terminal lines: "7,000 of 10,000 steps delivered." / "1,500 steps a day carries for the next 2 days."; with the goal already met, "The movement landed." / "Nothing carries forward." | `TITHE-UI-SPEC-2026-08-11.md:1066-1072` | SUPERSEDED | DEC-021; DEC-026 (frames E8, E8b). REG:914 holds the current carry line (P-135). Grep: none of these is in the copy register; source hits exist (not opened). | no |
| S-165 | Money terminals name the actual destination. | `TITHE-UI-SPEC-2026-08-11.md:1074-1075` | ALREADY APPROVED | DEC-068. | no |

Also in this section, extracted elsewhere: one cue for every terminal (1051-1052) is S-020; the Fitness framing line (1077-1078) is in S-077.

### 13. Tab 2 — Schedule

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-166 | Schedule holds sessions that can begin themselves. | `TITHE-UI-SPEC-2026-08-11.md:1084-1085` | ALREADY APPROVED | DEC-090 (a scheduled block is a session, ended on standing terms). DEC-081 leaves the Health-read guard for scheduled starts until after submission. | yes |
| S-167 | Schedule's components: month calendar, recurring starting schedules, generated blocks informed by the Audit, calendar synchronization, a schedule editor, a schedule list. | `TITHE-UI-SPEC-2026-08-11.md:1087-1093` | CONFLICTING | In part. DEC-092 freezes starting schedule phase two, one-off dated sessions and two-way calendar sync, and defers calendar events on the grid; DEC-082 lists month view as a brief owed, not approved. By reference, differently: PB:61 ("No Day/Week/Month control"), RM:30 (D1 Week board). Code: the non-redesign branch still names `ScheduleMonthView`, `Tithe/TitheApp.swift:719` (verified). Card U-23. | no |
| S-168 | Each schedule stores its own selected apps and duration. | `TITHE-UI-SPEC-2026-08-11.md:1095-1097` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: T2e New schedule (RM:32), not opened. Code: the schedule model stores its own times and app selection (`Tithe/Models/SchemaV5.swift:183-188`, verified). Card U-12. | yes |
| S-169 | Each schedule stores its own redirect path and Tithe configuration. | `TITHE-UI-SPEC-2026-08-11.md:1098-1099` | CONFLICTING | DEC-090 says a scheduled block is a session "ended on standing terms". On record elsewhere, not in the log: REG:768 (addendum 4: the schedule editor's Method picker and amount field are removed; adopted sessions run on the member's standing terms), FOD:147 (FD-119). Code: the schedule model still has `redirectMethod` and `redirectAmount` fields (`Tithe/Models/SchemaV5.swift:189-190`, verified); what reads them was not checked. Card U-12. | yes |
| S-170 | Calendar behaviour follows familiar interaction patterns rather than inventing new date mechanics. | `TITHE-UI-SPEC-2026-08-11.md:1103` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). Card U-23. | no |

Also in this section, extracted elsewhere: the order line (1101) is S-014.

### 14. Tab 3 — Clarity

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-171 | Clarity is the mirror: where members examine their own attention rather than merely operate Tithe. | `TITHE-UI-SPEC-2026-08-11.md:1109-1110` | NEVER EXPLICITLY APPROVED | No row; DEC-092 freezes the Clarity capture screen. Handoff frame only: L1 The record (RM:30), not opened. On record elsewhere, not in the log: REG:564 (K.1: Clarity rescoped as an active self-knowledge and planning system). Card U-24. | no |
| S-172 | The Audit flow covers platform selection, time assessment, trigger identification, emotional response, intended behavioural changes, values and goals, past audit detail, periodic check-ins and retake. | `TITHE-UI-SPEC-2026-08-11.md:1112-1122` | CONFLICTING | In part. DEC-086 makes the intro line "Three questions about where your attention already goes." (P-51) final, and DEC-076 sends the audit and intake flows to a separate session before launch. Handoff frame only: 17 to 21 (RM:24) and L4 (RM:30), not opened. Card U-24. | no |
| S-173 | The Audit's output is an honest summary: when attention is most vulnerable, where it goes, which platforms dominate, what the member says matters, and optional recommended schedules. | `TITHE-UI-SPEC-2026-08-11.md:1124-1129` | NEVER EXPLICITLY APPROVED | No row; the flow is owned by the DEC-076 session. On record elsewhere, not in the log: REG:241-245 (G2: the audit is saved and can be revisited). Card U-24. | no |
| S-174 | Observed session behaviour may deepen Clarity later; nothing is designed around the unsupported claim that Tithe automatically "discovers patterns after a week". | `TITHE-UI-SPEC-2026-08-11.md:1131-1132` | NEVER EXPLICITLY APPROVED | DEC-029 names invented averages, not conclusions; DEC-016 keeps AI out of the member-facing loop. By reference: LAW:155-166, LAW:186-190. Card U-01. | no |
| S-175 | Habits: habit cards are tracked alongside sessions. | `TITHE-UI-SPEC-2026-08-11.md:1134-1135` | ALREADY APPROVED | DEC-090 (Habits stays: attested only, no streaks, custom text seen only by its author). | no |
| S-176 | Session History is the raw historical record. | `TITHE-UI-SPEC-2026-08-11.md:1137-1138` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: B7 (RM:28) and T17 Time reclaimed (RM:32), not opened. Card U-24. | no |

### 15. Tab 4 — Community

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-177 | Community is presence, not performance. | `TITHE-UI-SPEC-2026-08-11.md:1144-1145` | ALREADY APPROVED | DEC-090 (presence is a state, not a metric), DEC-007. | no |
| S-178 | Community's concepts: opt-in member presence, invitation links, reciprocal connections, a community feed. | `TITHE-UI-SPEC-2026-08-11.md:1147-1151` | SUPERSEDED | DEC-037 (the M0 placeholder at launch; M0b deferred), DEC-092 (the Community spec is frozen for this release). | no |
| S-179 | Nothing publishes, connects or exposes member activity without consent. | `TITHE-UI-SPEC-2026-08-11.md:1153` | NEVER EXPLICITLY APPROVED | DEC-090 lists Community rulings (no share to circle; departures are silent) but not consent. Dormant at launch (DEC-037). On record elsewhere, not in the log: REG:571-572 (K.8, K.9: what is public, and who can read it). Card U-22. | no |
| S-180 | No competitive productivity mechanics; no leaderboard mentality. | `TITHE-UI-SPEC-2026-08-11.md:1154` | ALREADY APPROVED | DEC-007. | no |

### 16. Tab 5 — Settings

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-181 | Settings' sections: Schedules, Calendar, Account, Subscription, Tithe Configuration, Habits, Audit, Session, Appearance, Legal. | `TITHE-UI-SPEC-2026-08-11.md:1160-1190` | CONFLICTING | In part. DEC-001 (dark only) leaves no Appearance choice; DEC-084 adds Manage subscription, Privacy Policy, Terms and Version rows. By reference, with different groups: PB:70 (Your Tithe, Shield, Practice, Notifications, Your data, Account). On record elsewhere, not in the log: REG:853 (remove the appearance switch), REG:536 (a "Session defaults" row never existed), REG:754 (the shipped Settings screen stays for launch). Code: no `appearance_mode` under `Tithe/` (verified by grep). Card U-20. | no |
| S-182 | Legal holds the Privacy Policy and the Terms. | `TITHE-UI-SPEC-2026-08-11.md:1188-1190` | ALREADY APPROVED | DEC-084, DEC-047 (the two web addresses keep their slugs). | no |
| S-183 | Account holds Sign out and Delete Account. | `TITHE-UI-SPEC-2026-08-11.md:1167-1169` | NEVER EXPLICITLY APPROVED | No row states it; DEC-092 (sign out during a running reclaim is handled explicitly) and DEC-107 (the remove-account dialog line goes to counsel) presuppose both. Handoff frame only: Sign out, Delete account, Delete failed (RM:32), not opened. Card U-20. | no |
| S-184 | Deletion copy describes what the product actually deletes, not what it intends to delete later. | `TITHE-UI-SPEC-2026-08-11.md:1171` | NEVER EXPLICITLY APPROVED | No row; DEC-091 (copy that could mislead is a release blocker) and DEC-107 are adjacent. On record elsewhere, not in the log: REG:794 (P-57, the failed-deletion title), REG:964 (deletion now covers the witness records). Card U-20. | no |
| S-185 | Tithe Configuration holds the selected path, the amount and the Fitness goals. | `TITHE-UI-SPEC-2026-08-11.md:1175-1178` | NEVER EXPLICITLY APPROVED | No row; DEC-079 (stakes under $10 move to $10) touches the amount. Handoff frame only: T9 Where it goes, T9f Fitness goal (RM:32), not opened. Card U-20. | yes |

Also in this section, extracted elsewhere: the Calendar row (1164-1165) is S-069.

### 17. Your Data

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-186 | "Your Data" is a high-priority Settings section: the single place where a member can understand every external data relationship, in the spirit of Oura's data transparency. | `TITHE-UI-SPEC-2026-08-11.md:1196-1199` | NEVER EXPLICITLY APPROVED | No row; frame U6 is first-update (DEC-039) and full data export is frozen (DEC-092). By reference: LAW:437-449, PB:70, DR:47. On record elsewhere, not in the log: REG:45 (C5), REG:556 (J.4), REG:567 (K.4). docs/FRAME-MAP.md says the "Your data" view is reachable only from the Debug router (not re-verified). Card U-20. | no |
| S-187 | Bank: show the connected institution, the transaction-level verification scope, what Tithe can read, what Tithe cannot do, and a disconnect. | `TITHE-UI-SPEC-2026-08-11.md:1210-1216` | NEVER EXPLICITLY APPROVED | No row; DEC-107 sends the remove-account dialog line to counsel. By reference: LAW:441-449. On record elsewhere, not in the log: REG:963 (C-3: "Remove linked accounts" now removes the bank items), FND:75. Card U-20. | yes |
| S-188 | Calendar: show the connection, its scope, a disconnect, and what happens to stored data. | `TITHE-UI-SPEC-2026-08-11.md:1220-1225` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:441-449. Card U-20. | yes |
| S-189 | Your Data includes a clear data-control entry point for Delete Account. | `TITHE-UI-SPEC-2026-08-11.md:1227-1228` | NEVER EXPLICITLY APPROVED | No row and no record found (grep). Card U-20. | no |

Also in this section, extracted elsewhere: Apple Health (1201-1208) is S-066; "Tithe does not move the member's money" (1218) is S-071.

### 18. Companion Surfaces

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-190 | The Apple Watch mirrors active sessions. | `TITHE-UI-SPEC-2026-08-11.md:1234-1235` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: X6 in four states, ready, reclaiming, reclaimed, not set up (RM:34), not opened. Card U-21. | no |
| S-191 | The Watch offers Begin only when onboarding is complete, a valid app selection exists and the phone can honour the request; it never lights an action the phone will reject. | `TITHE-UI-SPEC-2026-08-11.md:1237-1242` | NEVER EXPLICITLY APPROVED | No row states it; DEC-077 gives the principle for every entry point, and DEC-081 leaves the Health-read guard for Watch starts until after submission. On record elsewhere, not in the log: REG:1124 (P-185: the watch's line under a dimmed Begin), FND:95. Code: `Tithe/Services/WatchSessionBridge.swift:76-78` and `Tithe/Services/BlockedApps.swift:99-100` (verified); one stated gap: Begin can be lit while the store is unavailable, and the phone then refuses (`Tithe/TitheApp.swift:336-344`, verified). Card U-09. | yes |
| S-192 | The widget is a Ledger snapshot. | `TITHE-UI-SPEC-2026-08-11.md:1244-1245` | NEVER EXPLICITLY APPROVED | No row; "ledger" is banned as an in-app word (DEC-008). Handoff frame only: X2 (RM:34), not opened. Code: `TitheWidgets/TitheWidgetsBundle.swift:168` (`LedgerWidgetView`, verified by grep). Card U-21. | no |
| S-193 | Widget numbers follow the same honesty rules as the app. | `TITHE-UI-SPEC-2026-08-11.md:1245` | ALREADY APPROVED | DEC-029, DEC-090. | no |
| S-194 | The Live Activity reflects the active session state from the lock screen. | `TITHE-UI-SPEC-2026-08-11.md:1247-1248` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: X1 (RM:34), not opened. On record elsewhere, not in the log: REG:910 (M3, keeping the Live Activity through earn back, waits for the first update), FND:92. Card U-21. | no |
| S-195 | The interface shown inside a shielded app is part of the product and is deliberately designed. | `TITHE-UI-SPEC-2026-08-11.md:1250-1252` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: X3 shield card (RM:34), not opened. On record elsewhere, not in the log: REG:46 (C6), REG:766 (P-48). docs/FRAME-MAP.md notes the extension can only set text, so it cannot match the drawn card (not re-verified). Card U-21. | yes |
| S-196 | The shield may carry Tithe identity, the current session state and path-aware context. | `TITHE-UI-SPEC-2026-08-11.md:1254-1256`, `:1258` | NEVER EXPLICITLY APPROVED | No row. Handoff frame only: X3 in three states, in session, scheduled, Fitness (RM:34), not opened. FND:94 lists what it does not show today. Card U-21. | yes |
| S-197 | The shield may carry a concise quote. | `TITHE-UI-SPEC-2026-08-11.md:1257` | SUPERSEDED | DEC-015 (its Supersedes cell names the shield quotes). | no |
| S-198 | The shield never becomes an engagement surface. | `TITHE-UI-SPEC-2026-08-11.md:1260` | ALREADY APPROVED | DEC-007, DEC-015. | no |

### 19. Universal Screen States

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-199 | Every relevant screen is designed and tested against six states (empty, unreadable, permission denied, carried, settled, light and dark); a design that works only with perfect data is incomplete. | `TITHE-UI-SPEC-2026-08-11.md:1266`, `:1498-1507` | CONFLICTING | In part. DEC-001 removes "light and dark"; DEC-039 schedules seven named universal frames (U1 to U7), which is a different list. By reference: LAW:453-479 gives a longer list; DR:52-53 keeps the six, with "light and dark" struck at DR:9. Card U-25. | no |
| S-200 | Empty: warm, no zero-filled dashboards, one useful action where appropriate. | `TITHE-UI-SPEC-2026-08-11.md:1268-1269` | ALREADY APPROVED | DEC-029; DEC-092 (the empty schedule board gets an add action). PB:58 gives every empty state a primary action. | no |
| S-201 | Unreadable is a state distinct from empty. | `TITHE-UI-SPEC-2026-08-11.md:1271-1275` | ALREADY APPROVED | DEC-029. | no |
| S-202 | Permission denied is cause-specific, actionable and never blaming. | `TITHE-UI-SPEC-2026-08-11.md:1277-1278` | NEVER EXPLICITLY APPROVED | DEC-023 covers "never blaming"; no row covers the rest. By reference: LAW:435. Card U-15. | yes |
| S-203 | Every standard surface supports light and dark; immersive session and consequence surfaces stay dark. | `TITHE-UI-SPEC-2026-08-11.md:1286-1288` | SUPERSEDED | DEC-001 (its Supersedes cell names line 1287). | no |

Also in this section, extracted elsewhere: Carried (1280-1281) is S-115 and S-030; Settled (1283-1284) is S-032.

### 20. Visual System

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-204 | Visual values, superseded as a set: type families and weights, capsule buttons, palette anchors, carried and settled colour roles, and elevation by surface tone, hairlines and spacing with one sanctioned shadow. | `TITHE-UI-SPEC-2026-08-11.md:1294-1298`, `:1302-1314`, `:1317-1323` | SUPERSEDED | DEC-054, DEC-049, DEC-059, DEC-055, DEC-027 (no hairlines and no shadows at all), DEC-001, DEC-057. DEC-032 restates the capsule rule. | no |
| S-205 | Micro labels are never created simply to fill a hierarchy slot. | `TITHE-UI-SPEC-2026-08-11.md:1299-1300` | ALREADY APPROVED | DEC-022; DEC-054 (Futura for eyebrows and tab labels only). LAW:296-300 says the same. | no |
| S-206 | No automatic red-for-negative or green-for-success behaviour. | `TITHE-UI-SPEC-2026-08-11.md:1315` | ALREADY APPROVED | DEC-048 (red is never a money or warning colour), DEC-049 (state is told by opacity). DEC-057's red-glass destructive pill is the one red action the log allows. | no |
| S-207 | Numbers are always digit-grouped. | `TITHE-UI-SPEC-2026-08-11.md:1325-1326` | NEVER EXPLICITLY APPROVED | No row. By reference: PB:76, DR:33. Code: not checked. Card U-01. | no |
| S-208 | Durations read in the form "2h 30m". | `TITHE-UI-SPEC-2026-08-11.md:1328-1329` | ALREADY APPROVED | DEC-090 ("1h 27m"). | no |

Also in this section, extracted elsewhere: no punctuation-heavy constructions (1331) is S-099.

### 21. UI Composition Laws

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-209 | Copy handles meaning: words are used when the interface cannot communicate the idea on its own. | `TITHE-UI-SPEC-2026-08-11.md:1339-1340` | ALREADY APPROVED | DEC-022. | no |
| S-210 | Typography handles hierarchy: large numbers carry the visual weight where the number is the value. | `TITHE-UI-SPEC-2026-08-11.md:1342-1343` | ALREADY APPROVED | DEC-024 (hierarchy is size and weight, then spacing), DEC-028, DEC-054. | no |
| S-211 | Spacing handles relationships: closer elements belong together; more space signals a new concept. | `TITHE-UI-SPEC-2026-08-11.md:1345-1346` | ALREADY APPROVED | DEC-027, DEC-024, DEC-055. | no |
| S-212 | Cards are used only when information truly forms a separate conceptual unit; not every piece of information is carded. | `TITHE-UI-SPEC-2026-08-11.md:1348-1350` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:251-261, DR:32. Card U-01. | no |
| S-213 | Icons are used only when they improve comprehension or navigation, never as decoration. | `TITHE-UI-SPEC-2026-08-11.md:1352-1354` | NEVER EXPLICITLY APPROVED | No row; DEC-092 freezes Lucide icons for this release. By reference: LAW:302-308, DR:32. Card U-01. | no |

Also in this section, extracted elsewhere: punctuation and the middle dot (1356-1358) are S-099 and S-100.

### 22. Dashboard-Specific Scope Guardrail

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-214 | Home never permanently renders all available dashboard material simply because the backend exposes it: no permanent modules for greeting or presence, method context, miscellaneous stats, weekly recap, Audit, Habits, Ledger summary, upcoming schedule or Community preview; each may surface contextually. | `TITHE-UI-SPEC-2026-08-11.md:1364-1377` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:336-348. On record elsewhere, not in the log: REG:31 (B6), REG:234-240 (G1: the trial-ending notice was commissioned as a contextual module under this section; DEC-084 still wants that notice planned). Card U-19. | no |
| S-215 | The default test for a Home module: does the member need this now, or does it materially show what their attention has produced? If neither, it belongs elsewhere. | `TITHE-UI-SPEC-2026-08-11.md:1379-1382` | NEVER EXPLICITLY APPROVED | No row. By reference: LAW:200. On record elsewhere, not in the log: REG:739. Card U-19. | no |

### 23. Final Home Blueprint

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-216 | The four Home blueprints (default, carried, active session, unresolved Future obligation) fix the order of elements on the page. | `TITHE-UI-SPEC-2026-08-11.md:1388-1483` | SUPERSEDED | DEC-026, DEC-097 (Home is the handoff's fourteen states, RM:26); DEC-069 (the button). The tab row matches DEC-061. | no |
| S-217 | With a carried Fitness obligation the start button stays on Home, above the carried card. | `TITHE-UI-SPEC-2026-08-11.md:1428-1438` | CONFLICTING | Two readings against DEC-077, which hides "Start reclaiming" while an earn-back is locked: the spec's carried state (a multi-day remainder, apps open) may or may not be what DEC-077 calls a locked earn-back. Handoff frame only: H11 Carried, H12 Carried alert (RM:26), not opened. On record elsewhere, not in the log: REG:947 (P-124a, the refusal line for an unmoved Tithe). Code today draws what the spec draws: the carried card sits under the "Start reclaiming" button (`Tithe/Screens/Redesign/HomeIdleScreen.swift:13-17`, verified); whether the button starts a session in that state was not checked. Card U-06. | yes |

### 24. The Three Questions Before Diverging

| Rule ID | Rule | Spec line(s) | Class | Decision row(s) or reason | Founder-gated |
|---|---|---|---|---|---|
| S-218 | Before adding or changing any surface, ask whether it is deciding or reflecting: decision surfaces may use consequence and unlock language; reflective surfaces use reclamation and redirection language. | `TITHE-UI-SPEC-2026-08-11.md:1487-1493` | CONFLICTING | In part. DEC-046 bans "unlock"; DEC-062 supplies the consequence words (End early, Redirect, Earn back, Move, Give). DEC-022 is a different "three-question test", for copy only; the two share a name. Card U-25. | no |

Also in this section, extracted elsewhere: question two, honest numbers (1495-1496), is S-021; question three, the states (1498-1507), is S-199.

### What this version locks (lines 1511 to 1526)

The spec closes with fourteen bullets. Each restates a rule already extracted above; none is
counted twice.

| Spec line | Bullet, in brief | Extracted as |
|---|---|---|
| `TITHE-UI-SPEC-2026-08-11.md:1513` | Future, Fitness and Philanthropy are equal peers in that order | S-006, S-014 |
| `TITHE-UI-SPEC-2026-08-11.md:1514` | "Reclaimed" is the word for time returned | S-029 |
| `TITHE-UI-SPEC-2026-08-11.md:1515` | "Carried" is an open Fitness obligation | S-030 |
| `TITHE-UI-SPEC-2026-08-11.md:1516` | "Settled" is resolution and recedes | S-031, S-032 |
| `TITHE-UI-SPEC-2026-08-11.md:1517` | Home is doorway and record, not an index of features | S-095 |
| `TITHE-UI-SPEC-2026-08-11.md:1518` | Current operational state outranks reflective information | S-108, S-146 |
| `TITHE-UI-SPEC-2026-08-11.md:1519` | Monthly reclaimed time is the strongest persistent Home metric | S-122 |
| `TITHE-UI-SPEC-2026-08-11.md:1520` | Where It Redirects shows only used paths, in native units | S-132, S-134 |
| `TITHE-UI-SPEC-2026-08-11.md:1521` | Clarity contributes at most one insight to Home | S-137 |
| `TITHE-UI-SPEC-2026-08-11.md:1522` | Typography, spacing and widgets do the structural work; copy stays minimal | S-098, S-210, S-211 |
| `TITHE-UI-SPEC-2026-08-11.md:1523` | No middle-dot separators anywhere | S-100 |
| `TITHE-UI-SPEC-2026-08-11.md:1524` | No zeros merely to fill empty cards | S-023, S-102 |
| `TITHE-UI-SPEC-2026-08-11.md:1525` | No invented standards or behavioural conclusions | S-022 |
| `TITHE-UI-SPEC-2026-08-11.md:1526` | No celebration hierarchy between completion and carrying | S-020 |

## 3. Proposed decision cards

25 cards, most consequential first, after one card (U-01) that changes how much the others
have to settle. Each groups related rules. Every card offers "Lock it as written" and "Retire
it". A recommendation is marked only on a card that is not founder-gated, and only where an
ACTIVE row or the code already makes one option the status quo. Locking a rule records it;
it approves no code (DEC-082).

### U-01. Rules that stand only by reference

**Question.** Many of the spec's rules have no row of their own but are restated in two documents that ACTIVE rows keep in force, the design law (DEC-089) and the handoff folder (DEC-026): do those rules stand by reference, or does each need its own row?

**The spec's rules.**

- S-021 (`TITHE-UI-SPEC-2026-08-11.md:69`, `:1495-1496`): No number appears unless Tithe can truthfully compute it from available data.
- S-022 (`TITHE-UI-SPEC-2026-08-11.md:71-77`, `:1525`): Tithe never fabricates standards, savings, lifetime figures, monthly figures or behavioural conclusions.
- S-024 (`TITHE-UI-SPEC-2026-08-11.md:89`): Terminology is used consistently across product, notifications, companion surfaces and support copy.
- S-025 (`TITHE-UI-SPEC-2026-08-11.md:93`): The person using Tithe is the "Member".
- S-038 (`TITHE-UI-SPEC-2026-08-11.md:148-166`): The loop: choose apps and duration, Begin, apps are shielded and the clock begins; either the clock completes (session recorded, time reclaimed) or the member exits early, confirms, and the Tithe goes to Future, Fitness or Philanthropy.
- S-078 (`TITHE-UI-SPEC-2026-08-11.md:351-355`): Steps 6B and 6C: the chosen mechanism is made concrete and the commitment is made explicit before any permission or money configuration.
- S-124 (`TITHE-UI-SPEC-2026-08-11.md:635`): A month comparison appears only when valid sessions exist in both months.
- S-145 (`TITHE-UI-SPEC-2026-08-11.md:843-850`): Imagery evokes the life attention returns to, never productivity tropes (generic laptops, Pomodoro imagery, "digital detox" iconography, phone prohibition signs, productivity desk clichés).
- S-174 (`TITHE-UI-SPEC-2026-08-11.md:1131-1132`): Observed session behaviour may deepen Clarity later; nothing is designed around the unsupported claim that Tithe automatically "discovers patterns after a week".
- S-207 (`TITHE-UI-SPEC-2026-08-11.md:1325-1326`): Numbers are always digit-grouped.
- S-212 (`TITHE-UI-SPEC-2026-08-11.md:1348-1350`): Cards are used only when information truly forms a separate conceptual unit; not every piece of information is carded.
- S-213 (`TITHE-UI-SPEC-2026-08-11.md:1352-1354`): Icons are used only when they improve comprehension or navigation, never as decoration.

**What is on record.**

- The design law (`.planning/design/design-law.md`, dated 18 September 2026) is the founder's own document, and DEC-089 says it "stays the principle document". It restates most of the spec's principles, sometimes in different words (Home's three questions, LAW:314-320; the list of universal states, LAW:453-479).
- The handoff folder holds `Design Rules.md`, whose first line reads "binding design rules (from UI Flow & Product Design Specification, build 28, Aug 2026)". It is a digest of this spec. It strikes four of its own lines (DR:5-10) and says the Playbook wins where the two disagree. Retiring the spec under DEC-108 does not retire that digest.
- `CLAUDE.md` on this branch lists the handoff fifth in its order of authority, as "the binding design spec", below `docs/DECISIONS.md`. DEC-094 says nothing else becomes a competing authority.
- These 12 rules have no other card. 40 more rules in the cards below carry the same "By reference" note, so the answer here also changes how much those cards have to settle.

**Options.**

- A. Lock it as written: a rule restated in the design law or the handoff stands by reference, and each is lifted into the log as a row that cites the document and line.
- B. Retire it: these rules live only where the design law and the Playbook state them; no rows are added, and `Design Rules.md` is marked retired with the spec.
- C. Lift only what the design law states (her own document); treat `Design Rules.md` as retired with the spec.
- D. Brief me: one page with these rules, each beside the sentence from the design law or the handoff.

**Founder-gated.** In part. Two of them touch gated areas (S-038, S-078). Answering this card records a rule; it approves no change to code (DEC-082).

**Recommendation.** None. This is a question about authority (DEC-094), not a status quo to read off.

### U-02. Future: how a transfer is confirmed

**Question.** After ending early on Future, does the member get back in by entering the amount from memory and attesting at once (the spec), or under the later rulings on record?

**The spec's rules.**

- S-041 (`TITHE-UI-SPEC-2026-08-11.md:170`, `:1030-1033`): Future: the member returns to Tithe, enters the amount from memory, deliberately attests, and regains access.
- S-042 (`TITHE-UI-SPEC-2026-08-11.md:171`, `:1034`): Future: Tithe verifies the transfer after the fact, through Plaid transaction data.
- S-070 (`TITHE-UI-SPEC-2026-08-11.md:301-302`): The bank connection serves Future verification only: Tithe observes the transaction-level data needed to verify member-initiated transfers.

**What is on record.**

- REG:362-374, 13 August 2026, her words: "Tithe verifies the transfer afterward, read-only, through Plaid data the user consented to share."
- REG:770 and REG:776, 19 September 2026: once the 7-day window has passed the member may confirm on their word; "no cap on attestations".
- REG:892, 29 September 2026: a settled transfer reads "moved to %@" with "On your word" when attested, and "reached %@" with "Settled" when matched.
- DEC-082 lists "Confirm on my word" (C18) among the briefs owed, with nothing approved. DEC-083 is PENDING.
- Code: not checked. REG:1036 describes `ObligationPolicy.attest` as allowing attestation only after the window (asserted there, not opened here).

**Options.**

- A. Lock it as written: attest on return, amount from memory, verification later.
- B. Retire it, and log the later rulings on record in its place (the witness checks first; the member may confirm on their word after the 7-day window).
- C. Brief me: fold this into the "Confirm on my word" brief already owed under DEC-082.

**Founder-gated.** Yes (money, settlement).

**Recommendation.** None (founder-gated).

### U-03. What Tithe may claim about money

**Question.** Should the log carry the rule that money is never described as reached or verified before the bank data supports it, with attested, pending and verified kept visibly apart?

**The spec's rules.**

- S-118 (`TITHE-UI-SPEC-2026-08-11.md:597-604`): A pending transfer shows a "TRANSFER PENDING" status, the amount as "on its way", a promise to update once it is verified, and an optional "View details".
- S-119 (`TITHE-UI-SPEC-2026-08-11.md:606`): Tithe never says money "reached" its destination until Plaid verification supports the claim.
- S-120 (`TITHE-UI-SPEC-2026-08-11.md:610-616`): A settled transfer reads as reached and verified, then recedes into history.
- S-133 (`TITHE-UI-SPEC-2026-08-11.md:701-705`): Pending and verified amounts stay distinguishable ("$200 verified", "$25 pending").
- S-162 (`TITHE-UI-SPEC-2026-08-11.md:1036-1039`): The design distinguishes attested from verified and never implies verification prematurely.

**What is on record.**

- By reference: LAW:149-153 ("Do not imply verification before verification has occurred"), DR:24, PB:32-34 (verified at 100%, settled at 85%, pending and attested at 70%).
- REG:892, 29 September 2026: her two forms for a settled transfer (see U-02).
- REG:491-508: the "Verified" wording was to ship only with a counsel notice. DEC-086 records that the wording "was cleared".
- FND:30 and FND:32 are open behaviour items on the pending and settled states. DEC-083 (delayed verification reads as pending) is PENDING.

**Options.**

- A. Lock it as written.
- B. Retire it; the design law's "Name the level of certainty" stays as the only statement.
- C. Lock it together with her 29 September wording for the two forms (REG:892).
- D. Brief me.

**Founder-gated.** Yes (money, settlement).

**Recommendation.** None (founder-gated).

### U-04. The HealthKit law

**Question.** Is the HealthKit law absolute at launch (no Fitness Tithe arms without a readable Health source), or does DEC-081's later date for scheduled, Watch and calendar starts stand?

**The spec's rules.**

- S-064 (`TITHE-UI-SPEC-2026-08-11.md:268-270`): HealthKit law: a Fitness Tithe never arms when Tithe cannot observe the required Health data; a member is never placed behind a movement requirement the product cannot verify.
- S-065 (`TITHE-UI-SPEC-2026-08-11.md:272-273`): If Health is unavailable, Fitness cannot be selected for an armed session.
- S-085 (`TITHE-UI-SPEC-2026-08-11.md:373-374`): Step 10, HealthKit priming appears for Fitness only.
- S-161 (`TITHE-UI-SPEC-2026-08-11.md:1023-1024`): If Health is unavailable at early exit, no movement lock is armed and the exit resolves as a plain early exit.

**What is on record.**

- DEC-081 (ACTIVE): "The Health-read guard for scheduled, Watch and calendar starts converts after submission."
- REG:794, 20 September 2026: Health is asked before a Fitness session starts and a decline starts nothing; the scheduled-block, Watch and calendar routes were left out: "Still open and NOT granted".
- REG:918, 30 September 2026: an early exit whose Health reading could not be verified routes to frame E9. REG:951 holds the line shown there (P-164).
- Code: a start by hand on Fitness without a verified Health read stops at a Health gate (`Tithe/Screens/SessionSetupView.swift:183-192`, verified). The scheduled, Watch and calendar routes were not checked.
- The spec's "plain early exit" (S-161) is not defined; REG:951 reads as apps open and nothing carried.

**Options.**

- A. Lock it as written, with no exception: the three routes are guarded before submission. This changes DEC-081's timing.
- B. Lock it with DEC-081's exception written into the row: sessions the member starts by hand are guarded at launch; scheduled, Watch and calendar starts follow after submission.
- C. Retire it as a law; DEC-081 alone stands.
- D. Brief me: what a member on Fitness meets today on each of the three routes.

**Founder-gated.** Yes (consequences, permissions).

**Recommendation.** None (founder-gated).

### U-05. Ending early on Fitness

**Question.** Which account of ending early on Fitness goes into the log: the spec's (two options, the gap split over 2 days, a way back always present) or the later one on record (earn back within 48 hours, carried from day 3, an alert at day 7, a ceiling at day 14)?

**The spec's rules.**

- S-011 (`TITHE-UI-SPEC-2026-08-11.md:32`): Fitness: a real movement goal must be completed, or the remaining requirement carries forward.
- S-043 (`TITHE-UI-SPEC-2026-08-11.md:174`, `:987-990`): Fitness: at early exit the member sees their live progress first ("6,400 of 10,000 steps").
- S-044 (`TITHE-UI-SPEC-2026-08-11.md:175-179`, `:992-998`): Fitness: the member chooses between two peer options, "Move to unlock now" and "Carry the gap forward".
- S-045 (`TITHE-UI-SPEC-2026-08-11.md:181`, `:994-996`): Fitness: if the member chooses movement now, apps stay shielded until the full requirement is met; progress refreshes from Health; unlock is automatic once the goal is reached.
- S-046 (`TITHE-UI-SPEC-2026-08-11.md:182`, `:998-1003`): Fitness: if the member carries, only the remaining gap carries, split across days (3,600 remaining becomes 1,800 steps a day for 2 days); the whole original goal is never carried again.
- S-158 (`TITHE-UI-SPEC-2026-08-11.md:1005-1012`): If the requirement is already met ("12,000 of 10,000 steps"), nothing carries forward, the member gets one action ("Unlock my apps"), and no decision screen is shown.
- S-159 (`TITHE-UI-SPEC-2026-08-11.md:1014-1018`): A factual line such as "Third early exit this week." may sit below the decision area, as context, not judgment.
- S-160 (`TITHE-UI-SPEC-2026-08-11.md:1020-1021`): "Continue session" always remains available as the way back.

**What is on record.**

- FOD:195 (FD-22, 10 September 2026): "2 / 7 / 14", with R10 (a carried debt closes once the Health total covers the gap) and R11 (the 48 hours start at the break).
- REG:553 (J.1): the exit is a two-card deck, "Carry it forward" and "Keep reclaiming". FOD:208 (FD-3): no extra escape hatch; "Keep reclaiming" is the return route.
- REG:802: the weekly Fitness break count is converted. REG:910: the Fitness decision screen, earn back's exit link and its restore after a force quit are converted; "Give instead" is deferred (also DEC-081).
- REG:1038: with no goal readable, earn back has no way out until the end time. DEC-091 says a shield failure must not leave a member trapped.
- DEC-092 (ACTIVE) already orders "the Fitness exit variants are finalized" before launch. DEC-046 bans "unlock" (two of the spec's labels); DEC-008 bans "exit" (the count line).

**Options.**

- A. Lock it as written.
- B. Retire it, and log the later rulings on record in its place (FD-22 with R10 and R11, J.1, FD-3).
- C. Brief me: settle it inside the DEC-092 item on the Fitness exit variants, with frames E6 to E8c beside the rules.

**Founder-gated.** Yes (consequences, shielding, recovery).

**Recommendation.** None (founder-gated).

### U-06. Home's order of states

**Question.** Should Home's order of states be locked as the spec lists it, or as the app runs it today, which departs from the list in three places?

**The spec's rules.**

- S-108 (`TITHE-UI-SPEC-2026-08-11.md:523-524`, `:1518`): An active session outranks reflective information on Home, and the interface becomes calmer, not more engaging.
- S-114 (`TITHE-UI-SPEC-2026-08-11.md:561`, `:865`): A carried Fitness requirement is operationally relevant: it sits high on Home, before reflective statistics, without displacing a critical system failure.
- S-116 (`TITHE-UI-SPEC-2026-08-11.md:579`, `:593`, `:1472-1483`): If the member must complete a transfer, that becomes the primary Home action and outranks the accumulated record.
- S-146 (`TITHE-UI-SPEC-2026-08-11.md:854-863`): Home state precedence: 1 critical Screen Time or shield failure, 2 outstanding action requiring the member, 3 active session, 4 starting-soon session, 5 newly reclaimed session state, 6 transfer verification state, 7 relevant upcoming session, 8 default session entry.
- S-217 (`TITHE-UI-SPEC-2026-08-11.md:1428-1438`): With a carried Fitness obligation the start button stays on Home, above the carried card.

**What is on record.**

- By reference: RM:26 ("Only one state renders; the resolver picks the highest that applies"), DR:37. FOD:138 (FD-115(f)) notes the order "now lives only in code".
- Code, `Tithe/Screens/Home/HomeStateResolver.swift:50-70` (verified): the spec's eight ranks, with three departures. An outstanding obligation does not displace a running session (`:52-57`). Unreadable ranks between pending and settled (`:64-67`; FND:33 asked for this). Pending and settled are ranked apart, and an empty state sits just above idle (`:64-69`). A carried Fitness obligation is a section of the page, not a state (`:19-22`), which agrees with the spec's line 865.
- DEC-077 (ACTIVE) hides "Start reclaiming" while an earn-back is locked. The spec keeps the start button with a carried obligation (S-217). Whether "carried" is "locked" is not stated in either.
- REG:892, 29 September 2026: "Home stays Home, the transfer is a card, and B4 opens as a sheet when the member taps it."

**Options.**

- A. Lock it as written: the eight ranks.
- B. Lock the order the app runs today: the eight ranks with the three departures above.
- C. Retire it: the handoff's fourteen Home states stand, with no written order in the log.
- D. Brief me, including whether a carried Fitness obligation hides the start button.

**Founder-gated.** Yes (shield failure, obligations).

**Recommendation.** None (founder-gated).

### U-07. The Screen Time gate

**Question.** When Screen Time access is lost, is the gate undismissable until access returns (the spec, and her 30 September answer), or does "Not now" get a real exit (DEC-092)?

**The spec's rules.**

- S-055 (`TITHE-UI-SPEC-2026-08-11.md:222-223`): The reauthorization gate is full-screen and undismissable whenever required Screen Time access is lost.
- S-056 (`TITHE-UI-SPEC-2026-08-11.md:225-231`): The gate's recovery state changes by cause (permission declined, restricted device, Apple Account issue, unknown authorization state), explains what is happening and gives the right next action.
- S-059 (`TITHE-UI-SPEC-2026-08-11.md:244-248`): Screen Time is the core shielding mechanic; without it the app is gated, and the copy says exactly what is missing and what to do.
- S-062 (`TITHE-UI-SPEC-2026-08-11.md:258-259`): The gate's actions vary by cause: Open Settings or Try again.
- S-063 (`TITHE-UI-SPEC-2026-08-11.md:261`): A "continue without blocking" option appears only if the product truly supports a meaningful non-shielded mode.

**What is on record.**

- REG:906, 30 September 2026, her words: "it should stay up until restored". `.planning/FOUNDER-FEEDBACK.md:94` lists that as still in force.
- DEC-092 (ACTIVE, 11 October 2026): "the Screen Time gate's 'Not now' gets a real exit" and "the revoked-member gate is redesigned". FND:90: "Not now" does nothing today.
- Code (verified): the cover cannot be dismissed (`Tithe/TitheApp.swift:856-864`); "Not now" is a no-op (`:888`); by a code comment dated 29 September the gate shows only for a member who never granted access, one whose access went off during a shielded session in the background, or a revoked membership (`:857-861`).
- REG:35 (B10): whether a "continue without blocking" mode exists was reopened and never ruled.

**Options.**

- A. Lock it as written: the gate cannot be dismissed, so "Not now" is removed rather than given an exit. This narrows DEC-092.
- B. Retire "undismissable": DEC-092 stands and "Not now" leaves the gate for a stated place.
- C. Brief me: where "a real exit" leads, set against her 30 September answer, with the gate's frames.

**Founder-gated.** Yes (permissions, shielding, recovery).

**Recommendation.** None (founder-gated).

### U-08. The gates before the tab bar

**Question.** Should the log state the order of the gates before the tab bar, and that a phone whose local store cannot open is blocked from everything?

**The spec's rules.**

- S-049 (`TITHE-UI-SPEC-2026-08-11.md:195-215`): Tithe is a sequence of full-screen gates before the tab bar, in this order: store unavailable, onboarding, authentication, subscription, app proper.
- S-050 (`TITHE-UI-SPEC-2026-08-11.md:197-202`): Gate 0: when the local database cannot open, a store-unavailable screen blocks everything, because a commitment must never run if it cannot be reliably recorded; the screen says so plainly, without technical overload.
- S-051 (`TITHE-UI-SPEC-2026-08-11.md:204-205`): Gate 1: onboarding is shown on first run and again after account deletion.

**What is on record.**

- The handoff has frames for each gate (RM:34: G0 Splash, G1 Storage, G2, G3, G5, G6), not opened; its inventory gives no order.
- DEC-091 (ACTIVE): "financial failures should prevent new obligations"; "a universal fail-closed rule is too broad". It does not name this gate.
- Code (verified): the order is store, onboarding, sign-in, paywall, tabs (`Tithe/TitheApp.swift:623-676`); a watch start is refused while the store is unavailable (`:341-344`).

**Options.**

- A. Lock it as written.
- B. Retire it.
- C. Brief me: Gate 0 set against DEC-091's wording.

**Founder-gated.** Yes (recovery, consequences, subscription).

**Recommendation.** None (founder-gated).

### U-09. No stake before onboarding is complete

**Question.** Should the log carry the onboarding law (no stake before onboarding is complete) and its Watch rule (Begin is lit only when the phone will honour it)?

**The spec's rules.**

- S-093 (`TITHE-UI-SPEC-2026-08-11.md:395-402`): Onboarding law: before onboarding is complete the member has agreed to no stake, so neither the Watch nor Calendar can begin a valid session, stale data cannot imply a commitment, and no session artifacts appear.
- S-191 (`TITHE-UI-SPEC-2026-08-11.md:1237-1242`): The Watch offers Begin only when onboarding is complete, a valid app selection exists and the phone can honour the request; it never lights an action the phone will reject.

**What is on record.**

- No ruling on the law itself was found in REG or FOD (grep). DEC-077 gives the principle for every entry point ("other entry points must also refuse an ineligible start"). DEC-081 leaves the Health-read guard for Watch starts until after submission.
- Code enforces the law (verified): `Tithe/Services/SessionService.swift:317-320` refuses a start, `:701-706` clears stale session state, `Tithe/Services/BlockedApps.swift:99-100` and `Tithe/Services/WatchSessionBridge.swift:76-78` keep Begin dark.
- One stated gap: Begin can be lit while the store is unavailable, and the phone then refuses (`Tithe/TitheApp.swift:336-344`, verified). FND:95 adds that a refused watch start gives no feedback and that a watch start has no subscription check (asserted there, not checked).

**Options.**

- A. Lock it as written.
- B. Retire it.
- C. Brief me: the two gaps above.

**Founder-gated.** Yes (consequences).

**Recommendation.** None (founder-gated).

### U-10. What must be true before Begin

**Question.** Before a session begins, is Begin disabled until a duration and at least one app are set (the spec), or does the button stay live and open the app picker (the later ruling on record)?

**The spec's rules.**

- S-080 (`TITHE-UI-SPEC-2026-08-11.md:360-361`, `:949-950`): Step 8, App selection uses Apple's native Family Activity picker, in onboarding and again in session setup.
- S-150 (`TITHE-UI-SPEC-2026-08-11.md:940-944`): Session setup requires a duration and at least one shielded app; Begin is enabled only when both are set.
- S-151 (`TITHE-UI-SPEC-2026-08-11.md:946-947`): Duration presets are 15, 25, 45 and 60 minutes, plus a custom wheel.
- S-152 (`TITHE-UI-SPEC-2026-08-11.md:952-958`): The selected Tithe is shown before Begin, so the member knows the consequence before committing.

**What is on record.**

- REG:794, 20 September 2026 (FD-103 option (a)): "Start reclaiming" stays enabled and a tap with no apps chosen opens the app picker.
- Code follows that ruling: the start tap opens the picker when no app is chosen (`Tithe/Screens/SessionSetupView.swift:183-192`, verified).
- FOD:121 (FD-104): she ordered the terms screen rethought as a walked sequence. PB:62 describes the current Terms frame (a pinned value and slider, rows beneath).
- DEC-083 (PENDING) prefers persistent terms with contextual confirmation, to be decided with the terms screen rethink. DEC-091 makes copy about financial consent a release blocker.
- DEC-092 and DEC-080 add two picker rules (clearing needs confirmation; essential apps are protected).

**Options.**

- A. Lock it as written.
- B. Retire the disabled Begin and the preset list; log the 20 September ruling, and keep "the Tithe is shown before Begin".
- C. Brief me: decide it with the terms screen rethink and DEC-083.

**Founder-gated.** Yes (shielding, consent to the consequence).

**Recommendation.** None (founder-gated).

### U-11. The running session

**Question.** Should the log state what the running session always shows (the countdown, the Tithe, where it goes, one route out) and that its timer survives backgrounding, a force quit and the lock screen?

**The spec's rules.**

- S-154 (`TITHE-UI-SPEC-2026-08-11.md:966-970`): The active session shows the countdown, the Tithe, the selected path and one route out.
- S-156 (`TITHE-UI-SPEC-2026-08-11.md:974-977`): The timer survives backgrounding, force quit and the lock screen.

**What is on record.**

- REG:917, 30 September 2026: "End early" and the stake's destination stay visible on every phone; "The board says ending is always available".
- DEC-082 lists "settle survives a kill" (C1) among the briefs owed, with nothing approved. FOD:169 and FND:98 record what is lost on a kill today (asserted there, not checked).
- DEC-015 keeps the session screen bare.

**Options.**

- A. Lock it as written.
- B. Retire it.
- C. Brief me: fold it into the "settle survives a kill" brief owed under DEC-082.

**Founder-gated.** Yes (shielding, recovery).

**Recommendation.** None (founder-gated).

### U-12. A schedule's own terms

**Question.** Does each schedule carry its own path and Tithe (the spec), or does every scheduled block end on the member's standing terms (DEC-090)?

**The spec's rules.**

- S-168 (`TITHE-UI-SPEC-2026-08-11.md:1095-1097`): Each schedule stores its own selected apps and duration.
- S-169 (`TITHE-UI-SPEC-2026-08-11.md:1098-1099`): Each schedule stores its own redirect path and Tithe configuration.

**What is on record.**

- DEC-090 (ACTIVE): "a scheduled block is a session, ended on standing terms".
- REG:768, 19 September 2026: the schedule editor's Method picker and amount field are removed, "nothing is shown in their place". FOD:147 (FD-119) holds her words on standing terms.
- Code: the schedule model still has `redirectMethod` and `redirectAmount` fields beside its times and app selection (`Tithe/Models/SchemaV5.swift:183-190`, verified). What reads them was not checked.
- DEC-083 (PENDING) leaves the shape of standing terms to the terms screen rethink.

**Options.**

- A. Lock it as written: a path and a Tithe per schedule. This reverses DEC-090 in part.
- B. Retire the per-schedule path and Tithe; keep per-schedule apps and duration; DEC-090 stands.
- C. Brief me.

**Founder-gated.** Yes (consequences).

**Recommendation.** None (founder-gated). DEC-090 is the ACTIVE row.

### U-13. Floors and the one place they live

**Question.** Which Fitness floors go into the log for calories and workouts, and should "one authority for the $10 to $200 bounds" be a row?

**The spec's rules.**

- S-083 (`TITHE-UI-SPEC-2026-08-11.md:366-368`): `TitheAmountPolicy` is the single authority for the bounds; neither number is written as a literal anywhere else.
- S-088 (`TITHE-UI-SPEC-2026-08-11.md:383-384`): Fitness floors: 350 active calories and 1 workout.

**What is on record.**

- DEC-090 (ACTIVE) rules steps (8,000 to 30,000) and minutes (30 to 180) only.
- The spec says 350 active calories and 1 workout. The code runs calories 100 to 1,500 and workouts 1 to 5, under a comment that reads "recommended defaults, founder may veto" (`Tithe/Services/OnboardingStore.swift:55-59`, verified). No record of 350 was found in REG or FOD (grep).
- `TitheAmountPolicy` holds the $10 and $200 bounds in one place (`Tithe/Services/OnboardingStore.swift:25-27`, verified). REG:280-284 records the second, hard-coded clamp that once sat beside it.

**Options.**

- A. Lock it as written: 350 calories, 1 workout, one authority for the bounds.
- B. Lock what the code runs: calories 100 to 1,500, workouts 1 to 5, one authority for the bounds.
- C. Retire it: calories and workouts stay unruled.
- D. Brief me.

**Founder-gated.** Yes (the terms of a consequence).

**Recommendation.** None (founder-gated).

### U-14. Rules for features that are not live

**Question.** For features that are coming soon or frozen at launch (Philanthropy, the monthly standard), are the spec's rules locked now, retired, or parked with the feature?

**The spec's rules.**

- S-012 (`TITHE-UI-SPEC-2026-08-11.md:33`): Philanthropy: real money is donated to a charity.
- S-047 (`TITHE-UI-SPEC-2026-08-11.md:185-188`, `:1043`): Philanthropy: the committed amount is shown, the member completes the donation through Every.org, returns through the deep link, and apps unlock.
- S-048 (`TITHE-UI-SPEC-2026-08-11.md:189`, `:1044-1045`): Philanthropy: the obligation enters the Ledger and settles there; prior unsettled donations may also be fulfilled from the Ledger.
- S-130 (`TITHE-UI-SPEC-2026-08-11.md:669-677`): If a monthly standard exists it sits below reclaimed time ("42 / 60 hours", a progress indicator, hours remaining), visually subordinate, never in a heavy card.

**What is on record.**

- DEC-040 and DEC-105 (ACTIVE): Philanthropy is coming soon at launch. DEC-092 (ACTIVE) freezes member-set monthly standards for this release. DEC-081 parks the charity hand-off kill case and defers "Give instead".
- `docs/PLAN.md` already parks the gift sheet, the 7 day gift deadline and "Give instead" until Philanthropy turns on.
- REG:1036: letting a member settle a gift on their word the same day is "a money-path change for her to convert". REG:902 and REG:956 hold two gift rulings made under her delegation.

**Options.**

- A. Lock it as written now.
- B. Retire it.
- C. Park each rule with its feature: an explicit deferred status in the log, asked again when the feature turns on.

**Founder-gated.** Yes for the three Philanthropy rows (money); no for the monthly standard.

**Recommendation.** None (founder-gated).

### U-15. Permissions and connections

**Question.** Should the log carry the spec's permission rules: every permission is primed and has an honest denied state, notifications never gate the app, and a missing calendar or bank connection disables only what depends on it?

**The spec's rules.**

- S-058 (`TITHE-UI-SPEC-2026-08-11.md:240`): Every permission has an intentional priming screen and, where applicable, an honest denial and recovery state.
- S-068 (`TITHE-UI-SPEC-2026-08-11.md:288-289`): If notifications are unavailable the product degrades quietly; notifications never gate the app.
- S-069 (`TITHE-UI-SPEC-2026-08-11.md:293-297`, `:1164-1165`): Calendar access serves scheduled and meeting-aware sessions; if unavailable, calendar-based automation is disabled and Settings shows the connection state truthfully, with honest disconnect language.
- S-072 (`TITHE-UI-SPEC-2026-08-11.md:304-305`): If the bank connection is unavailable, Future setup cannot complete.
- S-079 (`TITHE-UI-SPEC-2026-08-11.md:357-358`): Step 7, Screen Time priming: explain why access is needed, then trigger Apple's permission surface.
- S-084 (`TITHE-UI-SPEC-2026-08-11.md:370-371`): Step 9B, Link accounts appears for Future only and uses Plaid linking.
- S-089 (`TITHE-UI-SPEC-2026-08-11.md:386-387`): Step 12, Notification priming: a contextual explanation before the system prompt.
- S-202 (`TITHE-UI-SPEC-2026-08-11.md:1277-1278`): Permission denied is cause-specific, actionable and never blaming.

**What is on record.**

- By reference: LAW:420-449 (ask only when the value is clear; explain a denial without pressure; never imply access is required where the product works without it). The handoff has the frames (RM:24: 23 to 26; RM:30: D3), not opened.
- REG:82-89 and REG:104-110: the notification step's promise, and the part of it that was cut. FOD:213 (FD-9): the Schedule calendar takeover stands as drawn.

**Options.**

- A. Lock it as written.
- B. Retire it; the design law's section 8 stays as the statement.
- C. Brief me.

**Founder-gated.** Yes (permissions).

**Recommendation.** None (founder-gated).

### U-16. Carried, Settled, Shielded

**Question.** Are "Carried", "Settled" and "Shielded" the product's words, now that DEC-062 names the Fitness mechanism "Earn back"?

**The spec's rules.**

- S-028 (`TITHE-UI-SPEC-2026-08-11.md:96`): Apps made inaccessible are "Shielded".
- S-030 (`TITHE-UI-SPEC-2026-08-11.md:98`, `:126-132`, `:1515`): The remaining Fitness obligation is "Carried": the obligation stays open and moves forward.
- S-031 (`TITHE-UI-SPEC-2026-08-11.md:99`, `:134-135`): A fulfilled obligation is "Settled".

**What is on record.**

- By reference: LAW:41-49 makes "Carried" and "Settled" canonical. LAW:65-69 says the word for apps made inaccessible "remains under review"; FOD:138 (FD-115(a)) carries that as open.
- The handoff draws E7 Earn back and E8 Carried as two frames (RM:28), and PB:32-34 uses carried and settled as state names.
- Code ships all three (verified by grep): "Carried" at `Tithe/Screens/Redesign/ConsequenceScreens.swift:194`, "Shielded" at `Tithe/Screens/Redesign/ScheduleScreen.swift:520`, "Settled" at `Tithe/Screens/Redesign/HomeScreen.swift:1401`.

**Options.**

- A. Lock it as written: all three.
- B. Lock "Carried" and "Settled"; leave "Shielded" open, as the design law does.
- C. Retire it.
- D. Brief me.

**Founder-gated.** No.

**Recommendation.** Status quo is B: the design law, kept by DEC-089, makes two of the words canonical and leaves the third open; the code ships all three. "Earn back" (DEC-062) and "Carried" already sit side by side as frames E7 and E8.

### U-17. One cue for every ending

**Question.** Should every way a session ends carry the same quiet sound and haptic, with completion marked no more strongly than carrying?

**The spec's rules.**

- S-020 (`TITHE-UI-SPEC-2026-08-11.md:66`, `:1051-1052`, `:1526`): Every session terminal gets the same quiet audio and haptic cue; completion is not celebrated more strongly than a carried obligation.

**What is on record.**

- REG:12 (A1) ratifies "one quiet cue for every terminal" and notes that a `.celebration` escape hatch "can eventually be removed".
- By reference: LAW:388-416 ("Completion is a state, not a victory"; "A haptic may confirm"), DR:21. DEC-023 bans celebration without naming the cue.
- Code: not checked.

**Options.**

- A. Lock it as written.
- B. Retire it.
- C. Brief me: what the app plays today at each ending.

**Founder-gated.** No.

**Recommendation.** Status quo is A, by the design law (DEC-089) and register A1. The code was not checked.

### U-18. The two sanctioned warm moments

**Question.** Does the product keep two sanctioned warm moments, onboarding's Completion screen and a Founding Member Acknowledgment, against DEC-023's "no celebration"?

**The spec's rules.**

- S-057 (`TITHE-UI-SPEC-2026-08-11.md:233-234`): A Founding Member Acknowledgment is shown full-screen, once, to the early cohort, as a sanctioned warmer brand moment.
- S-091 (`TITHE-UI-SPEC-2026-08-11.md:392-393`): Step 14, Completion is the one sanctioned celebratory onboarding moment.

**What is on record.**

- DEC-038 (ACTIVE) keeps frame 39 Enter as drawn; DEC-069 makes "Take Your Tithe" the final onboarding action; DEC-022 exempts onboarding from the copy critique only.
- Founding Member Acknowledgment: no row, no record in REG, FOD, the design law or the handoff (grep), and no Swift file under `Tithe/` contains "founding" (verified by grep).

**Options.**

- A. Lock it as written: both are sanctioned exceptions to DEC-023.
- B. Retire both as exceptions: 39 Enter stays as drawn but is not a celebration, and the Founding Member screen is dropped.
- C. Lock the Completion screen as the one exception; retire the Founding Member screen.
- D. Brief me.

**Founder-gated.** No.

**Recommendation.** For the Founding Member screen the status quo is that nothing is built and nothing is on record. Frame 39 stays as drawn under DEC-038; whether it counts as a celebration is hers to say.

### U-19. What Home contains

**Question.** Should the spec's rules for what Home contains be logged, or does Home follow the handoff's fourteen states and the design law?

**The spec's rules.**

- S-094 (`TITHE-UI-SPEC-2026-08-11.md:408-414`): Home is the reflective and operational heart: it answers what matters now, what attention has returned, and whether anything is still open.
- S-095 (`TITHE-UI-SPEC-2026-08-11.md:416-420`, `:1517`): Home is both the doorway into a new session and the highest-level reflection of accumulated value; it never becomes a table of contents for every feature.
- S-096 (`TITHE-UI-SPEC-2026-08-11.md:422-431`): Home surfaces something only when it is operational now, material accumulated value, or one genuinely useful insight; everything else lives elsewhere in the app.
- S-097 (`TITHE-UI-SPEC-2026-08-11.md:433-446`): NOW, RECORD and CONTEXT set Home's information priority and are never visible labels.
- S-105 (`TITHE-UI-SPEC-2026-08-11.md:500`): Home carries no "View schedule" link, because the Schedule tab is always in the bar.
- S-106 (`TITHE-UI-SPEC-2026-08-11.md:504-519`): There is no permanent "Next Session" module; an upcoming session surfaces only when relevant, and its timing grows more prominent when it is imminent.
- S-107 (`TITHE-UI-SPEC-2026-08-11.md:512-517`, `:531-535`, `:1455-1466`): An upcoming or active session shows a compact terms component (apps shielded; the Tithe and where it goes if ended early) with a "View terms" action.
- S-117 (`TITHE-UI-SPEC-2026-08-11.md:588-591`): The time reclaimed from that session may appear beneath the outstanding transfer.
- S-122 (`TITHE-UI-SPEC-2026-08-11.md:621-626`, `:1519`): Reclaimed time this month is the dominant persistent Home metric.
- S-131 (`TITHE-UI-SPEC-2026-08-11.md:683-686`): The section "WHERE IT REDIRECTS" stays labelled, because the heading explains how otherwise unlike metrics relate.
- S-137 (`TITHE-UI-SPEC-2026-08-11.md:756-766`, `:1521`): Home shows at most one insight, never separate weekly recap, audit, habit, stats, method and Ledger summary modules all at once.
- S-138 (`TITHE-UI-SPEC-2026-08-11.md:774`): Tapping the insight routes to Clarity.
- S-140 (`TITHE-UI-SPEC-2026-08-11.md:787-797`): No permanent Home card states the member's current path; the method shows only where relevant (session setup, an open obligation, the accumulated record).
- S-214 (`TITHE-UI-SPEC-2026-08-11.md:1364-1377`): Home never permanently renders all available dashboard material simply because the backend exposes it: no permanent modules for greeting or presence, method context, miscellaneous stats, weekly recap, Audit, Habits, Ledger summary, upcoming schedule or Community preview; each may surface contextually.
- S-215 (`TITHE-UI-SPEC-2026-08-11.md:1379-1382`): The default test for a Home module: does the member need this now, or does it materially show what their attention has produced? If neither, it belongs elsewhere.

**What is on record.**

- DEC-026 (ACTIVE) binds the Home frames H1 to H12 (RM:26). The design law's section 5 (LAW:312-354) states Home's principle in its own words.
- Three versions of Home's "three questions" exist: the spec's (S-094), the design law's (LAW:314-320) and her 18 September ruling's (REG:739). FOD:138 (FD-115(d)) carries the difference as open.
- Code today (`Tithe/Screens/Redesign/HomeIdleScreen.swift:10-22`, verified): idle Home draws, in order, the photograph and date, a headline and "Start reclaiming", a carried card under the button when one exists, the record with its month comparison, "Where it redirects", one insight line and an Upcoming card. Each is absent rather than zero.
- FOD:43 (FD-32, 13 September 2026, "founder aligned") retired the redirect tiles, the upcoming cell and the insight from Home under the earlier prototype. The handoff's H11 frame, as the code comment describes it, has them again, and step 2 built them (REG:896), so that entry is overtaken.
- REG:732-735: her 18 September rulings on the imminent state, the day's rows and the zero-state headline. REG:735 keeps the headline for a true zero-state; the code draws one on idle Home.

**Options.**

- A. Lock it as written.
- B. Retire it: Home is the handoff's fourteen states under the design law's section 5.
- C. Lock the four rules the app already follows (S-122, S-131, S-137, S-106) and retire the rest.
- D. Brief me: the three versions of the three questions side by side.

**Founder-gated.** No.

**Recommendation.** For the built modules the status quo is C: the code, built to the handoff's frames (DEC-026), already shows the record, "Where it redirects" only when used, at most one insight and an upcoming session only when one exists. None on which wording of Home's three questions stands.

### U-20. Settings and Your Data

**Question.** Should Settings follow the spec's section list and its "Your Data" section, or the handoff's six groups, with Your Data's contents in the first update?

**The spec's rules.**

- S-066 (`TITHE-UI-SPEC-2026-08-11.md:275-281`, `:1201-1208`): Settings shows Health's state: connected, denied, never asked, what Tithe reads, why, and a Settings recovery action.
- S-141 (`TITHE-UI-SPEC-2026-08-11.md:799`): Settings owns persistent configuration.
- S-181 (`TITHE-UI-SPEC-2026-08-11.md:1160-1190`): Settings' sections: Schedules, Calendar, Account, Subscription, Tithe Configuration, Habits, Audit, Session, Appearance, Legal.
- S-183 (`TITHE-UI-SPEC-2026-08-11.md:1167-1169`): Account holds Sign out and Delete Account.
- S-184 (`TITHE-UI-SPEC-2026-08-11.md:1171`): Deletion copy describes what the product actually deletes, not what it intends to delete later.
- S-185 (`TITHE-UI-SPEC-2026-08-11.md:1175-1178`): Tithe Configuration holds the selected path, the amount and the Fitness goals.
- S-186 (`TITHE-UI-SPEC-2026-08-11.md:1196-1199`): "Your Data" is a high-priority Settings section: the single place where a member can understand every external data relationship, in the spirit of Oura's data transparency.
- S-187 (`TITHE-UI-SPEC-2026-08-11.md:1210-1216`): Bank: show the connected institution, the transaction-level verification scope, what Tithe can read, what Tithe cannot do, and a disconnect.
- S-188 (`TITHE-UI-SPEC-2026-08-11.md:1220-1225`): Calendar: show the connection, its scope, a disconnect, and what happens to stored data.
- S-189 (`TITHE-UI-SPEC-2026-08-11.md:1227-1228`): Your Data includes a clear data-control entry point for Delete Account.

**What is on record.**

- By reference: PB:70 groups Settings as Your Tithe, Shield, Practice, Notifications, Your data, Account. RM:32 lists the frames. `docs/FRAME-MAP.md` lists the live Settings screen as the shipped one, not the handoff's (not re-verified).
- DEC-001 (dark only) leaves no Appearance choice; REG:853 ordered the switch deleted, and no `appearance_mode` remains under `Tithe/` (verified by grep). DEC-084 adds four rows before submission.
- DEC-039 puts the unreadable "Your Data" frame (U6) in the first update; DEC-092 freezes full data export; REG:754 keeps the shipped Settings screen for launch.
- REG:1033: HealthKit does not reveal whether read access was denied, so the spec's "Denied" and "Never asked" cannot both be shown truthfully for reads (asserted there from Apple's documents).
- DEC-107 sends the remove-account dialog line to counsel.

**Options.**

- A. Lock it as written.
- B. Retire the section list in favour of the handoff's groups; keep "deletion copy says what is actually deleted" as a rule; park Your Data's contents with the first update.
- C. Brief me.

**Founder-gated.** In part: S-185, S-066, S-187 and S-188 touch money or permissions.

**Recommendation.** For the layout the status quo is B (DEC-026, DEC-001, DEC-084). None on the four gated rows.

### U-21. Watch, widget, Live Activity, shield

**Question.** Should the log say what each companion surface is for, or leave them to the handoff's frames?

**The spec's rules.**

- S-002 (`TITHE-UI-SPEC-2026-08-11.md:9-10`): Tithe is iPhone-first, with Apple Watch, widget, Live Activity and Screen Time shield companions.
- S-157 (`TITHE-UI-SPEC-2026-08-11.md:979`): Companion surfaces stay synchronized where technically supported.
- S-190 (`TITHE-UI-SPEC-2026-08-11.md:1234-1235`): The Apple Watch mirrors active sessions.
- S-192 (`TITHE-UI-SPEC-2026-08-11.md:1244-1245`): The widget is a Ledger snapshot.
- S-194 (`TITHE-UI-SPEC-2026-08-11.md:1247-1248`): The Live Activity reflects the active session state from the lock screen.
- S-195 (`TITHE-UI-SPEC-2026-08-11.md:1250-1252`): The interface shown inside a shielded app is part of the product and is deliberately designed.
- S-196 (`TITHE-UI-SPEC-2026-08-11.md:1254-1256`, `:1258`): The shield may carry Tithe identity, the current session state and path-aware context.

**What is on record.**

- The handoff has frames for all four (RM:34: X1 Live Activity, X2 widgets, X3 the shield card in three states, X6 the watch in four), not opened. Its words do not say what each surface is for.
- FND:92-95 lists open behaviour items on all four. REG:910: keeping the Live Activity through earn back waits for the first update.
- `docs/FRAME-MAP.md` notes the shield extension can set text only (not re-verified). "Ledger", the spec's word for the widget, is banned in-app by DEC-008.

**Options.**

- A. Lock it as written.
- B. Retire it in favour of frames X1 to X6.
- C. Brief me.

**Founder-gated.** In part: S-195 and S-196 touch shielding.

**Recommendation.** For the look the status quo is B (DEC-026). None on the two shield rows.

### U-22. Consent in Community

**Question.** Should "nothing publishes, connects or exposes member activity without consent" be a standing rule now, while Community is a placeholder?

**The spec's rules.**

- S-179 (`TITHE-UI-SPEC-2026-08-11.md:1153`): Nothing publishes, connects or exposes member activity without consent.

**What is on record.**

- DEC-037 (ACTIVE): the tab is a placeholder at launch. DEC-092 freezes the Community spec for this release. DEC-090 lists Community rulings without naming consent.
- REG:571-572 (K.8, K.9): what a shared moment exposes (first name, duration, path label, timestamp) and who can read it.

**Options.**

- A. Lock it as written, now.
- B. Retire it.
- C. Park it with the Community spec.

**Founder-gated.** No.

**Recommendation.** None. No row and no code makes one option the status quo.

### U-23. What the Schedule tab is made of

**Question.** Which of the spec's Schedule parts stand: the month calendar, generated blocks and calendar sync, or the handoff's week board with those parts frozen?

**The spec's rules.**

- S-167 (`TITHE-UI-SPEC-2026-08-11.md:1087-1093`): Schedule's components: month calendar, recurring starting schedules, generated blocks informed by the Audit, calendar synchronization, a schedule editor, a schedule list.
- S-170 (`TITHE-UI-SPEC-2026-08-11.md:1103`): Calendar behaviour follows familiar interaction patterns rather than inventing new date mechanics.

**What is on record.**

- DEC-092 (ACTIVE) freezes starting schedule phase two, one-off dated sessions and two-way calendar sync, and defers calendar events on the grid. DEC-082 lists month view as a brief owed.
- By reference: PB:61 ("No Day/Week/Month control"), RM:30 (D1 Week board, D2, D3, D4).
- Code: the non-redesign branch still names `ScheduleMonthView` (`Tithe/TitheApp.swift:719`, verified).

**Options.**

- A. Lock it as written.
- B. Retire it: the week board and DEC-092's freezes stand.
- C. Brief me: wait for the month view brief already owed under DEC-082.

**Founder-gated.** No.

**Recommendation.** Status quo is B (DEC-026, DEC-092); the month view brief is still owed.

### U-24. Clarity and the Audit

**Question.** Should the spec's account of Clarity and the Audit be logged, or go to the audit and intake session DEC-076 already orders?

**The spec's rules.**

- S-171 (`TITHE-UI-SPEC-2026-08-11.md:1109-1110`): Clarity is the mirror: where members examine their own attention rather than merely operate Tithe.
- S-172 (`TITHE-UI-SPEC-2026-08-11.md:1112-1122`): The Audit flow covers platform selection, time assessment, trigger identification, emotional response, intended behavioural changes, values and goals, past audit detail, periodic check-ins and retake.
- S-173 (`TITHE-UI-SPEC-2026-08-11.md:1124-1129`): The Audit's output is an honest summary: when attention is most vulnerable, where it goes, which platforms dominate, what the member says matters, and optional recommended schedules.
- S-176 (`TITHE-UI-SPEC-2026-08-11.md:1137-1138`): Session History is the raw historical record.

**What is on record.**

- DEC-076 (ACTIVE): the audit and intake flows are refined in a separate session before launch, and its decisions merge back. DEC-086 makes "Three questions about where your attention already goes." final. DEC-092 freezes the Clarity capture screen.
- REG:564 (K.1): Clarity was rescoped as an active self-knowledge and planning system, not an analytics dashboard.

**Options.**

- A. Lock it as written.
- B. Retire it.
- C. Send it to the DEC-076 session as input.

**Founder-gated.** No.

**Recommendation.** Status quo is C (DEC-076).

### U-25. The spec's three questions and six states

**Question.** Does the spec's test for any new surface (deciding or reflecting; is every number honest; which state breaks it) stay as a rule?

**The spec's rules.**

- S-199 (`TITHE-UI-SPEC-2026-08-11.md:1266`, `:1498-1507`): Every relevant screen is designed and tested against six states (empty, unreadable, permission denied, carried, settled, light and dark); a design that works only with perfect data is incomplete.
- S-218 (`TITHE-UI-SPEC-2026-08-11.md:1487-1493`): Before adding or changing any surface, ask whether it is deciding or reflecting: decision surfaces may use consequence and unlock language; reflective surfaces use reclamation and redirection language.

**What is on record.**

- DEC-022 (ACTIVE) is a different "three-question test", for copy. Question one's "unlock language" uses a word DEC-046 bans. Question two restates DEC-029 in part (see S-021). Question three's list includes "light and dark", removed by DEC-001.
- By reference: LAW:453-479 lists ten states; DR:52-53 keeps the spec's six with one struck. DEC-039 schedules the seven universal frames.

**Options.**

- A. Lock it as written, with "unlock" and "light and dark" taken out.
- B. Retire it: DEC-022 tests copy, DEC-029 covers numbers, and the design law's section 9 lists the states.
- C. Brief me.

**Founder-gated.** No.

**Recommendation.** Status quo is B (DEC-022, DEC-029, DEC-046, DEC-001, and the design law under DEC-089).

### Conflicting rules that need no card

| Rule ID | Why no card |
|---|---|
| S-076 | In part. DEC-011 keeps the three as peers in name and order, but DEC-040 and DEC-105 make Philanthropy "coming soon" at launch, so two can be chosen; DEC-092 adds a back path to this screen. No card: the ACTIVE rows settle launch. |
| S-115 | In part. DEC-048 draws the earn-back track in red (as the shield accent, and never as "a money or warning colour"), and the handoff has a state named "Carried alert" (RM:26); DEC-070 and DEC-007 support the rest. By reference: LAW:396-398. No card: DEC-048 rules the colour; the day-7 alert belongs to U-05. |

## 4. Safe to lift without a card

These 73 rules only restate an ACTIVE row. No founder action is needed. Lifting them adds no
new decision: the row already governs. Where a row is narrower than the spec, the reason cell
in section 2 says what the row does not carry. 15 of them touch gated areas; restating a rule
changes nothing in code.

| Rule ID | Rule | ACTIVE row(s) named in section 2 |
|---|---|---|
| S-003 | Attention has inherent value that screens normally extract; Tithe lets a member redirect that value somewhere they chose in advance. | DEC-063, DEC-103, DEC-089 |
| S-004 | The three are Future (finances), Fitness (physical goals) and Philanthropy (a cause). | DEC-011, DEC-068 |
| S-006 | The three are peers; none is a better, more serious or more valuable use of attention. | DEC-011 |
| S-007 | A member shields distracting apps for a timed session; if the full session runs, the time was theirs. | DEC-090, DEC-102 |
| S-008 | If the member exits early, the Tithe they committed is redirected. | DEC-062, DEC-066, DEC-008 |
| S-009 | Future: the member transfers real money themselves. | DEC-090, DEC-018 |
| S-013 | Tithe does not keep the member's money. | DEC-018 |
| S-014 | Whenever all three appear, the order is Future, Fitness, Philanthropy. | DEC-011, DEC-068 |
| S-015 | The three are never reordered by usage, value, popularity or visual composition. | DEC-011 |
| S-016 | No path frames its consequence as punishment. | DEC-008, DEC-070 |
| S-017 | Acknowledge the act; never judge the person. | DEC-023 |
| S-018 | The accumulating record carries the emotional weight; Tithe notices, it does not cheer and does not scold. | DEC-023 |
| S-019 | Partial progress is stated as delivered value ("7,000 of 10,000 steps delivered.", not "You only completed 7,000 steps."). | DEC-023, DEC-090, DEC-021 |
| S-023 | Tithe never fabricates an average or shows a zero-value destination (no "$0 Philanthropy" for a member who never chose it); absence is preferable to false completeness. | DEC-029 |
| S-026 | Committed money or movement is the "Tithe". | DEC-020, DEC-062, DEC-066 |
| S-029 | Completed or protected time is "Reclaimed", the canonical word for time already returned to the member. | DEC-090, DEC-069 |
| S-032 | Settled states visually recede and are never celebratory ("a closed chapter", not "a win"). | DEC-023, DEC-026, DEC-049 |
| S-033 | Language to avoid: failure, winning, losing, fines, guilt. | DEC-046 |
| S-034 | Language to avoid: punishment, discipline scores. | DEC-008 |
| S-035 | Language to avoid: streak preservation. | DEC-019, DEC-046, DEC-007 |
| S-036 | "Owed" is avoided on the Fitness path. | DEC-046 |
| S-037 | Reclaimed stays true for a session that ended before its end time (a two-hour session ended at 1h 13m is 1h 13m reclaimed); delivered value is never erased. | DEC-090 |
| S-039 | Ending early always passes through a confirmation. | DEC-031, DEC-066, DEC-067 |
| S-040 | Future: the member moves the committed amount between their own accounts, in their own banking app. | DEC-090, DEC-018 |
| S-053 | Gate 3: a trial and subscription gate stands between sign-in and the app. | DEC-034, DEC-072 |
| S-054 | Gate 4: five primary tabs, labelled Home, Schedule, Clarity, Community, Settings (Home is the former Dashboard). | DEC-061 |
| S-060 | The line "Without access, there's nothing to hold." is redesigned before launch, because "hold" is no longer product language. | DEC-008 |
| S-067 | Notifications carry session-related events and reminders. | DEC-084 |
| S-071 | Tithe does not move the money. | DEC-090, DEC-018 |
| S-075 | Step 5B, How it works: the mechanic is explained in three steps. | DEC-013, DEC-036 |
| S-082 | The Tithe amount runs from $10 to $200. | DEC-020 |
| S-086 | Fitness supports four goal types: steps, active calories, exercise minutes, logged workouts. | DEC-030 |
| S-087 | Fitness floors: 8,000 steps and 30 exercise minutes. | DEC-090 |
| S-090 | Step 13, the paywall starts the trial. | DEC-034, DEC-084 |
| S-099 | Relationships are shown by type hierarchy, spacing, boundaries, surface and alignment, never by punctuation-heavy metadata strings. | DEC-027, DEC-024 |
| S-100 | Hard rule: no middle-dot separator anywhere in the UI. | DEC-027 |
| S-101 | No eyebrow by default; one appears only when it states something that cannot otherwise be inferred ("TRANSFER PENDING" yes, "SHIELD ACTIVE" no). | DEC-022, DEC-054 |
| S-102 | Empty modules disappear unless the empty state itself teaches or enables something useful; Home is never filled with zeroes for symmetry. | DEC-029 |
| S-103 | With no session running, the top of Home is the primary entry into session setup, and its button opens setup. | DEC-069, DEC-077 |
| S-109 | No prominent Home button during an active session; the member has already made the decision. | DEC-032 |
| S-110 | Tithe never creates another reason to remain in the app during a session. | DEC-007, DEC-015 |
| S-111 | Home distinguishes "there is nothing open" from "Tithe cannot currently determine whether something is open". | DEC-029 |
| S-112 | With nothing outstanding there is no permanent reassurance widget; silence is enough. | DEC-029 |
| S-113 | When history cannot be read, Home says so explicitly, offers recovery where available, and never presents missing data as an empty ledger or as "0h reclaimed", nor silently removes modules so the account looks new. | DEC-029, DEC-092, DEC-021 |
| S-121 | Settled states use no green success treatment and no celebratory motion. | DEC-023, DEC-049, DEC-031 |
| S-123 | The metric carries no extra heading (such as "Your Return") unless usability testing shows context is missing. | DEC-022 |
| S-126 | No red downward state: the comparison is information, not a grade. | DEC-048, DEC-023 |
| S-127 | Reclaimed time is the actual elapsed time the member's selected apps were successfully shielded inside a valid session; a partial session still counts. | DEC-090 |
| S-128 | That one definition holds across Home, Clarity, history, notifications, recaps and companion surfaces. | DEC-090 |
| S-129 | No monthly standard is rendered unless the product stores a real member-defined one; it is never fabricated for a design. | DEC-029, DEC-092 |
| S-132 | Only destinations the member has actually used are shown. | DEC-029 |
| S-134 | Fitness stays in its native unit and is never converted into dollars or an artificial score. | DEC-030 |
| S-135 | Unlike Fitness metrics are never summed into one invented number. | DEC-030, DEC-029 |
| S-139 | With too little data for a meaningful conclusion, no insight module is drawn and no placeholder takes its place. | DEC-029 |
| S-142 | A new member never sees a wall of zeros; metric modules appear only once they contain something real. | DEC-029 |
| S-153 | The active session is a full-screen immersive surface, always dark. | DEC-001, DEC-026 |
| S-155 | The primary escape is "End early". | DEC-062 |
| S-165 | Money terminals name the actual destination. | DEC-068 |
| S-166 | Schedule holds sessions that can begin themselves. | DEC-090, DEC-081 |
| S-175 | Habits: habit cards are tracked alongside sessions. | DEC-090 |
| S-177 | Community is presence, not performance. | DEC-090, DEC-007 |
| S-180 | No competitive productivity mechanics; no leaderboard mentality. | DEC-007 |
| S-182 | Legal holds the Privacy Policy and the Terms. | DEC-084, DEC-047 |
| S-193 | Widget numbers follow the same honesty rules as the app. | DEC-029, DEC-090 |
| S-198 | The shield never becomes an engagement surface. | DEC-007, DEC-015 |
| S-200 | Empty: warm, no zero-filled dashboards, one useful action where appropriate. | DEC-029, DEC-092 |
| S-201 | Unreadable is a state distinct from empty. | DEC-029 |
| S-205 | Micro labels are never created simply to fill a hierarchy slot. | DEC-022, DEC-054 |
| S-206 | No automatic red-for-negative or green-for-success behaviour. | DEC-048, DEC-049, DEC-057 |
| S-208 | Durations read in the form "2h 30m". | DEC-090 |
| S-209 | Copy handles meaning: words are used when the interface cannot communicate the idea on its own. | DEC-022 |
| S-210 | Typography handles hierarchy: large numbers carry the visual weight where the number is the value. | DEC-024, DEC-028, DEC-054 |
| S-211 | Spacing handles relationships: closer elements belong together; more space signals a new concept. | DEC-027, DEC-024, DEC-055 |

### Superseded: nothing to lift

These 27 rules are replaced by the ACTIVE rows named in section 2. They need no card and no
transfer; they are the part of the spec that is already retired.

S-001, S-005, S-010, S-027, S-052, S-061, S-073, S-074, S-077, S-081, S-092, S-098, S-104, S-125, S-136, S-143, S-144, S-147, S-148, S-149, S-163, S-164, S-178, S-197, S-203, S-204, S-216.

## 5. Not checked

- `.planning/FOUNDER-OPEN-DECISIONS.md` was not read end to end (214 lines, about 200,000 characters). It was searched for: attest, from memory, Founding, Continue without, Not now, Health-read guard, FD-108, onboarding complete, no stake, precedence, insight, lifecycle, escape hatch, Continue session, FD-3, FD-5, FD-8, FD-9, FD-22, FD-58, FD-104, FD-115, FD-119, month comparison, P-108, Your Data, View terms, widget, Live Activity, watch start, force quit, digit group, deletion copy, store unavailable, revoked-member, standing terms. A ruling there that none of those terms catches is not in this file.
- "No record found (grep)" means no hit for the terms tried, in REG and FOD only. It does not mean no ruling exists in a session transcript, the response sheet, or another planning file.
- The founder's response sheet of 2026-10-11 and her operating system report are not in the repo. The DEC rows that record them were taken as their record.
- Rulings quoted from REG and FOD were not traced back to their original source (session transcripts, her HTML and PDF files).
- Not opened: `docs/CLAUDE-REFERENCE.md`, `docs/COMPONENTS.md`, `TITHE.md`, `CONTEXT.md`, the `.planning/DECISIONS-*.md` files, the design system PDF, the handoff boards and screenshots. Frame names are from the handoff README and `docs/FRAME-MAP.md`; no frame was looked at.
- The copy register (`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv`) was searched by substring only. No row's status was read, so this file does not say whether any spec string is final. Counts are in the table below.
- Code not checked: what plays at each session terminal (S-020); whether onboarding shows again after account deletion (S-051); the reauthorization causes (S-056); the duration control (S-151); what reads the path and amount stored on a schedule (S-169); the scheduled, Watch and calendar start routes on Fitness (S-064); where a tap on the Home insight leads (S-138); digit grouping (S-207); what the app does when a member returns from a Future transfer (S-041); how the watch stays in sync (S-157); the contents of the view FRAME-MAP names `CelebrationScreen` (S-091).
- `docs/FRAME-MAP.md` statements repeated here (the "Your data" view is Debug-only; the shield extension sets text only) were not re-verified.
- Statements quoted from `Findings.md` (FND) are the handoff's findings as of 27 September 2026. Later work may have fixed some; none was re-checked.
- Code line numbers are from `mods/setup` at `f98b7ae4`. The launch lane `redesign-2026-09` may differ.
- The Implementation state table added to `docs/DECISIONS.md` during this audit was not read in full; it records how far a decision has got, not what was decided. Rows DEC-094 to DEC-108 were read before they were committed and only spot-checked afterwards.
- Nothing was built, run or tested. No state-changing git command was used.
- DEC-083 is PENDING and was not treated as a rule anywhere.
- Two classing calls a reader may want to overturn: a rule restated only in the design law or the handoff is classed NEVER EXPLICITLY APPROVED, not ALREADY APPROVED (card U-01 asks); and a spec string is classed SUPERSEDED by DEC-021, because the register, not the spec, is where a string becomes final.

### Spec strings: search counts only

Substring search, case-insensitive, on 2026-10-11. "Register rows" counts lines of the copy
register that contain the string; "source files" counts files under `Tithe/`,
`ShieldConfigExtension/`, `TitheWidgets/` and `TitheWatch/` that contain it, including dead
code, previews and comments. No line was opened. This is not a claim that any string ships.

| Spec string | Spec line | Register rows | Source files |
|---|---|---|---|
| We can't read your tithe history right now | `TITHE-UI-SPEC-2026-08-11.md:555` | 2 | 2 |
| Your first session starts the count | `TITHE-UI-SPEC-2026-08-11.md:807` | 1 | 3 |
| Your time is still yours | `TITHE-UI-SPEC-2026-08-11.md:494` | 1 | 2 |
| Set the terms | `TITHE-UI-SPEC-2026-08-11.md:496` | 3 | 8 |
| Where it redirects | `TITHE-UI-SPEC-2026-08-11.md:686` | 1 | 14 |
| The movement landed | `TITHE-UI-SPEC-2026-08-11.md:1071` | 0 | 1 |
| Nothing carries forward | `TITHE-UI-SPEC-2026-08-11.md:1009` | 0 | 2 |
| early exit this week | `TITHE-UI-SPEC-2026-08-11.md:1016` | 0 | 1 |
| Move to unlock now | `TITHE-UI-SPEC-2026-08-11.md:177` | 0 | 3 |
| Carry the gap forward | `TITHE-UI-SPEC-2026-08-11.md:179` | 0 | 1 |
| Unlock my apps | `TITHE-UI-SPEC-2026-08-11.md:1010` | 0 | 1 |
| Continue session | `TITHE-UI-SPEC-2026-08-11.md:1021` | 0 | 2 |
| somewhere it compounds | `TITHE-UI-SPEC-2026-08-11.md:341` | 0 | 3 |
| the body you're building | `TITHE-UI-SPEC-2026-08-11.md:344` | 0 | 2 |
| outlasts the moment | `TITHE-UI-SPEC-2026-08-11.md:347` | 0 | 1 |
| What's it worth | `TITHE-UI-SPEC-2026-08-11.md:364` | 0 | 1 |
| Transfer pending | `TITHE-UI-SPEC-2026-08-11.md:599` | 2 | 6 |
| Complete transfer | `TITHE-UI-SPEC-2026-08-11.md:586` | 1 | 1 |
| See patterns | `TITHE-UI-SPEC-2026-08-11.md:772` | 0 | 2 |
| View terms | `TITHE-UI-SPEC-2026-08-11.md:517` | 2 | 10 |
| reclaimed this month | `TITHE-UI-SPEC-2026-08-11.md:626` | 3 | 7 |
| protect your window | `TITHE-UI-SPEC-2026-08-11.md:256` | 0 | 0 |
| Your strongest hours | `TITHE-UI-SPEC-2026-08-11.md:770` | 0 | 1 |

