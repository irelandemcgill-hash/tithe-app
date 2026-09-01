# Design-Coverage Matrix — the TestFlight Embargo Gate

**Purpose:** the canonical checklist for the founder's 2026-08-31 embargo ruling ("no
TestFlight until every single screen reflects the updated design"). 99 prototype nodes
(the `FLOW` registry in `Tithe Prototype.dc.html:444-568`, 12 sections = the 12 Flow
sheets). **Update this file as slices land** — a node flips to DESIGN-BUILT only at a
passed founder gate. The embargo lifts when DESIGN-BUILT = 98 (99 minus the one
proto-only reference node).

**Headline (2026-08-31): DESIGN-BUILT 18 · OLD-CHROME 70 · NOT-BUILT 10 · N/A 1 → 18% met.
UNASSIGNED: 0 — every node has an owning slice.**

| Slice | Nodes | Built | Remaining |
|---|---|---|---|
| DONE (core-loop, merged d248fec) | 18 | 18 | 0 |
| ONBOARDING (spec 2026-08-31) | 27 | 2† | 25 |
| HABITS (WORTHY_HABITS.md; parallel lane) | 22 | 0 | 22 |
| TABS-SURFACES (parallel lane; scope=everything) | 32 | 0 | 32 |

† paywall (OB-4: shipped stands, prototype corrects to match) + nodes shared with DONE.

## Per-node status (status · owning slice; OC = OLD-CHROME, NB = NOT-BUILT, DB = DESIGN-BUILT)

**0 Cold start:** splash OC·ONBOARDING · gateScreenTime OC·ONBOARDING
**1 Onboarding:** manifesto DB·DONE · thesis OC·ONB · problem OC·ONB · tagline OC·ONB ·
howItWorks OC·ONB · fork OC·ONB (OB-3 pending) · pathConcrete OC·ONB · theDeal OC·ONB
("Here's the deal." recorded miss) · auditIntro OC·ONB · auditPlatforms OC·ONB ·
auditRatings OC·ONB · auditCommitments OC·ONB (WANTS question not shipped) ·
auditNoted OC·ONB · signIn DB·DONE · permissions DB·DONE · appSelection OC·ONB
(FamilyActivityPicker interaction stands)
**2 Future branch:** amountFuture OC·ONB · linkChoose/linkChecking/linkConsent/
linkComplete OC·ONB (all Screen9B; link-account-comp lane retired)
**3 Fitness branch:** fitGoal OC·ONB (OB-2 single-unit supersedes compound) ·
fitTarget OC·ONB
**4 Philanthropy:** amountCause OC·ONB · charityPicker OC·ONB
**5 Convergence:** paywall DB†·ONB · startingSchedule OC·ONB (OB-1 hybrid) ·
celebration OC·ONB ("Take your Tithe." line replaced)
**6 Home (11 states, HomeStateResolver → HomeView/HomeComponents, zero TitheDark):**
homeFailure · obOutstanding · obDayTen · homeActive · homeSoon · homeReclaimed ·
obPending · obVerified · homeIdle · homeEmpty · homeUnreadable — all OC·TABS-SURFACES
**7 Session loop:** sessionSetup DB · commitPaths DB · commitReview DB ·
sessionSetupDark N/A (subsumed by SessionSetupView) · sessionActive DB · shield DB ·
shieldConfirm DB · shieldEnded DB · commitUnlock DB · exitPending DB · exitConfirm DB ·
sessionComplete DB — all DONE · fitnessExit OC·TABS-SURFACES (two-card deck NB in
design terms; "Keep reclaiming" reserved) · conseqActive/conseqCompleted/conseqExpired
OC·TABS-SURFACES (RECLASSED 2026-09-01 per §L.1 — no dedicated screens exist; copy lives in HomeStandingCard inline) ·
conseqConfirm OC·TABS-SURFACES (ConsequenceConfirmationView)
**8 Obligation:** obLapsed OC·T-S · obDebtSettle OC·T-S · fulfill OC·T-S
(LedgerView FulfillSheet) · ledger OC·T-S (tones fixed 2026-08-31; row grammar +
"Reached→Verified" wording + counsel notice land here)
**9 Other tabs:** schedNormal/schedEmpty/schedPerm/schedUnread OC·T-S
(ScheduleListView) · clarNormal/clarEmpty/clarUnread OC·T-S · commNormal/commQuiet
OC·T-S (CommunityView/Feed)
**10 Worthy Habits (22):** clarHabits OC · habQuizValues OC · habQuizWeighs OC ·
habQuizPace OC · habProposal OC · habView OC · habAdd OC · habCustom NB · habBind NB ·
habViewBound NB · homeActiveBound NB · habHold NB · habHoldClear NB · habLifted NB ·
clarHabitsBound NB · clarHabitsUnset OC · habQuizUnanswered OC · habNone OC · habAll OC ·
habEmpty OC · habUnreadable NB · habViewLight OC — all HABITS. (bind/hold/lifted/custom
mechanics: zero code hits — engine work, needs the shield-ceiling recon + spec.)
**11 Settings:** profile OC·T-S · setLinked OC·T-S · setPresets OC·T-S (PresetsManagementView) ·
setHistory OC·T-S (SessionHistoryView) · setData NB·T-S (no data/export screen exists —
NEW SCREEN; wiring + design needed, missing-screens protocol applies) · setDelete OC·T-S

## Judgment calls (flagged)

- paywall counted DB under OB-4's exception — the one node where conformance runs
  prototype←shipped. Reclassify if the founder wants the stricter read.
- conseq* nodes counted DB via their rebuilt host files; copy fidelity vs the new
  registry nodes not pixel-diffed — spot-QA before final close.
- obDayTen is a cosmetic variant of obOutstanding's HomeState case, not a separate path.

## Source provenance

Verified per-file (grep TitheDark/token provenance) by the 2026-08-31 coverage recon;
cross-checked against SCREEN-FLOW-MAP, both specs, WORTHY_HABITS.md, and the register's
embargo + sequencing rulings.
