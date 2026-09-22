# Holistic audit, 2026-09-22: executive assessment (controller's synthesis)

Lane `redesign-2026-09` at `3eb8323e` (code unchanged since the gate at `0f404ce6`). Five read-only
reviews against the founder's two briefs (`PROMPT-UX.md`, `PROMPT-ENG.md`): `UX-AUDIT.md`,
`ENG-1-engine-screentime-state.md`, `ENG-2-concurrency-swiftui-persistence.md`,
`ENG-3-money-storekit-backend-security.md`, `ENG-4-errors-perf-tests-observability.md`. Each file
carries the controller's note on which of its top claims were re-opened in code. **Everything
below marked C was confirmed by the controller reading the code; everything else is the
reviewer's claim.** No P0 in the engineering sense (no data exposure, no secret, no money moves,
no critical-path crash) was found by anyone. **Nothing in this file is landed or approved;
every fix is a proposal, and most touch founder-gated files.**

## The ten findings that matter most

1. **C · Every member who links a bank is shown a fixture bank name.** `LinkCompleteScreen` prints
   the literal "Chase Checking, ending 4289." (`LinkCompleteScreen.swift:79`); the live route
   passes no account (`RedesignLinkFlow.swift:112-116`). The real masked name is already stored.
   One parameter plus a replacement string (a P-item: the literal is `final` in the register).
   UX H-02.
2. **C · The witness can watch the wrong bank account.** The server picks the newest Plaid item
   with no regard for source vs destination (`index.js:75-82, 255-257`); the client's "destination
   linked" check reads the source slot (`SettlementService.swift:104`). A checking-only link, or a
   Settings re-link of checking, makes Tithe watch the account the money leaves while the screen
   says it is watching where it arrives. ENG-3 C-1.
3. **C · A transfer cancelled while pending stays "verified".** Plaid's `removed` ids are computed
   and discarded (`transactionsSync.js:103-112`; nothing in `index.js` reads them). ENG-3 C-2.
4. **C · "Remove linked accounts" does not disconnect the bank.** No `itemRemove`
   (`index.js:1240-1281`); Tithe keeps read access after telling the member it is gone. ENG-3 C-3.
5. **C · Account deletion leaves bank transaction ids behind.** `witness` is not in the deletion
   list (`index.js:1324-1328`; written at `:332`). Guideline 5.1.1(v). ENG-3 C-4.
6. **C · The day-7 Fitness "Choose how to settle it." screen writes nothing.** Both choices
   dismiss (`RedesignDebtSettleFlow.swift:27-28`); the Home alert card leads there. UX H-01.
7. **C (mechanism) · Tapping Start during the Fitness earn-back lock destroys the lock.**
   `beginSetup()` has no guard (`SessionService.swift:240-242`); the next sweep lifts the lock's
   shields. That Home offers the button during the lock is plausible, not walked. ENG-1 01.
8. **C · A bank link is recorded before the server confirms it, and a failed exchange never
   clears it** (`LinkAccountsLiveBridge.swift:232-240`, `BankConnectionService.swift:147-152`);
   on relaunch the link step is skipped for good. ENG-4 F-1. Related, C: one failed Keychain read
   at phone unlock erases the stored account (`OnboardingState.swift:245-254, 517`). ENG-2 C-3.
9. **C · After paying to leave a calendar-started session, the calendar rail can re-shield the
   member for the rest of the meeting** (`CalendarService.triggerIfAllowed` checks time, length
   and apps only; `canStartSession` admits `.earlyExit`, `SessionService.swift:251`). ENG-1 02.
10. **The product's own diagnostics cannot answer any of the brief's four questions** (why a
    session failed to activate, why a verification failed, why the UI disagreed with Screen Time,
    why a schedule failed): extensions log nothing, backend logs carry no correlation id, session
    events carry no id or outcome. ENG-4 REVIEW 18. And the suite's StoreKit coverage is zero
    executing tests (the four are `XCTSkip`). Reviewer's claims, not re-measured.

## What the UX audit says about the whole

Home has one purpose and keeps it; the daily loop around it does not (the path is re-asked every
start, scheduling lives in the old Settings, the active cover locks the member out until the
staged "stay focused returns home" lands). Three visual systems are reachable in one week. Money
decisions are taken on screens that do not carry the instruction. Four different phrases name two
obligation states. Several onboarding and Settings disclosures state things the app does not do.
Counts, new items: P0 4 (two confirmed, one is ruling R15's recorded cost, one a copy question),
P1 16, P2 27, P3 8. Full detail in `UX-AUDIT.md` sections C, D, F, G, I, J.

## What must be true before submission, and who does it

| # | Item | Files | Owner |
|---|---|---|---|
| 1 | Link-complete shows the member's own bank (finding 1) | `LinkCompleteScreen`, `RedesignLinkFlow` + one P-item | founder rules the string; engineering stages |
| 2 | Witness watches the destination item; client reads the destination slot (finding 2) | `index.js`, `SettlementService.swift` | proposal → founder converts → founder deploys |
| 3 | `witness` added to deletion (finding 5) | `index.js` one line | same |
| 4 | Removed pending ids withdraw (finding 3) | `index.js` | same |
| 5 | Day-7 settle screen either acts or is not offered (finding 6) | `RedesignDebtSettleFlow`, Home alert | founder ruling on FD-6 first |
| 6 | Guard `beginSetup()` during the lock, or hide Start (finding 7) | `SessionService` (gated) or Home | proposal |
| 7 | Link record only after exchange succeeds (finding 8) | `LinkAccountsLiveBridge`, `BankConnectionService` (gated) | proposal |
| 8 | "Remove linked accounts" calls `itemRemove` (finding 4), and its dialog copy under Ruling H | `index.js`; copy hold | proposal + counsel |

Items 2, 3, 4 and 8's server half ride ONE backend deploy the founder runs; ENG-3 wrote the
branches and the jest cases. Item 9 (calendar rail) and item 10 (observability) are before-scale.

## Before scale (from the four engineering slices)

Concurrency mode is Swift 5 with no strict-concurrency flag; five root covers are get-only bindings
that may not present under a gate flip (needs a simulator); the SwiftData mirror loses history after
a store recovery; schedules reach the OS before SwiftData saves; StoreKit `Transaction.updates` is
never finished and Gate 3 fails open until products load; post-window claims spend a billed refresh
for nothing; error classification turns a disconnected Plaid item into "Couldn't check just now";
the `consequences` collection is client-writable with no client writer; the 1 Hz clock decodes the
token blob every second on Home; the design system has the same colours in three namespaces and
the back glyph at three sizes. Each has a file:line and a proposed fix in its report.

## What the reviewers could not settle (device or console only)

Whether iOS clears the shield store on Family Controls revocation; `HKStatisticsQuery` error
semantics for a denied read vs zero samples (either a denier is "verified" or a zero-step member is
told Health is unreadable); whether `BGAppRefreshTask` ever runs without a `UIBackgroundModes` key
(no such key in `Info.plist`); Plaid Link's account-selection cardinality; legacy `plaidItems`
without `purpose` in production; App Store Connect grace period and family sharing; Every.org
honouring the `tithe://` return inside Safari; the five covers under a gate flip.

## What the controller recommends, in order

1. Founder rules the one string for finding 1 and says "go" on items 1, 5, 6, 7 as a staged plan
   (client only, no deploy).
2. Founder says "convert" on the ENG-3 backend set (items 2, 3, 4, 8) and runs one functions
   deploy; the client half of item 2 lands with it.
3. The 09-24 walk gains the device-only checks above, plus finding 7 (Start during the lock) and
   finding 9 (calendar re-shield) as walk steps.
4. Everything else in the four reports is queued for the first update, in the order ENG-4 §I gives.
