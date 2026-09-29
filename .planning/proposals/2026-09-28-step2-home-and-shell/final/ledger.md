# SDD ledger — plan: .planning/plans/2026-09-28-step2-home-and-shell.md

Branch staged/step2-home-shell, worktree ~/Tithe-staged-home, started at 830678ba (lane head). Approval: founder, verbatim, "Approve step 2 and I accept your recommendations for d6,7,8" (register §T addendum 37). Spec: design_handoff_tithe_launch/ + her rulings file (.planning/DECISIONS-2026-09-29-step2-rulings.html) + revision.md.

## Pre-flight scan

| Pair / task | Produces vs consumes | Found |
|---|---|---|
| T1 own text | theme roles vs shell titles | consistent; `tabActive`/`tabActiveTileFill` readers must all go (grep) |
| T2 own text | TitheApp root vs Settings | consistent; Schema appearanceMode untouched (gated) |
| T3 own text | both resolvers + pins | consistent |
| T4 ↔ T5 ↔ T7–T12 | HomeScreen.swift Copy/header shared | sequential on one branch; no conflict |
| T4b ↔ T5, T8, T8b, T9, T10, T12 | `DestinationNaming.destination(...)` consumed by every destination string | T4b must land first; dispatched together with T5 |
| T5 own text | provisional P-batch vs her table | CONFLICT: provisional strings ("to your savings", P-112 "your savings", P-113 "Fitness, read…", P-76 "hour") superseded |
| T6 ↔ T8 | photoTreatment(.actionOutstanding) framed vs v2 full-bleed | CONFLICT |
| T8 ↔ T8b | H2/H2b card pill → B4 sheet | consistent; same dispatch |
| T9 own text | H3 figure "1:27" vs her durations rule | CONFLICT |
| T10 own text | H7 eyebrow per attested vs her two forms (main + small line) | CONFLICT |
| T11 own text | H8 "record card without comparison" vs her P-108 rule | CONFLICT |
| T12 own text | P-112/P-113 provisional vs her table; H11 Carried capture route | CONFLICT (strings); route added by revision |
| Global Constraints | trailer "Claude Fable 5.1"; floor 2785; red edge "Upcoming cell only" | CONFLICT: trailer now Opus 5.5 per the harness attribution; floor is 2801 since email landed; red edge also H3 shielded cell per her rule |

Ruling: T5 uses her strings table in revision.md, not the provisional P-batch — her file wins by her words — cost if wrong: string rework, pins move again.
Ruling: T6 maps `.actionOutstanding` (H2, H2b) to full-bleed, not framed — her v2 screens draw both full-bleed — cost if wrong: one enum case.
Ruling: T9 H3 figure is a duration ("1h 27m") and the S5 dial moves to `durationLabel` — her durations rule — cost if wrong: one formatter call.
Ruling: T10 H7 draws two forms (main line P-106/P-115, small line "Settled"/P-107) — her D4 table — cost if wrong: one function.
Ruling: T11 H8 record card carries P-108 when both months have data — her comparison-line rule — cost if wrong: one conditional.
Ruling: T12 strings per her table (P-112 "%@", P-113 "read from Apple Health") — her file — cost if wrong: two constants.
Ruling: commit trailer is `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` — the current harness attribution reminder replaced the earlier one — cost if wrong: trailer text in commit messages only.
Ruling: floor base is 2801 (lane gate at e0513498) — measured — cost if wrong: floor arithmetic, caught by the gate.
Ruling: red edge on H3's shielded cell stays — her red-edge rule — cost if wrong: none (the board draws it).
Ruling: dispatch grouping: T3+T4 together (small, same file family); T4b+T5 together (resolver feeds strings); T8+T8b together (card opens sheet) — each group reviewed as one unit — cost if wrong: larger review diffs.

## Tasks
Task 1: dispatched (base 830678ba, implementer a79f96714c0640954, sonnet)
Task 1: first pass 557fe481 (DONE_WITH_CONCERNS). Its 6 "pre-existing" failures were the controller's error: common.md set the simulator to content_size medium; iOS default (100%) is large. Reset to large; the 96 tests pass at 830678ba. common.md corrected.
Ruling: the live shell hides iOS 26's native glass tab bar and draws TitheTabBar retuned to the handoff (labels always, 55% idle, no tile, SF Symbols light incl. eye) — the native bar cannot render D1 on iOS 26 (captures 01a-01d show the system pill) — cost if wrong: native tab behaviours (re-tap to top, system a11y) must be rebuilt; reversible to native.
Ruling: tab labels display uppercase via textCase; the string and VoiceOver name stay title case — the board draws caps; copy unchanged — cost if wrong: one modifier.
Task 1: fix round 1/5 dispatched (resume a79f96714c0640954) — drawn bar + uppercase + 0 failures at content_size large.
Task 1: fix round 1/5 done a64898fd (drawn bar, uppercase; 2796/4/0 at large). Task 1: fix round 2/5 dispatched — remove new VoiceOver string "%d of %d" (use system tab-bar trait), fix Clarity empty-state overflow the drawn bar introduced.
Task 1: fix round 2/5 done 553c077c (no new string: system .isTabBar trait; TabBarInsetWriter sets additionalSafeAreaInsets so pages clear the bar; 2799/4/0). common.md: uninstall before captures (seed data leaked into 01a).
Task 1: review (opus) — spec ✅; Important 1: inset/hider tests miss the restore direction and carry a vacuous row. Minors: fixed sleeps; titheRedesignPush unpinned; stale comments; dead code; native re-tap-to-root and Large Content Viewer not rebuilt; tag/content index agreement unpinned.
Task 1: minor (deferred): dead code TitheTabBar.Metrics.standardInactiveOpacity, TitheDark.tabBarStandard, TitheTypography.Tracking.tabLabel, TitheTabGlyph.swift (pbxproj edit needed).
Task 1: minor (deferred): re-tapping the active tab no longer pops to root; no Large Content Viewer at accessibility sizes (cost of the drawn-bar ruling).
Task 1: minor (deferred): tag/content index agreement no longer pinned.
Task 1: ⚠️ items resolved by controller: VoiceOver "Tab, n of 5" not heard (device check owed, stated to founder); Settings-selected capture owed at Task 13; iOS 17/18 not run (no runtime installed; stated); accessibility-size label growth in the 58pt bar deferred to the a11y pass.
Task 1: fix round 3/5 dispatched (resume) — restore-direction test, no vacuous row, poll not sleep, push pin, stale comments.
Task 1: fix round 3/5 done d06da99c (restore-direction test, poll not sleep, push pin, comments; 2799/4/0). Re-review dispatched (sonnet). Task 2 dispatched in parallel from d06da99c (reviewers are read-only; a Task 1 fix, if any, is sequenced after Task 2).
Task 1: fix round 3 re-review: 4 addressed, 0 open. Task 1: complete (commits 830678ba..d06da99c, review clean after 3 fix rounds)
Task 2: implemented 961058c1 (2800/4/0; Schema appearanceMode left, gated). Minor (deferred): CopyBank appearanceSectionTitle "Appearance" now unused; withdraw in the register at landing.
Task 2: review dispatched (sonnet, a3fe7067bbe0b9c02). Tasks 3+4: dispatched from 961058c1 (implementer a9c1291be684d7a08, sonnet).
Task 2: review approved (spec ✅, 0 Critical/Important; flag count verified 32 in Tithe/ by controller — reviewer's 72 counted the whole repo). Task 2: complete (commits d06da99c..961058c1, review clean)
Tasks 3+4: implemented 09508334 (rank) + 8e6dbfb0 (header); 2801/4/0. Ruling: fixture header dates take the live EEEE d MMMM shape — the pictures she approves must show what a member sees — cost if wrong: fixture strings only. Pre-review fix sent to implementer.
Tasks 3+4: pre-review fix f42cd240 (fixture dates in the live shape, drift pin). Review dispatched. Tasks 4b+5 dispatched from f42cd240.
Tasks 3+4: review approved (0 Critical/Important). Tasks 3+4: complete (commits 961058c1..f42cd240, review clean)
Tasks 3+4: minor (deferred): date header carries .isHeader (VoiceOver heading rotor stop) — HomeScreen.swift:661; stray comma in HomeIdleScreenPinTests:927 comment; HomeCopyPinTests citations Commit:65/Tabs:1367 now differ (reshaped to live format); stale comma-format comments in ScreenFixtures/TitheDesignSystem; file-wide uppercase allow-list for HomeScreen.swift.
Tasks 4b+5: implemented 554fa50d + aa3865e6 (2812 executed, 0 failed per xcresult; 9 mutants). Not drawn yet: P-96, P-114, P-115, P-107, P-108, P-109..P-113 (later tasks).
Ruling: the linked destination name is accountLabel(institution:type:) ("Chase Savings"), not Plaid's raw accountName — her example reads "to Chase Savings" and the B4 Into row already draws that label — cost if wrong: one input to the resolver.
Ruling: HomeView caches the resolved destination in @State instead of reading the Keychain each render — the TimelineView re-renders every second — cost if wrong: a stale name until the next refresh hook.
Tasks 4b+5: pre-review fix dispatched (resume a295c794edacec8e2).
Founder item: the lane already carries P-65a "Reclaiming starts again once you give it." (HomeScreen.blockingNote gift arm), marked PROPOSED/not approved in its own comment; her step 2 table has no gift note. Raise at the end.
Tasks 4b+5: pre-review fix 9a8e8503 (label from Into row; names cached in refresh(); 2813/4/0). Review dispatched (opus). Task 6 dispatched from 9a8e8503.
Tasks 4b+5: review approved (opus; strings byte-checked against her table; check/settle/attest untouched). Tasks 4b+5: complete (commits f42cd240..9a8e8503, review clean)
Tasks 4b+5: minor (carry to Task 9): H3 stake label should resolve with onboardingState.selectedMethod, not the surface record's method (gift record receding while a Future session runs would name the charity).
Tasks 4b+5: minor (carry to Task 8): FulfillScreen.destination defaults to "Chase Savings" (ObligationScreens.swift:395) — make the default DestinationNaming.noAccountFallback or remove it.
Tasks 4b+5: minor (deferred): a gift with no cause name reads "your financial future" on Home but "your cause" on B4 — rare degraded state; follows the revision's code; mention to founder.
Tasks 4b+5: minor (carry to final fix): test_noBannedWordSurvivesOnHome skips "failure" and does not scan RedesignHomeMapping.swift / RedesignHomeContent.swift.
Tasks 4b+5: note: saveDestinationName has no production writer, so D6's second rung never fires today.
Task 6: implemented dcc86d9c (13 imagesets, TitheFramedPhoto, slot map; 2818/4/0). Review dispatched (sonnet). Task 7 dispatched from dcc86d9c (opus).
Task 6: carry to Task 8: ObLapsedScreen sits on opaque TitheGroundScreen; H2b photo mapped but not drawn; pass the lapsed treatment. Full-bleed crops (view offsets) for h2, h2b to Task 8; h11c to Task 12.
Task 6: carry to Task 7: the standard column's date sits ~22pt lower than the board (frames start 118pt vs 96pt) — fix the header's top offset across the standard states in Task 7.
Task 6: minor (deferred): homeStandardGround-default and homeIdleGround-default imagesets unreferenced; photos are board resolution (founder supplies originals).
Task 6: review approved with one Important: full-bleed photo layers not hidden from VoiceOver (HomeScreen/HomeIdleScreen/HomeCommitFlowScreens photoLayer).
Ruling: Task 6's Important is fixed by the Task 7 implementer as a separate commit (sent mid-dispatch) — it is the only writer on the branch; a second writer would conflict — cost if wrong: Task 6 closes one task late; re-review scoped to that commit.
Task 6: minor (deferred): framed states' block region drops 472→298pt; check an accessibility text size capture on H7/H9 in the a11y pass; -41pt H9 offset is width-dependent.
Task 7: implemented 173896a5 (header top 58) + 9465cff9 (D3 gate: hasEverBeenAuthorized, mid-session latch; three-strike revocation keeps today's gate) + a7e0879f (Task 6's Important: photos hidden from VoiceOver). 2826/4/0; 16 mutants.
Task 7: carry to Task 8: standard column sits 2pt left of the board (26 vs 28pt); idle and commit-flow date at 64pt vs 58 (Tasks 9, 12).
Founder item: D3 latch holds past the session until access is restored (the agent's reading); confirm.
Task 7: review dispatched (opus, covers Task 6's fix commit too). Tasks 8+8b dispatched from a7e0879f (opus).
Task 7: review (opus) Needs fixes — Important 1: the latch fires when access was already off before backgrounding and a scheduled block is adopted on return (ingest has no auth guard) → gate instead of H1, sticky until re-grant. Fix: persist isAuthorized at background; latch only if access was on at background and is off now. Minors: over-approximation doc; H1 flash before gate (evaluate persisted note in init); noteApproved compares memory not disk after purge; FocusEnforcementTests:245 vacuous guard; stale comments DebugScreenRouter:66-68, GateScreenTimeScreen:7; duplicated rising block HomeScreen:373-393 (defer: Task 8 is writing HomeScreen).
Ruling: Task 7's fix round waits until Task 8's implementer finishes — two writers in one worktree share the git index — cost if wrong: an hour of latency on Task 7.
Task 7: fix round 1/5 queued (resume ace00c0b6cea4f8d6 after Task 8 reports): Important 1 + Minors 1,2,3,5,7.
Tasks 8+8b: implemented 47f149ef + ec8e161e (2834/4/0; 15 mutants). Gutter 26→28 shared (Tasks 9-12 recapture). DEBUG seed fulfillLapsed added; seed clears a leftover Keychain account.
Ruling: on a failed check the B4 sheet stays open and draws P-98 inside it; claim() changes only its dismissal on .failed (settle/attest untouched); Home no longer draws P-98 — her B4 rule "a failed check shows the P-98 notice inside the sheet" and P-98 "Moves off Home and into the sheet" — cost if wrong: one branch in claim().
Ruling: the U-12 line (P-60, "N days left to move it.") leaves the H2 card and stays in the B4 sheet — her card list omits it and "the details are now in the sheet" — cost if wrong: re-add one line to the card; raise with the founder.
Task 7: fix round 1/5 dispatched (resume ace00c0b6cea4f8d6). Tasks 8+8b: review dispatched (opus) in parallel; fix round (with the two rulings) follows Task 7's fix.
Tasks 8+8b: review (opus) Needs fixes — Important 1: 120 s hero rule runs to ~179 s (TimelineView .everyMinute); Important 2: H2b keyed on ObligationSurface.lapsed, which foreground maintenance erases for Future (lapse sets claimedAt nil) → Future members see H2 after day 7. Minors: gift+lapsed comment wrong; swipe-down during check; DEBUG seed reopens sheet each refresh; stale comments (HomeView:1556-1561, TitheDesignSystem:1685-1688); dead Into computation in RedesignFulfillFlow; gutter scope (recapture); checking state dims whole sheet below 55%.
Ruling: H2b ("The 7 days passed.") keys on the record's window having passed (lapsedAt != nil || ObligationPolicy window passed, read-only), not on ObligationSurface.lapsed — her words name the 7 days passing, and maintenance erases .lapsed for Future — cost if wrong: H2b shows where H2 was meant; one flag in HomeView.
Ruling: gift past its window keeps P-114 + P-99 — "Confirm on my word" is available to a gift past its window today (FD-130(b)), so P-99 reads true — cost if wrong: one conditional; mention to founder.
Ruling: the checking state dims only the pill, not the sheet — nothing below 55% — cost if wrong: visual only.
Tasks 8+8b: fix round 1/5 queued (resume aba9549b58ee42d20 after Task 7's fix): P-98 in sheet (claim() dismissal on .failed), P-60 off card, Important 1, Important 2 per ruling, Minors 1-5, 7.
Task 7: fix round 1 done 8344a19b (latch needs access ON at background; init decides latch; disk check; tests; 2837/4/0). Re-review dispatched. Tasks 8+8b fix round 1 dispatched (resume aba9549b58ee42d20).
Task 7: fix round 1/5 (6 addressed, 0 open; commits ec8e161e..8344a19b). Task 7: complete (commits dcc86d9c..8344a19b interleaved with Task 8's 47f149ef/ec8e161e, review clean)
Task 7: minor (deferred): cold relaunch after a session that ended while away (access on at leave) can flash H1 one frame before .onAppear latches; members whose access is off at upgrade see the gate until they grant once (TestFlight only).
Task 6: complete (Important fixed in a7e0879f, verified by Task 7's review: all three full-bleed sites hidden).
Tasks 8+8b: fix round 1 done 9a3f4e61 (2841/4/0). Re-review dispatched. Task 9 dispatched from 9a3f4e61.
Tasks 8+8b: fix round 1/5 (A, B, 2-7 addressed; 1 open — inclusive <= at RedesignHomeMapping.swift:392 keeps the hero at the exact deadline entry, so it still rolls at the next minute; 8 unverified — outer .disabled(working) may dim TitheQuietLink below 55%; commits 8344a19b..9a3f4e61).
Tasks 8+8b: fix round 2/5 queued (resume aba9549b58ee42d20 after Task 9's implementer finishes): strict < or entry past the deadline, pin now == ended+120 as nil; checking-state capture for the quiet link or drop the outer .disabled in favour of the pill guard + an attest guard.
Tasks 8+8b: minor (deferred): outstandingWindowLabel on RedesignHomeContent now unused by any renderer; TitheMoveRows draws nowhere.
Task 9: implemented 2deb1d35 + 0ed5db2d (2844/4/0; 9 mutants). End early → requestUnlockOptions() (no SessionService change). New titheSelectTab action. H2 record card moved onto the shared 17/15 card (recapture H2 at Task 13).
Ruling: H8's Upcoming card opening the Schedule tab (it shares the viewTerms branch) stands — the card names a scheduled time and Schedule is where it lives — cost if wrong: one branch in Task 11.
Task 9: review dispatched (opus). Tasks 8+8b fix round 2 dispatched in parallel (resume aba9549b58ee42d20).
Task 9: review approved (opus; End early traced, H3 84pt measured against her v2). Task 9: complete (commits 9a3f4e61..0ed5db2d, review clean)
Ruling: time-left surfaces (H3 figure, S5 dial) round UP to the minute, so a running shield never reads "0m left to reclaim"; elapsed/reclaimed keep rounding down — her durations rule is about form, and "0m left" while shielded is false — cost if wrong: one minute of rounding; carry to Task 10's dispatch.
Ruling: H3 figure token Bold 84 measured from her v2 H3 stands over the board markup's 96 (which drew the retired "1:27") — her v2 is the build reference — cost if wrong: one token value.
Task 9: minor (deferred): Copy.remainingLabel holds "left to reclaim" (rename); two cross-tab mechanisms (Clarity binding vs titheSelectTab); S5 dial TimelineView not minute-aligned (pre-existing); backing out of E2 lands on the shield cover (pre-existing).
Tasks 8+8b: fix round 2 done 369618ea (strict < 120; sheet uses allowsHitTesting; pill at 0.55 rung; 2844/4/0). Re-review dispatched.
Finding (landed code, the controller's own): TithePillButton(enabled: false) stacks SwiftUI's disabled dimming on the glass pill's 55% label (~32% measured) — this hits the G2e email sheet's disabled Continue, which landed on the lane at 088fcffd. Ruling: fix it in the shared component on this branch (Task 10's dispatch), with a pin and a G2e capture — nothing below 55% — cost if wrong: one modifier in a shared component.
Task 10 dispatched from 369618ea (carries: time-left rounds up; TithePillButton disabled stacking).
Tasks 8+8b: fix round 2/5 (2 addressed, 0 open; commits 0ed5db2d..369618ea). Tasks 8+8b: complete (commits a7e0879f..369618ea interleaved with Tasks 7 and 9, review clean after 2 fix rounds)
Task 10: implemented 32959554 (H6/H7, D4) + bfbd77cb (disabled pill holds 55%: 27.8%→54.9% measured) + 4b1d5ac9 (time left rounds up). 2851/4/0; 10 mutants. DEBUG seeds -titheSeedHomeAttested, -titheSeedEmailSheet added.
Task 10: note for Task 13 pictures: the pill fix brightens every disabled pill style (onboarding, paywall, decision screens) to the intended 55%; recapture a disabled paywall pill and G2e.
Task 10: minor (deferred): disabled outline pill label at 40% (unused disabled today); pill labels draw Bold 17 where the board draws Medium — check README's pill token in the final pass before changing a shared component.
Task 10: review dispatched (opus). Task 11 dispatched from 4b1d5ac9.
Task 10: review (opus) Needs fixes — Important 1: H6 dismissal keyed on record id; a withdrawn-then-re-claimed record stays hidden (member gets no H6 after the second claim). Minors: E2/fitnessExit time-left still round down (RedesignExitChain:44,83); TithePrimitivesPinTests doc line misplaced + 32% vs 28% comment; filter also runs on shipped Home (doc note); dismissal keys never pruned; disabled outline ink 0.40; Done label Bold 17 vs board Medium (shared token).
Ruling: E2 "still yours" and the fitness exit's remaining time also round up (her rule: "Wherever a member reads time left") — cost if wrong: one call each.
Ruling: disabled outline ink rises to the 0.55 rung — nothing below 55% — cost if wrong: latent only (no disabled outline today).
Task 10: fix round 1/5 queued (resume a66c7422c8fcc383a after Task 11): Important 1 (key on the claim), Minors 2, 3, 4 (doc), 6.
Task 10: minor (deferred): dismissal keys never pruned; pill label weight (shared token) to the final pass with Task 11's README quote.
Task 11: implemented a13dfe0b (H8 route homeUpcoming, H9, H10; 2854/4/0; 7 mutants). Review dispatched (sonnet). Task 10 fix round 1 dispatched (resume a66c7422c8fcc383a).
Finding (controller's own plan error): the plan listed "Upcoming" as an existing FINAL string; it is not in the register or in code before this branch. It is drawn on her v2 H8 and H11 screens but not in her P-table. Ruling: it becomes P-116 "Upcoming", PROPOSED, kept in code as drawn and put to the founder with the pictures; nothing lands before her word anyway — cost if wrong: one label.
Ruling: pill labels follow README.md:66 "Pill label: 17px Medium" (code ctaLabel is Bold 17) — the handoff is the binding spec — a shared-token change, its own commit in Task 12's dispatch, pictures at Task 13 — cost if wrong: one token.
Ruling: "Try again" on H9 as the board's quiet-tone pill stands (the board draws a pill) — cost if wrong: one view.
Task 11: review approved (sonnet). Task 11: complete (commits 4b1d5ac9..a13dfe0b, review clean)
Task 11: carry to final fix: HomeScreensPinTests block(_:in:) throws XCTSkip on a scan miss (should fail); delete unreachable upcomingNote branch + mapping arm + upcomingNoteFormat (would draw an unapproved path-name string); rename OutlinePillBorderAlphaPinTests test; H8 headline wraps "Your time is / still yours." vs v2 "…still / yours." (find the width cap).
Task 10: fix round 1 done 2260262a (claim-keyed dismissal; exit-chain time left rounds up; disabled outline/quiet/destructive at 0.55; 2856/4/0). Re-review dispatched. Task 12 dispatched from 2260262a (opus).
Ruling: "Where it redirects" figures come from records, not HealthKit's raw month total — her words "The figures are read from records and never entered by hand" — Verified = witnessed matches only; attested-only counted under Pending (her P-105 "Only a matched transfer reads as verified"); Delivered = steps delivered on this month's Fitness records — cost if wrong: one mapping function.
Task 12 dispatched (implementer ae78f820272754376? see notification; opus) with: pill label token to Medium 17 (own commit), Task 11 tidies, H11 carried capture route, idle date at 58.
Task 10: fix round 1/5 (5 addressed, 0 open; commits a13dfe0b..2260262a). Task 10: complete (commits 369618ea..2260262a interleaved with Task 11, review clean)
Task 12: implemented af1ba171 (pill 17 Medium) + ac4f5acc (Task 11 tidies) + 2abbb146 (ctaLabel line box) + d7261c5a (H11 module, carried, H12). 2866/4/0; 13 mutants. "Where it redirects" is existing FINAL (CopyBank.Home.redirectsHeading) — P-117 unused.
Ruling: "Verified" uses ObligationPolicy's own .verified classification (also a gift closed by its charity round trip) — the app's single definition, the same the ledger reads — cost if wrong: one line.
Controller items for Task 12's fix round: H12 drops the record card (the board draws none); H11 carried sits 5-6pt low; fixture figures set to the board's (3,000 steps on H12; "2 days remaining" at the carried capture) so pictures compare.
Task 12: review dispatched (opus).
Task 12: review (opus) Needs fixes — Important 1: the live exit-time gift (.cause, completed, no settledAt → notAnObligation) never reaches the module. Minors: Delivered can draw minutes/calories/workouts/"goal"; month-edge pending claims vanish; chevrons ~17pt vs board ~10pt; opensAtEnd capture parameter on a Release screen.
Ruling: the exit-time gift counts under Pending in its triggeredAt month with the cause name — the service says the amount is asked, not verified; P-105 — cost if wrong: one arm.
Ruling: Delivered counts steps goals only — her words "shows steps" — cost if wrong: other units reappear by one filter.
Ruling: Pending = claims open now, whatever month claimed — a pending claim must never vanish — cost if wrong: one predicate.
Task 12: fix round 1/5 dispatched (resume a25e25f0c654e5c83) with the three rulings, chevrons, opensAtEnd, and the controller's H12 record card / H11 carried offset / fixture figures.
Task 12: fix round 1 done fb37427e (2868/4/0; 4 mutants). Re-review dispatched.
Task 12: fix round 1/5 (8 addressed, 0 open; commits d7261c5a..fb37427e). Task 12: complete (commits 2260262a..fb37427e, review clean)
Founder item: an exit-time gift reads Pending for its whole month (nothing settles it later), per the ruling; say so with the pictures.
Task 12: minor (deferred): H12 pill 2pt low and card figure 1.7pt low (same per-frame correction available); statement lines 2-3 on H11 0.7-2.2pt low.
Task 13: ship check started at fb37427e (controller, gate lock); final whole-branch review dispatched (opus).
Task 13: ship check PASS at fb37427e (iOS 2868/4/0; backend 153/153; Release build). Capture script trial: 24/24 routes draw.
Final review (opus): With fixes. Important 1: B4 attest() still dismisses on .failed and Home now swallows .failed → a failed "Confirm on my word" says nothing (regression). Important 2: HomeTimelineSchedule's first entry is the minute start, before startDate → the 120 s hero can hold or return up to ~59 s. Important 3: the drawn shell never ran on iOS 17/18 (only the 26.2 runtime is installed).
Ruling: Important 3 goes to the founder — installing an iOS 17/18 runtime is a multi-GB download that needs her yes; the alternative is her waiver — cost if wrong: the tab pages sit under the bar on 17/18 if the inset writer finds nothing.
Final fix wave dispatched (one implementer, opus): Important 1, 2; minors: RedesignHomeContent "Chase Savings" defaults → noAccountFallback; banned-word pin widened (failure on word boundary; mapping/content/module/fulfill files); B4 Keychain read cached off body; inset writer caches its controller weakly; Large Content Viewer on tab items; tag/content index pin.
Final fix wave: e8f42a1d (8 items; 2874/4/0; 8 mutants). Scoped re-review dispatched.
Ruling: the implementer's concern that TabShellAccessibilityTests' item(name) finds the hidden native bar's _UITabButton before the drawn item is load-bearing (VoiceOver pins may test the wrong bar, and hidden native buttons might be reachable by VoiceOver) — one targeted follow-up: scope the helper to the drawn bar, pin that no native tab button is an accessibility element VoiceOver can reach, mutant — cost if wrong: one test helper.
Final fix wave re-review: items 1-4, 6-8 addressed; item 5 opens a risk — B4 body is an empty Group until .onAppear fills storedNames (may never fire → blank sheet). Sent to the fix implementer (read at init; runtime capture; drop testZZProbe).
Final fix wave: 8d659ef7 (B4 names read at init via @StateObject holder; blank sheet reproduced and fixed; captured) + 5a4af827 (tab pins read the drawn bar; VoiceOver reaches exactly five drawn items once settled). 2875/4/0. Final review residuals: closed; iOS 17/18 run → founder.
