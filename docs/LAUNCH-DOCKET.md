# Tithe — Launch Readiness Docket

The launch task ledger (DEC-093, DEC-099): every open launch item on one line, in P0, P1 or P2,
with an owner and a state. It is a supporting file. `docs/DECISIONS.md` says what is decided and
`docs/PLAN.md` says what is being worked on; where this file disagrees with either, they win and
this file is corrected, visibly and dated (DEC-094).

**As of 2026-10-11.** Launch lane `redesign-2026-09` at `ef5a3ae8`. Submission target 15 October
(DEC-073). Scope: Fitness and Future live, Philanthropy coming soon (DEC-105). Task contract:
`docs/tasks/TOS-002.md`.

## Read this first

- **Nothing in P0 is verified, and nothing on this docket has been built since the fidelity
  program was approved.** The lane head has not moved since 10 October.
- **The date.** P0 holds 57 lines. The fidelity plan's own cadence is build 34, one build per
  later wave, then a release candidate, each ending in her walk on TestFlight; none has started.
  At the house standard (plan, pictures, ship check, her walk) that does not fit in the four
  days to 15 October. The date is hers (DEC-073). Said once.
- **11 October, later.** Her Consolidated UX Direction replaces the audit and the intake with
  one merged flow (DEC-129 to DEC-137). It added LD-111 to LD-120 and withdrew LD-011 and
  LD-025. The merged flow has no frame yet, and its build order is hers (DEC-135).
- **Priorities are the agent's first reading**, for her to correct. The calls it is least sure
  of are listed under "Priority calls to check".

| | Lines | approved | implemented | verified | blocked | deferred |
|---|---|---|---|---|---|---|
| P0 | 57 | 45 | 4 | 0 | 6 | 2 |
| P1 | 50 | 42 | 0 | 0 | 8 | 0 |
| P2 | 15 | 7 | 0 | 0 | 0 | 8 |

## Delivery risk to 15 October

Escalated on 11 October under DEC-145, which asks for specific blockers and forbids swapping in
an inferior flow to make the date.

| Blocker | What clears it | Whose move | Lines |
|---|---|---|---|
| The merged flow has no frames: the introduction, the picker step, the priority, time and days, and the reveal with its editor and four states. | The draw. | Founder and her designer | LD-111 |
| The schema migration is not planned. The store is at version 4; drafts, states and the priority need a new version, a migration and tests. | A migration plan, then the build. | Toolkit, then Lane | LD-113 |
| One app selection needs a change to the session engine, which is gated. | The proposal, then her conversion. | Toolkit, then Founder | LD-114 |
| Figures that are not measured still show. Home's "reclaimed this month" counts planned time. | An inventory, her words for what each surface says instead, then the change. | Toolkit, Founder, Lane | LD-121 |
| The two money proposals she named as launch blockers are not written. | The proposals, then her conversion. | Toolkit, then Founder | LD-017, LD-018 |
| Onboarding 10 to 16, 22 to 36 and 39, and Settings, still draw the older design. | Waves 3 to 5, each with a plan, pictures and her walk. | Lane, then Founder | LD-006, LD-007, LD-010, LD-012, LD-013, LD-014, LD-015 |
| The submission package: Terms final and hosted, the App Store Connect faults, the counsel packet. | Her console steps and counsel's answers. | Founder, Counsel | LD-037, LD-038, LD-046 |

The first three run in sequence for the merged flow: the draw, then the plan, then the build,
then pictures and her walk. On its own that chain does not fit in the four days to 15 October.
The merged flow is not swapped for the old screens to make the date. The date is hers.

## How to read a line

**Priority.**
- **P0** blocks submission. Without it the build fails one of her three tests (every visible
  action works, every commitment is accounted for, every member can recover), or App Review
  would refuse it, or it is copy she ruled a release blocker (financial consent, subscription
  disclosure, accessibility, an instruction that could mislead; DEC-091), or she named it a
  launch blocker.
- **P1** belongs in the submitted build. It ships without it only on her word, and then moves to
  the first update.
- **P2** is not needed to submit.

**State** (DEC-099). `approved`: decided, and the code or the files do not yet reflect it.
`implemented`: they do. `verified`: a named test, run or walk demonstrates it. `deferred`:
decided, and deliberately not for now. `blocked`: cannot move until the thing named happens.

**Owner** is whoever moves the line next.
- **Founder**: her word, her walk, her console, her draw.
- **Lane**: the code session on `redesign-2026-09` in `~/Tithe-lane`, one writer (DEC-044).
- **Toolkit**: this branch. Briefs, proposals, plans, register entries, read-only reviews. It
  changes no app code.
- **Counsel**, and **Website** (the `tithe-website` agent, which never publishes; DEC-047).

**Rules of this file.**
- A state changes only with evidence named on the line: a commit, a file, a test, a walk.
- An agent never marks UI verified. A UI line stops at `implemented` until she approves its
  side-by-side; then it is `verified` and names the picture.
- A money-path line moves on her quotable words only (DEC-042). A brief approves nothing, and a
  proposal authorizes nothing (DEC-082).
- Lines are never deleted. A finished line moves to Closed with its date and evidence. IDs do
  not change. After her first read, a priority moves only on her word.
- A new item gets the next ID and an entry under Changes.

**Sources.** "FP" is the fidelity plan, `.planning/plans/2026-10-09-launch-fidelity-program.md`,
with the row letters of its Gap Audit. "Status" is `.planning/STATUS.md`. "Audit" is the
appendix of `docs/audits/stale-sources-2026-10-10.md`, whose claims its readers asserted and
nobody re-verified. "(checked)" means the cited line was read in code on 2026-10-11 at the lane
head. Every other code claim is carried from its source as written.

## Waiting on the founder

In the order that unblocks the most.

1. **The draw of the merged flow** (LD-111). Her rulings are in; the draw is now the first
   dependency, and nothing in the flow can be planned for build before it.
2. **Marking her ruled strings final** once they are numbered (LD-048). No wave can land copy
   without it.
3. **Her draws**: the revoked-member gate (LD-027), the ledger screen's empty and unreadable
   states (LD-029), frames for the Fitness exit variants (LD-028).
4. **The walk that separates the $10 Future record's two causes** (LD-020).
5. **App Store Connect, the Terms, the support page, the original photographs** (LD-037 to
   LD-040).
6. **Device walks**: revocation proof, email sign-in on the real project, account deletion, the
   phone checks and the hardware walk (LD-042 to LD-045).
7. **Rulings**: replacement words for banned words still shipping (LD-052); where the Community
   welcome line goes (LD-056); the iOS 17 runtime or a waiver (LD-067); six money proposals on
   record (LD-074); the unsettled Settings rules from the August spec cards (LD-094); her words for each surface
   that loses an unmeasured figure (LD-121).
8. **The $200 cap note to counsel** (LD-076).

## Priority calls to check

- LD-005, the capture seed and the tripwire, is P0 though no member sees it: she put it in
  build 34 and every later picture depends on it.
- LD-021, reading the kill switch and recovery paths against DEC-091, is P0 because "every
  member can recover" is her launch test and no code has been read against it.
- LD-034, the dead switch, is P0 under "every visible action works".
- LD-051, the retired words still in live strings, is P1: it is not in DEC-091's list of copy
  that blocks a release.
- LD-065, the remaining pre-redesign surfaces, is P1: the fidelity plan marks them "degrades".
- LD-068, the token migration plan, is P1; whether any of its waves runs before submission is
  hers.
- The briefs are P1, except the three that feed a P0 line (LD-024, LD-028, LD-036).

---

## P0: blocks submission

### One paywall, one entitlement (money path; granted in DEC-072)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-001 | A verified purchase counts as an entitlement until it expires, and the onboarding paywall moves on only when the member is entitled. The updates listener finishes its transactions. | Lane | approved | Granted, "Convert". Build by FP Task 1.1. The proposal diff the plan names was never staged: `.planning/proposals/2026-10-09-entitlement/` does not exist. Task contract `docs/tasks/TOS-004.md` covers LD-001 to LD-004; the first message for Session A was issued on 11 October. | DEC-072, DEC-042; FP A1, A7; `Tithe/Services/SubscriptionService.swift:271,286` (checked) |
| LD-002 | The lapsed-member gate reads entitlements again when it appears and every time the app comes to the foreground. | Lane | approved | FP Task 1.2. Today `Tithe/TitheApp.swift` never calls the refresh (checked). | DEC-072; FP A2 |
| LD-003 | A subscription log with no personal data, so a repeat of the build 33 trap can be diagnosed. | Lane | approved | FP Task 1.4. | DEC-072; FP A6 |
| LD-004 | The lapsed-member gate draws the board's paywall, with her headline "Your attention is still worth protecting." The old gate and its "View my history" sheet (a probable crash, inferred in the plan, never run) are retired with it. | Lane | approved | Granted, "Convert, headline below". The headline is set aside as P-203: Session A registers it and she marks it final. FP Task 1.3. | DEC-072, DEC-034; FP A3, A4; `Tithe/TitheApp.swift:673` (checked) |

### The board on every live screen (fidelity program, DEC-071)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-005 | Wave 2: the live-flow capture seed, the router's intake node, the tripwire that fails when a pre-redesign screen is reachable in Release, and the `advance()` audit. | Lane | approved | FP Tasks 2.1 to 2.3. Every later picture depends on the seed (DEC-045). Task contract `docs/tasks/TOS-005.md`; the first message for Session B was issued on 11 October. A seed for the live route already exists (`Tithe/Debug/OnboardingSeed.swift`, checked), so its first step is to say what Task 2.1 still adds. | DEC-071, DEC-045; FP D1 to D4 |
| LD-006 | Wave 3: one onboarding chrome and the glass pill across screens 10 to 39. | Lane | approved | Its own task-level plan from the board, then pictures for her. | DEC-071; FP part B |
| LD-007 | Wave 4a: 36 Paywall and 39 Enter, to the board. Screens 37 and 38 left this wave on 11 October: the merged flow replaces them (LD-111 to LD-116). | Lane | approved | A P-batch for 36 and 39. The app still shows the pre-redesign 37 until the merged flow lands. A risk to that is escalated to her; 37 is not rebuilt here without her word (DEC-145). | DEC-071, DEC-038, DEC-129, DEC-133; FP B13 to B16; `Tithe/Screens/Redesign/Integration/RedesignStartingScheduleFlow.swift:41` (checked) |
| LD-008 | The audit and intake session: one intake or two, the audit's questions and "Other apps", 38's buttons. | Founder | implemented | Answered on 11 October by her Consolidated UX Direction, recorded as DEC-129 to DEC-137. The pictures she ruled from are at https://claude.ai/artifact/96DAFoq7YDG9K9KD2ziyTf. What follows is LD-111 to LD-120. | DEC-076, DEC-129 |
| LD-009 | Build 34: waves 1 to 3 and 4a. Ship check, her archive and upload, her walk on TestFlight. The handover lists what the build does not contain. | Lane, then Founder | approved | LD-001 to LD-007. | DEC-071 |
| LD-010 | Wave 4b: 10 What do you value, 11 to 13 Nothing is lost, 14 to 16 Your Tithe. | Lane | approved | A task-level plan and a P-batch: the board's headlines differ from the code's. LD-023 lands here. | DEC-071; FP B1 to B3 |
| LD-011 | Wave 4c: 17 Audit intro, 18 to 20 the questions, 21 Noted. | Lane | deferred | Withdrawn on 11 October: the merged flow replaces these screens, so they are not rebuilt to the board (LD-111 to LD-116). It reopens only on her word (DEC-145). Until the merged flow lands the app still says "Four questions" on 17 (checked) and P-51 stands for it. | DEC-129, DEC-071, DEC-086; FP B4 to B6; `Tithe/Screens/Redesign/AuditIntroScreen.swift:69` |
| LD-012 | Wave 4d: 22 The threshold, 23 to 26 Permissions, 27 What gets shielded. | Lane | approved | A task-level plan and a P-batch: 24's lines, which the board calls untrue; 25's headline, which uses the banned "unlock" (checked); 26's three strings. | DEC-071, DEC-046, DEC-116; FP B7 to B9; `Tithe/Screens/Redesign/PermissionsScreen.swift:958` |
| LD-013 | Wave 4e: 28 Set your Tithe, 29 to 32 Link, 33 to 35 Fitness and cause. | Lane | approved | A task-level plan and a P-batch. 31's consent strings stay as shipped until counsel answers (LD-046). She praised today's Tithe-setting screens on 23 September ("look really nice") and the board draws 28 differently: she sees both before 28 changes. | DEC-071; FP B10 to B12; Status 2026-09-23 |
| LD-014 | Wave 5: the "Save as Preset" sheet shown after every completed session is the old design. | Lane | approved | A board check first. The plan found none drawn as a sheet, so it may need her draw. | DEC-071; FP C1; `Tithe/Screens/Home/HomeView.swift:1155` (checked) |
| LD-015 | Wave 5: the Settings tab still draws the pre-redesign Settings and its sub-screens. Rebuild to the handoff's groups. | Lane | approved | Per-surface plans; several sub-screens have no board. Carries LD-033, LD-034 and LD-047. | DEC-071, DEC-121, DEC-061; FP C2, C3; `Tithe/TitheApp.swift:754` (checked) |
| LD-016 | Wave 6, the release candidate: a full device walk of each live path (Fitness, Future); U1, U2, U3 and U7 seen on a device; the tripwire's allowlist at zero; the ship check; the pre-ship checklist with its dated corrections. | Lane, then Founder | approved | Every P0 line above it. | DEC-071, DEC-039, DEC-093; FP wave 6; `.planning/PRE-SHIP-CHECKLIST.md` |

### The merged onboarding flow (her Consolidated UX Direction, DEC-129 to DEC-136)

Added 11 October. She put function and data integrity first in the build order (DEC-135).
The trace is `docs/audits/merged-intake-trace-2026-10-11.md`.

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-111 | The draw of the merged flow: the introduction, app selection, the life priority, time and days, and the schedule reveal with its editor and states. Screen 19's question is dropped (DEC-139). No frame exists. | Founder and her designer | approved | Starts from her direction and the trace. Nothing can be planned for build before it. | DEC-129, DEC-130, DEC-132, DEC-133, DEC-138, DEC-139, DEC-140, DEC-026 |
| LD-112 | Her rulings on what the trace raised. | Founder | implemented | All ruled on 11 October: the order (DEC-138), screen 19 removed (DEC-139), "Focus" as a noun (DEC-140), the schema changes (DEC-141), one app selection (DEC-142), the three time terms (DEC-143). Four smaller points of DEC-137 are held to the existing decisions. | DEC-138, DEC-139, DEC-140, DEC-141, DEC-142, DEC-143, DEC-137 |
| LD-113 | The schema migration for the merged flow: schedule drafts with their states, and one life priority. | Toolkit (plan), then Lane | approved | Approved by name on 11 October (DEC-141). Next: a migration plan; the store is at schema version 4 (checked). Measured time and the session identifier are targets only, and any money-path schema change needs its own reviewed plan. | DEC-141, DEC-133, DEC-132, DEC-136, DEC-090; `Tithe/Services/ModelContainerLoader.swift:115` |
| LD-114 | Proposal: one protected app selection. Today there are three stores, and the one made in onboarding is deleted at the end of every session. | Toolkit, then Founder converts | approved | The behaviour is approved (DEC-142): ending a session must not erase the default. The proposal is not written, and the engine change is reviewed under the money-path gate. | DEC-142, DEC-130, DEC-136, DEC-042; `Tithe/Services/SessionService.swift:2016` (checked) |
| LD-115 | The plan for the merged flow, with a Gap Audit: the order of screens, answers kept across sign-in and the paywall, the draft editor, the activation states. | Toolkit (plan), then Founder approves | blocked | The draw (LD-111) and the migration plan (LD-113). | DEC-129, DEC-136, DEC-043 |
| LD-116 | Build the merged flow: selections reused, the intake kept, an editable schedule, a truthful activation state. Screen 19 is retired with it: saved records keep decoding, its tests retire, and new records carry no verdicts. | Lane | blocked | LD-114 and LD-115. | DEC-135, DEC-129, DEC-130, DEC-133, DEC-139 |
| LD-121 | Remove or relabel the figures that are not measured. Known: Home's "reclaimed this month", which counts a completed session's planned length. First an inventory of every figure taken from session duration: Home, Clarity, the widget, the yearly account. | Toolkit (inventory), Founder (her words), then Lane | approved | The inventory. What each surface says instead is her copy; none is invented. | DEC-143, DEC-145, DEC-120; `Tithe/Models/LedgerNarrative.swift:593-595` (checked) |

### Money: what must be true before Future is live (DEC-105, DEC-082, DEC-093)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-017 | Proposal: a lapsed money obligation reads as outstanding again after the first foreground. | Toolkit, then Founder converts | approved | Not written. A proposal only; conversion is her words. She named it a launch blocker. | DEC-082, DEC-042; must-fix 22 in `.planning/redesign/must-fix-before-c7.md` |
| LD-018 | Proposal: the 59 second window in which a scheduled block ending can strip a new reclaim's shields. | Toolkit, then Founder converts | approved | Not written. Same terms as LD-017. | DEC-082, DEC-042; FD-121(c) |
| LD-019 | The obligation state machine, written down, with transition tests, before Money is enabled. | Toolkit drafts; Founder approves; Lane writes the tests | approved | Not written. The tests touch gated files (DEC-042). | DEC-093 |
| LD-020 | The $10 Future record made by a Fitness exit on her phone on 24 September: the cause is still not separated. Two explanations remain: the paths step commits on one tap, or a store disagreement the code does not show. | Founder (walk step S25), then Toolkit | blocked | Her walk. | Status 2026-09-24; PLAN Next 12 |
| LD-021 | Kill switch and recovery, read against her wording: a financial failure prevents new obligations; a shield failure never leaves a member trapped without a way to recover. | Toolkit (read-only) | approved | No code has been reviewed against the wording. The brief LD-090 is part of it. | DEC-091, DEC-093 |
| LD-022 | The submitted build shows Fitness and Future live and Philanthropy as coming soon. Confirm the live savings switch at submission. | Founder (the remote value), Lane (the check) | approved | In code Philanthropy is off (checked). The savings switch was reported on, 22 September; not re-verified. Future live waits on LD-017 to LD-019. | DEC-105, DEC-040; `Tithe/OnboardingState.swift:101` |

### Fix before launch (DEC-092)

Ten rulings she marked to fix before launch. Whether the rebuilds have already overtaken any of
them was not checked; that check is the first step of each.

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-023 | The fork screen gets a back path. | Lane | approved | Lands with LD-010. | DEC-092 |
| LD-024 | The Screen Time gate's "Not now" gets a real exit. | Toolkit (brief), then Lane | approved | The brief on where the exit leads comes first (DEC-125, U-07). | DEC-092, DEC-125 |
| LD-025 | An empty platform pick in the audit is allowed and handled. | Lane | deferred | Withdrawn on 11 October: the platform list goes when Apple's picker replaces screen 18. Reopens with LD-011. | DEC-092, DEC-130 |
| LD-026 | Clearing the app picker clears the saved selection only when the member explicitly confirms. | Lane | approved | A plan. | DEC-092 |
| LD-027 | The revoked-member gate is redesigned. | Founder (her draw), then Lane | blocked | Her draw. Its line goes to counsel (LD-046). | DEC-092, DEC-107 |
| LD-028 | The Fitness exit variants are finalized. | Toolkit (brief), Founder (frames), then Lane | blocked | The brief on ending early on Fitness (DEC-125, U-05) and her frames. Must-fix 21, a refresh gap on the Fitness record that breaks nothing today, travels with it. | DEC-092, DEC-125 |
| LD-029 | The ledger screen's (B7) empty and unreadable states are designed. | Founder (her draw), then Lane | blocked | Her draw. Unreadable is never drawn as empty (DEC-029). | DEC-092, DEC-029 |
| LD-030 | The empty schedule board gets an add action. | Lane | approved | A plan. | DEC-092, DEC-123 |
| LD-031 | Sign out during a running reclaim is handled explicitly. | Toolkit (plan), then Lane | approved | A plan; the session engine files are founder-gated. | DEC-092, DEC-042 |
| LD-032 | A second outstanding record gets a reachable path. | Toolkit (proposal), then Founder | approved | A proposal: it is on the money path. | DEC-092, DEC-042 |

### App Review package (DEC-084, DEC-107)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-033 | Settings rows: Manage subscription, Privacy Policy, Terms, Version. | Lane | approved | Lands with LD-015, or ahead of it on the current Settings if LD-015 slips. | DEC-084 |
| LD-034 | The dead "Absence Notifications" switch is removed. | Lane | approved | Same as LD-033. | DEC-084; `Tithe/Screens/SettingsView.swift:1230` (checked) |
| LD-035 | The review notes, finished for her to send: Philanthropy is coming soon, the revocation line, and none of the old text's false sentences. | Toolkit drafts; Founder sends | approved | A draft of 20 September exists. App Store Connect held the old text on 24 September. | DEC-084, DEC-105; FD-131 |
| LD-036 | The privacy manifest, the age questionnaire, export compliance and the privacy label: the brief, then her answers. | Toolkit (brief), then Founder | approved | The brief is not delivered. | DEC-082; FD-142 |
| LD-037 | App Store Connect: one subscription group, not two; United States only; the "12-Month Commitment" plan off; a review screenshot on each subscription; the version record at 2.0; the Support and Marketing URLs; the description; the keywords as ruled; the build attached; a demo account for review. | Founder, walked through by the agent | approved | Read on 24 September; not read since. | DEC-084, DEC-107; Status 2026-09-24 |
| LD-038 | Terms of Service final and hosted at `/terms`, privacy at `/privacy`. Both say email sign-in exists, and their effective dates match the repo copies. | Founder and Counsel; Website stages | approved | On 1 October the policy and terms said Apple-only sign-in; not checked since. | DEC-107, DEC-047, DEC-035; Status 2026-10-01 |
| LD-039 | The `/support` page is published. It is the listing's Support URL. | Website stages; Founder publishes | approved | Staged on Webflow as a draft on 23 September; not checked since. | Status 2026-09-23; DEC-047 |
| LD-040 | One page listing every screen that needs a final photograph; then her originals, before App Review. | Toolkit (the page), Founder (the originals) | approved | The page is not made. | DEC-071 |
| LD-041 | App Store screenshots, taken on her device. | Founder | approved | The screens must be final first (LD-016). | PLAN Next 12 |
| LD-042 | The Sign in with Apple revocation proof walk on TestFlight, and its line in the review notes. | Founder | implemented | Landed at `8044be9d`. The proof is her walk. | Status 2026-10-07 |
| LD-043 | Email sign-in checked against the real project and on a device. | Founder signs in; the agent reads the result | implemented | Landed at `088fcffd`. Verified against the local emulator only. | DEC-035; Status 2026-09-29 |
| LD-044 | Account deletion run on a real account and checked. | Founder | approved | With LD-016. | `.planning/PRE-SHIP-CHECKLIST.md:124` |
| LD-045 | The phone checks owed since build 31, and the hardware walk that has never been run. | Founder | approved | The next TestFlight build. | Status 2026-10-09; PLAN Next 12 |

### Counsel and consent copy (release blockers under DEC-091)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-046 | The counsel packet: the remove-account dialog line, the revoked-screen line, the link consent button and the "Agreed" row with the consent screen. | Toolkit prepares; Founder sends; Counsel answers | approved | Not prepared. Today's consent strings stay until counsel answers. | DEC-107, DEC-071, DEC-091 |
| LD-047 | Settings' data and deletion copy says only what the product actually deletes. | Lane, with LD-015 | approved | An earlier check found one claim false and three partly true (audit; not re-verified). | DEC-121 |

### Copy the P0 screens need

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-048 | P-numbers in the copy register for her ruled strings (DEC-066, DEC-067, DEC-072, DEC-077, DEC-086, DEC-087, DEC-102, DEC-103, DEC-104, DEC-106) and for the strings in her Consolidated UX Direction (DEC-129, DEC-132, DEC-133, DEC-134), each then marked final by her. | Toolkit enters; Founder marks final | approved | None has a number; the register stops at P-202 (checked). P-203 is set aside for the lapsed-member headline (TOS-004); the rest are numbered from P-204. No wave can land a string without one (DEC-021). | DEC-021; PLAN Next 7 |

### Release

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-049 | `redesign-2026-09` merges into main when the lane is release-candidate ready, immediately before submission. | Founder's word; Lane | approved | LD-016. | DEC-088 |
| LD-050 | The final release candidate is hers to approve. Then submission. | Founder | approved | Every P0 line. | DEC-093, DEC-073 |

---

## P1: belongs in the submitted build

### Copy

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-051 | Retired words replaced in live strings: about 7 "step away" strings, "End now" at the first gate, P-69. | Lane | approved | LD-048. | DEC-051, DEC-062, DEC-066, DEC-067 |
| LD-052 | Banned words still shipping with no replacement on record: the list in DEC-008's Status cell ("ledger", "exit", "holds" and others). The shipped "focus" strings are to be read against DEC-140 first: a noun for a chosen priority stays, a productivity promise goes. | Founder | blocked | Her words. None may be invented (DEC-021). | DEC-008, DEC-046, DEC-140 |
| LD-053 | The two habit strings that shipped without her word, shown to her. | Toolkit | approved | None. | PLAN Next 7 |
| LD-054 | One sheet, with pictures, of the roughly 25 strings still proposed. | Toolkit | approved | None. | PLAN Next 7 |
| LD-055 | Website wording: the destination names, "Step away early" on the join page, any line that says Philanthropy is available, three unsourced figures. | Website; Founder publishes | approved | Routed to the website agent. Never published without her consent. | DEC-047, DEC-011, DEC-051; Audit batch 04 |
| LD-056 | Where the Community welcome line appears before the feed returns. | Founder | blocked | Her answer. The tab at launch is the placeholder. | DEC-106, DEC-037 |

### Screens and behaviour

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-057 | Home during an earn-back lock: "Start reclaiming" is hidden and Home leads with continuing the earn-back. | Lane | approved | A plan, and a P-number for her button wording. The engine guard is separate (LD-079). | DEC-077 |
| LD-058 | The first gate's "28 hours a year" figure, larger and dynamic to the member. | Lane | approved | A plan and pictures. | DEC-067 |
| LD-059 | A schedule row's label logic: a row can read "Mornings" over an afternoon block. | Lane | approved | Lands with the redesigned reveal (LD-116), or on its own plan if that slips. Seen in the app picture of 11 October. | DEC-086, DEC-133; `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:28` (checked) |
| LD-060 | Splash: the one second hold, with the movement shown to her first. | Lane | approved | Pictures of the movement before it lands. | DEC-071 |
| LD-061 | The store-unavailable and "Your session didn't start." notices, with her strings. | Lane | approved | LD-048. The second is used only when the app has verified that no commitment was created. | DEC-087, DEC-102 |
| LD-062 | One conversion push, at trial end only. Eight are scheduled today (FD-71; not re-verified). | Lane | approved | A plan. | DEC-084 |
| LD-063 | The trial-ending notice: planned. | Toolkit (plan), then Lane | approved | The August plan for it never landed. | DEC-084 |
| LD-064 | Watch: large-text clipping, and the dimmed Begin at 40% against the 55% floor. | Lane | approved | A plan. | DEC-028; Status 2026-10-09 |
| LD-065 | Wave 5, the rest: the sign-in-again gate and the trial-end upsell still draw old designs. Clarity's "Retake" and the automatic audit check-in left this line on 11 October: they are retired, not redesigned (LD-122). | Lane | approved | Per-surface plans. The upsell may show as a third paywall on TestFlight (not checked). | DEC-071, DEC-144; FP C4 to C6, A5 |
| LD-066 | Wave 5, rare states: re-authorization, the consequence confirmation fallback, donation open failed, the legacy cause picker inside consequence flows, the orphaned intent arm. | Lane | approved | Per-surface plans. The consequence flows are proposal only. | DEC-071, DEC-042; FP C7 to C10 |
| LD-067 | The drawn tab shell has never run on iOS 17, the oldest system the app supports. | Founder's word, then Lane | blocked | The simulator runtime (about 8 GB) or her waiver. | Status 2026-09-30 |
| LD-068 | The token file and its five-wave migration: planned. It carries the red glass destructive pill, the ink ladder without 75%, body at 16 and the off-list spacing. | Toolkit (plan), then Lane | approved | A written plan. Every wave ends in side-by-sides. Whether any wave runs before submission is hers. | DEC-060, DEC-057, DEC-059, DEC-054, DEC-055 |
| LD-069 | Decisions the implementation table marks "not checked", each read against the lane: DEC-015, DEC-029, DEC-030, DEC-031, DEC-061, DEC-068, DEC-069, DEC-070, DEC-113, DEC-116, DEC-117, DEC-118. | Toolkit (read-only) | approved | None. | `docs/DECISIONS.md`, Implementation state |
| LD-070 | A weekday pattern that is not deterministic on a tie. | Lane | approved | A plan. Found by the audit; not re-verified. | DEC-091; Audit batch 15 (`Tithe/Services/PatternsEngine.swift:104-111`) |

### The merged flow's frontend and Home (DEC-134, DEC-135)

Added 11 October. Second in her build order.

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-117 | Home under the new direction: the next protection for a new member, time protected after verified sessions, and planned, started, completed and interrupted told apart. | Lane | blocked | The draw (LD-111) and the unmeasured figures coming off (LD-121). | DEC-134, DEC-143, DEC-120 |
| LD-118 | Retire the duplicated screens and land her strings, each numbered first. | Lane | blocked | LD-116 and LD-048. | DEC-129, DEC-021 |
| LD-119 | Proposal: record measured protected time and give a session and its outcome a shared identifier. Today a completed session stores its planned length and the two are joined by a time match. | Toolkit (proposal), then Founder converts | approved | Not written. Both are approved as targets (DEC-141); the engine and the outcome record are gated, and a money-path schema change needs its own reviewed plan. | DEC-141, DEC-136, DEC-042; `Tithe/Services/SessionService.swift:1744` (checked) |
| LD-122 | Retire the older audit and its Retake: Clarity's "Retake", the automatic check-in, and the audit history and detail screens. Clarity reads the member's preferences instead. | Toolkit (plan), then Lane | approved | A plan that names each file to delete, for her word. | DEC-144; `Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift:68` (checked) |

### Money policy into proposals (DEC-042)

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-071 | Future is savings and brokerage; the brokerage switch is off. | Toolkit (proposal), then Founder converts | approved | The proposal is not written. | DEC-078; `Tithe/Screens/Redesign/Integration/LinkAccountsPolicy.swift:16` (checked) |
| LD-072 | Members holding a stake below $10 are moved to $10. | Toolkit (proposal), then Founder converts | approved | The proposal is not written. | DEC-079 |
| LD-073 | What Tithe may claim about money (pending, on its way, reached and verified): the app's strings read against the rule. | Toolkit (read-only) | approved | Not checked against the app. | DEC-112 |
| LD-074 | Money proposals on record and not converted: four from ENG-3 (the item-remove failure tombstone, clearing the pending-disconnect fields, purpose validation at link, the scanner widening) and two on witness checks (P2-2, P2-3). | Founder | blocked | Her words, per proposal. | `.planning/SPEC-DELTA-REGISTER-2026-08-11.md` addenda 59, 60; DEC-042 |
| LD-075 | Her provisional money answers (pending, not outstanding; a correction and review flow; standing terms) stay PENDING. | Founder | blocked | The briefs below. | DEC-083 |
| LD-076 | The $200 cap note to counsel. | Founder | approved | She sends it herself. | DEC-086 |

### Briefs owed (DEC-082, DEC-125)

One page each, with code cited. A brief approves nothing. Three more briefs feed P0 lines and
sit there: LD-024, LD-028, LD-036.

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-077 | Settle survives a kill, with the running session. | Toolkit | approved | Not delivered. | DEC-082, DEC-125 (U-11) |
| LD-078 | The two first-break versions. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-079 | The earn-back start guard. | Toolkit | approved | Not delivered. A patch exists only on `staged/audit-client-fixes` (`ea5acd9c`), unapplied. | DEC-082, DEC-077 |
| LD-080 | The three money rules of 1 October. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-081 | "Confirm on my word", with how a Future transfer is confirmed. | Toolkit | approved | Not delivered. | DEC-082, DEC-125 (U-02) |
| LD-082 | The second Apple Account. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-083 | The charity link nonce. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-084 | The in-app money terminal. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-085 | Month view. | Toolkit | approved | Not delivered. | DEC-082, DEC-123 |
| LD-086 | Her money questions M1, M3, M4 and M6. | Toolkit | approved | Not delivered. | DEC-082 |
| LD-087 | Essential apps (Messages, Phone) protected from shielding: feasibility. | Toolkit | approved | Not delivered. DEC-080 itself is blocked on it: an earlier finding says the app cannot tell which app a selection token is. | DEC-080 |
| LD-088 | The HealthKit law, and what a Fitness member meets today on the scheduled, Watch and calendar routes. | Toolkit | approved | Not delivered. | DEC-125 (U-04) |
| LD-089 | Home's order of states, including whether a carried obligation hides the start button. | Toolkit | approved | Not delivered. | DEC-125 (U-06) |
| LD-090 | The gates before the tab bar, against the kill switch wording. | Toolkit | approved | Not delivered. Feeds LD-021. | DEC-125 (U-08) |
| LD-091 | No stake before onboarding is complete, and the two gaps found. | Toolkit | approved | Not delivered. | DEC-125 (U-09) |
| LD-092 | Fitness floors for calories and workouts. | Toolkit | approved | Not delivered. | DEC-125 (U-13) |
| LD-093 | The companion surfaces. | Toolkit | approved | Not delivered. | DEC-125 (U-21) |

### Rulings and plans still owed

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-094 | One answer on the August spec cards still leaves rules unsettled: four Settings rules that touch money or permissions (S-066, S-185, S-187, S-188). Apple's own picker (S-080) was settled on 11 October. | Founder | blocked | Her ruling. The four bear on LD-015. | DEC-121, DEC-113, DEC-130 |
| LD-095 | The long tail of older open decisions, about 100 rows in `.planning/FOUNDER-OPEN-DECISIONS.md`: first checked for what the rebuilds overtook, then asked. | Toolkit, then Founder | approved | Not started. | DEC-092, DEC-088 |
| LD-096 | The habits data migration: planned now. Planning does not authorize the schema change. | Toolkit (plan) | approved | Not written. | DEC-082 |

---

## P2: not needed to submit

| ID | Item | Owner | State | Waits on, or next step | Source |
|---|---|---|---|---|---|
| LD-097 | A second factor at sign-in, risk-based. | Toolkit (plan) | deferred | Not for this submission. | DEC-085 |
| LD-098 | The Health-read guard for scheduled, Watch and calendar starts. | Toolkit (proposal), then Founder | deferred | Converts after submission. | DEC-081 |
| LD-099 | Philanthropy's turn-on set: the charity hand-off kill case, the gift sheet, the 7 day gift deadline, "Give instead", the parked spec rules. | Toolkit, then Founder | deferred | Until Philanthropy turns on. | DEC-081, DEC-115 |
| LD-100 | U4, U5 and U6 universal states; sign-out purges local data (FD-130(a)). | Lane | deferred | The first update. | DEC-039; PLAN Parked |
| LD-101 | The per-schedule destination and Tithe fields are retired from the data model. | Founder, then Lane | approved | A schema change: her approval and a plan first. | DEC-114; `Tithe/Models/SchemaV5.swift:189-190` (audit) |
| LD-102 | Retire the August UI spec: lift the roughly 48 rules that stand by reference, check every rule has a home, then the archive move. | Toolkit | approved | The lift has not started. | DEC-108, DEC-111 |
| LD-103 | Toolkit and repo housekeeping, in order: the verification standard gets its own file; the archive move; the linter hooks; retire the GSD tracker; reconcile the founder decisions file; retire the old checkout. | Toolkit | approved | Nothing moved yet. | DEC-088 |
| LD-104 | Brand documents: retire the September token document and lift its rules; amend the design law's Dynamic Type line; archive the beta invite draft and the audit intake folder; drop Season One letters 9 to 12; delete the empty designer notes file. | Toolkit | approved | Not carried out. Each deletion is confirmed with her first. | DEC-089 |
| LD-105 | Snapshot testing, on its own branch. | Lane (own branch) | approved | By its plan: it adds a dependency and edits the project file. | DEC-058 |
| LD-106 | A stale-code removal plan. | Toolkit | deferred | After launch. | DEC-088 |
| LD-107 | The 20 voice rules from `CONTEXT.md`, sent to her to pick from. | Toolkit, then Founder | approved | None. | PLAN Next 7 |
| LD-108 | The operating system: the agent mapping with a context guardian and a release manager, a design QA reviewer, the visual harness, CI gates, the Control Center Mods. | Toolkit | deferred | After submission. | DEC-095, DEC-097, DEC-098 |
| LD-109 | Harden the preflight and the scope guard. | Toolkit | deferred | After submission. | DEC-126 |
| LD-110 | Frozen for this release. The list is under Parked in `docs/PLAN.md` and is not repeated here. | Founder | deferred | Her word to reopen any of it. | DEC-092 |
| LD-120 | Clarity's three sections: the final structure and truthful first states now, richer history only where it is measured. Third in her build order. | Founder and her designer (draw), then Lane | approved | A draw. Your Attention waits on measured time (LD-119) and on a shared identifier between a session and its outcome. | DEC-134, DEC-135 |

---

## Coverage

Every Next item in `docs/PLAN.md`, and the lines that carry it.

| PLAN Next | Lines |
|---|---|
| 1. Launch fidelity program | LD-001 to LD-016, LD-065, LD-066 |
| 2. Two proposals, both launch blockers | LD-017, LD-018 |
| 3. Briefs owed | LD-024, LD-028, LD-036, LD-077 to LD-093 |
| 4. Merged onboarding flow | LD-008, LD-111 to LD-122 |
| 5. Fix-before-launch rulings | LD-023 to LD-032 |
| 6. App Review package | LD-033 to LD-041, LD-046, LD-062, LD-063 |
| 7. Copy through the register | LD-048, LD-051 to LD-055, LD-107 |
| 8. Money policy into proposals | LD-071, LD-072, LD-098, LD-099 |
| 9. Retire the August UI spec | LD-102 |
| 10. Toolkit and repo housekeeping | LD-068, LD-096, LD-103 to LD-106 |
| 11. Operating system, after submission | LD-108 |
| 12. Hers | LD-020, LD-040 to LD-043, LD-045, LD-076 |
| 13. Harden the preflight and the scope guard | LD-109 |

Lines the plan's Next list does not name, found in the sources while building this file: LD-019,
LD-021, LD-022, LD-044, LD-047, LD-049, LD-050, LD-056 to LD-061, LD-064, LD-067, LD-069,
LD-070, LD-073 to LD-075, LD-094, LD-095, LD-097, LD-100, LD-101, LD-110.

## Not on the docket

- Settled since the stale-sources audit, so no line: the TestFlight embargo (DEC-074); reminders
  on by default (DEC-084); the "Verified" wording (DEC-086); the tab names (DEC-061); the
  submission date (DEC-073).
- Parked in `docs/PLAN.md` and not a launch item: `npm audit`'s 24 findings;
  `staged/remove-manifesto`, which must not land (DEC-036).
- The launch board page of 23 September is not updated. Under DEC-088 the board starts fresh;
  the agent reads that as: launch items are tracked here from now on.

## Closed

None yet.

## Changes

- **2026-10-11.** Created on the founder's word in chat, "Confirmed, build the docket": 110 lines
  from the plan's Next list, the implementation-state table, the fidelity plan, the status log
  and the stale-sources audit. Priorities and owners are the agent's first reading.
- **2026-10-11, later.** Her Consolidated UX Direction (DEC-129 to DEC-137) answered LD-008.
  LD-007 narrowed to 36 and 39. LD-011 and LD-025 withdrawn, to reopen if the merged flow is not
  in the submitted build. LD-048, LD-059 and LD-094 updated. LD-111 to LD-120 added from the
  direction and from the trace at `docs/audits/merged-intake-trace-2026-10-11.md`.
- **2026-10-11, later still.** She ruled order A (DEC-138) and said "start the two tracks". Task
  contracts written for two code sessions on their own branches: `docs/tasks/TOS-004.md`
  (LD-001 to LD-004) and `docs/tasks/TOS-005.md` (LD-005). No state changed: nothing is built.
- **2026-10-11, evening.** She removed screen 19's question from onboarding (DEC-139) and locked
  "Focus" as a noun for a chosen priority (DEC-140). LD-052, LD-111, LD-112 and LD-116 updated.
- **2026-10-11, night.** Her rulings on the trace (DEC-141 to DEC-145): schema changes approved,
  one app selection, three time terms, the older audit retired, and the launch requirement.
  LD-112 closed; LD-113, LD-114, LD-115, LD-117, LD-119, LD-065, LD-007 and LD-011 updated;
  LD-121 and LD-122 added; the delivery risk written out at the head of this file.
