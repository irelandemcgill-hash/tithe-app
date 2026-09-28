# Design handoff (launch spec) — mapping, blockers and order

> **For agentic workers:** this is the FOUNDER-APPROVAL plan the handoff prompt asked for. It writes no UI code. After approval, each tree gets its own implementation plan (REQUIRED SUB-SKILL superpowers:writing-plans, executed with superpowers:subagent-driven-development), one atlas ID at a time, screenshot open, copy verbatim from the board, tokens from the README.

**Goal:** bring every member-facing surface to `design_handoff_tithe_launch/` (139 atlas IDs) without touching the money path on my own, in the order the founder set.

**Architecture:** the redesign route already exists behind `REDESIGN_ENABLED` (32 sites) with a Home resolver, flow containers per tree and a debug screen router; the handoff mostly re-skins existing screens, replaces the pre-redesign survivors (the Settings tab, Terms, the root gates, the Fitness exit), and adds twelve states that do not exist. Tokens change first so every screen that follows is drawn on the new ground.

**Spec:** `design_handoff_tithe_launch/README.md`, `Playbook.md`, `Design Rules.md`, `Findings.md`; screenshots under `screenshots/<board>/`; boards under `boards/`. Assets are under `boards/assets/` (README corrected 2026-09-28). 47 member photos (`user-*.webp`); `boards/assets/photos/user-map.json` is the source of truth for slots.

**Read on 2026-09-27**, in the handoff's order (CLAUDE.md.handoff → README → Playbook → Design Rules → Findings). The handoff rules are appended to `CLAUDE.md` (`dcfcc117`); the adoption and the token ruling are register §T addendum 27.

> **Revised 2026-09-28** against the updated handoff package (three files changed, verified by checksum against the lane copy; boards, screenshots and assets identical): `Design Rules.md` opens with four superseded lines (both "window" strings, hairlines as elevation, "Light and dark"), the Playbook wins on conflict and every member-facing string comes from the boards; `Playbook.md` counts 14 Home states (H2b and H11 Carried); `README.md` asset paths are `boards/assets/` and the photo count is 47. In this plan: Part 3 renumbered 1 to 8 with the closing paragraph made to agree; G8 and collision 9 split U1/U2 (launch) from U3 to U7 (pending ruling); asset references checked, all `boards/assets/`.

## Global constraints (from the spec, verbatim where quoted)

- Ground `#22160C`, surface `#2E1F13`, ink `#F5F1EA`, glass blue fill `rgba(168,200,230,0.20)` / stroke `rgba(168,200,230,0.70)` 1.5px, quiet tone `rgba(245,241,234,0.08)`, red `#D32929` accent only, rouge `#E8706A` text only. Dark-only.
- "One display number per screen. Nothing below 55% opacity on the dark ground." "No hairlines, drop shadows, or middle-dot separators."
- "Banned words: window, session (except as grammatical fallback), owed, unlock, streak, discipline, failure, punishment." Copy verbatim from the boards.
- Pricing $9.99 monthly, $79.99 yearly; yearly default on the paywall.
- Standing rules still apply: money path is a hard gate (SettlementService, ConsequenceService, SessionService, DonationService, LinkedAccountStore, BankConnectionService, SubscriptionService, LaunchConfigService, ObligationPolicy, Schema*); copy enters through the register as P-items; no `#if` in `PaywallScreen.swift`; pictures before any screen change lands; no `xcodeproj` gem.

---

## Gap Audit (tree level; each tree's implementation plan carries the full audit)

| # | Flow | What exists (verified) | Gap to the handoff | Severity | Owner |
|---|---|---|---|---|---|
| G1 | Every screen | tokens `TitheColors`/`TitheDark` on `#1E1515`/`#1A1211`/`#241A16` grounds, cells `#241A18`, hairlines at ink 15% (`TitheDesignSystem.swift:41,1600-1650`) | new ground, surface, no hairlines; the whole app repaints | launch | engineering (ruled: addendum 27) |
| G2 | Home | resolver order coded (`RedesignHomeState.swift:83-100`) | H9 must outrank upcoming/settled; H1 vs G5 duplicate; H3/H5 shadowed by covers | launch | engineering + founder (which of H1/G5 goes) |
| G3 | Session loop | S1 is the shipped `SessionSetupView`; E5/E6/E7 shipped views; B7 unreadable falls to the shipped ledger | four pre-redesign survivors inside the loop | launch | engineering; E6/E7 behaviour is founder-gated |
| G4 | Onboarding | 39 of 39 drawn on the redesign route | manifesto ruled out on 09-25; step 37/38/39 ruled out on 09-24; email sign-in does not exist | launch | founder (collisions), backend (email auth) |
| G5 | Schedule / Clarity | all states drawn | D1 add/edit/day-tap, D2 route to creator, L1 sums, K9 has no reference | launch for D2, rest per Findings | engineering |
| G6 | Settings | the fifth tab is the shipped `SettingsView` with no redesign branch (`TitheApp.swift:713-716`) | 20 screens to rebuild; "Your data" is new | launch | engineering; T12 wording is counsel |
| G7 | System surfaces | gates G1/G2/G6 and the root paywall are pre-redesign; shield card cannot draw custom UI | G1/G2/G3/G6 rebuild; X3 stays text-only (platform limit) | launch except X3 | engineering; founder on G3 vs onboarding paywall |
| G8 | Universal | seven states; U1 exists in part (the root gate), U2 to U7 do not | U1/U2: one trigger for Screen Time revoked, U2 as the resolved in-app state with G6 only when the app was backgrounded (README, Universal states); U3 to U7: reachability per source and offline queueing are new services, not screens | U1/U2 launch; U3 to U7 after launch unless ruled | engineering (U1/U2); founder decides U3 to U7 |

No sequence diagram at this level; the async gaps (U3 offline sync, U7 offline queue, E7 earn-back restore) get theirs in the tree plans.

---

## Part 0. Collisions the founder must rule on before any tree starts

1. **Copy governance.** The handoff says copy is verbatim from the boards. The standing rule says every new member-facing string enters the register as a numbered P-item she approves. Proposed reconciliation: each tree's plan lists the board strings as one P-batch (P-73 onward) and she approves the batch with the plan; strings that already exist and match stay as they are.
2. **Community tab (M0).** Ruled 2026-09-25 (addendum 25): "An hour is easier to keep with company." / "This space opens in a later update." / "Bring someone." / share text, built and staged. The Playbook draws "Reclaiming, together.", "Invite a friend", quiet "Copy link", four type-only feature cards, and a 14-day friend offer that needs backend support. Which wins.
3. **Manifesto (01–05).** Ruled out 2026-09-25 (addendum 26, staged `d4b9fb55`). The handoff lists the five beats. Which wins.
4. **After the paywall (37, 38, 39).** Founder note 2026-09-24: paywall straight to Home, no scheduling step. The handoff draws 37 A few questions, 38 Your schedule, 39 Enter. Which wins.
5. **Six register strings contain "session"** ("Your first session starts the record.", "You can end a session early at any time…", "During a session", "Your first session starts the count.", "Stay in session", one feed line) and two contain "unlock". The handoff bans both. Each needs a replacement P-item or a "grammatical fallback" exemption.
6. **Dark-only.** Settings offers an appearance switch (`SettingsView.swift:1213-1291`, `appearance_mode`). Remove it, or keep it inert.
7. **Email sign-in (22, G2).** The build has Sign in with Apple only. Email sign-in is a backend and auth change (magic link or password), not a screen. Launch with Apple only, or delay for it.
8. **Two paywalls (36 vs G3).** Already on the board from 09-24. The handoff keeps both by design (36 in onboarding, G3 for a lapsed member). Confirm, and confirm G3 is drawn on the new tokens.
9. **Universal states U3 to U7.** U1 and U2 are launch scope and are not in question: the README ships U2 as the resolved in-app state for Screen Time revoked mid-session, with G6 only when the app was backgrounded, and U1 rides with the H1/G5 single trigger. The other five need new services (reachability per source, offline queue, Health backfill). Launch scope or first update, for U3 to U7 only.
10. **Date.** Submission was targeted for 2026-09-28. This plan replaces that: see Part 3.

**Ruled 2026-09-28** (her rulings file, register §T addendum 29; the file is at `.planning/DECISIONS-2026-09-28-handoff-rulings.md`): 1 batch per tree, P-73 onward. 2 hybrid: Playbook layout, addendum 25 copy, no 14-day offer, no M0b. 3 **01–05 stay**; the manifesto-removal landing was reverted at `cf0e65d7`. 4 37, 38, 39 stay; the 09-24 note is reversed. 5 eight strings become P-73 to P-80 (her five FINAL, three PROPOSED by the agent), plus P-81 and P-82 found by the sweep. 6 the appearance switch is deleted (pulled into step 2). 7 email sign-in ships on 22 and G2; backend feasibility read in STATUS. 8 two paywalls confirmed, G3 on the new tokens, yearly default. 9 U1, U2, U3, U7 launch; U4, U5, U6 first update; U7 is a money-path proposal. 10 submission 2026-10-01, steps 1 to 3 minimum. Every tree is unblocked on rulings; what remains before a tree starts is its own plan and P-batch.

---

## Part 1. Atlas ID → Swift file today

Verification: 173 file:line citations from five read-only mapping agents were checked by script (file exists, line within the file, named symbol within four lines of the cited line): all 173 hold. Status words are the mappers' judgement from reading the code, not a pixel comparison with the boards; NEW claims rest on the mappers' repo-wide greps and are marked as theirs. Totals over 152 rows (grouped IDs counted once): 95 EXISTS, 45 PARTIAL (a view exists on the pre-redesign system or with a material difference; 01 to 05 added 2026-09-28 from the pictures, the 09-27 mapping had no rows for them), 12 NEW.

### Home (Tree 6) and Universal states

Resolver: shipped `HomeStateResolver` (`HomeView.swift:434-466` doc, `:467-497` inputs, `:1080-1093` live) mirrored by `RedesignHomeStateResolver.resolve` (`RedesignHomeState.swift:83-100`); dispatcher `RedesignHomeFlow.body` (`RedesignHomeFlow.swift:121-226`). Order: shieldFailure > actionOutstanding (unless active) > sessionActive > startingSoon > justReclaimed > transferPending > transferSettled > upcomingRelevant > unreadable > empty > idle. Carried/alert standing is a section flag (`RedesignHomeState.swift:20-29,56-58`).

| ID | Existing file(s) and lines | Status | Note |
|---|---|---|---|
| H1 Screen Time off | `HomeScreen.swift:476-505` (`shieldFailureBlock`); `RedesignHomeFlow.swift:124-125` | PARTIAL | Shadowed by the app-level gate `TitheApp.swift:824-854` (Findings H1/G5) |
| H2 Complete transfer | `RedesignHomeFlow.swift:126,139-141` → `HomeScreen.swift:507` (`actionOutstandingBlock`) | EXISTS | |
| H2b The 7 days passed | `RedesignHomeFlow.swift:127-138` → `ObLapsedScreen` (`ObligationScreens.swift`); lapsed flag `HomeView.swift:348-351` | EXISTS | |
| H3 Active | `HomeScreen.swift:569` (`sessionActiveBlock`) | PARTIAL | never visible: `ShieldScreen` cover `HomeView.swift:1016,1844-1846` |
| H4 Starting soon | `RedesignHomeFlow.swift:177-191` → `HomeCommitFlowScreens.swift:24,51` (`HomeSoonScreen`) | EXISTS | View terms opens the shipped month view (Findings H4) |
| H5 Came back to you | `RedesignHomeFlow.swift:192-209` → `HomeCommitFlowScreens.swift:70,106` (`HomeReclaimedScreen`) | PARTIAL | never visible: terminal cover `HomeView.swift:1017,1934-1935` |
| H6 On its way | `RedesignHomeFlow.swift:210-219` → `ObPendingScreen.swift:26,50` | EXISTS | Done pushes the ledger (founder 09-24) |
| H7 Settled | `HomeScreen.swift:744` (`transferSettledBlock`) | EXISTS | attested vs verified not distinguished (Findings H7) |
| H8 Upcoming | `HomeScreen.swift:471-472` (`upcomingBlock`) | EXISTS | |
| H9 Unreadable | `HomeScreen.swift:808` (`unreadableBlock`) | EXISTS | ranks below upcoming and settled (Findings H9) |
| H10 Empty | `HomeScreen.swift:783` (`emptyBlock`) | EXISTS | |
| H11 Idle | `RedesignHomeFlow.swift:142-176` → `HomeIdleScreen.swift:30,77` | EXISTS | |
| H11 Carried | same, carried section `HomeIdleScreen.swift:66-75,275-279`; values `HomeView.swift:297-306` | EXISTS | |
| H12 Carried alert | `RedesignHomeFlow.swift:158-160` → `HomeScreen.swift:913-957` (`standingCard` `.alert`) | EXISTS | leads to B8 (FD-6) |
| Tab shell | `Tithe/Design/TitheTabShell.swift:30,52-103`; `TitheApp.swift:657-720` | PARTIAL | Profile tab is the shipped `SettingsView` (`TitheApp.swift:717-720`); `RedesignProfileScreen` exists, debug-only |
| U1 Home, Screen Time revoked | the gate `TitheApp.swift:824-854` wins over H1 | PARTIAL | two paths fire on one condition |
| U2 Active, Screen Time revoked | gate fires regardless of phase; `ShieldScreen` reads no auth state | NEW | |
| U3 Active, offline | no reachability signal in session/shield code | NEW | |
| U4 Clarity, Health revoked | `ClarityScreen.swift:36-37` has normal/empty/unreadable only; `RedesignClarityTab.swift:167-171` | NEW | nearest shape: `ScheduleScreen.swift:28-29,86-91` permission card |
| U5 Community first day | `CommunityScreen.swift:38-39` normal/quiet only | NEW | superseded by M0 at launch |
| U6 Your Data unreadable | Settings "Your data" (`SettingsRecordScreen` `.setData`, debug-only) has no unreadable branch; Clarity's unreadable exists (`ClarityScreen.swift:37,169`) | NEW | per-source reachability does not exist |
| U7 Transfer pending, offline | `ObPendingScreen.swift:26,50`, online-only; no queue | NEW | |

### Session loop (Trees 7 to 9)

| ID | Existing file(s) and lines | Status | Note |
|---|---|---|---|
| S1 Terms | `Tithe/Screens/SessionSetupView.swift:36` (struct `SessionSetupView`); `RedesignSetupFlow.swift:56`; cover `HomeView.swift:1015,1863-1877` | PARTIAL | Shipped pre-redesign terms screen reused under the flag |
| S1h Health | `PermissionsScreen.swift:135` (`.health` step `:864-868`); `SessionSetupView.swift:404-421`; `RedesignSetupFlow.swift:97-103,169-187` | EXISTS | Reused permissions screen as the gate |
| S2 Where it redirects | `CommitFlowSessionScreens.swift:45` (struct `CommitPathsScreen`); `RedesignSetupFlow.swift:60-70` | EXISTS | Commits on one card tap; founder's 09-24 finding |
| S3 Review | `CommitFlowSessionScreens.swift:207` (struct `CommitReviewScreen`); `RedesignSetupFlow.swift:72-78,131-154` | EXISTS | Engine refusal dismisses silently (Findings S3) |
| S5 Shield | `CommitFlowSessionScreens.swift:369` (struct `ShieldScreen`); `RedesignShieldFlow.swift:16-38`; cover `HomeView.swift:1016,1906-1913` | EXISTS | `scheduleLabel: nil` hard-coded (`RedesignShieldFlow.swift:28`) |
| S6 Reclaimed | `SessionExitScreens.swift:206` (struct `SessionCompleteScreen`); `RedesignTerminalFlow.swift:22-27`; cover `HomeView.swift:1017,1927-1932` | EXISTS | |
| S7 Keep this shape | `HomeView.swift:2007-2039` (`savePresetSheet`), fired `:1978-1983` | PARTIAL | Shipped sheet on both routes; presets never read on the redesign route |
| E1 Gate 1 | `CommitFlowSessionScreens.swift:488` (struct `CommitUnlockScreen`); `RedesignExitChain.swift:21-38`; `TitheApp.swift:886-899` | EXISTS | |
| E2 Gate 2 | `SessionExitScreens.swift:35` (struct `ExitPendingScreen`); `RedesignExitChain.swift:42-48`; `TitheApp.swift:900-902` | EXISTS | |
| E3 Gate 3 Future | `SessionExitScreens.swift:131` (struct `ExitConfirmScreen`); `RedesignExitChain.swift:52-63`; `TitheApp.swift:903-904` | EXISTS | Calls `confirmTitheAndExit()` (gated engine) |
| E3 Gate 3 Philanthropy | same struct; headline by method `RedesignExitChain.swift:55-56` | EXISTS | one screen, two headlines |
| E4 Future | `ConsequenceScreens.swift:237` (struct `ConsequenceConfirmScreen`); `RedesignExitChain.swift:99-123`; `TitheApp.swift:960-994` | EXISTS | "Tithe is watching for it." before any claim (Findings E4) |
| E4 Philanthropy | same struct, `(.cause, .completed)` only (`RedesignExitChain.swift:101`) | EXISTS | |
| E5 Gift not completed | `Tithe/Views/ConsequenceConfirmationView.swift:9` (shipped); fallback `TitheApp.swift:983-994` | PARTIAL | pre-redesign view as fallback |
| E6 Fitness decision | `Tithe/Views/FitnessExitDecisionView.swift:28` (shipped); `TitheApp.swift:909-917`; redesign `FitnessExitScreen` at `SessionExitScreens.swift:274` unreachable (`RedesignExitChain.swift:69-71` vs `SessionService.swift:529`) | PARTIAL | FD-139/140 |
| E7 Earn back | `Tithe/Screens/ActiveSessionView.swift:48` (shipped); `RedesignShieldFlow.swift:22-23,51-66` | NEW | FD-36 kept the shipped view |
| E8 Carried | `ConsequenceScreens.swift:28` (struct `ConsequenceCarriedScreen`, `.open`); `RedesignTerminalFlow.swift:28-31,122-136` | EXISTS | renders when nothing carried (Findings E8) |
| E8b Settled | `ConsequenceScreens.swift:155` (struct `ConsequenceCompletedScreen`); `RedesignTerminalFlow.swift:46-51` | EXISTS | |
| E8c Passed | `ConsequenceScreens.swift:28` (`.expired`); `RedesignTerminalFlow.swift:52-54` | EXISTS | |
| E9 Shield alert | `.alert` at `TitheApp.swift:1155-1163` | EXISTS | system alert, not a screen |
| B4 Fulfil linked | `ObligationScreens.swift:336` (struct `FulfillScreen`); `RedesignFulfillFlow.swift:19-105`; `HomeView.swift:1047-1050` | EXISTS | calls `SettlementService` (`RedesignFulfillFlow.swift:160,174`), gated |
| B4 Fulfil not linked | same, `ObligationScreens.swift:521-545` | EXISTS | no route to Plaid Link (Findings B4) |
| B4 Fulfil Philanthropy | same, copy overrides `RedesignFulfillFlow.swift:55-68` | EXISTS | |
| B4 Checking | same, `ObligationScreens.swift:360-368` | EXISTS | a state, not a screen |
| B7 Ledger | `ObligationScreens.swift:587` (struct `LedgerScreen`); `RedesignLedgerFlow.swift:32-71`; `HomeView.swift:1027-1039` | EXISTS | |
| B7 Ledger empty | same, `ObligationScreens.swift:648-653` | EXISTS | |
| B7 Ledger unreadable | falls back to shipped `Tithe/Screens/LedgerView.swift:14` (`RedesignLedgerFlow.swift:39-77`) | NEW | |
| B8 Settle another way | `ObligationScreens.swift:199` (struct `ObDebtSettleScreen`); `RedesignDebtSettleFlow.swift:13-34` (`:27` both dismiss); `HomeView.swift:1055-1058` | PARTIAL | FD-6 |

### Onboarding (Trees 2 to 5)

| ID | Existing file(s) and lines | Status | Note |
|---|---|---|---|
| 01–05 Manifesto beats | `Tithe/Screens/Redesign/ManifestoScreen.swift:23` (`Copy.beats` `:360-407`); container `RedesignOnboardingContainerView.swift:55-56`; `OnboardingState.swift:109,178,619` | EXISTS | Founder ruled them OUT on 09-25 (addendum 26; staged `staged/remove-manifesto` @ `d4b9fb55`, unlanded). The handoff still lists them: collision to rule |
| 01 Beat 1 | `ManifestoScreen.swift` (five photo beats, five-dot pager, Continue / "Set the terms", wordmark, Skip; captures `.planning/redesign/release-flag-walk/0N-manifesto-beatN.png`) | PARTIAL | added 2026-09-28, from the pictures: same surface; the board changes the copy (five headlines, five sub lines), the photographs, drops the wordmark and Skip, adds a back chevron from beat 2 |
| 02 Beat 2 | `ManifestoScreen.swift` (five photo beats, five-dot pager, Continue / "Set the terms", wordmark, Skip; captures `.planning/redesign/release-flag-walk/0N-manifesto-beatN.png`) | PARTIAL | added 2026-09-28, from the pictures: same surface; the board changes the copy (five headlines, five sub lines), the photographs, drops the wordmark and Skip, adds a back chevron from beat 2 |
| 03 Beat 3 | `ManifestoScreen.swift` (five photo beats, five-dot pager, Continue / "Set the terms", wordmark, Skip; captures `.planning/redesign/release-flag-walk/0N-manifesto-beatN.png`) | PARTIAL | added 2026-09-28, from the pictures: same surface; the board changes the copy (five headlines, five sub lines), the photographs, drops the wordmark and Skip, adds a back chevron from beat 2 |
| 04 Beat 4 | `ManifestoScreen.swift` (five photo beats, five-dot pager, Continue / "Set the terms", wordmark, Skip; captures `.planning/redesign/release-flag-walk/0N-manifesto-beatN.png`) | PARTIAL | added 2026-09-28, from the pictures: same surface; the board changes the copy (five headlines, five sub lines), the photographs, drops the wordmark and Skip, adds a back chevron from beat 2 |
| 05 Beat 5 | `ManifestoScreen.swift` (five photo beats, five-dot pager, Continue / "Set the terms", wordmark, Skip; captures `.planning/redesign/release-flag-walk/0N-manifesto-beatN.png`) | PARTIAL | added 2026-09-28, from the pictures: same surface; the board changes the copy (five headlines, five sub lines), the photographs, drops the wordmark and Skip, adds a back chevron from beat 2 |
| 06 Thesis | `ThesisScreen.swift:15`; container `:57-58` | EXISTS | |
| 07 Problem | `ProblemScreen.swift:12`; `:59-60` | EXISTS | |
| 08 Tagline | `TaglineScreen.swift:11`; `:61-62` | EXISTS | |
| 09 How it works | `HowItWorksScreen.swift:12`; `:65-66` | EXISTS | |
| 10 What do you value | `ForkScreen.swift:51`; `:67-73` (`.redirect`) | EXISTS | |
| 11–13 Nothing is lost | `PathConcreteScreen.swift:15` (per-path sub `:59-61`); `:74-76` | EXISTS | one view, three paths |
| 14–16 Your Tithe | `TheDealScreen.swift:22` (cells `:72-84`); `:77-79` | EXISTS | one view, three paths |
| 17 Audit intro | `AuditIntroScreen.swift:20`; `RedesignAuditFlow.swift:32-33`; container `:80-81` | EXISTS | |
| 18 Which takes the most | `AuditPlatformsScreen.swift:39` (options `:112`, list pinned to five at `AuditContentBlocks.swift:466-469`) | EXISTS | founder: add "Other apps" (FD-89) |
| 19 What did it give back | `AuditRatingsScreen.swift:23`; flow `:38-39` | EXISTS | |
| 20 What do you want back | `AuditCommitmentsScreen.swift:18`; flow `:40-43` | EXISTS | |
| 21 Noted | `AuditNotedScreen.swift:23`; flow `:44-45` | EXISTS | |
| 22 The threshold | `SignInScreen.swift:67`; container `:94-129` | PARTIAL | Sign in with Apple only; handoff asks for email sign-in too (Findings G2/O14) |
| 23 Screen Time | `PermissionsScreen.swift:135` step `.screenTime`; `RedesignPermissionsFlow.swift:27-30`; container `:82-91` | EXISTS | |
| 24 Notifications | same, step `.notifications` | EXISTS | `OnboardingScreen.notifications` is an unrelated auto-advance stub (`:185`) |
| 25 Apple Health | same, step `.health`, Fitness only (`:90-91`) | EXISTS | |
| 26 Permissions checklist | same, step `.done` | EXISTS | |
| 27 What gets shielded | `AppSelectionScreen.swift:72`; `RedesignAppSelectionFlow.swift:26`; container `:92-93` | EXISTS | |
| 28 Set your Tithe | `AmountFutureScreen.swift:18,54`; `RedesignAmountFlow.swift:31-53`; container `:133-145` | EXISTS | |
| 29 Where does your Tithe go | `LinkChooseScreen.swift:17`; `RedesignLinkFlow.swift:78-93`; container `:147-177`, live `:296-315` | EXISTS | |
| 30 Which account | `LinkCheckingScreen.swift:18` (`:115`); flow `:95-109` | EXISTS | |
| 31 Link consent | `LinkConsentScreen.swift:52`; flow `:110-121` | EXISTS | |
| 32 Linked | `LinkCompleteScreen.swift:23`; flow `:122-136` | EXISTS | P-68 landed 09-22 |
| 33 How measured | `FitGoalScreen.swift:16`; container `:179-184` | EXISTS | |
| 34 How much | `FitTargetScreen.swift:25`; same flow | EXISTS | |
| 35 Which cause | `CharityPickerScreen.swift:43`; `RedesignCharityFlow`; container `:263-272` | EXISTS | five causes, no search |
| 36 Paywall | `PaywallScreen.swift:24`; `RedesignPaywallFlow.swift:35`; container `:186-206` | EXISTS | no `#if` allowed in this file (standing rule) |
| 37 A few questions | `Tithe/Screens/Schedules/StartingScheduleFlowView.swift:24` (pre-redesign "Paper"); `RedesignStartingScheduleFlow.swift:38-42`; container `:207-241` | PARTIAL | founder 09-24: drop this step after the paywall |
| 38 Your schedule | `StartingScheduleScreen.swift:20`; flow `:50-58` | EXISTS | same note |
| 39 Enter | `CelebrationScreen.swift:42`; container `:242-256` | EXISTS | founder 09-24: paywall straight to Home |

### Schedule and Clarity (Trees 10 to 11), Community and Settings (Trees 12 to 13)

| ID | Existing file(s) and lines | Status | Note |
|---|---|---|---|
| D1 Week board | `ScheduleScreen.swift:26` (`RedesignScheduleScreen` `.normal`); `RedesignScheduleTab.swift:72-81`; `TitheApp.swift:672` | EXISTS | no add, edit or day tap (Findings D1) |
| D2 Nothing scheduled | same, `.empty` | EXISTS | no route to the schedule creator (Findings D2) |
| D3 Calendar access off | same, `.permission`; `RedesignScheduleTab.swift:135-146` | EXISTS | takes over while schedules run (Findings D3) |
| D4 Unreadable | same, `.unreadable`; `RedesignScheduleTab.swift:76-80` (`retryAction: {}`) | EXISTS, dead | never reaches the live tab |
| L1 The record | `ClarityScreen.swift:34` (`RedesignClarityScreen` `.normal`); `TitheApp.swift:686-696` | EXISTS | "redirected this week" sums durations (Findings L1) |
| L2 Empty | same, `.empty`; `RedesignClarityTab.swift:284-289` | EXISTS | |
| L3 Unreadable | same, `.unreadable` | EXISTS | habits failure takes the whole tab (Findings L3) |
| L4 Audit | `Tithe/Screens/AuditRetakeView.swift:12` (shipped) | PARTIAL | pre-redesign |
| K1 Habits | `HabitsScreens.swift:35` (`RedesignHabitsScreen` `.habits`); `RedesignHabitsFlow.swift:20-38` | EXISTS | |
| K2 Nothing chosen | same, `.empty` | EXISTS | |
| K3 Unreadable | same, `.unreadable` | EXISTS | |
| K4 Quiz 1 of 3 | same, `.quizValues` | EXISTS | |
| K5 Quiz 2 of 3 | same, `.quizWeighs` | EXISTS | |
| K6 Quiz 3 of 3 | same, `.quizPace` | EXISTS | |
| K6p Proposed | same, `.proposal`; save `RedesignHabitsFlow.swift:305-322` | EXISTS | keeping reactivates old habits (Findings K6p) |
| K7 The library | same, `.addLibrary` | EXISTS | |
| K8 Write your own | same, `.custom` | EXISTS | |
| K9 When | `HabitsScreens.swift:35,69` (`.cue`); `RedesignHabitsFlow.swift:43-45` | EXISTS | post-atlas (FD-57); no debug node |
| M0 Coming soon | none on the lane; `RedesignCommunityPlaceholder` on `staged/community-placeholder` (worktree `~/Tithe-staged-community`, `CommunityScreen.swift:383`) | NEW (staged) | copy collision: P-69..P-72 (09-25) vs the Playbook's "Invite a friend" / "Reclaiming, together." |
| M0b After invites | none | NEW | invite tokens parked (`TitheApp.swift:721-726`) |
| M1 Members this week | `CommunityScreen.swift:36` (`.normal`); `RedesignCommunityTab.swift:15-52` | EXISTS | post-launch per README |
| M2 Quiet | same, `.quiet` | EXISTS | post-launch |
| M2u Unreadable | none | NEW | post-launch |
| M3 Piece | `Tithe/Screens/Community/CommunityPieceReaderView.swift:20`; `RedesignCommunityTab.swift:20-26` | EXISTS | post-launch |
| T1 Settings | `Tithe/Screens/SettingsView.swift:3` (shipped, unconditional `TitheApp.swift:713-716`); `RedesignProfileScreen` (`ProfileScreen.swift:35`) debug-only | PARTIAL | the whole fifth tab is pre-redesign |
| T2 Schedules / empty / T2e New | `Tithe/Screens/Schedules/ScheduleListView.swift:4`, `ScheduleEditorView.swift:4`; `SettingsView.swift:162` | PARTIAL | pre-redesign |
| T9 Where it goes | `Screen6_Redirect.swift:253` (`MethodSwitcherSheet`); `SettingsView.swift:594-597,1042-1043` | PARTIAL | pre-redesign |
| T9c Your cause | `Screen6_Redirect.swift:154` (`Screen9C_CharityPicker`); `SettingsView.swift:1045-1046` | PARTIAL | pre-redesign |
| T9f Fitness goal | `Screen6_Redirect.swift:407` (`FitnessGoalEditorSheet`); `SettingsView.swift:1048-1049` | PARTIAL | pre-redesign; no Health path (Findings) |
| T10 Monthly standard | `Screen6_Redirect.swift:581` (`MonthlyStandardEditorSheet`); `SettingsView.swift:1051-1052` | PARTIAL | pre-redesign |
| T10r Remove standard | same, dialog `:636-648` | PARTIAL | |
| T11 Checking account | `SettingsView.swift:691-701, 773-806`; `Tithe/Views/PlaidLinkView.swift:10` | PARTIAL | the only bank-link surface |
| T12 Remove linked | `SettingsView.swift:735-753` | PARTIAL | dialog wording is a counsel item; ENG-3 C-3 |
| Sign out | `SettingsView.swift:368-404` | PARTIAL | pre-redesign dialog |
| Delete account | `SettingsView.swift:409-450`; `SettingsDeleteScreen` (`SettingsScreens.swift:320`) debug-only | PARTIAL | |
| Delete failed | `SettingsView.swift:452-460` | PARTIAL | P-57 landed |
| Your data | `SettingsRecordScreen(.setData)` (`SettingsScreens.swift:35,39-40`) debug-only | NEW on the live route | per-source reachability does not exist |
| T15 Audit history | `Tithe/Screens/AuditHistoryView.swift:8`; `SettingsView.swift:1060-1061` | PARTIAL | pre-redesign |
| T17 Time reclaimed | `Tithe/Screens/SessionHistoryView.swift:8`; `SettingsView.swift:1188-1189`; redesign `SettingsRecordScreen(.setHistory)` debug-only | PARTIAL | |
| T18 Legal | `Tithe/Views/PrivacyPolicyView.swift:7`, `TermsOfServiceView.swift:7`, `LegalWebView.swift:7-21`; `SettingsView.swift:1324,1330` | PARTIAL | no loading/error state |

### System surfaces (Trees 0, 1, 14, 15)

| ID | Existing file(s) and lines | Status | Note |
|---|---|---|---|
| G0 Splash | `Tithe/Screens/SplashView.swift:226-393`; overlay at `TitheApp.swift:1347-1353` | EXISTS | Lockup, grain, bloom, 800 ms indicator; handoff G0 needs the ruled 1 s hold (addendum 24) |
| G1 Storage | `Tithe/Views/StoreUnavailableView.swift:31-101`; gate `TitheApp.swift:587-594` | PARTIAL | Pre-redesign light ground with a hairline |
| G2 Sign in again | `Tithe/Screens/Auth/SignInView.swift:3-87`; gate `TitheApp.swift:614-617` | PARTIAL | Flat ground, no campaign still or scrim; email sign-in does not exist |
| G3 Paywall again | `Tithe/Screens/Paywall/PaywallView.swift:16-379` (`isExpiredMode` `:34-36`); gate `TitheApp.swift:618-637` | PARTIAL | Pre-redesign paywall; founder's "two paywalls" note |
| G5 Screen Time gate | `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:36-156`; `TitheApp.swift:824-854` (non-revoked arm) | PARTIAL | Redesign screen exists; revoked arm falls back to the modal |
| G6 Revoked mid-session | `Tithe/Views/ReAuthorizationModalView.swift:8-117`; `TitheApp.swift:839-842, 855-859` | PARTIAL | Pre-redesign modal; `TitheApp.swift:829-838` says no redesign surface exists |
| X1 Live Activity Lock Screen | `TitheWidgets/TitheWidgetsBundle.swift:86-113` | EXISTS | Countdown + consequence line |
| X1 Dynamic Island | `TitheWidgets/TitheWidgetsBundle.swift:38-63` | EXISTS | |
| X1 Compact | `TitheWidgets/TitheWidgetsBundle.swift:64-81` | EXISTS | |
| X2 Rectangular | `TitheWidgets/TitheWidgetsBundle.swift:186-197` | EXISTS | |
| X2 Small | `TitheWidgets/TitheWidgetsBundle.swift:199-220` | EXISTS | |
| X2 Inline | `TitheWidgets/TitheWidgetsBundle.swift:182-184` | EXISTS | |
| X3 Shield in session | `ShieldConfigExtension/ShieldConfigurationProvider.swift:156-187`; `Tithe/ShieldCopy.swift:149-163` | PARTIAL | ManagedSettingsUI allows no custom view: no clock, ring, custom type (provider header `:6-43`) |
| X3 Shield scheduled | `Tithe/ShieldCopy.swift:65-94`; provider `:157-187` | PARTIAL | Same ceiling |
| X3 Shield Fitness | `Tithe/ShieldCopy.swift:110-123, 149-163`; provider `:126-152` | PARTIAL | Same ceiling |
| X6 Watch ready | `TitheWatch/TitheWatchApp.swift:206-268` | EXISTS | |
| X6 Watch reclaiming | `TitheWatch/TitheWatchApp.swift:165-191` | PARTIAL | Label "In session" |
| X6 Watch reclaimed | `TitheWatch/TitheWatchApp.swift:196-201` | PARTIAL | "Kept." wording |
| X6 Watch not set up | `TitheWatch/TitheWatchApp.swift:252-265` | EXISTS | |
| X7 Complete | `Tithe/Services/NotificationService.swift:212-226`, copy `:180-183` | EXISTS | |
| X7 Reminder | `NotificationService.swift:412-460, 544-576` | EXISTS | Says "focus session" (Findings X7) |
| X7 Summary | `NotificationService.swift:584-604` | EXISTS | |
| X7 Trial | `NotificationService.swift:230-243, 286-337` | EXISTS | |
| X7 Lapsed | `NotificationService.swift:236-239, 349-387` | EXISTS | |
| R6 Refused start | `SessionService.swift:90, 257-266`; `ScheduleService.swift:280-293`; `HomeView.swift:918-1002`; copy `CopyBank.swift:1873` | PARTIAL | Generic notice; the board names the schedule block |
| R7 Reversed | `SettlementService.swift:231-233`; copy `CopyBank.swift:1870` | PARTIAL | Home-side consumer of the withdrawn notice not found by the mapper (to verify) |

---

## Part 2. Findings items that block each tree, with a proposed owner

Owner key: **F** founder ruling in her words · **E** engineering, no gate · **M** money path, founder converts · **B** backend deploy, founder runs · **C** counsel · **D** design (a screen is missing from the boards) · **P** platform limit.

### Tree 6, Home
| Item | Blocks | Owner | Already on record |
|---|---|---|---|
| H1 and G5 both fire on revoked Screen Time | H1, U1, U2 | F (which goes) then E | Findings; `TitheApp.swift:820-823` |
| H3 and H5 never render under the covers | H3, H5 | F (remove the covers or the states) | UX audit A.8; "stay focused returns home" staged `782ec43e` |
| H3 End early bypasses gate E1 | H3 | M (`SessionService.requestEarlyExit`) | caveat recorded 09-21 |
| H4 View terms opens the month view | H4 | E | Findings |
| H6 Done pushes the ledger; should dismiss | H6 | F (ruled 09-24 as a question: Home while pending) | board item |
| H6 copy vs 7-day check | H6 | F (copy) + E | Findings |
| H7 attested vs verified | H7 | E (ObligationPolicy read only) | Findings |
| H9 must outrank upcoming and settled | H9 | E (`RedesignHomeState.swift:94-97` order) | Findings |
| H11 redirect module passed nil | H11 | E | Findings |
| H12 opens B8 which writes nothing | H12, B8 | F (FD-6) then M | FD-6 held |
| Destination literal "Future" | H2, H6, H7, E3, E4 | E (reads the record; P-64a/65a/66a landed for gifts) | partly landed 09-22 |

### Trees 7 to 9, Session loop
| Item | Blocks | Owner | Already on record |
|---|---|---|---|
| S1 app selection deleted after each session | S1 | E | Findings |
| S1/S3/Home counts and clock formats differ | S1, S3 | E | Findings |
| S3 engine refusal dismisses silently | S3 | E (screen) + M if the engine changes | Findings |
| S2 re-asks the path and commits on one tap | S2 | F (ruled as a question 09-24) then E | founder's 09-24 walk |
| S5 Stay focused does nothing; schedule label nil | S5 | F ("stay focused returns home" staged) + E | staged `782ec43e` |
| S7 presets never read on the redesign route | S7 | F (keep or drop S7) | Findings |
| E4 "Tithe is watching for it" before a claim | E4 | F (copy) | Findings |
| E4 Philanthropy amount unverified; kill during handoff | E4, E5 | M (`ConsequenceService`, `DonationService`) | Findings |
| E6 redesign screen unreachable; three options vs two | E6 | F (FD-139(b) vs FD-140(b)) then M | held |
| E7 progress never shown; Live Activity ends; poller not restored | E7 | M (`SessionService`) + D (no redesign E7 exists) | FD-36 |
| E8 renders when nothing is carried | E8 | M | Findings |
| E8c fires at session end, not day 2 | E8c | M | Findings |
| B4 not linked has no route to Plaid Link | B4 | E (route) + M (`BankConnectionService`) | Findings; T11 is the only surface |
| B7 unreadable falls to the shipped ledger | B7 | E | Findings |
| B8 both choices dismiss | B8 | F (FD-6) then M | held |
| R3 kills on E1–E3 lose the exit | E1–E3, E6 | M ("convert settle survives a kill" reviewed safe) | FD-140(a) held |
| Witness backend | B4, H6, H7 | B (ENG-3 C-1..C-4 then one deploy) | held |

### Trees 2 to 5, Onboarding
| Item | Blocks | Owner | Already on record |
|---|---|---|---|
| Manifesto in or out | 01–05 | F | addendum 26 staged |
| Email sign-in | 22, G2 | F then B | new |
| After the paywall | 37–39 | F | 09-24 note |
| Audit "Other apps" | 18 | F ("add Other apps to the audit") then E | FD-89 |
| 32 Linked fixture literal | 32 | done (P-68) | landed 09-22 |
| G3 in onboarding shows "Fourteen days free" to ineligible members | 36 | done (FD-135) | landed 09-20 |

### Trees 10 to 11, Schedule and Clarity
| Item | Blocks | Owner |
|---|---|---|
| D1 calendar events as grey blocks, day tap, Shield this | D1 | D confirms the drawn board; E |
| D2 "Add a schedule" opens T2 | D2 | E (T2 is pre-redesign; order matters) |
| D3 takes over while schedules run | D3 | E |
| D4 Try again is a no-op; unreachable | D4 | E (or drop) |
| L1 sums durations; habits count ignores rest day | L1 | E |
| L2 habits and audit unreachable until a session | L2 | E |
| L3 habits failure takes the whole tab | L3 | E |
| K1 invite row leads to a dead switch; binding schema not live | K1 | F (drop the row for launch) |
| K6p reactivates old habits silently | K6p | E (FD-79 fix) |
| K9 no reference design | K9 | D |

### Trees 12 to 13, Community and Settings
| Item | Blocks | Owner |
|---|---|---|
| M0 copy and the invite mechanism (token service parked; 14-day offer needs backend) | M0, M0b | F (which copy) + B (offer) |
| T1 fifth tab is the shipped SettingsView | every T | E (largest single tree) |
| T12 dialog claims Tithe can debit | T12 | C + F (copy) |
| Remove linked accounts fails silently | T12 | B (ENG-3 C-3) |
| T2 context-menu delete has no confirmation | T2 | E |
| T9 Future dims when savings off | T9 | E |
| T9f no Health path | T9f | E |
| T13/T14 second habits list and quiz | T1 | E (remove; FD-79) |
| T17 early exits in the destructive colour | T17 | E |
| T18 web views have no loading/error state | T18 | E |
| Your data per-source reachability | Your data, U6 | F (scope) then E |

### Trees 0, 1, 14, 15, System surfaces
| Item | Blocks | Owner |
|---|---|---|
| G1, G2, G6 are pre-redesign | G1, G2, G6 | E |
| G3 root paywall | G3 | F (collision 8) then E; no `#if` in `PaywallScreen.swift` |
| G5 "Not now" does nothing; wrong copy for never-granted | G5 | E |
| G6 "membership suspended" overstates | G6 | C + F (copy) |
| G0 splash hold | G0 | F (movement) then E; addendum 24 |
| X1 Live Activity ends during earn-back | X1, E7 | M |
| X2 widget counts early-exit time; not reloaded on deletion | X2 | E |
| X3 no end time or destination; earn-back figures | X3 | P (ManagedSettingsUI draws text only) + E for the figures |
| X6 watch wording and refused-start feedback | X6 | E; subscription check on watch start is M |
| X7 reminder says "focus session"; timings; audit check-in | X7 | E |
| R6 notice names the block | R6 | E |
| R7 withdrawn notice consumer | R7 | E (verify first) |
| A1 listing stale | A1 | F (ASC; P-63 A recorded) |

---

## Part 3. Implementation order

Each step is a tree plan with its own Gap Audit, P-batch, pins, captures and gate; each lands on the founder's word after pictures; builds are cut only at the marked points. Money-path items inside a step ride as proposals until converted.

1. **Tokens** (ruled, addendum 27): ground, surface, ink, glass, quiet, red, rouge; hairlines to zero; launch colour set; token pins moved. One branch, pictures of Home idle, Terms, Settings, the paywall before landing. Every later step draws on this.
2. **Home resolver and tab shell**: H9 rank, H1/G5 single trigger (U1 is this state on Home), Profile tab onto the redesign shell, H4 route, H11 module, destination from the record, H6/H7 per the rulings. Covers question (H3/H5) as ruled.
3. **Session loop S1–S7 and E-gates**: S1 rebuilt on the redesign (the largest single screen), S2 per ruling, S3 refusal state, S5 label and Stay focused, S6, S7 per ruling, E1–E4 re-skin, E5 redesign, E6 per FD-139/140, E7 designed then built, E8/E8b/E8c, B4 route to link, B7 unreadable, B8 per FD-6, U2 as the resolved shield state for Screen Time revoked with G6 only when backgrounded. **Build 31 here**: TestFlight walk of the whole loop.
4. **Onboarding**: the ruled collisions first, then a re-skin pass over 06–36 against the screenshots, 22 threshold per the email ruling.
5. **Schedule and Clarity**: D2 route, D1 board, D3, L1 sums, L2/L3, K6p, K9. 
6. **Settings**: the fifth tab onto the redesign shell with the 20 screens, Your data, T12 wording after counsel.
7. **System surfaces**: G0 hold, G1/G2/G6 rebuilt, G3 per ruling, G5, X-surfaces text and figures, X7 wording, R6/R7. **Build 32 here**: full hardware walk.
8. **Universal states** (ruled 2026-09-28): U3 (offline during the shield) and U7 (offline transfer queue, a money-path proposal) move into step 3 with the session loop; U4 (Health revoke and backfill), U5 (superseded by M0) and U6 (per-source reachability) are first update. U1 and U2 are already in steps 2 and 3.

**What this does to the date.** Steps 1 to 3 are the minimum that makes the app one visual system on the path Review walks (Home, the loop, the exit). Read as a submission: step 3 ends with build 31 and a walk; steps 4 to 7 are two to three further builds, with build 32 at the end of step 7; step 8's launch half (U3, U7) folds into step 3. **Ruled 2026-09-28: submission 2026-10-01, steps 1 to 3 minimum, trees 4 to 8 in the first update if they miss it.** Step 2 also carries the appearance-switch deletion (ruling 6). Email sign-in (ruling 7) is a backend item on the same date; the controller's reachability finding is in STATUS, dated 2026-09-28.

---

## Execution handoff

After approval: per-tree plans in `.planning/plans/` with full code steps, executed one atlas ID at a time by subagent-driven development, screenshot open, board copy verbatim, tokens from the README, and a question to the founder before any Playbook rule is bent.
