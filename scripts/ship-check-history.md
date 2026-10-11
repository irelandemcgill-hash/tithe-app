# `ship-check.sh` — test-count floor history

Append-only record of every `MIN_IOS_TESTS` / `MIN_BACKEND_TESTS` bump: what landed,
which tests it counted, and the measured total that justified the number.

Split out of `scripts/ship-check.sh` on **2026-09-07** (Part 1 whole-branch review,
MEDIUM-5). The script had grown to 1682 lines of which ~1545 were this comment ledger,
and it was one of the two real conflicts in the C4 merge — a conflict region made
almost entirely of prose. The script now holds only the numbers it executes; this file
holds the reasoning. **The move changed no floor, no step, no threshold and no check.**

Entries are reproduced VERBATIM from the script's comment block, `#` prefixes stripped.
The script carried them in two runs — one above the floor assignments and one below —
and both are preserved here in the order they appeared, under their own headings, so a
reader can still map any line back to where it lived.

## Appending a new entry

Bump the floor in `scripts/ship-check.sh` (its own `chore(gate):` commit, measured with
`xcrun xcresulttool get test-results summary` on a retained result bundle) and append the
entry here in that same commit.

## Entries — the block that stood above `MIN_IOS_TESTS`

2026-08-09 merge: 666 (surface-lane T1) + 5 (HealthReadVerificationFreshnessSeamTests) = 671
2026-08-09 surface-lane T2 (reclaimed hero, R4): +30 = 701
  17 LedgerNarrativeTests   — the reclaimed figure, the movement units, the delta rule
   3 DashboardLedgerOrderTests — #36b, the R3 three-peer order
   5 LedgerDisplayStateTests   — #36d, unreadable outranks empty
   5 ConsequenceStoreTests     — #36a, the shared predicate + the single-decode read
2026-08-09 review follow-up: +1 = 702 (whole-minute focus totals reach the hero
  intact — the focusHours round trip rendered exactly 65 minutes as "1h 4m")
2026-08-10 onboarding-purge (the phantom "Complete." on a fresh install): +5 = 707
   2 ScenePhaseReconcileSeamTests — the founder's full mid-session key shape
     purged when onboarding is incomplete, and its control (the same keys past
     onboarding still auto-complete, which is what forbids "purge always")
   2 WatchStartSeamTests           — BlockedApps.selectionIsUsable's onboarding
     term, and its control
   1 SessionCompleteCopyTests      — "1 minute" / "25 minutes" agreement
2026-08-10 onboarding-purge review follow-up: +2 = 709 (the calendar entry
  point — CalendarService.triggerIfAllowed never reads BlockedApps, so the
  onboarding term had to move to the startSession chokepoint; refusal + control)
2026-08-10 Family Controls error surfacing (task #41): +14 = 723
  FocusAuthorizationFailureSeamTests — the FamilyControlsError → bucket mapping
  (8-case table + 3 mutant guards + non-FC control), the log diagnostics that
  make a device walk reproducible, and the copy pins that keep the four buckets
  saying four different things. The throw → lastFailure wiring stays review-only:
  AuthorizationCenter.shared is a non-injectable system singleton.
2026-08-10 review closeout: +3 = 726 (FocusAuthorizationPrompt.next — the
  session-setup alert's state transition, extracted from the view when the Bool
  re-arm was found droppable mid-dismiss. Pure, so it is table-tested; the
  SwiftUI presentation it feeds stays review-only.)
2026-08-10 design-coherence lane (type consolidation, H6): +7 = 733
  BrandFontTests grew from 1 test to 8 when the app's three type helpers were
  consolidated onto one layer. The new ones pin that layer: the four face
  constants resolve to BUNDLED faces and carry their exact PostScript names
  (incl. the genuinely-truncated "NeueHaasDisplay-Mediu"); all 65 tokens across
  the ramp resolve to one of those faces at their shipped size and text style;
  the four deliberate Font.system ICON tokens are pinned so that exemption
  cannot quietly grow; the deprecated AppFont/FocusHomeType names still reach
  the canonical namespace; the FocusHome size->TextStyle ramp is pinned on both
  sides of every boundary; and the three role names that COLLIDE between the two
  fixed ramps are asserted to stay DISTINCT, since flattening them would
  silently resize ~130 call sites.
  Mutation-verified: pointing TitheTypography.bodySmall at Font.system(size: 16)
  fails testEveryTypeTokenResolvesToABundledBrandFace on NamedProvider vs
  SystemProvider — the exact silent-fallback the audit called the "gave up on
  typography" tripwire.
2026-08-10 design-coherence review closeout: +4 = 737
  The growth guard the previous entry CLAIMED did not exist: the table was
  compared to a hardcoded copy of its own length, which caught deleted rows and
  was blind to ramp additions (a reviewer added a Font.system token and the
  suite stayed green). TitheTypography now carries a token REGISTRY next to its
  declarations, and the suite walks it:
   1 testCharacterizationTableCoversExactlyTheRegistry — a registered token with
     no characterization row fails; adding a row forces naming a bundled face
   1 testIconExemptionListIsExactlyTheFourSymbolTokens — the Font.system
     exemption asserted BY NAME so it cannot grow by accident
   2 testColourRolesResolveIn{Light,Dark}Mode — resolved-RGBA pins for all ten
     colour roles from the raw-literal sweep, both modes. Characterization pins
     for the design-landing period: when the founder's screens change a value,
     UPDATE the expectation in the same commit. A drift should be a red test.
  Mutation-verified: registering a Font.system token fails the coverage test
  (["bodyTiny"] != []); shifting moduleCardFill dark #2D2824 -> #2D2825 fails
  the dark pin with the exact hex diff. Residual, stated in both the design file
  and the test: a token added and never registered still evades — statics do not
  enumerate in Swift, so adjacency is the mitigation, not a proof.
2026-08-11 spec-alignment lane (UI spec deltas B1/B2/B4/B5/B8/B9): +7 = 744
  Copy pins moved rather than grew for B2, B5, B8 and B9 — those are deliberate
  updates to existing assertions. The additions are all mutation-verified:
   4 LedgerNarrativeTests    — the reclaimed block stacks rather than joining on
     a middle dot; the delta chip names the month it ACTUALLY compared against
     (incl. across a year boundary, which a "current month minus one" cannot
     produce) and tracks its fixture; the week case keeps the relative word
   3 SessionCompleteCopyTests — the terminal headline is the session's own
     duration in the house format, and the partial line reads both figures
  Mutation-verified: reading the wrong window edge for the month renames every
  monthly chip ("from June" for a May comparison); restoring " · " to the
  separator fails the stacking pin; printing elapsed on both sides of the
  partial line fails on "1h 35m of 1h 35m".
2026-08-11 spec-alignment closeout: +2 = 746
  MiddleDotBanTests — the product-wide source sweep for UI spec §8.2's hard
  rule. The lane it closes swept the rule by grepping the GLYPH and declared
  the app clean; PresetsManagementView wrote the same character as the ESCAPE
  "\u{00B7}" and shipped "45 min · 3 apps" on every saved-preset row. The guard
  lexes every Swift file under the shipping source roots into code/comment/
  string zones and rejects both spellings outside comments, so the rule is
  guarded where it actually applies instead of on four strings of one surface.
   1 testNoMiddleDotReachesAnyShippingUIString — the sweep itself
   1 testTheSweepDetectsBothSpellingsAndSparesComments — the lexer's own pins:
     both spellings caught, nested block comments and a "//" inside a string
     handled, interpolation re-entered and exited
  Mutation evidence is the bug itself: on the tree before the one-line fix the
  sweep failed naming "Tithe/Screens/PresetsManagementView.swift:64 — middle
  dot, written as an escape", and passed after it, with all 11 legitimate
  comment hits untouched in both runs.
2026-08-12 design-implementation Slice A (token bridge + tab shell): +10 = 756
  TitheTabsThemeTests — characterization pins for the web→Swift bridge of the
  founder's comp ("Tithe Tabs.dc.html"). The bridge carries 28 colour roles
  (25 adaptive + 3 photo-override) and only four have call sites in this
  slice; the other 24 are what Slices B–F
  consume, and an unused token is precisely the one that drifts unnoticed.
   2 testThemeRolesResolveIn{Paper,Espresso}Mode — resolved-RGBA pins for all
     25 adaptive roles in BOTH modes, keyed to THEME's own names so the table
     diffs against the comp by eye
   1 testPhotoOverrideRolesAreIdenticalInBothModes — the three tab-bar-over-
     photograph values, pinned as NON-adaptive (THEME applies them in both)
   1 testR8CanonicalAnchorReplacedTheCompsWarmEspresso — ruling R8 is the one
     place the bridge does NOT transcribe the comp literally (THEME's #2B1F14 /
     rgba(43,31,20,α) family carries the canonical #1E1515 / rgba(30,21,21,α),
     alphas preserved), so a future agent handed the comp again and
     re-transcribing it faithfully fails here and is sent to read the ruling
   2 testEveryTabSymbolResolvesToARealSFSymbol / testTabSymbolMappingIsThe... —
     a wrong SF Symbol name renders a BLANK tab rather than throwing; and the
     comp→symbol mapping is pinned by name and order because two of the five
     changed and both went to the founder (Clarity sparkles→waveform by
     founder ruling from a rendered comparison — chart.bar was the review-era
     stand-in — and Settings person.crop.circle→slider.horizontal.3,
     founder-confirmed)
   2 testTabLabelUIFont... — UITabBarAppearance takes a UIFont, and
     UIFont(name:) returns nil for an unbundled face, which would silently drop
     the bar's labels to the system face; plus the UIKit font and its SwiftUI
     twin (TitheTypography.tabLabel) asserted to stay one role
   2 testTabBarAppearanceCarriesTheCompTreatment / testAllThreeLayout... — what
     the appearance actually produces in both modes (tint, hairline, idle vs
     active, face, the comp's 0.06em kern), and that the inline/compact layouts
     were configured too, not just the stacked one an iPhone pass exercises
  BrandFontTests stays at 12 tests: `tabLabel` was added to the ramp registry
  and to the characterization TABLE, which the existing tests walk.
  Mutation-verified: paper `ground` #FAF8F0 -> #FAF8F1 fails the paper pin with
  the exact hex diff; espresso `tabIdle` 0.68 -> 0.69 fails the espresso pin AND
  both appearance assertions, which is the evidence that the token is what
  actually reaches the shipped bar rather than a parallel value.
2026-08-12 monthly-standard lane (founder ruling R7): +19 = 765
  The member-set monthly standard — the §8.13 module rebuilt as a real
  feature. The app once shipped a Home progress bar against a "60-hour
  standard" that no setting and no member ever chose; it was deleted in the
  reclaimed-hero rebuild, and most of this coverage exists so it cannot come
  back by a different route.
   8 OnboardingStoreTests — the storage half: an absent key reads as UNSET
     rather than as `double(forKey:)`'s silent 0; the band clamps on save and
     on load in both directions (0 and -40 to the floor, 10,000 to the cap);
     whole-hour rounding; nil-clears-to-unset, which is what "remove my
     standard" means; the task-#42 deletion-inventory purge; and the dial's
     step lattice, extracted from the view so it can be tabled.
  11 LedgerNarrativeTests — the computation: nil standard produces NO module
     even with a full month of real focus behind it; the parameter defaults
     to absent so a call site that forgets it cannot fabricate; §8.13's
     worked example (42 / 60 hours, 18h remaining); truncation rather than
     rounding at 59h 59m; the exactly-met form; the OVER case, where
     `progress` stays uncapped and only `displayProgress` clamps; nil for
     every period except .month; the module and the hero counting the same
     seconds; the singular hour noun at the floor; a bar that rounds to zero
     refused; and the register sweep over all three remainder forms plus the
     Settings chrome.
  Mutation-verified: returning a module for a nil standard (any substituted
  figure — the policy floor, the comp's 60, a rounded average of the member's
  own hours) fails testMonthlyStandardIsNilWhenTheMemberHasNotSetOne, which is
  the fabricated-60-hours bug itself; rounding reclaimed seconds instead of
  truncating fails the 59h 59m pin on "60 / 60 hours" / "Standard met";
  clamping `progress` at the source fails the over case on 1.0 vs 1.1166;
  dropping the `period == .month` term renders a monthly bar against a week;
  and swapping the `object(forKey:)` guard for a bare `double(forKey:)` fails
  the empty-store read with 0.0 instead of nil.
2026-08-12 monthly-standard review closeout: +1 = 766
  The cap end of `MonthlyStandard.make`'s belt. The constructor's doc claimed
  it holds if a future caller bypasses the store's clamp, but only the zero
  end was guarded — make(standardHours: 10_000, ...) sailed through and
  rendered "10 / 10000 hours". `make` now clamps into MonthlyStandardPolicy's
  band on both ends.
   1 LedgerNarrativeTests — testMonthlyStandardClampsAnOutOfBandBarToThePolicyCap:
     10,000 in renders against 300 (figures, remainder, and fraction all pinned).
  Mutation-verified: removing the band clamp fails the pin on the raw 10,000
  ("10 / 10000 hours", standardHours 10000 != 300).
2026-08-12 MERGE NOTE: tabs-foundation (+10) and monthly-standard (+19+1)
  landed on the same base of 746. A merge that takes either side's floor
  silently lowers the gate; the floor is the SUM of both lanes' deltas:
  746 + 10 + 20 = 776. The gate run on the merge commit must land exactly
  here.
2026-08-12 imagery slots (founder ruling R9): +22 = 768
   8 ImageryTruthOrderTests    — the fallback chain, every rung and every
     descent into it: remote wins and is cached; a failed download, bytes
     that do not decode, and an unreachable manifest each fall to the cache;
     a cold cache falls to the bundled default; prime() resolves every slot
     with no network; a 4-row table asserts the ORDER rather than the
     branches; refresh() is debounced to one manifest read per window.
   3 ImageryManifestTests      — the console-edited document: a well-formed
     field (whitespace included, because that is what a paste looks like),
     12 malformed shapes that must yield nil rather than crash, and the
     field name matching the slot name the founder actually types.
   4 ImagerySlotRegistryTests  — every slot has a contract; every bundled
     default resolves out of the asset catalog (the same tripwire posture as
     testBundledSeedDecodesAllEightPieces); the contract's aspect/focal/
     scrim/default values pinned literally.
   6 ImageryScrimTests         — the legibility guarantee as pure maths: the
     ramp holds at or above the measured AA floor (0.62, the alpha at which
     cream #FAF8F0 on espresso #1E1515 clears 4.5:1 over a WHITE photograph)
     everywhere content is allowed to sit, sampled at 1000 points per scrim.
   1 ImageryCachePurgeTests    — account deletion removes the cache
     directory, and doing it twice does not throw.
  Mutation-verified, three mutants, each reverted by inverse edit:
    M1 remote fails -> publish blank instead of descending to the cache:
       killed by 6 tests.
    M2 cache cold -> publish blank instead of descending to the bundled
       default: killed by 4 tests.
    M3 rungs reordered so the cache is consulted before the remote (a
       rotation never reaching a member with a warm cache): killed by
       testTruthOrderPrefersRemoteThenCacheThenBundled — "remote ok, cache
       warm: expected remote", got cached. M1 and M2 are the blanking
       mutants R9 exists to forbid; M3 is the one that fails silently.
2026-08-12 imagery-slots closeout (review: the system rendered nothing while
  claiming it shipped): +10 = 778. welcomeBackdrop is now MOUNTED on
  Screen1_Thesis — the first live call site — and homeHero is honestly
  REGISTERED, NOT MOUNTED (Slice B), with fetching gated per-slot. The
  truth-order fixtures moved to welcomeBackdrop for that reason. Additions:
   5 ImageryTruthOrderTests    — an unmounted slot costs ZERO fetches and
     publishes no resolution; the debounce window is literally 30 minutes;
     a failed manifest fetch does not start the window (offline retries
     every foreground — deliberate); a byte-identical re-download keeps the
     resolution's content identity stable (the cross-fade key, so no alpha
     dip for a non-change); corrupt cached bytes are EVICTED on decode
     failure, then descend to the bundle.
   3 ImageryDownloadCeilingTests — the per-image ceiling now bites BEFORE
     buffering (collectWithinCeiling is generic so this is testable without
     a network): declared oversize refused reading 0 bytes; undeclared
     oversize aborted mid-stream having consumed <= ceiling; exact-ceiling
     body delivered intact.
   1 ImageryScrimTests          — the AA floor recomputed from the LIVE
     palette constants (espresso800, heroTextPrimary, AppColor.cream), not
     trusted from the comment, with a tightness check so a palette ruling
     breaks the suite instead of silently invalidating 0.62. (The comment's
     hand figures were corrected: 4.41/4.72, not 4.45/4.76.)
   1 ImagerySlotRegistryTests   — the mount inventory as a literal: exactly
     welcomeBackdrop is mounted today. (Also: the vacuous aspect test that
     only asserted CGFloat Equatable was replaced by one pinning the ratio
     as load-bearing contract data; net count unchanged by that swap.)
  Mutation-verified, ten mutants, each reverted by inverse edit:
    M1  resolveAll iterates allCases ignoring `mounted`: killed by
        testAnUnmountedSlotCostsZeroFetches (homeHero URL downloaded).
    M2  declared-length refusal dropped: killed — 9 bytes consumed, not 0.
    M3  buffer-whole-then-check (the reviewed bug): killed — 10,000 bytes
        consumed, not <= 65.
    M4  legibilityFloor 0.62 -> 0.50: killed by the live-palette recompute
        (3.21:1 and 3.14:1 against 4.5).
    M5  refreshInterval widened to a year: killed (31536000 != 1800).
    M6  lastManifestFetch stamped unconditionally: killed — the offline
        foreground stopped retrying (1 fetch where 2 were required).
    M7  content identity minted per resolve (UUID): killed — byte-identical
        refresh changed identity.
    M8  corrupt-cache eviction skipped: killed — removals [] and the bytes
        still on disk.
    M9  homeHero flipped to mounted: killed by 3 tests (inventory pin,
        contract pin, zero-fetch cost).
    M10 ratio-blind Geometry equality: killed — aspect(1.5) == aspect(4/3)
        waved through.
2026-08-12 MERGE NOTE (2 of 2): imagery-slots (+22+10) joins tabs-foundation
  (+10) and monthly-standard (+19+1), all off base 746. Sum of every lane's
  delta: 746 + 10 + 20 + 32 = 808. The gate on this merge commit must land
  exactly here; taking any one branch's literal silently lowers the gate.
2026-08-12 design-implementation Slice C (Schedule tab states): +5 = 761
  ScheduleStateCopyTests (in ScheduleServiceTests.swift — same domain, and no
  file-system-synchronized groups makes a new file pbxproj surgery) — the
  Schedule tab's four-state register (spec §19; comp `scheduleState`).
   1 testDisplayStateTable — the pure selection function's whole truth table:
     unreadable > permission-needed > empty > normal
   1 testCalendarPermissionMissingTable — sync-on + short-of-.fullAccess is
     the missing fact; sync-off never is, whatever the OS says
   1 testEmptyAndUnreadableSentencesAreDistinctAndPinned — "no schedules" and
     "can't read them" pinned verbatim and asserted distinct (from each other
     AND from Ledger.unreadable, a different store)
   1 testPermissionStateSharesTheSettingsCopySource — the tab state's title
     and action ARE CopyBank.CalendarSync's denied constants; only the
     tab-specific body line is new, pinned beside them
   1 testRuleLineGrammarTable — comp ruleLine register: nil for no enabled
     schedules (§2.3), singular/plural verb, no Oxford comma, and the comp's
     exact three-name line reproduced
  Mutation-verified, 8 mutants, each applied/observed/reverted by inverse
  edit: (1) empty<->unreadable arm swap dies naming "the empty<->unreadable
  collapse (audit history)" in BOTH directions; (2) permission arm deleted
  dies on both permission rows; (3) syncEnabled conjunct dropped dies on the
  sync-off rows; (4) is/are swapped dies on all three grammar rows; (5)
  Oxford comma inserted dies on the two- and three-name pins; (6) empty-list
  sentence instead of nil dies on the §2.3 pin; (7) unreadable sentence set
  to the empty title dies on distinctness AND the verbatim pin; (8) truncated
  scheduleTabDeniedBody dies on its pin.
2026-08-12 Slice C review closeout (permission-needed demoted to a banner): +1 = 762
  The reviewer's ruling: this tab renders SwiftData schedules, calendar access
  governs a different feature, so the takeover blanking a working board was an
  incomplete comp adaptation. displayState collapsed to THREE screen states
  (unreadable > empty > normal — the empty<->unreadable both-directions mutant
  still dies) and the permission fact now feeds one derived banner flag,
  ScheduleMonthView.showsCalendarPermissionBanner, rendered as a persistent
  non-dismissible banner above the board in normal AND empty.
   1 testCalendarPermissionBannerTable — the banner fact's whole table (shown
     in normal+empty when the permission fact holds, never otherwise, absent
     in unreadable — documented choice) plus the sync-off row composed
     through isCalendarPermissionMissing
  testDisplayStateTable shrank to the three-state contract (same test, count
  unchanged); testPermissionBannerSharesTheSettingsCopySource re-pins the
  body line, which grew the second exit ("or turn off Sync with Calendar in
  Tithe's Settings") for the member who revoked access deliberately.
  Mutation-verified: (a) empty<->unreadable arm swap dies in both directions;
  (b) syncEnabled conjunct dropped dies in the truth table AND the composed
  banner row; (c) banner suppressed in .empty dies on the empty row of the
  banner table; (d) second-exit clause truncated from the body dies on its pin.
2026-08-12 MERGE NOTE (3 of 3): schedule-states (+5+1) branched at the
  Slice A merge (base 756) and lands on a branch already carrying
  monthly-standard and imagery. Sum of every lane's delta over base 746:
  746 + 10 + 20 + 32 + 6 = 814. The gate on this merge commit must land
  exactly here.
2026-08-12 flow-splash lane (board comp "Tithe Splash", D2/C7): +7 = 815
  SplashViewTests — the splash's two pure decisions, pinned away from the view:
   4 the 800ms indicator rule (SplashIndicatorRule) — a fast launch shows NO
     indicator, with the comp's strict > boundary pinned at exactly 800ms;
     reveal at 801ms with fill measured from the REVEAL, not from boot; the
     2.6s ramp sampled at a quarter and half; and a full track that leaves
     rather than lingers, clamped so a late reader never sees 3.5 bars.
   3 the boot handoff (SplashHandoff) — past onboarding the splash HOLDS until
     the Keychain auth restore answers (currentUser == nil is ambiguous there);
     the two synchronous gates (.ephemeral store, onboarding incomplete)
     never wait on it — those are D2's fast launches; and the hold is BOUNDED
     (review closeout): the app's only fail-closed gate releases at the 3s
     ceiling onto Gate 2's sign-in rather than hanging on a restore that
     never answers, with the ceiling itself pinned so it cannot quietly grow.
  Mutation-verified, seven mutants, each reverted by inverse edit: dropping
  the 800ms gate turns the indicator on at 0s and fails the fast-launch test
  by name; > -> >= fails the same test at exactly 0.8; 2.6 -> 26 fails both
  ramp samples; dropping the clamp fails the late read on 3.538 != 1.0;
  handoff ignoring the restore fails the returning-member hold; dropping the
  ephemeral short-circuit fails the synchronous-gates row; dropping the
  watchdog term fails the fail-closed-hold test by name.
2026-08-12 MERGE NOTE (flow-splash x Slice C): integration landed Slice C
  (+6, floor 820 off the 814 this lane carried mid-flight) after this lane
  branched. A merge commit's floor is the SUM of every lane's delta off the
  shared 808 base: 808 + 7 + 6 = 821 — taking either branch's literal
  silently lowers the gate.
2026-08-12 MERGE NOTE (4): flow-splash (+6+1) branched pre-Slice-C off the
  3-lane base. Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 = 821. Gate on this merge commit must land
  exactly here.
2026-08-12 R10a/R10b active-tab tile + option-C labels: +4 = 780
  TitheTabsThemeTests grew from 10 to 14:
   1 testAppearanceCarriesTheTraitAdaptiveTile — the R10a tile is installed,
     trait-adaptive, .alwaysOriginal, at TabBar.tileSize (this pin caught a
     real bug in review: scale-free trait registration degraded the 64×34pt
     tile to 192×102pt).
   1 testTileFillAndStrokeCarryTheRulingInBothModes — tile pixels sampled
     through the appearance object, flattened over each mode's bar composite.
   1 testIdleTitlesAreHiddenAndActiveTitlesVisiblePerR10b — clear idle /
     tabActive active titles across all three layout appearances, both modes.
   1 testTabTitleHelperRendersTheTitleOnTheActiveTabOnly — the SwiftUI half
     of R10b (empty idle title strings; iOS 26 ignores the appearance half).
  The pre-existing role-pin table walks also grew three R10a rows
  (tabActive, tabActiveTileFill, tabActiveTileStroke) — rows, not tests.
  Mutation-verified (5 mutants, each killed): tabActive espresso +1 unit;
  tile fill espresso alpha 0.07→0.08; tile stroke paper +1 unit (forced the
  exact/±1 tolerance split in the pixel test); idle title clear→tabIdle;
  title helper ignoring isSelected.
2026-08-12 R10a/R10b review closeout (C1 + minors): +3 = 783
  1 TabShellAccessibilityTests.testEveryTabBarItemExposesANonEmptyAccessible-
    NameInBothSelectionStates — review C1's mandatory pin. The commit above
    claimed ".accessibilityLabel keeps VoiceOver names"; review PROVED the
    modifier never reaches the UITabBarItem (five placements, all inert), so
    with R10b's empty idle titles four of five tabs had NO accessible name
    (WCAG 4.1.2 on primary navigation). The fix is TabBarItemAccessibility-
    Writer (TitheTabShell.swift), which writes the live items directly; the
    pin hosts the REAL TitheTabShell in a UIHostingController (the review
    probe's shape) and asserts every UITabBarItem's accessible name in both
    selection states of an idle→active flip.
  1 TabShellAccessibilityTests.testTagAndIsSelectedIndexAgreeOnEveryTab —
    review M3: each tab's .tag(n) and its `isSelected: selectedTab == n`
    are independent literals; the table walks all five selections against
    the live bar and requires the R10b title to land on exactly the
    selected item.
  1 TitheTabsThemeTests.testTileFillEspressoIsExactlyCardFillEspresso —
    review M1: the bridge doc's "cardFill's espresso construction EXACTLY"
    made true in the suite, not just in prose.
  testAppearanceCarriesTheTraitAdaptiveTile also grew the review-M2
  assertions (2× variants registered, dark variant's scale) — lines, not
  tests.
  Mutation-verified (4 mutants, each killed — table in the DONE report):
  label-setting walk removed from TabBarItemLabelerView.apply() (four of
  five tabs lose their accessible name — the reviewer's probe result,
  reproduced by the pin); Clarity's isSelected index swapped 2→3 (M3 table
  fails in both directions); the 2 deleted from
  makeSelectionIndicatorImage's scales loop (nearest-match hands 2× traits
  the 3× raster); tabActiveTileFill espresso alpha 0.07→0.08 (kills M1's
  coupling assertion alongside the role pin).
2026-08-12 MERGE NOTE (review I3): integration is at 814; this lane's delta
  off the 776 base is +7 (R10a/R10b +4, review closeout +3). A merge that
  takes either side's floor literal silently lowers the gate; the merged
  floor is the SUM of integration and this lane's delta: 814 + 7 = 821,
  never either literal. The gate run on the merge commit must land exactly
  there.
2026-08-13 MERGE NOTE (5): active-tile (+4+3) branched pre-splash off the
  3-lane base (776). Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 + 7 = 828. Gate on this merge commit must
  land exactly here; taking any branch literal silently lowers the gate.
2026-08-12 flow-manifesto (flow board 03, five-beat manifesto): +17 = 831
  ManifestoTests.swift — the surface's pure seams; the view (cross-fade,
  beat-in rise, layout) stays review-only per the house convention.
   4 ManifestoCopyTests — every beat sentence verbatim (founder-authored;
     transcription drift is a copy defect); the D3 RULED closer ("You
     already know what it's worth. Now reclaim it.") pinned FOR and the
     comp's typo'd fallback pinned AGAINST; beat 5's three lines AS the
     R3 method order (Future → Fitness → Philanthropy); Skip / Continue /
     "Set the terms" (D5 clears the wording for this surface).
   8 ManifestoFlowTests — the comp's per-sentence weights (500/400) and
     the | / || gap notation as one table; each beat on its OWN R9 slot in
     order; Skip lands on the FINAL beat; advance walks 0..4 and clamps;
     previous clamps at 0 where the chevron does not exist; tap-any-dot
     jumps and clamps; the CTA morphs (outline "Continue" -> filled cream
     "Set the terms") only on the last beat; dot geometry 22x5@1.0 vs
     5x5@0.34 with "Beat N of 5" labels.
   4 ManifestoSlotContractTests — the five D12 slots share the manifesto
     contract (fill, center focal, own bundled default, .manifestoWash,
     MOUNTED); the wash never thins below the board's 0.56 anywhere (1000
     samples) and is FLAT 0.56 through the copy field; the ramp's bottom
     is the comp's separate bottom gradient folded exactly (0.802 at the
     edge, linear through 0.681 at the band's midpoint); the AA-LARGE
     guarantee recomputed from the live palette (28pt white beat copy over
     the 0.56 wash on a pure-white photograph), with the 17pt closer's
     shortfall vs AA-normal bounded on BOTH sides so the recorded judgment
     cannot silently go stale.
   1 ManifestoOnboardingScreenTests — .manifesto frozen at rawValue 22
     (tail append), self-chromed, no config progress bar. Flow WIRING is
     deliberately absent: NEEDS_CONTEXT (no sign-in -> permissions edge
     exists in the current flow) — see the lane report.
     [2026-08-13: the NEEDS_CONTEXT hold was superseded by founder ruling
     D14 — the manifesto is wired onto the sign-in -> permissions edge;
     see the flow-resequence entry (933) below. History kept as written.]
  Mutation-verified, 6 mutants (M1-M6 in the file header), each applied,
  observed killing the named test, reverted by inverse edit: the closer
  reverted to the comp's typo; beat-5 lines shuffled; skipTarget 0; the
  wash ramp zeroed (the unguarded-image mutant); the CTA morph dropped;
  a beat slot registered unmounted.
2026-08-13 flow-manifesto review closeout (APPROVE + D17): +1 = 832
  D17 (founder): the closer renders at the BEAT copy size — 28pt, sentence
  case, weight 400 (supersedes the comp's 17px; wash stays 0.56). At 28pt
  the closer is WCAG LARGE text, so the two-sided legibility tripwire in
  testTheBeatCopyClearsAALargeOverTheWorstPhotograph now reads it against
  the large-text threshold (3.426:1 >= 3.0 passes AA-large; still pinned
  below 4.5 so a change that clears AA-normal outright flags the stale
  record instead of passing silently).
   1 ManifestoSlotContractTests — testTheCloserRendersAtTheBeatSizePerD17:
     the size is contract (below 24pt the closer stops being large text
     and the classification the tripwire asserts becomes false).
  Also in the closeout, review items: .contentShape(Rectangle()) on the
  dots and the back chevron so the pinned 44/48pt targets are the real hit
  regions (SettingsView:1235 precedent); PressOpacityStyle on all four
  controls; the manifestoWash judgment record now names what the recolor
  discards (the comp's cool blue-grey bottom edge); stray §-tags dropped
  in favor of R3.
  Mutation-verified: M7 closer size reverted to 17 — killed by the D17
  size pin by name, reverted by inverse edit.
2026-08-13 MERGE NOTE (6): flow-manifesto (+17+1) branched at 07db6ea
  (base 814). Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 = 846. Gate must land exactly here.
2026-08-12 flow-signin lane (02·Threshold — comp `Tithe Sign In.dc.html`): +8 = 822
  The sign-in surface restyled to the founder's threshold: the `signinBackdrop`
  R9 slot (mounted, `.signinThreshold` scrim), the two-route threshold, and the
  Apple-only panel. What the coverage exists to hold:
   7 SignInThresholdTests — the A8 GATE (`shippedAuthRoutes == [.apple]`,
     failing with the ruling's name if anyone ships the comp's email+password
     form without an A8 reversal); the panel kicker naming the route that
     opened it; the view-dependent Apple labels ("Create with Apple" /
     "Continue with Apple", F5) and the preserved signed-in "Continue";
     the threshold action labels; the about headline verbatim; and the
     D10-confirmed trial-terms line pinned verbatim ("Fourteen days, then
     $9.99 a month or $79.99 a year. All are invited. Not all will stay.").
   1 ImageryScrimTests — the `.signinThreshold` scrim held to the comp it
     transcribes: flat 0.56 wash, the 300pt bottom gradient's knee at
     1 − 300/874 = 0.6568, the composited foot 1−(0.44)(0.38) = 0.8328
     (alphas preserved; colour R8-spirit recolored at the site), and the
     photographic band's 0.74 boundary already holding the AA floor.
  Extended in place (count unchanged): the mount inventory is now
  [.welcomeBackdrop, .signinBackdrop]; the contract pins carry the signin
  block; the dissolve test pins the new scrim's nil; the floor/monotonic/
  clamp sweeps walk all three scrims; BrandFontTests characterizes the two
  new Futura threshold tokens via the existing table walk.
  Mutation-verified, seven mutants, each applied/observed/reverted by inverse
  edit: M1 email route shipped (the A8 mutant) dies naming A8; M2 "$8.99"
  dies on the D10 verbatim pin; M3 kicker arms swapped dies in both
  directions; M4 pane-blind Apple label dies on "Create with Apple"; M5
  signed-in Continue dropped dies on both routes; M6 the gradient knee moved
  to 0.50 dies on the knee pin AND the flat-wash pin (0.6456 != 0.56); M9
  signinBackdrop unmounted dies on the inventory literal and the contract pin.
2026-08-13 flow-signin review closeout (minor 1 of 3): +1 = 823
  The about panel's Back had silently collapsed onto the auth panel's
  treatment; the comp differentiates them deliberately (line 70 centred
  quiet vs line 78 leading, full cream, 1px bottom rule at cream 0.4).
  The distinction now lives in the pure register
  (SignInThreshold.backTreatment(for:)) and the view renders from it.
   1 SignInThresholdTests — testTheTwoPanelsWearTheirOwnBackTreatments:
     the whole table (create/signIn centred-quiet, about leading-underlined,
     threshold nil).
  Mutation-verified: collapsing the about arm onto .centeredQuiet dies on
  the about row naming the comp's leading underlined form.
2026-08-13 MERGE NOTE (7): flow-signin (+8+1) branched at 07db6ea (base
  814). Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 = 855. Gate must land exactly
  here. NOTE: the two flow lanes rewrote the same mount-inventory pin;
  the merge unioned it (testTheMountInventoryIsExactlyTheLiveSlots), so
  the summed count assumes ONE pin, not two — the union replaced both.
2026-08-13 session-reminders lane (founder ruling D16): +19 = 840
  The 10-minute heads-up for BOTH session types. The scheduled reminder moved
  5 -> 10 through ONE constant (NotificationService.sessionReminderLeadMinutes)
  and the dormant zero-caller scheduleCalendarAlert was wired at event
  ingestion (CalendarService.ingest, called from rescanIfEnabled) behind the
  same Reminders preference gate, with a stale-alert sweep and a cancel on
  successful session start.
  14 SessionReminderLeadTests (NotificationServiceTests.swift) — the constant
     pinned at 10 naming D16; the shared body verbatim; the schedule trigger
     at start-10 incl. the midnight rollover; the calendar alert's fire date,
     one-shot-ness, and shared body; the skip when the lead moment has
     passed; the Reminders gate on EACH path plus the alerts-cleared-when-
     off posture; stable-identifier dedup on both paths; the stale-event
     sweep; and cancelCalendarAlert's single-event scope. All against a
     NotificationCentering fake with the real center's replace-by-identifier
     pending semantics (unauthorized `add` errors in the test host, so the
     real center cannot pin these deterministically).
   5 CalendarServiceTests — rescan reaches the alert sync when calendar sync
     is on and not when off; ingest hands EVERY upcoming event to the sync
     (not just the first the trigger consumes); a successful calendar start
     cancels its own event's alert; a REFUSED start leaves it pending. The
     fetch -> ingest line stays review-only (an unsaved EKEvent has a nil
     eventIdentifier, so the fetch cannot be faked through EventStoreProtocol
     — same residual as the staging/trigger wiring before this lane).
  Mutation-verified, four mutants, each applied/observed/reverted by inverse
  edit: (A) lead 10 -> 5 dies on 4 tests (7 assertion failures) incl. the
  constant pin naming D16 and both paths' arithmetic; (B) the ingest ->
  syncCalendarSessionAlerts call removed dies on
  testRescanReachesTheAlertSync... and testIngestSchedulesTheHeadsUp...;
  (C) per-call unique identifier (the stacking-on-rescan bug) dies on 6
  tests incl. the dedup pin; (D) both Reminders gates dropped on the
  calendar path dies on the gate test and the cleared-when-off test.
2026-08-13 session-reminders review closeout (I1/I2/I3 + minors): +3 = 843
  Three review findings, each of which the first pass's own tests had pinned
  AS INTENDED, so the fixes replace those pins rather than add beside them:
  I1 a successful calendar start now sweeps the heads-up of EVERY event its
     session window covers (was: own event only — a second meeting starting
     mid-session had its alert fire while shielded, announcing a session the
     running one already spans). Lifecycle moved to CalendarService.ingest,
     which alone sees the full event set; triggerIfAllowed now returns
     whether it started. testSuccessfulStartSweepsAlertsForEveryCoveredEvent
     replaces the own-event pin AND pins the boundary (an event starting at
     or after session end keeps its alert); the primitive-scope pin
     testCancelCalendarAlertRemovesOnlyThatEvent was removed with the
     behavior it endorsed.
  I2 turning calendar sync OFF now sweeps pending alerts —
     CalendarService.disableCalendarSync (flag write + empty-set sync) is the
     canonical off-switch, wired from SettingsView's toggle and from
     enableCalendarSync's denied branch; rescanIfEnabled returns before its
     sweep once the flag is off, so nothing else would ever clear them.
     testDisablingCalendarSyncSweepsPendingAlerts replaces the no-sweep pin
     testRescanLeavesAlertsUntouchedWhenSyncIsDisabled.
  I3 the midnight rollover now moves the WEEKDAY with the hour (Sunday 1
     wraps to Saturday 7): a 00:05 Monday schedule reminded at 23:55 MONDAY,
     23h50m late — pre-existing at lead 5, band doubled by D16's 10, and the
     first midnight test green-lit it by never asserting the weekday. That
     test now asserts weekday 2 -> 1; +1
     testScheduleReminderWrapsSundayMidnightToSaturday pins 1 -> 7.
  Minors: +1 testAMovedEventGetsAFreshTrigger (same eventId, new start ->
     the pending trigger tracks the NEW time); +1
     testAnEmptyPassSweepsEveryPendingAlert (the empty pass's clearing
     EFFECT, which is also the disable path's whole mechanism); +1
     testAStaleSnapshotCannotSweepANewerPassesAlerts — syncCalendarSessionAlerts
     now carries a pass-generation guard, because the pending snapshot
     answers on a background queue and an older pass's late snapshot would
     sweep a newer pass's just-added alerts as "stale" (the fake center
     gained deferred-query mode to reproduce exactly that interleaving).
  FOUNDER-PENDING note (I4) recorded at the staging site in
     CalendarService.ingest: the happy-path heads-up structural gap and the
     refusal-case truth basis are with the founder; start-at-detection is
     not to be redesigned in a lane.
  Mutation-verified, five mutants, each applied/observed/reverted by inverse
  edit: (E) covered-window sweep narrowed back to the trigger's own event
  dies on testSuccessfulStartSweepsAlertsForEveryCoveredEvent; (F) sweep
  dropped from disableCalendarSync dies on its pin; (G) weekday decrement
  removed dies on BOTH midnight tests; (H) generation guard removed dies on
  the stale-snapshot test; (I) a seen-event cache that skips re-scheduling a
  known eventId dies on the moved-event pin (and ONLY there — the dedup and
  count pins stay green, which is that pin's whole value).
2026-08-13 MERGE NOTE (8): session-reminders (+19+3) branched at 87a4d16
  (base 821). Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 + 22 = 877. Gate must land
  exactly here.
2026-08-12 flow-permissions lane (board comp "Tithe Permissions", D6/D8/B2/B10): +14 = 828
  PermissionsSequenceTests (12) — the sequence's pure decisions, pinned away
  from the view:
    step order (Screen Time FIRST, then Notifications, then Health) and the
    Fitness gate (Health asked ONLY when the redirect is Fitness); Back and
    Later hidden on step 1 (Screen Time is mandatory) and Not now absent
    there too (B10: the comp's hidden Later is the whole expression of the
    old "Continue without blocking"); the D8 Health footnote VERBATIM (the
    code-true read set — steps, active minutes, calories, workouts); the D6
    Notifications register VERBATIM (props-default reminders register; the
    "no reminders / no streaks" footnote pinned dead); the step-1 props
    register; ONE denied copy source per step (Screen Time reuses
    CopyBank.ScreenTimeFailure.line(for:) across all four buckets); a B2
    "hold" tripwire over every line the sequence can render; and the done
    checklist reporting GRANT FACTS (Health row only when asked; the comp's
    "Shield only" mock never ships).
  PermissionsRoutingTests (2) — the orphaning: .healthKitPriming and
    .notifications left the routed flow when their asks moved into
    PermissionsSequenceView (fitness signIn → fitnessConfig; every path's
    last setup screen → paywall, and Back from the paywall mirrors it).
    CharityPickerRoutingTests' picker exit pin was UPDATED (notifications →
    paywall), count unchanged.
  Mutation-verified, eight mutants, each reverted by inverse edit — table in
  the lane report: always-ask-Health; step reorder; Later-on-step-1; D8
  footnote under-claim; inline denied-line duplicate; fabricated Health row;
  routing revert signIn→healthKitPriming; routing revert
  fitnessConfig→notifications. Every mutant killed by a named test.
2026-08-13 flow-permissions review closeout (C1/I1/I3/M2): +5 = 833
  The step-1 lockout escape (C1): escapeLabel reveals a Not now ONLY once a
    denial is recorded — walked with .restricted, the supervised-device
    bucket the sim's auto-grant hid (mutant: escape removed → dies by name).
  Grant-fact checklist (I1): rows carry granted alongside the state word,
    coupled across the whole truth table; Screen Time reads the live
    service, never a hardcoded On (mutant: hardcode On → dies).
  Back entry (I3): entryState opens the DONE checklist, never step 1
    (mutant: back-entry → step 1 → dies), plus the named-case
    previousScreen(.appSelection) contract.
  Done register pinned incl. the "Ready" kicker (M2).
  Mutation-verified: three new mutants + M1 (health gating) re-run as the
  regression sentinel — table in the closeout report.
MERGE NOTE (flow lanes, same day; arithmetic corrected 2026-08-13 review):
  flow-splash's LITERAL is 815 because it was cut mid-flight off the 808
  base (808 + 7); its DELTA over the shared 814 base — which already
  contains Slice C's +6 that 815 also counts — is +7. A merge commit's
  floor is the shared base plus every lane's delta: e.g. flow-permissions x
  flow-splash lands at 814 + 19 + 7 = 840, NEVER either branch's literal —
  taking a literal silently lowers the gate (flow-splash x Slice C
  precedent above). flow-manifesto / flow-signin add their own deltas the
  same way.
2026-08-13 MERGE NOTE (9): flow-permissions (+14+5) branched at 07db6ea
  (base 814). Sum of all lane deltas over base 746:
  746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 + 22 + 19 = 896. Gate must
  land exactly here.
2026-08-12 home-rebuild B1 (§8.21 state resolver): +5 = 813
   5 HomeStateResolverTests — the Home page's ruling, as a table. The
     precedence table covers EVERY adjacent pair (1 shieldFailure ›
     2 outstandingAction › 3 active › 4 startingSoon › 5 reclaimed ›
     6a transferPending › 6b transferSettled › 7 upcoming › 8 idle);
     unreadable/empty are states of the RECORD, returned only when no
     operational state holds (an active session still renders over an
     unreadable ledger); unreadable outranks empty when both hold (the
     empty↔unreadable confusion is audit history); carried fitness
     standing is a section, not a page state, and moves nothing; and the
     three engine-gated transfer inputs (§8.8–§8.10) are pinned as FALSE
     CONSTANTS behind TransferEngineGate — states table-tested via the
     resolver, honestly unreachable in production until the self-transfer
     engine lands. Flipping a gate constant fails the pin, which is the
     tripwire that the engine landed or someone faked its output.
  Mutation-verified, five mutants, each reverted by inverse edit:
    M1 precedence arms 1↔2 swapped: killed by the table row "critical
       failure outranks an outstanding action" (outstandingAction !=
       shieldFailure).
    M2 resolver ignores ledgerUnreadable (arm deleted): killed by 2 tests
       (idle != unreadable; empty != unreadable on the both-hold row).
    M3 TransferEngineGate.transferPending flipped to true: killed by the
       unreachability pin (XCTAssertFalse + transferPending != idle).
    M4 unreadable↔empty arms swapped: killed by
       testUnreadableOutranksEmptyWhenBothHold ("an unreadable record is
       not an empty record").
    M5 arms 6a↔6b swapped: killed by the table row "awaiting verification
       outranks the settled celebration" (transferSettled !=
       transferPending).
2026-08-12 home-rebuild B2 (§8.22 component set): +8 = 821
   8 HomeCopyTests — the Home component set's pins, three families:
     COPY (testHomeCopyPinsExactly — all 30 CopyBank.Home strings verbatim
     from the comp incl. the R5 CTA "Take Your Tithe";
     testReusedSentencesStayReused — the three sentences Home reuses
     instead of re-minting: Ledger.unreadable, Reclaimed.emptyLine,
     MonthlyStandard.rowLabel; testFormatStringsJoinTheWayTheViewsRenderThem).
     TYPE (testEyebrowAndMicroLabelTiersAreFuturaPerR6 — eyebrow and
     micro-label resolve to the bundled Futura face, R6, plus the new
     parametric Focus.accent rides the shared style curve).
     HONESTY (testNoStandardModuleWithoutAMemberSetStandard — §8.13's
     nil-in-nil-out gate, the fabricated-60-hours class stays dead;
     testStandardBarAgreesWithThePrintedFiguresAtTheBoundary — the §2.3
     forward note: at 59h59m of a 60h standard displayProgress is 0.9997
     but the bar draws reclaimedHours/standardHours = 0.9833, a visible
     sliver beside "1h remaining"; testDestinationsRenderInTheR3Order-
     RegardlessOfInputOrder — R3 enforced by the section, not hoped from
     the caller; testDestinationNamesComeFromTheOneLabelSource).
  Mutation-verified, six mutants, each reverted by inverse edit:
    M1 barFill returns displayProgress: killed by the 59h59m boundary
       (0.99972 != 0.98333, and the visible-sliver bound).
    M2 standardDisplay fabricates "0 / 60 hours" for nil: killed by the
       XCTAssertNil (§8.13 — a module appeared without a member standard).
    M3 ordered() returns its input unsorted: killed twice (shuffled full
       set and the two-path subset both render out of R3 order).
    M4 eyebrow repointed Focus.accent(12) → Focus.medium(12): killed by
       the R6 construction-equality pin (NamedProvider mismatch).
    M5 primaryCTA rewritten to "Set the terms": killed by the copy pin
       (R5 supersedes §8.3).
    M6 HomeDestination.name bypasses the label source (rawValue): killed
       on all three paths ("Your Future" != "Future", etc.).
2026-08-13 home-rebuild B3 (HomeView wiring + dashboard retirement): +9 = 830
  (Merge note: this lane's floor line is the running SUM of the base plus
  every merged lane's deltas — a merge must land on the sum of both sides'
  deltas, never on either side's absolute floor alone.)
  9 HomeViewTests — the wiring's pure seams, no render pass:
    testHeroKindMapsEveryResolverStateOneToOne — the 1:1 state→hero table,
      plus a uniqueness sweep (two states may never share a hero).
    testRecordSectionIsAbsentExactlyForEmptyAndUnreadable — §8.18/§8.19.
    testEngineGatedInputsReadOnlyTheGateAcrossEveryLiveSignal — the three
      transfer inputs equal TransferEngineGate's constants across a 2^5×4
      grid of every other live signal, + B1's M3-equivalent re-run through
      makeInputs (at rest → .idle, never a transfer state).
    testInputSourceMapDrivesTheDocumentedStates — each documented source
      drives its §8.21 state; incl. the P0-3 row (a fitness consequence is
      NOT a running focus session) and the expired-debt standing row.
    testMetricModelNeverFabricatesAStandardThroughTheFullWiring — §8.13
      end to end: narrative → metric model → standardDisplay, nil stays nil.
    testDestinationsRenderOnlyUsedPathsInNativeUnits — §8.14: zero paths
      absent, movement in native units, money labeled with its window.
    testUpcomingResolutionFindsTheNearestEnabledRelevantOccurrence — §8.4:
      enabled-only, nearest-first, 24h relevance, 60m imminence boundary,
      Future-only stakes, relative-day words.
    testStandingCardsAreHonestAboutTheDebtWindow — §8.7/R2: delivered ÷
      owed from the debt's own arithmetic, both compound metrics carded,
      closed window or zero gap cards nothing.
    testUnsettledLineMovesWithItsRules — Ruling A moved intact; unreadable
      outranks any amount ("$0 unsettled" over undecodable records is the
      §8.6 lie).
  Mutation-verified, nine mutants, each reverted by inverse edit:
    M1 heroKind(.shieldFailure) → .idle: killed by the 1:1 table.
    M2 makeInputs wires transferPending ← ledgerUnreadable: killed by the
       grid rows where ledgerUnreadable is true.
    M3 metricModel fabricates MonthlyStandard.make(60h) for nil: killed by
       the end-to-end nil pin.
    M4 showsRecord answers true for .unreadable: killed by the §8.19 row.
    M5 destinations emits a card at $0 (>= 0): killed by the all-zero
       isEmpty pin.
    M6 nextUpcoming drops the isEnabled filter: killed by the
       disabled-today-would-win row.
    M7 standingCards ignores the debt window (guard drops now < endDate):
       killed by the closed-window row.
    M8 unsettledLine's unreadable branch removed: killed twice (amount
       line and nil where the unreadable sentence belongs).
    M9 makeInputs conflates isActive with isRunningFocusSession: killed by
       the P0-3 row (.fitnessConsequenceActive must resolve .idle).
2026-08-13 home-rebuild B4 (the one honest Home insight, §8.16): +7 = 837
  7 HomeInsightTests — LedgerNarrative.beforeNoonInsight (pure: sessions
  in, Insight? out) and the HomeView.showsInsight mount gate:
    testBeforeNoonInsightRequiresAMeaningfulSplit — the plan's seed test:
      ≥10 sessions AND ≥60% before-noon share → headline + COMPUTED
      sub-line verbatim; a 2-session month → nil, no placeholder (§8.16).
    testInsightDetailCarriesTheComputedFigureNotAConstant — two months,
      two figures ("9h…" / "14h 30m…"); no constant satisfies both.
    testShareIsComputedOverTheMonthsWholeFocusTime — the denominator is
      before + after (the hero's own seconds): 5h/9h = 56% → nil, and the
      failure message names the wrong-denominator arithmetic; 6h/10h at
      exactly 10 sessions renders (both bars inclusive).
    testTenSessionsIsTheFloor — 9 sessions at a 100% share → nil; empty
      history → nil (§2.3: behavioral conclusions are never fabricated).
    testSessionsSpanningNoonSplitAtTheBoundary — 09:00–13:00 splits 3h/1h
      (36h figure printed); ten 11:00–13:00 sessions read 50% → nil. Kills
      whole-session classifiers in both directions.
    testInsightCountsOnlyThisMonthsRealSessions — .interrupted excluded,
      prior-month sessions excluded, and .week/.quarter periods → nil
      (the sentence says "this month"; §8.13's own period-gate rationale).
    testInsightNeverRendersOnARecordlessState — showsInsight == showsRecord
      across all 11 states, both directions: no insight in .empty or
      .unreadable, and B4 widens none of B3's page logic.
  Mutation-verified, four mutants, each reverted by inverse edit:
    M1 Insight.minimumSessions 10 → 3: killed twice (the 9-session floor
       row and the interrupted-sessions row both render).
    M2 share denominator → (total − beforeNoon): killed by the 5h/4h row
       (125% renders where 56% must not) and the 50%-spanning row.
    M3 showsInsight hardcoded true: killed by the .empty equality row.
    M4 detail fabricated as the constant "18h 34m reclaimed before noon
       this month.": killed on four rows — every computed figure disagrees.
2026-08-13 home-rebuild closeout (review Important-2): +2 = 839
  2 HomeViewTests — the last two inline state gates extracted as pinned
  pure funcs, so the header's one-switch claim is table-tested end to end:
    testEmptyCountLineRendersExactlyForEmpty — showsEmptyCountLine true
      for .empty alone across all 11 states (§8.18).
    testUpcomingContextRendersExactlyForActiveAndUpcoming — the Act III
      upcoming card's gate is .active/.upcoming and nothing wider (§8.4).
  Mutation-verified, one per gate, each reverted by inverse edit:
    M1 showsEmptyCountLine arm widened to include .idle: killed on the
       idle row (a count line fabricated for an account with history).
    M2 showsUpcomingContext .upcoming dropped (arm flipped): killed on
       the upcoming row (the default entry loses its §8.4 context).
2026-08-13 MERGE NOTE (10, FINAL of the design wave): home-rebuild
  (+5+8+9+7+2) branched at 36c2398 (base 808). Sum of all lane deltas
  over base 746: 746+10+20+32+6+7+7+18+9+22+19+31 = 927. Gate must land
  exactly here.
2026-08-13 flow-resequence (founder ruling D14): +6 = 933
  6 ResequenceRoutingTests (in ManifestoTests.swift — the un-orphaning is
  the manifesto's story, and no file-system-synchronized groups makes a new
  file pbxproj surgery) — onboarding re-sequenced to the flow board's order:
  … audit → signIn → manifesto → familyControls (permissions) →
  appSelection → method setup → paywall.
    2 spine walks — the WHOLE forward and Back order as walked tables, all
      three method paths, so any single re-routed edge fails with the
      screen names in the message (Back walk also proves no dead branch —
      .notifications / .healthKitPriming / .kycCollection — is visited).
    1 signIn → manifesto (never straight to permissions), every method.
    1 manifesto advances to .familyControls (the pre-D14 hold-in-place
      orphan arm is the named mutant) and Backs to .signIn with the
      back flag set (the threshold's forward-skip suppressor).
    1 familyControls Back → manifesto, not the pre-D14 .theDeal.
    1 both audit exits (Continue via nextScreen, Skip via
      skipAlgorithmAudit's direct assignment) land on .signIn in lockstep.
  PermissionsRoutingTests updated in place (net 0): the fitness branch pin
  moved from signIn → fitnessConfig to appSelection → fitnessConfig; the
  paywall-is-never-skipped pin kept unchanged as the class of record.
  Mutation-verified (4 mutants, each applied/observed/reverted by inverse
  edit — table in the lane report): manifesto skipped, manifesto
  re-orphaned, familyControls Back → theDeal, fitnessConfig →
  .notifications (paywall skipped).
2026-08-13 calendar-timing lane (founder ruling D19): +12 = 939
  Calendar sessions start AT THE EVENT TIME, not at detection. Detection now
  stages the D16 heads-up (unchanged) AND registers the event-time start with
  the SAME DeviceActivityCenter machinery schedule-based sessions ride (a
  Pattern-3 one-off interval, "tithe.calendar.session.{start}.{eventId}");
  the monitor extension engages the shield when the event begins, and the
  SessionService chokepoint starts the in-app session on the first rescan
  pass inside the live window (foreground or the ~15-minute BG cadence),
  sized now -> event end. The early-start window is gone: no member loses
  up to 15 pre-event minutes. All in CalendarServiceTests:
   1 testTriggerRefusesAnEventThatHasNotBegun — D19's belt at the trigger
     itself (REPLACES testTriggerDuration_futureStart_coversUntilEventEnd,
     which pinned the retired early start as intended; count-neutral swap)
   1 testTriggerDuration_lateStart_coversTheRemainderOfTheWindow — a late
     chokepoint start covers the remainder, never the event's own length
   1 testDetectionDoesNotStartASessionForAFutureEvent — dies if
     start-at-detection returns through ingest
   1 testIngestStartsTheSessionThroughTheChokepointOnceTheEventBegins —
     injected clock; the start IS startSession (source recorded .calendar)
   1 testADeletedEventCancelsItsRegisteredStart — the start follows the
     alert's lifecycle (cancel on rescan, stable identifier)
   1 testAMovedEventReRegistersItsStartAndAnUnmovedOneDoesNotStack — the
     D16 dedup discipline extended to starts
   1 testRescanIsANoOpWhenCalendarSyncIsOff — inherited m1: the pin deleted
     with the I2 closeout's bug-blessing test, restored
   1 testAlertSweepAlwaysIncludesTheStartedEventsOwnAlert — inherited m2:
     the zero-length edge the coverage predicate can never claim
   1 testHeadsUpAndEventTimeStartCoexistUntilTheEventBegins — the D19
     point: the ping fires at T-10, the start at T; nothing eats the ping
   1 testStartActivityNameRoundTrips — the (event, start-time) identity in
     the activity name, dotted EventKit IDs included; foreign names nil
   1 testReconcileStartsTable — register-new / keep-unchanged / cancel-
     vanished / never-touch-foreign / no-zero-length, one table
   1 testReconcileNeverCancelsAStartThatHasAlreadyFired — stopping a live
     interval delivers no intervalDidEnd and strands its shields (audit-P1
     class); with testDisablingCalendarSyncCancelsRegisteredFutureStarts
     (below) pinning the disable side of the same rule
   1 testDisablingCalendarSyncCancelsRegisteredFutureStarts — I2's
     discipline extended: sync off sweeps alerts AND future starts
  Mutation table in the lane report: 7 mutants (start-at-detection revert;
  candidate never fires; cancellation dropped; sync-off guard dropped;
  own-alert sweep demoted to the coverage predicate; detection-time alert
  cancel restored; fired-start cancellation unleashed), each applied,
  observed killing the named tests, reverted by inverse edit.
2026-08-13 calendar-timing review closeout (I1/I2 + minors): +4 = 943
  I1 the calendar interval no longer steals shield ownership from a live
     SCHEDULE window: sessionIsActive is false while a backgrounded schedule
     shields, so the isActive-only deference let a synced meeting take
     ownerActivity and its end clear the schedule's shields hours early.
     The deference/teardown predicates moved to ShieldIntervalArbitration in
     ManagedSettingsStore+Tithe.swift — a file compiled into BOTH the app and
     DeviceActivityMonitorExtension — so the extension executes exactly what
     the suite pins.
     1 testCalendarStartDefersToARunningSessionAndAScheduleOwnedShield
  I2 sub-15-minute events register an interval padded to the DeviceActivity
     minimum (max(end, start+15min)) — pre-padding they got neither shield
     nor dependable session, a coverage regression from the pre-D19 early
     start. The in-app session still sizes now -> event end; the padded
     interval's late end is inert by ownership arbitration.
     1 testAShortEventRegistersThePlatformMinimumButTheSessionEndsWithTheEvent
     1 testAPaddedIntervalEndClearsNothingASessionOrScheduleOwns (the traced
       interaction: session owner refuses the padded name; nil owner is the
       legacy clear of an already-emptied store)
  Minors: calendarPendingEvent staged from the start CANDIDATE, never a
     merely-detected future event (RedirectRecommendationEngine reads it as
     current context) — pinned inside the existing detection test; malformed
     calendar-prefixed names (ours alone, unexpirable) are swept:
     1 testReconcileSweepsMalformedCalendarPrefixedNames
  Mutation-verified: 4 new mutants + mutant G re-run as regression sentinel
  — table in the closeout report.
2026-08-13 MERGE NOTE (11): integration is at 933 (D14 re-sequence's +6
  landed after this lane branched at b2fcc1b, base 927). This lane's delta
  is +16 (+12 D19, +4 closeout). A merge that takes either side's literal
  silently lowers the gate; the merged floor is the SUM of integration and
  this lane's delta: 933 + 16 = 949. The gate on the merge commit must land
  exactly there. On THIS branch the gate lands exactly 943 (927 + 16).
2026-08-13 MERGE NOTE (12): calendar-timing (+12 D19 +4 closeout) branched
  at b2fcc1b (base 927); D14 (+6) landed on integration afterward.
  933 + 16 = 949. Gate on this merge commit must land exactly here.
2026-08-13 amount-cap lane (founder ruling F2a, re-ruled): +5 = 954.
  The cap rises $100 → $200. Five pins, all mutation-verified:
     1 test_titheAmountPolicy_capIsTwoHundred_withNoServerMirrorToday
     1 test_titheAmountPolicy_clamp_admitsTwoHundred_andRaisesNineToFloor
     1 test_scheduleEditor_typedAmount_admitsTwoHundred_raisesNineToFloor
     1 test_scheduleEditor_prefill_preservesStoredFiveAndZero_clampsCapOnly
     1 test_saveLoad_titheAmount_atRaisedCap
  RULING PROVENANCE (review Important 3): the register entry this lane
  implements, .planning/SPEC-DELTA-REGISTER-2026-08-11.md:221-225, was
  CORRECTED at 22e9274 (on ui-ux-audit-polish). The pre-correction text on
  set-terms-era history still commands a client+server two-file pin. This
  lane implements the CORRECTED ruling; if you are reading the old entry,
  it is stale regardless of merge order.
  NOTE on the cap pin: F2a as first ruled required the backend's
  MAX_TRANSFER_AMOUNT to move in the same commit. That symbol, and the whole
  Dwolla rail it guarded, was deleted 2026-08-06 (7c93a00). No callable
  accepts an amount today; the one server surface that reads one at all,
  onConsequenceRecord (index.js:694-718), validates only positivity and
  feeds community stats — it enforces no ceiling. So the cap is client-only
  by ruling, not by oversight. The $200 server ceiling is a landing
  requirement of the self-transfer rail (D1); when it ships, the cap pin
  becomes a real two-file invariant.
  LOAD vs INPUT (review Critical): the editor clamps prefill to the CAP ONLY
  and typed input to BOTH bounds. Raising the floor must never rewrite a
  stored stake — a $5 schedule stays $5, a 0 (the no-stake sentinel behind
  HomeView:480) stays 0. Do not collapse the two clamps back into one.
  Mutants: cap→100 killed 4; editor literal min(max(v,1),100) restored
  killed the typed pin alone (policy pins stayed green, proving it is
  independently load-bearing); prefill routed through the full clamp killed
  the prefill pin alone. Table in the lane report.
2026-08-13 typed-edit lane: +1 = 955
  test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent —
  the cap review's one open residual. TextField(value:format:) may re-commit
  its parsed value through the binding on focus loss even when the member
  typed nothing; amountAfterTypedEdit refuses to treat a write-back carrying
  the value already stored as an edit, so that write cannot be raised to the
  floor. Mutation-verified: dropping the guard (always clamp) fails both
  XCTAssertNil cases; inverting to guard incoming == current fails all four
  assertions (the two nil cases AND both changed-value cases, since flipping
  the condition flips the whole truth table).
2026-08-13 audit-persistence lane (founder ruling G2, task #42): +11 = 965.
  AuditFlowView.swift:182 told members "Your audit is saved" while nothing
  saved anything. This lane makes it true: AuditResult (the value),
  AuditResultStore (App Group JSON, PresetStore shape), save-on-completion
  at the .noted transition with ratings normalized against deselected
  platforms, restore-on-re-entry gated to .intro only, and the deletion
  purge on the LIVE Delete Account path (OnboardingState.reset() — NOT
  OnboardingStore.clear(), which has zero production callers; a Task 1
  review caught the original plan pinning only the dead path). All 10 new
  tests in AuditResultStoreTests.swift + 1 in OnboardingStoreTests.swift,
  mutation-verified:
     1 testAResultRoundTripsEveryPieceOfMemberInput — 4-element rating
       fixture hitting the -1 unset sentinel AuditFlowView actually writes
     1 testAResultKnowsWhetherItHasAnythingToRestore — isRestorable's guard
       mutated to `{ true }` unconditionally; an empty result must never
       masquerade as a saved audit
     1 testAnEmptyStoreReturnsNilNotAnEmptyAudit — load()'s guard arm
       mutated to `?? AuditResult.empty`
     1 testACorruptBlobLoadsAsNilNotAnEmptyAudit — load()'s DECODE arm (the
       other half of the same nil contract) mutated to `?? .empty`; the
       guard-arm test alone stayed green against this exact mutant
     1 testSavedResultLoadsBackIdentically — save() mutated to encode
       `.empty` regardless of the argument; re-verified for this floor
       raise (no mutant recorded in the lane's own commits): applied,
       killed only this test, reverted by inverse edit
     1 testClearRemovesTheAudit — clear() mutated to a no-op; also
       re-verified for this floor raise, same protocol — kills this test
       AND testDeletingTheAccountPurgesTheSavedAudit (below), reverted
     1 testPersistenceKeysAreFrozenToTheDisplayStringsMemberDataIsKeyedBy —
       AuditResult is keyed by AuditContent's display strings AND
       statement POSITION; mutation-verified a platform rename, a
       two-element statement reorder, and a fifth-statement append, each
       independently caught
     1 testRestoreHappensOnlyAtTheStartAndOnlyWithRealContent — dropping
       `step == .intro` from shouldRestore fails on the mid-flow row
     1 testNormalizedRatingsDropsEntriesForDeselectedPlatforms — dropping
       the filter from normalizedRatings leaves a deselected platform's
       stale rating in the save
     1 testDeletingTheAccountPurgesTheSavedAudit — removing
       `AuditResultStore().clear()` from OnboardingState.reset(), the LIVE
       Delete Account path (SettingsView.swift:436), fails it naming task
       #42; this is the test the original task plan would have shipped
       WITHOUT, since it pinned OnboardingStore.clear() (zero production
       callers) instead
     1 test_clear_removesSavedAuditResult (OnboardingStoreTests.swift) —
       removing `AuditResultStore().clear()` from OnboardingStore.clear()
       fails it; kept in sync for that store's own test suite even though
       clear() itself is dead code (candidate task #42 finding — SEE ALSO
       SessionStore.clear() and PresetStore.clear(), same dead-code shape,
       reported but NOT fixed in this lane)
  The two-inventory deletion pin (testDeletingTheAccountPurgesTheSavedAudit
  / test_clear_removesSavedAuditResult) has its mutant applied separately
  to each of the two purge call sites, per house convention — a single
  shared mutant would not prove the LIVE path is covered.
MERGE 2026-08-13: floors are the SUM of both lanes' deltas over the
  merge-base 954 — typed-edit +1, audit-persistence +11 — never either
  side's literal. 954 + 1 + 11 = 966.
2026-08-13 clarity-intention lane (Clarity Slice 1, founder ruling: Clarity is
  the behaviour-design layer): +38 = 1004. Two new suites, IntentionTests (21)
  and ScheduledOccurrenceTests (17).
  Intention + IntentionStore: the member's own sentence plus a window/weekday
  commitment. Store keeps FULL history (a single slot would have overwritten a
  retired intention the moment a new one was authored — caught in review before
  any code was written), refuses an intention no window can ever match, and
  REFUSES TO WRITE over a history it could not decode (SessionStore.swift:121
  precedent). Mutants: single-slot overwrite killed the history pin; dropping
  the blocker guard killed the refusal pin; the unreadable-history guard
  removal killed both assertions of its own pin.
  ScheduledOccurrence + OccurrenceEvaluator: threshold-free outcome rule.
  .interrupted resolves to .kept — a crash or an incoming call is not the
  member ending early, and recording it as such would blame them for something
  they did not do (§2.2). OccurrenceMerge: settled history is NEVER rewritten
  (the P0-3 shape). OccurrenceReconciler: enumeration excludes the watermark
  day by ADVANCING BEFORE APPENDING — a prescribed `<`/`<=` mutant proved inert
  and was replaced with the check-then-advance mutant that actually kills it.
  Spring-forward produces NO occurrence (§2.3 absence over invention);
  Calendar.date(from:) does not return nil for a skipped clock time, so the
  hour re-read is load-bearing and must not be simplified away.
  Deletion purges all of it on OnboardingState.reset() — the LIVE
  account-deletion path, not OnboardingStore.clear(), which has zero
  production callers (task #42).
  The capture card (373ae0e) was REVERTED in 4758caf by founder ruling: both
  its CTAs were no-ops with no screen to route to. It adds no tests.
2026-08-13 witness lane (Slice 1 of the Witness — founder ruling H: the member
  moves their own money; Tithe verifies read-only and never initiates,
  transmits, holds, or instructs): +21 = 987.
  NOTE this lane branched BEFORE the clarity-intention merge, so its baseline
  is 966, not integration's 1004. On merge the floor is the SUM of both
  deltas over the merge-base: 966 + 38 (clarity) + 21 (witness) = 1025.
  WitnessRule decides whether a credit observed in the member's linked savings
  account IS the transfer that settles a specific obligation. Pure — no
  network, no persistence, no UI.
  Pinned, each mutation-verified:
    - Plaid's sign convention is INVERTED: negative is money IN. Flipping it
      would witness a WITHDRAWAL as a payment.
    - accountID must equal the destination. Plaid returns transactions for
      EVERY account on the Item, so a credit into CHECKING of the right amount
      would otherwise settle a savings obligation the member never paid.
    - cent-exact amount; window [incurredAt, +windowDays], boundary inclusive;
      windowDays = 7 is FOUNDER-TUNABLE in one place.
    - earliest qualifying credit wins.
    - alreadySpent checks BOTH transactionID and pendingTransactionID —
      proven independently load-bearing in both directions, because the posted
      form of a spent pending sighting carries a different id and would
      otherwise settle a second obligation.
    - pending->posted reconcile: .updated / .withdrawn / .unchanged, so one
      transfer is never witnessed twice, and a posted amount that contradicts
      the sighting withdraws the match (the integrity-bound pattern
      SettlementService already uses).
MERGE 2026-08-13: floors are the SUM of both lanes' deltas over the
  merge-base 966 — clarity-intention +38, witness +21 — never either
  side's literal. 966 + 38 + 21 = 1025. The witness lane branched
  BEFORE the clarity merge, which is why its own floor read 987.
2026-08-13 deletion-purge lane (task #42, founder ruling: nothing survives
  account deletion): +6 = 1031.
  SettingsView:445 promised "session history, and all associated data" while
  OnboardingState.reset() cleared ~15 of 68 App Group keys by hand-written
  enumeration — its own comment admitted "anything member-typed that is not
  listed here survives deletion." The RED run named 15 survivors, including
  tithe.session.history (the phrase in the dialog), tithe.preset.presets,
  tithe.onboarding.destinationName, all three tithe.ledger.* keys reset()
  never touched, and a runtime-built tithe.schedule.<uuid> key.
  AppGroupPurge sweeps every tithe.-prefixed key read from the LIVE suite,
  never from a list. An enumeration cannot be right here twice over: it drifts,
  and it cannot NAME dynamic tithe.schedule.<id> keys at all.
  Pins, each mutation-verified:
    - an INVENTED key (tithe.some.future.feature) is purged. Regressing to an
      enumeration kills this and the dynamic-key pin together.
    - non-tithe. keys survive: a UserDefaults suite inherits global-domain
      values, so an unfiltered sweep would reach outside the app's own data.
    - reset() end-to-end leaves ZERO tithe. keys. Moving the sweep to the
      first line of reset() resurrected exactly the 7 keys backed by didSet
      observers — the ordering is load-bearing, not stylistic, and that list
      is the proof.
  remainingTitheKeys() subtracts the REGISTRATION domain. A fresh empty suite
  reports 6 tithe.* keys (audio, haptics, 4 notification toggles) that
  TitheApp/NotificationService register process-wide; without that filter the
  emptiness assertion could never pass even against correct code — a red that
  proves nothing. The removal sweep stays unfiltered: removeObject on a
  non-persisted key is a harmless no-op.
2026-08-22 witness-slice-4 lane (Slice 4 of the Witness — the consequence
  moment under Ruling H: the commitment, the teeth, the check, attestation).
  Floors measured BY EXECUTION on lane tip 75e20b0 (base 494ee27 carried
  1031/18, which were already below the executed counts of the merged
  Slices 2-3 — recorded here, not re-derived): iOS 1093 executed
  (4 skipped at runtime), backend 99.
  iOS +62: ObligationPolicy (state from facts, one clock, the gate, Ruling C,
  public-total rule, transitions), SessionGate (both entry points refuse),
  ConsequenceRecord witness facts, WitnessCheckService decode,
  SettlementWitness (claim/check/apply/attest/maintenance, fresh-transform,
  no re-bill), CommitmentCopy (pinned verbatim; founder gate on wording).
  backend +81: witnessCheck refresh flag, capability, reconcile
  updated/withdrawn, write-before-cursor, noDestination, recordConsent
  accept-set; plus Slices 2-3 tests never floored.
2026-08-24 witness-slice-5 lane (Slice 5 of the Witness — surfaces: the
  three parked hero comps wired to the real lifecycle; lapsed/charity/
  unlinked/attested cards; the gate's refusal-by-absence; the honest
  break-moment line; ledger lifecycle captions).
  Floors by EXECUTION on lane tip: iOS 1115 (4 skipped at runtime),
  backend 99 (untouched this lane).
  iOS +22 net: ObligationSurface (12), ObligationCopy (4), live-attest +
  billed-stamp (5+1 in witness suites), resolver/HomeView rewires; minus
  nothing floored — SavingsConsequenceServiceTests deleted was NEVER
  registered (0 pbxproj entries; green-by-absence, not a floor change).
2026-08-28 vocabulary migration (design law: "owed"/"window" banned member-
  facing; prototype-locked strings adopted). Two commitment-variant pins
  consolidated into one universal pin (+watchLine pin, -window-in-commitment
  pin): net -1, floor 1115 -> 1114 in the same commit that changes the tests.
2026-08-29 telemetry-key migration (ConsequenceTelemetry's July 2026 keys —
  lastFiredKey + the per-event/method local counters — rekeyed under the
  "tithe." prefix so AppGroupPurge's prefix sweep covers them on account
  deletion, with a one-time read-old/write-new/delete-old migration).
  iOS +6: prefix pin, purge sweep, additive counter merge, localCount read
  migration, rearmed gating across migration, and purge-without-prior-
  telemetry-call (silent-failure-hunter CRITICAL: the purge itself now
  migrates first, so coverage never depends on a lazy call site having
  fired) — all in ConsequenceTelemetryTests.
  Floor 1147 -> 1153 in the same commit that adds the tests.
2026-08-29 CommunityFeedTelemetry rekey (the sibling gap the entry above
  flagged: localKey "telemetry.communityFeed.viewed" carried no "tithe."
  prefix either, so the purge sweep missed it AND isFirstVisit — which is
  localCount == 0 — misread a pre-rekey member as brand-new after update).
  iOS +5 in CommunityFeedTests: prefix pin, purge sweep, additive merge on
  record, localCount read migration, and purge-without-prior-telemetry-call
  (the purge migrates first, same structural guarantee as above).
  Floor 1153 -> 1158 in the same commit that adds the tests.
2026-08-30 core-loop rebuild (T1-T12): full suite re-baselined via
  xcresulttool test-results summary (authoritative, not grep) — 1295 total
  (1291 passed, 4 skipped, 0 failed). Floor 1147 -> 1295.
2026-08-30 core-loop fix wave (route screen grounds through TitheDark
  tokens + shared radial): +7 CoreLoopDesignTokenTests hex pins for the
  new gateGround/photoGround/radial-stop tokens — xcresulttool test-results
  summary — 1302 total (1298 passed, 4 skipped, 0 failed). Floor 1295 -> 1302.
2026-08-30 merge core-loop into ui-ux-audit-polish: both lanes' tests join
  one tree; floor re-baselined from the MERGED suite's xcresulttool total
  xcresulttool on the merged tree: 1313 total (1309 passed, 4 skipped, 0 failed).
2026-09-07 redesign REGISTRATION ROUND: floor 1798 -> 1807, +9, matching
  `git diff bc731e2 HEAD -- TitheTests/` exactly (9 added `func test`, 0 removed):
  2 in RedesignDiffToolPinTests (compare.mjs registers the reference onto the
  screen's own origin, and the shot is sliced rather than stretched) and 7 in the
  new RegistrationLayoutPinTests (linkConsent's three line boxes; manifesto's
  dots-row 44pt buttons, its zero row gap, and the wordmark's drawing and
  placement). Measured with `xcrun xcresulttool get test-results summary` on a
  pinned result bundle: 1807 total, 1803 passed, 4 skipped, 0 failed.
2026-09-07 redesign POLISH ROUND (fix-round re-review residuals):
  floor 1764 -> 1773, +9, matching `git diff 5dd7515 HEAD -- TitheTests/` exactly
  (9 added `func test`, 0 removed). Measured with xcresulttool test-results summary
  on a pinned result bundle: 1773 total, 1769 passed, 4 skipped, 0 failed.
  The 9:
    +3  BackGlyphPinTests (H-2 residual) — a runtime disk sweep of Screens/Redesign
        + Components/Redesign (66 files): the non-empty-sweep guard, a TWO-WAY
        allow-list forbidding `chevron.left` outside four CITED files, and the
        positive claim that PermissionsScreen draws the ported Lucide arrow at the
        source's own 20pt. The corpus carries BOTH Lucide shapes, so only one of
        the seven surviving sites was wrong; the other six cite their own markup.
    +5  AccessibilitySizeFallbackPinTests (H-3 residual) — the AX5 fallback on
        fulfill / habHold / commitReview. The gate is pinned as BEHAVIOUR
        (`Gate.usesFallback` false for all seven standard sizes, true for all five
        accessibility sizes) because `05-VISUAL-VERIFICATION` §5's binding line is
        "one step up does not clip" and the DESIGNED layout must survive `.xLarge`;
        the pattern rule requires the `else` branch to return content UNTOUCHED,
        which is what makes the default rendering unchanged by construction; and
        the site list is two-way, so a fourth screen also fails.
    +1  RedesignDesignLinterTests (RR-3) — the duration ceiling now SWEEPS every
        `static let …Duration…` out of the tree at runtime (9 today) instead of
        reading five named constants, with the 900ms hold keyed by `file:constant`
        as the single sanctioned exception. The gap was real: reverting
        PermissionsScreen.Metrics.stepDuration 0.42 -> 0.44 left the OLD rule green
        and only the swept one red.
  10 named mutants run in 6 batches (H-2 4 in 3, H-3 4 in 2, MEDIUM 2 in 1):
  ALL KILLED, none surviving. No two mutants in a batch share a detector;
  every mutated file restored and shasum-verified; the executed-test count and the
  named detector were read out of the result bundle on every run, never the verdict.
2026-09-07 redesign NAV-CHROME GEOMETRY ROUND (glyph/a11y round's open list,
  items 4, 5, 6 and 7): floor 1791 -> 1798, +7, matching
  `git diff 31c6211 HEAD -- TitheTests/` exactly (7 added `func test`, 0 removed,
  all in the new NavChromeGeometryPinTests). Measured with xcresulttool
  test-results summary on a pinned result bundle: 1798 total, 1794 passed,
  4 skipped, 0 failed.
  The 7, all in NavChromeGeometryPinTests (new):
    +2  `linkConsent`'s back/progress row. It is the SECOND child of the frame's
        own flex column (`Tithe Link Account.dc.html:28`), so its top edge is the
        62pt status row (`:30`) plus its own `padding:4px` (`:39`); it carried the
        4 alone and rendered under the real status bar and the dynamic island.
        The composed constant is pinned, the bare `.padding(.top, 4)` literal is
        forbidden, and the four box-model constants are pinned to their lines.
        Measured: chevron ink centre 26.17pt -> 88.17pt; node 4.27% -> 4.09%.
    +3  `manifesto`'s chrome. `chromeTop`/`chromeHorizontal` were 64/16 out of
        `02-onboarding.md`'s row, which gives one row two origins;
        `Tithe Manifesto.dc.html:48`/`:52` say 88/14 and the node outranks the
        section doc. And `:121` is `prevOpacity: i === 0 ? 0 : 0.72`, so the back
        control is invisible on the beat the reference captures — the build drew
        it on every beat. The visibility rule is pinned through the TYPE
        (`backInkOpacity(atBeat:)` over every beat, with a `beatCount > 1` guard)
        plus a call-site scan so it cannot be correct and orphaned.
        Measured: Skip ink centre 88.50pt -> 112.50pt; node 2.73% -> 2.67%.
    +2  The four commit/shield back controls — the defect that was NOT one. The
        glyph round recorded them "2pt above their reference positions"; measured
        in BOTH axes they are their markup's exactly (139.00/79.00/87.00/87.00 for
        a markup 139/79/87/87) and the horizontal column agrees to the hundredth.
        The 2pt is the reference PNG's own frame offset (1pt page-ground lip + the
        `[data-screen-label]` element's 1px border), measured from the live DOM,
        from the reference's pixel structure, and from every other top-anchored
        element on those screens. Nothing changed; the constants are pinned to
        their source lines so a later round cannot "fix" the phantom.
  7 named mutants in 3 batches: ALL KILLED, none surviving. No two mutants in a
  batch share a detector; every mutated file restored and shasum-verified; the
  executed-test count and the failing tests' own names were read out of the result
  bundle on every run, never the verdict.
2026-09-07 redesign GLYPH-METRICS + A11Y-CORPUS ROUND (polish round's open list,
  items 3, 4 and 5): floor 1773 -> 1791, +18, matching `git diff 83167a9 HEAD --
  TitheTests/` exactly (18 added `func test`, 0 removed — 6 in the amended
  BackGlyphPinTests, 12 in the new RedesignCorpusAccessibilityTests). Measured with
  xcresulttool test-results summary on a pinned result bundle: 1791 total, 1787
  passed, 4 skipped, 0 failed.
  The 18:
    +6  BackGlyphPinTests 9 -> 15 (glyph metrics) — the six back controls whose own
        markup draws Lucide `chevron-left` and PermissionsScreen's "Later"
        `arrow-right` are now PORTED rather than drawn as SF Symbols, so: the
        chevron shape has no shaft (6 viewBox units against the arrow's 14); the
        arrow-right's head is at the shaft's FAR end, asserted from the path's own
        vertices because a bounding box cannot tell left from right; both of the
        corpus's stroke widths (1.6 and 1.7) resolve through the viewBox transform;
        each of the six sites draws the ported glyph the right NUMBER of times at
        its own cited size and width; SF `arrow.right` is confined to a two-way
        allow-list of the two remaining component sites, each cited; and the "Later"
        affordance's positive claim is pinned separately. The `chevron.left`
        allow-list is now EMPTY and still asserted both ways.
    +12 RedesignCorpusAccessibilityTests (new) — the prototype's own accessibility
        specification, checked against the build for the first time. 64 semantic
        attributes across the 25 `.dc.html` files; 14 misses found and fixed. These
        are HOSTED-VIEW tests on the H-1 template: real views in a
        UIHostingController, the live UIAccessibility surface, nothing asserted
        against Swift source, so a modifier that does not reach UIKit fails.
  11 named mutants run in 4 batches: ALL KILLED. No two in a batch share a detector;
  every mutated file restored and shasum-verified; the executed-test count and the
  named detectors were read out of the result bundle on every run, never the verdict.
  THREE tests were strengthened because a mutant survived them first (two computed
  their expectation from the constant under test), and ONE survivor is recorded
  rather than counted: removing `.accessibilityAddTraits(.isImage)` from the
  Community feed leaves its pin green because SwiftUI's Image confers the trait
  itself — same class as H-1's own recorded survivor.
2026-09-07 redesign FIX ROUND (whole-branch review H-1..H-5 + MEDIUM):
  floor 1729 -> 1764, +35, matching `git diff 48d52ac HEAD -- TitheTests/` exactly
  (36 added `func test`, 1 removed — the removal is a SIGNATURE CHANGE, not a
  deletion: `testHabViewLightIsHabViewOnThePaperThemeAndNotASecondScreen` gained
  `throws` when M-6 re-aimed it from a tautology at the two router resolutions,
  so the old signature line reads as removed and the new one as added; same class
  as the documented renames in b596c24 and 49e312f).
  The 36:
    +9  HoldControlAccessibilityTests (H-1) — hosts the REAL TitheHoldButton /
        TitheSlideToCommit / TitheKnobConfirm in a UIHostingController and drives
        the LIVE UIAccessibility surface (accessibilityActivate + the custom
        action handler). SwiftUI builds no accessibility tree until an assistive
        technology attaches, so the harness attaches _AXSSetAutomationEnabled by
        dlsym (TEST TARGET ONLY) and setUpWithError asserts it resolved, so the
        pins cannot pass vacuously.
    +6  BackGlyphPinTests (H-2) — the Lucide arrow-left port; the load-bearing pin
        separates arrow from chevron by bounding width in the 24-viewBox (14 vs 6).
    +4  TabBarDynamicTypePinTests (H-3) — the conditional fixedSize, its ceiling
        and ramp, and the measured reference geometry the choice rests on.
    +4  HomeCopyPinTests (H-4) — a 46-row byte-verbatim copy table over all eleven
        Home states, every string cited into Tithe Tabs / Tithe Commit Flow.
    +3  PlanCardGeometryPinTests (H-5) — the two measured paywall fixes plus the
        markup's own card-height arithmetic.
    +9  RedesignDesignLinterTests (M-7) — the program-wide design linter, sweeping
        Screens/Redesign + Components/Redesign + Debug ENUMERATED FROM DISK.
    +1  RedesignSourceScan.swift carries no tests (shared helper, L-6).
  29 named mutants run in 15 batches (H-1 3, H-2 1, H-3 3, H-4 3, H-5 2, MEDIUM 3):
  28 killed, 1 recorded as SURVIVING with its measured reason — removing
  TitheHoldButton's explicit `.accessibilityAddTraits(.isButton)` is a no-op
  because `.accessibilityAction` confers the trait itself. Every mutated file
  restored and shasum-verified.
  xcodebuild test -scheme Tithe -destination id=23488B64-3DF9-4381-A8D9-678B29E32A29
  -derivedDataPath ~/Library/Developer/Xcode/DerivedData/tithe-redesign-fixR,
  xcresulttool test-results summary: 1764 total (1760 passed, 4 skipped, 0 failed).
  Floor 1729 -> 1764.
2026-09-07 redesign Phase 10 (Settings, the program's LAST section) + its Task 0:
  floor 1674 -> 1729, +55, matching `git diff 9182a44 HEAD -- TitheTests/` exactly
  (56 added `func test`, 1 removed — the removal is a RENAME, not a deletion: the
  router tripwire `testKnownNonHomeIdleNodeResolvesToNotYetRebuiltWithItsOwnId` ran
  out of subject when the last three unbuilt node ids were built, and became
  `testEveryScreenNodeNowResolvesToARealScreenAndNoneToThePlaceholder`, the opposite
  and stronger assertion; both files' diffs show the pair).
   9 OutlinePillBorderAlphaPinTests — Task 0(b), the five outline-pill border alphas
     the markup draws where 02-TOKENS §5 names one
  24 SettingsPinTests               — profile / setLinked / setPresets
  22 SettingsRecordPinTests         — setHistory / setData / setDelete
  Measured: 1729 total, 1725 passed, 4 skipped, 0 failed (xcresulttool test-results
  summary on a pinned -resultBundlePath, lane tithe-redesign-p10). 56 named mutants
  in eight batches, each seen to fail its OWN pin, every file restored and verified
  by shasum.
2026-09-03 redesign scoped fix round (fix5-wraps-glyphs-report.md): homeFailure/obPending
  headline wraps (embedded \n at the reference's own measured break point, same mechanism
  AuditIntroScreen.Copy.headline already established) + TitheTabGlyph.swift (new file) ports
  Tithe Tabs.dc.html:789-801's four custom 23x23 stroke SVGs into TitheTabBar.standard,
  replacing the SF Symbol substitutes for Schedule/Clarity/Community/Settings (Home's Tithe
  mask unchanged; .commitFlow unchanged — its own tab bar draws a different, simpler path
  set, Tithe Commit Flow.dc.html:467-473). +3 net-new pins: HomeScreensPinTests.
  testShieldFailureHeadlineBreaksAtTheReferencesMeasuredPoint, DebugScreenRouterPinTests.
  testObPendingHeadlineFixtureBreaksAtTheReferencesMeasuredPoint, TithePrimitivesPinTests.
  testTabBarStandardTabsUseCustomGlyphShapesNotSystemSymbols. xcresulttool test-results
  summary (fix5-full-test.xcresult): 1541 total (1537 passed, 4 skipped, 0 failed). Floor
  1538 -> 1541.
2026-09-03 redesign scoped fix round, TitheTabBar.standard backdrop blur
  (scoreboard-after-primitives.md's own §Concerns item 1, closed): +1
  net-new pin — TithePrimitivesPinTests.testTabBarStandardBackgroundCarries
  BlurUnlessReduceTransparency (comment-stripped source-scan, no
  ViewInspector in this project) — asserting `TitheTabBar.swift`'s
  `background` computed property for `.standard` contains both
  `.ultraThinMaterial` and `reduceTransparency`, pinning the newly added
  `Rectangle().fill(.ultraThinMaterial)` layer (under the existing tint,
  gated off when Reduce Transparency is on) per `Tithe Tabs.dc.html:783`'s
  `backdrop-filter:blur(14px)`. Mutant (drop the material line, reverting
  to the tint-only fill) run and confirmed dead
  (`fix4-mutant-check.xcresult`), then restored byte-identical. xcresulttool
  test-results summary (`fix4-test-results-final.xcresult`): 1538 total
  (1534 passed, 4 skipped, 0 failed). Floor 1537 -> 1538.
2026-09-03 redesign scoped fix round (scoreboard-after-primitives.md item 7 /
  concern 2, and concern 3 / cross-screen-diagnosis.md Part B on auditRatings):
  +4 net-new, one pin pair per named fix, each with a run-and-reverted mutant
  this session.
  (1) obDayTen — HomeScreensPinTests.{testHomeScreenContentColumnIsClipped
  ToTheStandardTabBarInset, .testContentRegionHeightIsDerivedFromTheStandard
  TabBarHeightNotALiteral} — `RedesignHomeScreen`'s content column is now
  clipped to `Metrics.contentRegionHeight` (`Metrics.frameHeight -
  TitheTabBar.Metrics.height(for: .standard)`, 874-86=788) so the reclaimed
  record card no longer peeks into frame from behind the tab bar on
  obDayTen (the only standard-variant state that stacks both the `.alert`
  standing card and the record card). `_claude_code/00-SHELL.md` and every
  `.dc.html` prototype file are absent from this worktree (confirmed:
  worktree-wide find plus a machine-wide Spotlight search, both empty) —
  the exact clip value is inferred from a direct pixel measurement of
  `phase5-obDayTen-side-by-side.png`'s reference panel (no visible content,
  not even a blurred hint, behind the tab bar — ruling out a real backdrop
  blur, since `TitheTabBar.standard` is already a flat non-blurred
  translucent color) rather than read literally from the source markup; see
  the dated DIVERGENCE comment on `HomeScreen.swift`'s content `VStack` for
  the full reasoning. Mutant: delete the `.frame(height: Metrics.content
  RegionHeight...)` / `.clipped()` pair — reverted, killed exactly
  `testHomeScreenContentColumnIsClippedToTheStandardTabBarInset`'s two
  assertions (one test case, both its own).
  (2) auditRatings — AuditScreensPinTests.{testRateRowNameLineHeightReuses
  TheFactCellConstant, .testRateRowNameLineHeightIsAppliedInBody} —
  `TitheRateRow`'s own `name` `Text` (Medium 17, 1.32 per `00-SHELL.md`,
  quoted in this file's own header comment) shares the missing-line-height
  mechanism `cross-screen-diagnosis.md` Part B proved on `TitheChoiceRow`
  but could not confidently pixel-measure for this pill-based row; this
  session's own re-attempt against `phase2-auditRatings-side-by-side.png`
  hit the same noise floor, so the fix reuses `TitheFactCell.Metrics.
  labelLineHeight` (22.44 = 17 x 1.32, the same font size, already measured
  and pinned this same tree) via `.frame(minHeight:)` rather than a
  duplicate literal. Mutant: delete the `.frame(minHeight: TitheFactCell.
  Metrics.labelLineHeight...)` line — reverted, killed exactly
  `testRateRowNameLineHeightIsAppliedInBody`.
  Both mutants applied and tested together (`-only-testing:` against
  AuditScreensPinTests + HomeScreensPinTests), each killing exactly its own
  named pin and nothing else in that scoped run; then reverted and the full
  suite re-confirmed green. xcresulttool test-results summary
  (`fix3-test-results-authoritative.xcresult`): 1537 total (1533 passed, 4
  skipped, 0 failed). Floor 1533 -> 1537.
2026-09-03 redesign primitive-fix round (cross-screen-diagnosis.md +
  phase5-report.md's "primitive changes needed" list): +12 net-new pins,
  one per named fix, each with a run-and-reverted mutant this session
  (TithePrimitivesPinTests.testFactCellLabelNoteLeadingIsCorrected +
  ConvergencePinTests.testFactCellLeadingBlockAppliesTheMeasuredLineHeights
  — TitheFactCell leading correction, mutant: labelNoteGap 4->2;
  AuditScreensPinTests.testChoiceRowNameLineHeightMetric +
  .testChoiceRowNameLineHeightIsAppliedInBody — TitheChoiceRow leading
  correction, mutant: drop the `.frame(minHeight:)` line;
  OnboardingStatementBeatsPinTests.testPathCellInterCellGapIsNotDoubleNudged
  — TithePathCell.Metrics.gap 14->9, mutant: revert to 14;
  TithePrimitivesPinTests.{testTabBarStyleGeometryDiffersFromCommitFlow,
  .testTabBarStandardInactiveOpacityIsNotTheCommitFlowValue,
  .testTabBarStandardBackgroundOpacityAndToken,
  .testTabBarStandardLabelTrackingIsMeasuredNotThePreRedesignValue} +
  HomeScreensPinTests.{testHomeScreenNowRendersTheStandardTabBar,
  .testCommitFlowHomeScreensDoNotAdoptTheStandardStyle} — TitheTabBar
  `.standard` variant + wiring into `RedesignHomeScreen` (which called no
  `TitheTabBar` at all before this fix), mutant: swap `.standard` for
  `.commitFlow` in the call site;
  TithePrimitivesPinTests.testMicroLabelStrongDarkTonePinsThe070Rung —
  `TitheMicroLabel.Tone.strongDark` (0.70), mutant: repoint to
  `TitheOpacity.soft`). All 5 mutants run and reverted this session,
  each killing exactly its own named pin and nothing else. xcresulttool
  test-results summary: 1533 total (1529 passed, 4 skipped, 0 failed).
  Floor 1521 -> 1533.
2026-09-03 redesign Phase 5 (Home — 11 states): +27 net-new — 23 in
  TitheTests/RedesignHomeStateTests.swift (a table test over all 11
  `RedesignHomeState` cases plus the documented tie cases: a running
  session survives a gating obligation; shieldFailure outranks a carried
  obligation and a running session; unreadable never renders as empty;
  an exhaustiveness switch) and 4 in TitheTests/HomeScreensPinTests.swift
  (obDayTen's alert card never uses a red token — the dispatch's own named
  mutant; empty/unreadable never show the record card; the empty-state
  subtext is gated on `.empty` only, not nested inside the bottom-aligned
  state block; router-only-boundary source scan confirming this phase's
  4 new screen files never reference the shipped HomeStateResolver/
  HomeView). xcresulttool test-results summary: 1521 total (1517 passed,
  4 skipped, 0 failed). Floor 1494 -> 1521.
2026-09-03 redesign Phase 4 (Convergence — paywall, startingSchedule,
  celebration): +16 net-new, all in TitheTests/ConvergencePinTests.swift
  (router-resolution pins for the 3 new nodes; byte-verbatim copy pins per
  screen; the paywall footnote pin against the 07-DECISIONS.md §7 compliance
  ruling, distinct from the frame's own retired line; the plan-order pin;
  the celebration no-draft-drops-the-sub-line pin; the router-only-boundary
  source scan against the shipped StartingScheduleBuilder/HabitsService
  files, plus a paywall-specific scan confirming it never calls the real
  StoreKit purchase/entitlement surface). xcresulttool test-results summary:
  1494 total (1490 passed, 4 skipped, 0 failed). Floor 1478 -> 1494.
2026-09-02 redesign Phase 3 (the three branches — amountFuture, linkChoose,
  linkChecking, linkConsent, linkComplete, fitGoal, fitTarget, amountCause,
  charityPicker): +29 net-new, all in TitheTests/BranchesPinTests.swift
  (router-resolution pins for the 9 new nodes; byte-verbatim copy pins per
  screen; the consent pin diffing linkConsent's copy against
  CopyBank.WitnessConsent and pinning the known CTA-string divergence;
  named mutants for stepper bounds (RedesignAmountPolicy.clamped/
  fillFraction, incl. fitTarget's deliberate fillMin asymmetry), unit
  selection (TitheSingleChoiceList's replace-not-toggle semantics), and the
  charityPicker inert-CTA-until-picked rule; the router-only-boundary
  source scan against the shipped amount-policy/Plaid/StoreKit files).
  xcresulttool test-results summary: 1478 total (1474 passed, 4 skipped,
  0 failed). Floor 1449 -> 1478.
2026-09-02 redesign Phase 2 batch 3 fix round (signIn photo crop, per
  signin-crop-diagnosis.md): +1 net-new
  (testSignInPhotoCropMatchesTheDerivedPanFormula in
  OnboardingFinalScreensPinTests.swift — pins the four Metrics constants
  derived from the prototype's own image-slot pan-tool formula, replacing
  the prior ~41%-over-zoomed empirical values). One named mutant run and
  reverted this task: restored the old empirical `photoDisplayWidth: CGFloat
  = 1206 * 1.55`, confirmed the pin fails, reverted. xcresulttool
  test-results summary: 1449 total (1445 passed, 4 skipped, 0 failed). Floor
  1448 -> 1449.
2026-09-02 redesign Phase 2 batch 3 (Onboarding final screens — signIn,
  permissions, appSelection): +16 net-new, all in
  TitheTests/OnboardingFinalScreensPinTests.swift (router-resolution pins for
  the 3 new nodes; byte-verbatim copy pins per screen incl. the D8-overclaim
  pin on the Health footnote and the A8/D9 no-op-CTA pin; the permissions
  step-order pin; the RedesignShieldedApp order + default-selection pins; the
  router-only-boundary source scan for OnboardingState/FamilyControls/
  AuthorizationCenter/HKHealthStore/UNUserNotificationCenter). Three named
  mutants actually run and reverted this task: permissions step-order swap
  (notifications<->health), the D8 footnote pin, and the A8 no-op-CTA pin —
  all three killed their target test, none left mutated. xcresulttool
  test-results summary: 1448 total (1444 passed, 4 skipped, 0 failed). Floor
  1432 -> 1448.
2026-09-02 redesign Phase 2 batch 2 (Onboarding audit screens — auditIntro,
  auditPlatforms, auditRatings, auditCommitments, auditNoted): +18 net-new, all
  in TitheTests/AuditScreensPinTests.swift (router-resolution pins for the 5
  new nodes, byte-verbatim copy pins per screen, the RedesignAuditPlatform/
  AuditCommitmentOption order pins, the AuditEcho join/sub pure-function pins
  including the spec's own 4-item worked example, the "ratings single-pick
  structure" mutant pin, the router-only-boundary source scan). xcresulttool
  test-results summary: 1432 total (1428 passed, 4 skipped, 0 failed). Floor
  1414 -> 1432.
2026-09-02 redesign Phase 1 (Cold Start — splash, gateScreenTime): +11 net-new
  (4 DebugScreenRouterPinTests router-mapping pins for splash/gateScreenTime,
  7 GateScreenTimeScreenPinTests copy/structural pins). xcresulttool test-results
  summary: 1394 total (1390 passed, 4 skipped, 0 failed). Floor 1383 -> 1394.
2026-09-02 redesign Phase 1 fix round (gateScreenTime headline rung correction,
  gate-width-diagnosis.md): +1 net-new (testHeadlineUsesTheStatementRung, pins
  statementHeadline over the wrong headlineBold rung). xcresulttool test-results
  summary: 1395 total (1391 passed, 4 skipped, 0 failed). Floor 1394 -> 1395.
2026-09-02 redesign Phase 2 (Onboarding statement beats — manifesto, thesis,
  problem, tagline, howItWorks, fork, pathConcrete, theDeal): +18 net-new, all
  in TitheTests/OnboardingStatementBeatsPinTests.swift (router-resolution pins
  for the 8 new nodes, byte-verbatim copy pins per screen, the fork path ORDER
  pin, the theDeal fact-cell STRUCTURE pin, the router-only-boundary source
  scan). xcresulttool test-results summary: 1413 total (1409 passed, 4 skipped,
  0 failed). Floor 1395 -> 1413.
2026-09-02 redesign Phase 2 batch 1 fix round (batch1-residual-diagnosis.md —
  balanced-wrap break points on problem/manifesto beat 1, fork pathCell
  double-nudge): +1 net-new (testForkPathCellGroupTopMarginIsNotDoubleNudged,
  pins TithePathCell.Metrics.groupTopMargin against the reverted double-nudge).
  The wrap fixes retargeted 2 existing pins (testProblemCopyIsByteVerbatim,
  testManifestoBeatOneIsByteVerbatimAndBold) to the newline-carrying strings —
  no count change from those. xcresulttool test-results summary: 1414 total
  (1410 passed, 4 skipped, 0 failed). Floor 1413 -> 1414.
2026-09-07: worthy-habits non-visual port onto mainline (HabitsService, SchemaV5 inert, isolation sweep adapted from 6d97832, library copy from 0f78232) — xcresulttool total 1349 (1345 passed, 4 skipped, 0 failed)
2026-09-07: community-rules port onto mainline (9d262d5, 0b94355 — Firestore
  rules + SharedMoment model + CommunityFeedService + deleteAccount cascade,
  K.8/K.9). iOS +8 (TitheTests/SharedMomentTests.swift: encode/decode round
  trip, coding-keys pin, Mirror-based field-count guard, writable-field
  exclusion, undocumented-field tolerance, allowed-path-labels pin, two
  source-scan isolation pins on CommunityFeedService.share) — xcresulttool
  test-results summary 1357 total (1353 passed, 4 skipped, 0 failed). Floor
  1349 -> 1357.
  Backend +5 net-new in backend/functions/__tests__/deleteAccount.test.js
  (sharedMoments account-deletion cascade) — `npm test` in backend/functions:
  104 total, 104 passed, 0 failed. Floor 99 -> 104. Method mirrors lane
  commit 3a52239 (tabs-surfaces "chore(gate): bump MIN_IOS_TESTS 1328 ->
  1336, MIN_BACKEND_TESTS 99 -> 104 (Task 2)"): MIN_BACKEND_TESTS counts
  only the backend/functions jest total. The Firestore rules emulator
  suite (backend/firestore-rules-tests/sharedMoments.rules.test.js, 26/26
  passing under a local emulator via `npm run test:rules` in backend/) is
  verified separately and is NOT folded into MIN_BACKEND_TESTS, per that
  same lane commit's explicit note. Rules were NOT deployed — emulator
  only; no `firebase deploy` was run.
2026-09-10: fitness single-unit model conversion (founder ruling FD-23, option 1):
  739344a cherry-picked from the retired onboarding-redesign lane (Screen11
  two-step fitGoal/fitTarget, OnboardingStore.saveSingleUnitFitnessGoal,
  FitnessGoalMigration in ConsequenceRecord.swift, CopyBank.FitnessConfig).
  Conflicts resolved: the source lane's onboarding copy block not carried;
  pins moved from OnboardingRedesignCopyTests (absent here) into a new
  FitnessConfigCopyTests.swift; pbxproj registrations rebuilt. New pins:
  FitnessGoalMigrationTests, FitnessConfigCopyTests, FitnessConsequenceTests
  and OnboardingStoreTests additions. xcresulttool total 1443 (1439 passed,
  4 skipped, 0 failed). Floor 1420 -> 1443.
2026-09-10: fitness debt lifecycle conversion (founder rulings FD-22, R10, R11):
  M2's Day-10 session-service hunks plus the 2 / 7 / 14 amendment (alert day 7,
  ceiling day 14 closing as lapsed into history, latestBreakDate, larger-debt
  merge with the original clock), R10 delivery detection (HealthKit range read,
  settles on delivery), R11 window from the break instant. Cut and reviewed on
  proposal/fitness-debt-lifecycle (7ce89b4), applied by the founder. New pins:
  FitnessDebtThresholdTests (renamed from DayTen), FitnessDebtManagerTests,
  SessionServiceTests sweep/detector/order cases, HealthKitServiceTests range
  stub, HomeViewTests day 6/7, seam test. xcresulttool total 1420 (1416
  passed, 4 skipped, 0 failed). Floor 1377 -> 1420.
2026-09-07: Day-10 engine half (9e47053 minus money-path hunks -> proposal)
  + onboarding non-visual models (AuditResult, OnboardingState,
  StartingScheduleBuilder) -- xcresulttool total 1377 (1373 passed,
  4 skipped, 0 failed). Floor 1357 -> 1377.
2026-09-07 C4 MERGE (ui-ux-audit-polish -> redesign-2026-09): the two lanes'
  histories join above — the redesign block (registration/polish rounds, floors
  up to 1809) and the mainline port block (habits engine, community rules,
  Day-10 engine half, onboarding models; floors up to 1377, backend 99 -> 104).
  MIN_BACKEND_TESTS takes mainline's 104 (the redesign lane did not touch the
  backend suite). MIN_IOS_TESTS re-measured from the MERGED tree with
  `xcrun xcresulttool get test-results summary`: 1865 total (1861 passed,
  4 skipped, 0 failed). Floor 1809 -> 1865. The arithmetic is exact —
  1809 + (1377 - 1321) = 1865, i.e. the redesign floor plus the 56 tests the
  mainline ports added over their own 1321 base — so no test class was
  double-counted and none was lost to the merge.

## Entries — the block that stood below `MIN_BACKEND_TESTS`

2026-08-31 merge keychain-purge: lane's Keychain-deletion tests join the tree;
  merged run: 1317 total (1313 passed, 4 skipped, 0 failed). Floor 1313 -> 1317.
2026-08-31 audit-deltas (T1-T3: manifesto CTA, ledger tone neutralization,
  fitness exit label): +4 pins — testTheCTAMorphsOnlyOnTheFinalBeat and
  testChromeStringsArePinned were rewritten in place (no count change);
  NEW: testOutcomeToneColorsAreNeutralizedPerTheAug30Audit,
  testNoOutcomeToneEverResolvesToDestructive,
  testCreamLadderTonesNeverResolveToSuccess (LedgerViewTests), and
  testGoBackButtonReadsKeepReclaiming (FitnessExitDecisionCopyTests).
  xcresulttool test-results summary on the tree at cdf3f81: 1321 total
  (1317 passed, 4 skipped, 0 failed). Floor 1317 -> 1321.
2026-09-02 redesign Phase 0 Task 2 (02-TOKENS): +17 pins in NEW
  TitheTests/RedesignTokenPinTests.swift (grounds/inks hex, opacity ladder,
  type scale face/size/tracking, metrics, button motion — every token
  02-TOKENS.md §2-§5 adds or changes). xcodebuild test -scheme Tithe
  -destination id=44112A5F-97E5-4432-BC6A-9FA43FC75C1F, xcresulttool-
  confirmed: 1338 total (1334 passed, 4 skipped, 0 failed). Floor 1321 -> 1338.
2026-09-02 redesign Phase 0 Task 3 (03-PRIMITIVES): +26 pins in NEW
  TitheTests/TithePrimitivesPinTests.swift — geometry constants, style
  lookup tables, hold-state machine, and variant tables for the nine new
  primitives in Tithe/Components/Redesign/ (TithePillButton, TitheHoldButton,
  TitheHeroFigure, TitheMicroLabel, TitheFactCell, TitheGroundScreen,
  TitheStatementScreen, TitheDecisionScreen, TitheTermsSheet). Three named
  mutants verified to kill their pin then restored byte-identical: pill
  capsule -> roundedRect, hold duration 900ms -> 500ms, heroFigure tracking
  dropped to 0. xcodebuild test -scheme Tithe
  -destination id=8E84153F-6E7A-4EF9-B6D3-C152077D254A, xcresulttool
  test-results summary: 1364 total (1360 passed, 4 skipped, 0 failed).
  Floor 1338 -> 1364.
2026-09-02 redesign Phase 0 Task 4 (DEBUG screen router + fixtures): +11 pins
  in NEW TitheTests/DebugScreenRouterPinTests.swift — DebugScreenRouter.resolve()
  (homeIdle, a known non-homeIdle id, an unrecognized string), the 99-id
  ScreenNode universe count, [String].value(after:), every ScreenFixtures
  value, and two #if DEBUG fence source-scan pins (Tithe/Debug/*.swift +
  TitheApp.swift's call site). Named mutant (unmapped id -> nil instead of
  the honest placeholder) verified to kill testUnrecognizedStringResolves-
  ToNotYetRebuiltPlaceholder, restored byte-identical. xcodebuild test
  -scheme Tithe -destination id=8E84153F-6E7A-4EF9-B6D3-C152077D254A,
  xcresulttool test-results summary: 1375 total (1371 passed, 4 skipped,
  0 failed). Floor 1364 -> 1375.

## Entries appended after the split

2026-09-07 Part 1 whole-branch review fix dispatch (redesign-2026-09): +1 pin —
  `testTitheAppRouterBranchCarriesTheHabitsServiceSeam` in
  `TitheTests/DebugScreenRouterPinTests.swift`, the source-scan that holds the
  `#if DEBUG` DebugScreenRouter branch's `.environmentObject(habitsService)`
  (review MEDIUM-2; nothing consumes the object at runtime yet, so this pin is
  the only thing that would notice it being dropped). The dispatch's other four
  test-file edits added no method: HIGH-1 EXTENDED
  `test_sweepDetectsAPlantedOffender` in place rather than adding a case (two
  new planted lines, same method), HIGH-2 added a predicate and an assertion
  inside an existing method, and LOW-1 was a doc comment only.
  `xcrun xcresulttool get test-results summary` on the tree at 4215203,
  `-destination id=23488B64-3DF9-4381-A8D9-678B29E32A29`, DerivedData
  `tithe-redesign-polish`: 1866 total (1862 passed, 4 skipped, 0 failed).
  Floor 1865 -> 1866.

2026-09-08 Part 2 plan 1 Task 5 (redesign-2026-09): cold-start gate wiring, floor bump
  for the whole plan's pins (Tasks 1-5). +32 over the 1866 baseline: Task 1's flag-pin
  suite, Task 2's `RedesignPathMappingTests`/`RedesignOnboardingContainerPinTests`/
  `OnboardingSeedTests`, Task 3's `RedesignAuditMappingTests`/`RedesignAuditFlowModelTests`
  (source-scan pin deleted and replaced in fix round 1), Task 4's
  `RedesignPermissionsBridgeTests`, and this task's 3 new `OnboardingSeedTests` cases for
  `OnboardingSeed.isRevokedScreenTimeSeeded(arguments:)` (the DEBUG-only seed that lets
  `FocusAuthorizationService` leave Screen Time unauthorized under the existing
  `TITHE_SESSION_PHASE` boot-gate bypass, so cover 1's `GateScreenTimeScreen` can be
  captured through the real route). Two named mutants verified to kill their pin then
  restored shasum-verified: cover 1's `#else` deleted (RedesignFlagPinTests fails,
  "REDESIGN_ENABLED sites without #else: TitheApp.swift:630"), the revoked-seed parser
  loosened to a substring match (2 OnboardingSeedTests failures). `xcodebuild test -scheme
  Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData
  `tithe-redesign-p2a`, `xcresulttool get test-results summary`: 1898 total (1894 passed,
  4 skipped, 0 failed). Floor 1866 -> 1898.

2026-09-08 Part 2 plan 1 final-review fix wave (redesign-2026-09): 7 Important findings
  (F1-F7) plus four minors from the whole-branch final review. +9 over the 1898 baseline:
  `RedesignPermissionsBridgeTests` gains 2 (F1, `live(...)`'s new `includesHealth` no-op
  contract — one test per branch, false and true), `RedesignAuditFlowModelTests` gains 5
  (F3's empty-pick adoption and stray-verdict drop, 2 tests; F7's hydrate-from-store on
  `.intro`, 3 tests: hydrates, does-not-hydrate-when-not-restorable,
  does-not-hydrate-when-not-.intro), `ReleaseFixtureBoundaryPinTests` gains 2 (m3, the
  `ScreenFixtures.` sweep's walker parameterized and re-run against `OnboardingSeed.`, plus
  its own planted-offender proof). `RedesignOnboardingContainerPinTests`'s
  `test_unwiredCasesFallBackToTheShippedViews` was rewritten (F6) to derive its 12-case
  comparison from `Tithe/OnboardingContainerView.swift` itself rather than a hand list — no
  new test method, so no count change from that finding. Five named mutants verified to
  kill their test then restored shasum-verified: F6 (`Screen11_FitnessConfig()` ->
  `EmptyView()` in the redesign container, pin fails on the `.fitnessConfig` body diff), m3
  (an unfenced `OnboardingSeed.screen(named:)` planted in `SignInScreen.swift`, the new
  sweep test fails), F1 (the `includesHealth ? ... : {}` ternary in
  `RedesignPermissionsBridge.live` removed, `test_liveWithIncludesHealthFalseNever
  AuthorizesHealth` fails), F3 (`finish()`'s empty-pick/stray-verdict normalization
  removed, both new model tests fail), F7 (the hydration block removed from
  `RedesignAuditFlowModel.init`, the hydration test fails on all three fields). `xcodebuild
  test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData
  `tithe-redesign-p2a`, `xcresulttool get test-results summary`: 1907 total (1903 passed,
  4 skipped, 0 failed). Floor 1898 -> 1907.

2026-09-08 Part 2 plan 1a Task 4 (redesign-2026-09, lane `tithe-redesign-p2a`): floor bump
  for the appSelection two-state plan (Tasks 1-3). +6 over the 1907 baseline: Task 2's new
  `AppSelectionScreenPinTests` (+2, `test_footnoteIsTheSpecFormulaForTheSetState`,
  `test_approvedStringsOnlyAndNoShieldedAppList`) minus `OnboardingFinalScreensPinTests`'
  three deleted pins for the retired `RedesignShieldedApp` fixed list (-3,
  `testShieldedAppOrderIsPinned`, `testShieldedAppDefaultSelectionIsFirstFour`,
  `testAppSelectionFixtureMatchesDefaultSelection`), Task 3's new
  `RedesignAppSelectionFlowTests` (+6 across the initial implementation and fix round 1:
  `test_upgradeSetsIncludeEntireCategoryAndKeepsTokens`,
  `test_upgradeIsIdentityWhenAlreadyTrue`, `test_persistsUnderTheShippedKeyOnly`, two more
  from the initial 5, plus `test_setStateUsesTheShippedShieldPredicate` added in the fix
  round per ruling P4), and one new `OnboardingSeedTests` case
  (`test_appSelectionSetSeedParsesCounts`). Net (+2-3+6+1) = +6, matching the measured
  delta exactly. Named mutants verified per-task and restored shasum-verified (see
  `.superpowers/sdd/2026-09-08-redesign-appselection-two-state/task-2-report.md` and
  `task-3-report.md`'s Mutants sections and Fix round 1). `xcodebuild test -scheme Tithe
  -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData `tithe-redesign-p2a`,
  `xcresulttool get test-results summary`: 1913 total (1909 passed, 4 skipped, 0 failed).
  Floor 1907 -> 1913.

2026-09-08 Part 2 plan 1a final-review-wave fix (redesign-2026-09, lane `tithe-redesign-p2a`):
  floor bump for the appSelection final-fix wave (whole-branch final review's C1/C2/I1/I2/I4/
  minors, all folded into ruling P8). +2 over the 1913 baseline, both in
  `RedesignAppSelectionFlowTests.swift`: `test_simulatorEscapeHatchStaysInsideTheSimulatorFence`
  (I2, ruling P6 — a source pin that the shipped simulator-only escape hatch stays inside its
  `#if targetEnvironment(simulator)` fence) and
  `test_upgradeIsIdentityGuardIsPresentInSource` (I1 — a source pin added after this task's own
  named "always rebuild" mutant against `test_upgradeIsIdentityWhenAlreadyTrue` survived:
  `FamilyActivitySelection`'s structural `Equatable` cannot distinguish "returned the same
  instance" from "rebuilt an equal one" for the empty-token fixture a test can construct in
  this environment, so the guard is pinned by source instead). No other test file in this wave
  added or removed a case — `AppSelectionScreenPinTests` (I4, comment-stripping before the
  banned-token split) and `DebugScreenRouterPinTests` (the 99→100 MARK/test-name rename) both
  changed behavior/wording, not count. Net +2, matching the measured delta exactly. All named
  mutants (C1's head-metrics/footnote-clearance changes are not mutant-tested, being visual;
  I1's three original mutants plus the one discovered above; I2's fence mutant; I4's two
  mutants) run and restored shasum-verified — see
  `.superpowers/sdd/2026-09-08-redesign-appselection-two-state/final-fix-wave-report.md`.
  `xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`,
  DerivedData `tithe-redesign-p2a`, `xcresulttool get test-results summary`: 1915 total (1911
  passed, 4 skipped, 0 failed). Floor 1913 -> 1915.

2026-09-09 Part 2 plan 1b Task 4 (redesign-2026-09, lane `tithe-redesign-p2a`): floor bump
  for the permissions-node completion plan (Tasks 1-3, `fc49cf8..df4ac76`). +11 over the 1915
  baseline: `PermissionsScreenPinTests` +3
  (`test_sequenceSkipsHealthOffTheFitnessPath`, `test_screenIsPureAndHasNoLiteralChecklist`,
  `test_headlineKeepsFixedSizeAfterItsLineBox`), `OnboardingSeedTests` +1
  (`test_permissionsSeedParses`), the new `RedesignPermissionsFlowModelTests` file +8, and
  `RedesignPermissionsBridgeTests` net -1 (`test_eachStepCallsExactlyItsService` and
  `test_doneRequestsNothing` collapsed into one case,
  `test_eachStepReturnsItsServicesOutcomeAndDoneRequestsNothing`). Net (+3+1+8-1) = +11,
  matching the measured delta exactly. This task's own commit (`a8889ab`, ruling Q10) widened
  two design-lint allow-lists in `RedesignDesignLinterTests.swift` to admit two new
  `PermissionsScreen` device-mock sites but added no test method and changed no case count;
  see `.superpowers/sdd/2026-09-09-redesign-permissions-node-completion/task-4-attempt1-diagnosis.md`
  for why the first foreground run of this suite (2 failures against those same two pins, before
  Q10) is the first time this program's full suite ever exercised the mock content Task 2
  added, Tasks 2 and 3 having run only scoped `-only-testing:` suites. `xcodebuild test
  -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData
  `tithe-redesign-p2a`, `xcresulttool get test-results summary`: 1926 total (1922 passed,
  4 skipped, 0 failed). Floor 1915 -> 1926.

2026-09-09 Part 2 plan 1b final-review fix wave (redesign-2026-09, lane `tithe-redesign-p2a`):
  floor bump for the final whole-branch review's fix wave (I-2, I-3, M-6, M-9, M-11). +5 over
  the 1926 baseline: the model gained a stale-outcome guard (final review I-2) and a
  `hasCompleted` completion latch (M-6), pinned by `RedesignPermissionsFlowModelTests`
  +3 (`test_staleOutcomeAfterSkipDoesNotMoveTheSequence`,
  `test_staleDenialAfterBackDoesNotPinTheLineOnTheEarlierStep`, `test_doneCompletesExactlyOnce`);
  the bridge's three `isAuthorized -> PermissionOutcome` mappings became pure static functions
  pinned by `RedesignPermissionsBridgeTests` +1 (`test_liveMappingsUseTheSettledDeniedLines`,
  final review I-3); the seeded denied line now follows the seeded step (final review M-9),
  pinned by `OnboardingSeedTests` +1 (`test_seededDeniedLineFollowsTheStep`). Net (+3+1+1) = +5,
  matching the measured delta exactly. `xcodebuild test -scheme Tithe -destination
  id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData `tithe-redesign-p2a`, `xcresulttool get
  test-results summary`: 1931 total (1927 passed, 4 skipped, 0 failed). Floor 1926 -> 1931.

2026-09-10 Part 2 plan 2 Task 1 (redesign-2026-09, lane `tithe-redesign-p2a`): C4 merge of
  `ui-ux-audit-polish` (FD-22 fitness debt lifecycle, FD-23 single-unit fitness model) into
  the redesign lane. Both conflicts were in this file's own split-out sibling
  (`scripts/ship-check.sh`) and here — this file's two divergent history blocks (the lane's
  registration/polish/appSelection/permissions rounds and mainline's own worthy-habits/
  community-rules/FD-22/FD-23 entries, sharing the 2026-08-30 core-loop-merge and
  2026-09-07 Day-10-engine-half entries as common ancestors) are both kept, in the order
  git's own conflict regions already placed them: mainline's 2026-09-10 FD-23/FD-22 entries
  sit above the lane's newest (this 1931 entry). No entry was dropped or reworded.
  `scripts/ship-check.sh` took the lane's floor-line and line-count-prose hunks verbatim (per
  plan); the merge commit is `db476ac`. Money-path hard-gate files (`SessionService.swift`,
  `ConsequenceRecord.swift`, `FitnessExitDecisionView.swift`, `HealthKitService.swift`,
  `FitnessDebt.swift`, `OnboardingStore.swift`, `Screen11_FitnessConfig.swift`,
  `FitnessConsequenceService.swift`, `ConsequenceService.swift`,
  `ConsequenceConfirmationView.swift`) each had zero lane-side changes since the merge-base
  (`6e591ff`), so every one resolved to mainline's version with no conflict, as required.
  `Tithe.xcodeproj/project.pbxproj` auto-merged; verified by set comparison of every
  `... in Sources` registration across lane, mainline and merged trees: 430 (lane) + 4 new
  mainline files (`FitnessConfigCopyTests`, `FitnessDebtManagerTests`,
  `FitnessDebtThresholdTests`, `FitnessGoalMigrationTests`) - 1 removed
  (`FitnessDebtDayTenTests.swift`, renamed by mainline into `FitnessDebtThresholdTests`) =
  433, exactly matching the merged file; nothing from either parent is missing and nothing
  orphaned appears. Full suite on the merged tree, foreground,
  `xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`,
  DerivedData `tithe-redesign-p2a`, `xcresulttool get test-results summary`: 1997 total
  (1993 passed, 4 skipped, 0 failed), 0 compile breaks. Arithmetic: 1931 (lane floor) + 66
  (mainline's net-new tests since the shared 1377 Day-10-engine-half baseline: FD-22 debt
  lifecycle +43 to 1420, FD-23 single-unit model +23 to 1443) = 1997, matching the
  measured total exactly. Floor 1931 -> 1997.

2026-09-10 Part 2 plan 2 Tasks 2 through 5, closeout at Task 7 (redesign-2026-09, lane
  `tithe-redesign-p2a`): floor bump for the nine-node Branches wiring (amount both paths,
  fitness goal and target, charity picker, the four link nodes over a seeded bridge). Net
  +71 over the 1997 baseline set at Task 1: Task 2 (amount) +11
  (`RedesignAmountFlowTests` +9, `OnboardingSeedTests` +2; fix round 1 narrowed two
  pre-existing pins, `NodePairIdentityPinTests` and `BranchesPinTests`, without changing
  their case counts, ruling S4); Task 3 (fitness) +19 (`RedesignFitnessMappingTests` +5,
  `RedesignFitnessFlowModelTests` +8, `OnboardingSeedTests` +6); Task 4 (charity) +11
  (`RedesignCharityFlowTests` +8, `OnboardingSeedTests` +3); Task 5 (link flow, seeded)
  +21 (`RedesignLinkFlowModelTests`, `LinkAccountsSeededBridgeTests`, `OnboardingSeedTests`
  +5, `ReleaseFixtureBoundaryPinTests` +1); Task 5 fix round 1 (ruling S7, the requesting
  state shows on the screens, not only in the model) +9 (`RedesignLinkFlowPinTests`, new
  file). Task 6 (the live link bridge) lives entirely on the throwaway branch
  `proposal/link-accounts-live-bridge` and adds no test to this lane; its own full suite
  there read 2081, then 2084 after its fix round, neither of which this floor counts.
  Arithmetic: 1997 + 11 + 19 + 11 + 21 + 9 = 2068, matching the measured total exactly.
  `xcodebuild test -scheme Tithe -destination id=A4A9C095-2498-4583-8DB7-53A7713106F0`,
  DerivedData `tithe-redesign-p2a`, result bundle
  `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/task7/fullsuite-task7-1789087895.xcresult`,
  `xcresulttool get test-results summary`: 2068 total (2064 passed, 4 skipped, 0 failed).
  Floor 1997 -> 2068.

2026-09-10 Part 2 plan 2 final review fix wave (ruling S9, redesign-2026-09, lane
  `tithe-redesign-p2a`): I1 (`RedesignLinkFlowModel.complete()` guarded like
  `linkSource()`/`linkDestination()`) +2 (`RedesignLinkFlowModelTests
  .test_completeIgnoredWhileRequesting`, `.test_staleCompleteAfterBackDoesNotAdvance`); I2
  (`RedesignCharityFlow.charity(for:in:)` extracted, both `resolve` branches call it) net +2
  in `RedesignCharityFlowTests` (the old tautological
  `test_pickResolvesTheTappedRowToItsCharity` removed, three pins on the extracted function
  added: a hit, a miss, the spec-placeholder branch); I3 (the plan's missing currency-glyph
  pin) +1 (`BranchesPinTests.testFitnessScreensAndFlowNeverRenderACurrencyGlyph`); M2
  (`loadBenchmark` injected into `RedesignFitnessFlowModel`, the internal
  `OnboardingStore()` construction dropped) +1
  (`RedesignFitnessFlowModelTests.test_continueFromGoalFallsBackToPolicyFloorWhenNoBenchmarkIsSaved`,
  alongside the existing preference test rewritten in place, not counted twice); M4 (the
  vacuous chrome test deleted) -1 (`RedesignLinkFlowPinTests
  .testChromeStatesForIdleRequestingAndVerifying` removed). M3, M5, M1, M6, M7, M9 touch no
  test count. Arithmetic: 2068 + 2 + 2 + 1 + 1 - 1 = 2073, matching the measured total
  exactly. `xcodebuild test -scheme Tithe -destination
  id=A4A9C095-2498-4583-8DB7-53A7713106F0`, DerivedData `tithe-redesign-p2a`, result bundle
  `/private/tmp/claude-501/-Users-irelandmcgill/c117d5eb-b4a9-41c3-b9b9-5a7a97e184a0/scratchpad/fullsuite-final-fix-1789092623.xcresult`,
  `xcresulttool get test-results summary`: 2073 total (2069 passed, 4 skipped, 0 failed).
  Floor 2068 -> 2073.

## 2026-09-12 — Part 2 plan 3 (Convergence), pins: 2073 -> 2122

Lane `redesign-2026-09` at `b832e68` (Tasks 1, 3, 4 landed; Task 2 is a staged proposal with
no lane test change). Net-new tests, all in `TitheTests/`: `RedesignPaywallFlowModelTests` +15,
`PaywallSeededBridgeTests` +4, `OnboardingSeedTests` +5 (paywall seed) +4 (schedule and
celebration seeds), `RedesignScheduleRowMappingTests` +8, `RedesignStartingScheduleFlowModelTests`
+10, `RedesignCelebrationMappingTests` +3. Arithmetic: 2073 + 15 + 4 + 5 + 4 + 8 + 10 + 3 = 2122,
matching the measured total exactly. `xcodebuild test -scheme Tithe -destination
id=21BBED78-8619-4DEC-863D-BC0822AC0764` (simulator `tithe-p3-sim`, iPhone 16 Pro, iOS 26.5, the
new machine's first lane simulator), DerivedData `tithe-redesign-p3`, result bundle
`scratchpad/plan3/fullsuite-*.xcresult` (session scratch), `xcresulttool get test-results
summary`: 2122 total (2118 passed, 4 skipped, 0 failed). Floor 2073 -> 2122.

## 2026-09-12 — Part 2 plan 3 review fixes, pins: 2122 -> 2124

Lane `redesign-2026-09` at `1053055`. Net-new tests in `RedesignStartingScheduleFlowModelTests`:
`test_acceptOnAnEmptyDraftIsTheEmptyExit` (review M4) and `test_shippedContainerNeverSetsOnDraft`
(review I1), +2. Arithmetic: 2122 + 2 = 2124, matching the measured total exactly. Same
simulator and DerivedData as the previous line; result bundle `scratchpad/plan3/fullsuite2-*.xcresult`
(session scratch), `xcresulttool get test-results summary`: 2124 total (2120 passed, 4 skipped,
0 failed). Floor 2122 -> 2124.

## 2026-09-12 — Part 2 plan 4 (Home), pins: 2124 -> 2151

Lane `redesign-2026-09` after the plan 4 flag-site fix. Net-new tests, all in `TitheTests/`:
`RedesignHomeMappingTests` +18, `HomeSeedTests` +6, `RedesignHomeFlowPinTests` +3. Arithmetic:
2124 + 18 + 6 + 3 = 2151, matching the measured total exactly. `xcodebuild test -scheme Tithe
-destination id=21BBED78-8619-4DEC-863D-BC0822AC0764` (`tithe-p3-sim`), DerivedData
`tithe-redesign-p3`, result bundle `scratchpad/plan4/fullsuite2-*.xcresult` (session scratch),
`xcresulttool get test-results summary`: 2151 total (2147 passed, 4 skipped, 0 failed). Floor
2124 -> 2151.

## 2026-09-13 — Part 2 plan 5 (Session loop), pins: 2151 -> 2181

Lane `redesign-2026-09` after the plan 5 flag-site count fix (`af13204`). Net-new tests, all in
`TitheTests/`: `RedesignSessionLoopMappingTests` +19, `RedesignSessionLoopFlowPinTests` +11.
Arithmetic: 2151 + 19 + 11 = 2181, matching the measured total exactly. `xcodebuild test -scheme
Tithe -destination id=21BBED78-8619-4DEC-863D-BC0822AC0764` (`tithe-p3-sim`, erased first after a
hung runner), DerivedData `tithe-redesign-p3`, result bundle `scratchpad/plan5/fullsuite3-*.xcresult`
(session scratch), `xcresulttool get test-results summary`: 2181 total (2177 passed, 4 skipped,
0 failed). Floor 2151 -> 2181.

## 2026-09-13 — Fix plan 17/19 (must-fix 17 and 19), pins: 2181 -> 2185

Lane `redesign-2026-09` after the fix plan `2026-09-13-redesign-fixes-17-19` (Home refresh on
consequence confirmation, `3824374`; the reclaimed record module disappears with no record,
`d6118cb`). Net-new tests, all in `TitheTests/`: `RedesignSessionLoopFlowPinTests` +2,
`RedesignHomeMappingTests` +2. Arithmetic: 2181 + 2 + 2 = 2185, matching the measured total
exactly. `xcodebuild test -scheme Tithe -destination id=21BBED78-8619-4DEC-863D-BC0822AC0764`
(`tithe-p3-sim`, erased first), DerivedData `tithe-redesign-p3`, result bundle
`scratchpad/fix1719/fullsuite.xcresult` (session scratch), `xcresulttool get test-results
summary`: 2185 total (2181 passed, 4 skipped, 0 failed). Floor 2181 -> 2185.

## 2026-09-13 — Part 2 plan 6 (Obligation), pins: 2185 -> 2205

Lane `redesign-2026-09` after plan 6 Tasks 0-2 (`902ccff`..`02f92dd`) and Task 3's copy-pin
re-citation (`227ccbc`). Net-new tests, both new files in `TitheTests/`:
`RedesignObligationFlowPinTests` +9, `RedesignObligationMappingTests` +11.
`RedesignHomeFlowPinTests` and `HomeCopyPinTests` were modified (a count literal, a pin's
`file:` citation) but neither gained or lost a test function (3 -> 3, 4 -> 4, confirmed by
`git show <rev>:<path> | grep -c "func test"` at both `2885c95` and `227ccbc`). Arithmetic:
2185 + 9 + 11 = 2205, matching the measured total exactly. First full-suite run (before
`227ccbc` existed) measured 2205 total with 1 failure
(`HomeCopyPinTests.testEveryHomeStateCarriesItsPrototypeCopyByteVerbatim`, the `obDayTen`
"carried 10 days" row still citing `HomeScreen.swift` after plan 6 Task 1 moved that literal
into `ScreenFixtures.swift`, `ded202c`) — `227ccbc` re-cited the row to `file: fixtures` and
re-erased/reran; `xcodebuild test -project Tithe.xcodeproj -scheme Tithe -destination
'id=21BBED78-8619-4DEC-863D-BC0822AC0764'` (`tithe-p3-sim`, erased first), DerivedData
`tithe-redesign-p3`, result bundle `scratchpad/plan6/fullsuite.xcresult` (session scratch),
`xcresulttool get test-results summary`: 2205 total (2201 passed, 4 skipped, 0 failed). Floor
2185 -> 2205.

## 2026-09-13 — plan 6 Obligation, final fix wave (`13eace9`): 2205 -> 2207

The whole-branch review's fix wave added two pins (`RedesignObligationFlowPinTests.
test_theFulfillWorkingStateCarriesTheShippedVoiceOverLabel`,
`test_theLedgerFlowReadsItsStoreOnceInInitNotOnAppear`): 2205 + 2 = 2207. Measured by the ship
check on `13eace9` with the script's defaults (`iPhone 17`, erased first): `/tmp/tithe-61888-ios-tests.log`
"Executed 2207 tests, with 4 tests skipped and 0 failures". Floor 2205 -> 2207.

## 2026-09-14 — Part 2 plan 7 Other tabs: 2207 -> 2251

Plan 7 added 44 tests across three new files and one appended class: `MoneyPathDigestPinTests` 1
(new, must-fix 23's tripwire); `RedesignObligationFlowPinTests` 11 -> 13 (Task 0's shared push
chrome and the tab surface's in-shell shape); `RedesignTabsMappingTests` 28 (new — Task 1's 27 plus
ruling R-e's month test); `RedesignTabsFlowPinTests` 13 (new). 2207 + 1 + 2 + 28 + 13 = 2251.
`RedesignHomeFlowPinTests` was modified (a count literal) but stayed at 3 test functions, confirmed
against `46204a7` and the final tree. Measured on the lane: `xcodebuild test` against
`id=21BBED78-8619-4DEC-863D-BC0822AC0764` (`tithe-p3-sim`, erased first), DerivedData
`tithe-redesign-p3`, result bundle
`.superpowers/sdd/2026-09-13-redesign-other-tabs/task-3-logs/full-suite.xcresult` (session
workspace, gitignored), `xcresulttool get test-results summary`: 2251 total (2247 passed, 4 skipped,
0 failed). Re-measured by the ship check itself with the script's defaults (`iPhone 17`, erased
first): "Executed 2251 tests, with 4 tests skipped and 0 failures". Floor 2207 -> 2251.


## 2026-09-14 — Part 2 plan 7 final-review fix wave: 2251 -> 2254

`id=21BBED78-8619-4DEC-863D-BC0822AC0764` (`tithe-p3-sim`, erased first), DerivedData
`tithe-redesign-p3`, `COMPILATION_CACHE_ENABLE_CACHING=NO`, result bundle
`.superpowers/sdd/2026-09-13-redesign-other-tabs/fix-wave-logs/full-suite.xcresult` (session
workspace, gitignored), `xcresulttool get test-results summary`: **2254 total (2250 passed, 4
skipped, 0 failed)**, `"result": "Passed"`, iPhone 16 Pro / iOS 26.5.

Arithmetic: 2251 (plan 7's floor) + 2 (`RedesignTabsFlowPinTests` 13 -> 15:
`test_schedulePermissionIsStateRefreshedOnAppearAndOnForeground`, `test_theSeedHookIsCompiledOnlyInDebug`)
+ 1 (`RedesignCorpusAccessibilityTests` 12 -> 13:
`testTheTabScreensNavigationTriggersAnnounceAsButtons`) = **2254**, matching the measured total
exactly. No test was deleted or renamed; `OtherTabsPinTests`, `RedesignTabsMappingTests` and
`RedesignCorpusAccessibilityTests` gained assertions inside existing functions without changing
their counts (17 / 28 / 13).

Carried in the same commit as the code (the fix wave is one commit by the controller's
instruction), not in a separate `chore(gate):` commit as the header above prefers — recorded here
so the exception is visible.

---

## 2026-09-15 — `MIN_IOS_TESTS` 2254 → 2323 (Part 2 plan 8, Worthy Habits)

Measured with `xcrun xcresulttool get test-results summary` on the erased lane sim
`tithe-p3-sim` (21BBED78-8619-4DEC-863D-BC0822AC0764, iPhone 16 Pro, iOS 26.5 / 23F77),
derived data `tithe-redesign-p3`, `COMPILATION_CACHE_ENABLE_CACHING=NO`:

```
"result" : "Passed",  "totalTestCount" : 2323,
"passedTests" : 2319, "failedTests" : 0, "skippedTests" : 4, "expectedFailures" : 0
```

Bundle: `.superpowers/sdd/2026-09-14-redesign-worthy-habits/task-3-logs/full-suite-2.xcresult`.

**The arithmetic.** Test-function counts on the lane
(`git grep -h "func test" <commit> -- TitheTests | grep -c "func test"`):

| point | commit(s) | count | added |
|---|---|---|---|
| plan 8 review base | `a8bac59` | 2260 | — |
| after Task 0 (content structs, mapping, the P-18 tenure hero, FD-54(c), FD-57/61/62) | `078dab0` + `65a4df1` | 2284 | **+24** |
| after Task 1 (the flow: quiz, engine, writes, library, custom, cue, rest day, FD-63/64/79) | `7274185` + `1fadf44` | 2322 | **+38** |
| after Task 2 (the seeds and the scroll fix round) | `57b41c0` + `fd2b3d8` | 2329 | **+7** |

**2254 + 24 + 38 + 7 = 2323**, matching the measured total exactly. No test was deleted or
renamed. The static function count (2329) runs six ahead of the executed total (2323) for the
usual reason — helper `func test…` occurrences the runner does not schedule — so the MEASURED
number is what the floor takes, per the header's rule.

**One test was re-cited, not added, in this bump's lane** (`5f7ba9c`, plan 8 Task 3):
`WorthyHabitsSessionEndPinTests.testTheHoldListCarriesNoTenureColumn`'s second assertion had
anchored on a source literal that Task 0 refactored away at `078dab0`, so the pin was red for
three tasks while its subject was unchanged. It is re-anchored to the habits row's live form.
Count unaffected; recorded here because a floor bump that rides alongside a red-to-green test
should say why it went green. Committed alone, before this bump.

Carried in the plan 8 documentation commit rather than a standalone `chore(gate):` commit —
recorded here so the exception is visible, same as 2026-09-14's entry.

---

## 2026-09-15 — iOS floor 2323 → 2331 (plan 8 Worthy Habits, final-review fix wave)

Branch `redesign-2026-09`. The single fix wave after the whole-plan review of plan 8: the custom
field shows the capped value (Important 1), proposal cues are keyed by the habit rather than the
row (Minor 1), and two writes rules gain the pins they never had (Minor 5). Eight tests added,
none deleted, none renamed.

| where | tests | what they hold |
|---|---|---|
| `RedesignHabitsFlowPinTests` | **+4** | the setter stores raw and `content` caps (z1); 70 typed → 60 presented, "0 left"; the cue map is keyed by the habit (z2); `save(_:)` rolls back then rethrows, and exactly one `context.save()` exists (z3) |
| `RedesignHabitsMappingTests` | **+1** | `cueWrites` pairs each cue with its own habit and drops the unmatched (z4) |
| `RedesignHabitsWritesTests` | **+3** | a cue survives a swap of another row; a cue follows its habit when a row leaves the proposal; an unmark clears every one of today's completions and nothing older (z5) |

**2323 + 4 + 1 + 3 = 2331**, matching the measured total exactly
(`xcrun xcresulttool get test-results summary`: totalTestCount 2331, passedTests 2327,
failedTests 0, skippedTests 4, result Passed; bundle
`.superpowers/sdd/2026-09-14-redesign-worthy-habits/fix-wave-logs/full-suite.xcresult`, run on an
erased `21BBED78-8619-4DEC-863D-BC0822AC0764`).

Five named mutants (z1–z5) were applied, killed against the single pin each was written for, and
reverted by inverse edit with the revert proved byte-identical by `sha256`. Ledger:
`.superpowers/sdd/2026-09-14-redesign-worthy-habits/fix-wave-logs/mutants.log`.

Carried in the fix-wave commit rather than a standalone `chore(gate):` commit — the wave is one
commit by instruction; recorded here so the exception is visible, same as the two entries above.

---

## 2026-09-15 — iOS floor 2331 → 2393 (fix plan A, "acknowledgement and truth")

Branch `redesign-2026-09`. Fix plan A's five code tasks (`.planning/plans/2026-09-15-redesign-fix-plan-a.md`,
Gap Audit rows A1–A15 from ecosystem pass 1), ten commits, `14ce45d` through `eb3cd08`. No test
was deleted; two were renamed, each with its replacement added in the same commit.

| task | commit(s) | tests | what they hold |
|---|---|---|---|
| 1 — the permission hatch and the primitives' haptics | `14ce45d` +12, `7b37f9e` +2 −1 | **+13** | the shipped escape predicate mirrored on every step and every failure bucket; skip advances only on a RECORDED denial; the pill's `.action` default and the three opt-out sites, pinned as an invariant by call graph |
| 2 — Home tells the truth and acknowledges | `ceaaa5f` +18, `6c631fc` +4, `b7f23f7` 0, `551c3a2` 0 | **+22** | the notice's mapping, its six surfaces, its CALL (not its declaration) and both screen→layout hops; the carried card's composition off the shipped strings; the upcoming title off the shipped formatter; the Day-7 card's Release branch; the refusal observer; the ledger's scroll and empty branch; the seeds |
| 3 — the session loop's end | `c79da52` +8, `0a33479` +1 | **+9** | the fallback cover's guard before the sleep and the flag arm's `autoDismisses: false`; the acknowledgment cue per terminal arm (four arms, each able to die alone) and on the redesign node; the thirds grid's opt-in; `showsSecondary` at both ends of the hop |
| 4 — the OS shield | `7c9d2c0` +12 | **+12** | `ShieldCopy.subtitle`'s three guards and `progressLine`'s absent-key rule (5 pure tests); the provider's live-session flag, its optional reads and the key constant (7 source pins) |
| 4b — Worthy Habits residuals, FD-81 | `cc3853c` +7 −1, `eb3cd08` 0 | **+6** | the cap as one rule named by symbol on both sides of the seam; the rest-day re-read on `.active`; the cue arm's scroll; a chosen proposal cue before "Keep these"; the tenure hero's breathing room at BOTH call sites |

**2331 + 13 + 22 + 9 + 12 + 6 = 2393**, matching the measured total exactly
(`xcrun xcresulttool get test-results summary`: totalTestCount **2393**, passedTests 2389,
failedTests 0, skippedTests 4, result Passed; bundle
`.superpowers/sdd/2026-09-15-redesign-fix-plan-a/task-5-logs/full.xcresult`, run on an erased
`21BBED78-8619-4DEC-863D-BC0822AC0764`). Ship check PASS on an erased `iPhone 17` with the
script's defaults: iOS "Executed 2393 tests, with 4 tests skipped and 0 failures", backend 104 of
104, Release build clean, amount-clamp guard clean.

**One definition note, because a ruling named the other number.** The plan's Task 5 ruling (R-5-1)
said the floor moves to the full-suite *passed* count, 2389. This file's own convention and the
script's comparator are the **executed / totalTestCount** number — xctest counts XCTSkips in the
"Executed N tests" line the gate reads (`scripts/ship-check.sh:95`), and the 2026-09-15 entry
above set 2331 from `totalTestCount` while its passed count was 2327. Taking 2389 would have left
four tests deletable without the gate noticing. The floor is the measured total, 2393.

Mutants across the plan, each applied by an exact substitution and reverted by its inverse, each
killed by its NAMED pin's assertion with zero build failures: Task 1 six then seven, Task 2
thirteen then thirteen (eleven proven, two re-proven after two tooling results) then four (three
killed, one half-killed and split) then seven, Task 3 thirteen then fourteen, Task 4 eleven, Task
4b six then eight. Per-round table and the three harness defects they exposed:
`.planning/redesign/part2-fixplanA-report.md` §5 and §8.

Carried in fix plan A's documentation commit rather than a standalone `chore(gate):` commit — the
same exception the three entries above record; noted here so it stays visible.

## 2026-09-16 — fix plan A closed (whole-plan fix wave `3c37453`), floor 2393 → 2394

The fix wave added one test (`test_theSixNoticeCaptionsReportTheirOwnAppearance`; the render-latch
pin replaced an existing one): full suite on the erased lane sim **Executed 2394 tests, 4 skipped,
0 failures** (xcresult 2390 passed). The floor follows the measured total, 2394. Ship check PASS at
`5b2f262` stands: the wave changed no build setting, and the close-out commit is docs plus this
line. Carried in the close-out docs commit under the standing exception, noted here so it stays
visible.

---

## 2026-09-16 — iOS floor 2394 → 2401 (copy-test cuts, `.planning/plans/2026-09-16-copy-test-cuts.md`)

Branch `redesign-2026-09`. The three cut tasks, fix round 1, and Task 5's one-line tripwire repair
(R-C21). No test was deleted in any of them; Task 3's amendment removed two DUPLICATE survivor
assertions inside an existing test, not a test.

| task | commit | tests | what they hold |
|---|---|---|---|
| 1 — the habits cuts | `b5b5439` | **+0** | 11 pins re-cited in place (a cut string's pin is re-pointed at the constant's ABSENCE from the comment-stripped screen file); no test added, none deleted |
| 2 — Clarity / Schedule / Community / Settings | `7766dbc` | **+1** | the four `Copy.<control> == [Copy.active…]` identities, so a surviving segment label cannot drift to "whatever is left in the array" |
| 3 — Home and obligation cuts, D-1 | `f4dff71` | **+3** | `reclaimedSubLine(endedAt:)`'s three locales-and-nil rule; the `completeTransferNote` reuse pinned by SOURCE and by the absence of the literal; the Home count pin's own floor rewritten 46 → 44 with its message |
| fix round 1 — R-C15 / R-C16 / R-C17 | `0be6073` | **+3** | the reused clause pinned by VALUE through an internal accessor (R-C15); the two `homeReclaimed` accessibility-tree pins that settled R-C16 |
| 5 — close-out | this commit | **+0** | R-C21 only: `RedesignCorpusAccessibilityTests.swift:457-463` now asserts over `elements()` instead of a `compactMap(\.accessibilityLabel)` that silently dropped nil labels. Same test, an assertion that can now fail for the case its message names |

**2394 + 0 + 1 + 3 + 3 + 0 = 2401**, matching the measured total exactly
(`xcrun xcresulttool get test-results summary`: totalTestCount **2401**, passedTests 2397,
failedTests 0, skippedTests 4, result Passed; bundle
`.superpowers/sdd/2026-09-16-copy-test-cuts/task-5-logs/full.xcresult`, run on an erased
`21BBED78-8619-4DEC-863D-BC0822AC0764`). The floor is the measured **executed / totalTestCount**
number, not the 2397 passed — the convention the 2026-09-15 entry above states and the reason it
gives: `xctest` counts the four XCTSkips in the "Executed N tests" line the gate reads
(`scripts/ship-check.sh:95`), so taking the passed count would leave four tests deletable without
the gate noticing.

Task 5's one mutant, `t5-a11y-nameless-element` (`.accessibilityElement()` added to the reclaimed
screen's sub-line `Text`, `HomeCommitFlowScreens.swift:243`), was killed by the corrected pin's own
assertion at `RedesignCorpusAccessibilityTests.swift:463` and reverted by inverse edit, the revert
proved byte-identical by `sha256`
(`d3fbd41a2abe0843936ad76a49de16dd729185c2350dfd5600ff79c3b7c540b4` before and after). The mutant's
element prints in the tree as `label="<nil>" frame=(26,561,0,23)` — the exact shape
`compactMap(\.accessibilityLabel)` discarded, so the pre-fix assertion would have stayed green on
it. Log: `.superpowers/sdd/2026-09-16-copy-test-cuts/task-5-logs/mutant-t5-a11y-nameless-element.log`.

Carried in the plan's close-out docs commit rather than a standalone `chore(gate):` commit — the
standing exception this file's own header records; noted here so it stays visible.

---

## 2026-09-16 — iOS floor 2401 -> 2402 (the Health disclosure correction, `.planning/plans/2026-09-16-health-disclosure-correction.md`)

Branch `redesign-2026-09`. One commit, `59ee686`. No test was deleted; one was RENAMED and one
ADDED.

| change | tests | what it holds |
|---|---|---|
| `testPermissionsHealthFootnoteReproducesTheKnownD8Overclaim` -> `testPermissionsHealthFootnoteStatesWhatTheAppActuallyReads` | **+0** | a rename, not an addition: the same byte-verbatim pin, now holding the CORRECTED sentence instead of reproducing the D8 overclaim |
| `testHealthFootnoteNamesEveryTypeTheServiceRequests` (new) | **+1** | the derived pin: it parses `HealthKitService.readTypes`' own declaration and asserts `PermissionsScreen.Copy.step3Footnote` names every type it finds, so a fifth type added to the service turns the copy red instead of silently false |

**2401 + 0 + 1 = 2402**, matching the measured total exactly
(`xcrun xcresulttool get test-results summary`: totalTestCount **2402**, passedTests 2398,
failedTests 0, skippedTests 4, result Passed; bundle
`.superpowers/sdd/2026-09-16-health-disclosure/logs/full-final.xcresult`, run on the lane sim
`21BBED78-8619-4DEC-863D-BC0822AC0764`). The floor is the measured **executed / totalTestCount**
number, not the 2398 passed — the convention the 2026-09-15 entry states, because `xctest` counts
the four XCTSkips in the "Executed N tests" line the gate reads (`scripts/ship-check.sh:95`).

The correction's two mutants — `m1-old-overclaim-restored` (the old sentence put back) and
`m2-calories-dropped` ("calories, " removed from the new one) — were each killed by their own pin's
assertion, on the final tree, with zero build failures; both reverts proved byte-identical by
`sha256` (`f68adef2b1c43ec80a151d519777e497d0158bb20eeb98a8f1f3c6277bf0940e` before and after).
Logs: `.superpowers/sdd/2026-09-16-health-disclosure/logs/mutant-*.log`.

Carried in its OWN `chore(gate):` commit rather than the plan's docs commit — the file's header
records either as acceptable; this plan's docs commit is the code commit, so the number is split out
to keep the gate change reviewable on its own.

---

## 2026-09-18 — iOS floor 2402 → 2414 (setup-flow truth-fixes, `.planning/plans/2026-09-17-setup-flow-truth-fixes.md`)

Branch `redesign-2026-09`. Task 4 (gates and registers). No test was deleted in any of the four
contributing changes.

| change | commit | tests | what it holds |
|---|---|---|---|
| `test_theShieldLogoImagesetIsNotEmpty` | `41e682a` | **+1** | pre-existing pin, landed before this plan and never bumped the floor for it (F-14, the shield's imageset) |
| Task 1 — the review's goal fallback (S-4) | `71725c2` + `fdf3dea` | **+3** | `test_theReviewFallsBackToTheMembersOwnStoredGoalAndNeverToTheSessionRecord` plus its supporting pins on `RedesignSetupFlow.storedGoal`/`chosenElseStoredGoal`, walking the store-vs-session-record route named in F-20 |
| Task 2 — the path panels' real destinations | `be1718d` | **+4** | four pins in the session-loop pin class (ruling S-2), one named mutant each, covering the linked-account/goal/charity fallback chain `pathDestinations` now reads |
| Task 3 — the pill opens the chooser (incl. fix round 1) | `14d59b1` + `67883b5` | **+4** | the pill's tap route into `CommitPathsScreen`, the flag-gated hero hit-testing, and the re-seed-on-real-change guard (ruling S-8/S-9) |

**2402 + 1 + 3 + 4 + 4 = 2414**, matching the measured total exactly
(`xcrun xcresulttool get test-results summary` equivalent read from the raw log —
`Executed 2414 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/task-4-logs/measure-full-suite.log:7996`,
run on an erased `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`). The
floor is the measured **executed** number (2414), not the 2410 passed — the convention every
prior entry in this file states, because `xctest` counts the four XCTSkips in the "Executed N
tests" line the gate reads (`scripts/ship-check.sh:95`).

Carried in its own `chore(gate):` commit per Task 1's and Task 2's reports, which both flagged the
committed floor as falling behind (2402, then "4 behind", then "8 behind", then "12 behind" after
Task 3) with no `chore(gate):` commit landing mid-plan; this is that commit, closing the gap in one
step rather than four.

## 2026-09-18 — floor 2414 → 2416 (setup-flow truth-fixes, the plan's final fix wave)

| change | commit | tests | what it holds |
|---|---|---|---|
| item 6 — the review's fallback agrees with the goal the session arms (S-10) | `d300842` | **+1** | `test_theStoredGoalAgreesWithTheGoalTheSessionWillArm`: `storedGoal()` == `CompoundFitnessGoal.fromOnboarding()`'s primary for a seeded member AND for one with no benchmark key (the policy floor), and the rendered cell is the floor in native units, never "0 goal". Mutant `fw-stored-nil`. |
| item 1/5 — the pick compares against the path the chooser displayed | `d300842` | **+1** | `test_thePathPickComparesAgainstThePathTheChooserDisplayed`: the pick captures `selectedMethod ?? .future` — the chooser's own default — and defers to `SessionSetupView.shouldReSeedStake(from:to:)`. Mutant `fw-wason-raw`. |

No test was removed. `test_thePathPickReSeedsTheStakeOnlyWhenTheMethodActuallyChanged` was
REWRITTEN in place (source-text pin → an exhaustive statement of the rule over every ordered pair
of `TitheMethod`, mutant `fw-reseed-always`), so it counts once before and once after; the same is
true of `test_theReviewFallsBackToTheMembersOwnStoredGoalAndNeverToTheSessionRecord`, which kept
its name and lost only the implementation pins item 6 replaced.

**2414 + 1 + 1 = 2416**, matching the measured total exactly — `Executed 2416 tests, with 4 tests
skipped and 0 failures (0 unexpected)`,
`.superpowers/sdd/2026-09-17-setup-flow-truth-fixes/fixwave-logs/full.log:8508`, run on an erased
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`. The floor stays the
measured **executed** number (2416), not the 2412 passed, per the convention above.

---

## 2026-09-18 — iOS floor 2416 → 2499 (shield way out + scheduled blocks are sessions, measured; both plans' Task 5 close-out)

Branch `redesign-2026-09`. Closes two plans at once: `.planning/plans/2026-09-18-shield-way-out.md`
(Tasks 1–4; Task 5 was built, rejected by the founder under FD-119, and reverted) and
`.planning/plans/2026-09-18-scheduled-blocks-are-sessions.md` (Tasks 0–4). No test was deleted in
either plan.

**Shield way out** (base 2416):

| change | commit(s) | tests | what it holds |
|---|---|---|---|
| Task 1 — the three pure policies (ownership, interval, orphan verdict) | `f77ae74` | **+8** | `ScheduleInterval`, `ShieldOrphanPolicy`, `ShieldIntervalArbitration.unregisterClears` |
| Task 2 — unregister lifts an owned shield | `56e50d1` | **+6** | `ForeignShieldService`'s `ShieldStore` seam, `ScheduleService.unregister`'s lift path |
| Task 2 fix round 1 (R-SH6, the plan's own Critical: unregister could clear a live session's shield) | `fe7d6f8` | **+3** | `mayLift`'s flag/phase guard, wired in `TitheApp` |
| Task 3 — the sweep, cold-launch re-registration | `5d5f18d` | **+13** | `ForeignShieldService.standing/lift/sweep`, the launch and foreground sweep calls |
| Task 4 — the shield says why it is up and where to end it (P-44, P-45) | `7cddf02` + `bdcf75e` | **+6** | `ShieldCopy.title(isActive:ownerIsForeign:)`, `.foreignSubtitle(endsAt:)`, the provider wiring |
| Task 5 (Home's foreign-shield section) | `b3f5a05` + `cbdbfee` | **+6** | rejected under FD-119 (wrong logic, not wrong layout) and **reverted** by the scheduled-blocks-are-sessions plan's Task 0 |

Shield subtotal: 2416 + 8 + 6 + 3 + 13 + 6 + 6 = 2458, then **−6** on revert = **2452**
(`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-0-report.md`: "Full 2452 executed
/ 0 failed / 4 skipped").

**Scheduled blocks are sessions** (base 2452, after Task 0's revert):

| change | commit(s) | tests | what it holds |
|---|---|---|---|
| Task 1 — `ScheduleAdoption`, the pure policy | `ed389d6` | **+10** | candidate selection, `minutesToEnd`, `dayStamp`, the consumed-today key |
| Task 2 — `ScheduleService.ingest`, the engine chokepoint | `d7d6e78` | **+16** | the injected `startScheduledSession` closure, ownership hand-off, B-6's `leftEarly` |
| Task 3 — wiring: launch, foreground, background refresh, in order | `25a8f1f` | **+11** | source-order pins (`reconcile()` → `reRegisterAll` → `ingest` → sweep), the B-7/B-8 wiring |
| Task 3 fix round 1 (B-12, B-13, from the review) | `10dd7dc` | **+4** | `EarlyExitLookup` reads the later of the SwiftData mirror and the canonical `SessionStore`; the BG handler's order flipped |
| Task 4 — simulator evidence with a seeded block | `ff63cb2` | **+6** | `ScheduleSeedTests`, the `-titheSeedScheduleBlockNow` seam |

Blocks subtotal: 2452 + 10 + 16 + 11 + 4 + 6 = **2499**.

**2416 + 83 = 2499**, matching the measured total exactly (shield: 8 + 6 + 3 + 13 + 6 + 6 − 6 = 36;
blocks: 10 + 16 + 11 + 4 + 6 = 47; 36 + 47 = 83) —
`Executed 2499 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-5-logs/full.log:8215`, run on an
erased `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`. The floor is the
measured **executed** number (2499), not the 2495 passed, per the convention above. Ship check
re-ran the same count on an erased default `iPhone 17`
(`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/task-5-logs/ship-check.log:3-4`) and
returned **VERDICT: PASS**.

Carried in its OWN `chore(gate):` commit — the file's header records either as acceptable; this
number and the arithmetic behind it are large enough (two plans, eleven contributing changes) that
splitting it out keeps the gate change reviewable on its own, same as the 2026-09-16 Health
disclosure entry above.

## 2026-09-18 — `MIN_IOS_TESTS` 2499 → 2506 (whole-plan review fix wave, shield + scheduled blocks)

Fix wave closing the whole-plan review of both 2026-09-18 plans (rulings B-14 through B-17).
Tests added, none deleted — B-15 deleted PRODUCTION code
(`ForeignShieldService.standing(phase:now:)`, `struct Standing`) but kept every `ShieldWayOutTests`
test that also exercised `sweep`, stripping only the now-uncompilable `standing()`/`Standing`
assertions from eight call sites across six tests. No whole test function was removed.

| What | Commit | Delta | Notes |
|---|---|---|---|
| B-14 — 15-minute adoption floor | `d3395b7` | **+4** | `ScheduleAdoptionTests` (policy-level 14/15-min candidacy) + `ScheduleIngestTests` (ingest-level 14/15-min adoption) |
| B-16 / w1 — the canonical early-exit read throws | `d3395b7` | **+2** | `testAThrowingCanonicalSourceMakesMostRecentThrow`, `testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing` |
| w3 — no catch inside `EarlyExitLookup.mostRecent` | `d3395b7` | **+1** | `testEarlyExitLookupsBodyHasNoCatchThatReturnsNil` |
| w2 / F7 | `d3395b7` | **+0** | widened two existing pins (`testEveryAdoptionCallSitePassesTheMembersLastPaidExit`'s `try?` check; the two `prefix(400)` scans replaced by a brace-matched slice) — no new test function |
| B-15 — dead `standing`/`Standing` removed | `f30a28e` | **+0** | deletion in production only; six existing `ShieldWayOutTests` kept, stripped of eight now-uncompilable assertions |

Subtotal: 2499 + 4 + 2 + 1 = **2506**, matching the measured total exactly —
`Executed 2506 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/fixwave-logs/full.log`, run on an erased
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`. Ship check re-ran the same
count on an erased default `iPhone 17` (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`)
(`.superpowers/sdd/2026-09-18-scheduled-blocks-are-sessions/fixwave-logs/ship-check.log`).

Three named mutants killed: m1 (`minimumAdoptableMinutes` 15→1) by
`testABlockWithFewerThan15MinutesLeftIsNotACandidate`; m2 (`canonicalReadIsSuspect` always false)
by `testCanonicalReadIsSuspectOnlyWhenABlobExistsHasBytesAndDecodedToNothing`; m3 (`try?` at one
ingest call site) by `testEveryAdoptionCallSitePassesTheMembersLastPaidExit`.

## 2026-09-19 — `MIN_IOS_TESTS` 2506 → 2548 (three money-path conversions, measured)

Founder grant (verbatim, register §T addendum 2, 2026-09-19): "D-R1 a, convert link v3, paywall
v2, settings re-link". The controller applied three staged proposals unmodified on top of
`2b45527`: `8957178` (link v3), `63e8232` (paywall v2), `dd37e17` (Settings re-link). No test was
deleted by any of the three commits — `RedesignLinkFlowModelTests`'s
`test_bridgeProtocolHasNoLiveConformerOnTheLane` was renamed to
`test_noOnboardingSurfaceCallsCreateDwollaFundingSource` and widened in place (witness-model
re-base), not removed.

| change | commit | tests | what it holds |
|---|---|---|---|
| token-migration A1 | `34ca24f` | **+5** | already landed pre-baseline; measured baseline at `8c1d30a` was 2511 (2506 + 5) |
| flag plan Task 1 | `189c6db` + `f4a5642` | **+6** | `189c6db` +4 (`ReleaseFixtureBoundaryPinTests` first pass, DEBUG-fence sweep); `f4a5642` +2 (fix round 2: `otherDebugSeedFiles` folded into the sweep + the `.value(after:` token) |
| link v3 | `8957178` | **+25** | `BankConnectionServiceTests` +1 (digest re-pin to `bda34be7…c100eb`); `LinkAccountsLiveBridgeTests.swift` +17 across its two classes (`LinkAccountsHandoffTests` +8, `LinkAccountsLiveBridgeTests` +9 — mock-mode and live-mode source/destination linking, Plaid presentation, concurrent-call refusal); `LinkAccountsPolicyTests` +5; `RedesignLinkFlowModelTests` +2 net (the Dwolla-funding-source sweep widened to the witness model, see rename above) |
| paywall v2 | `63e8232` | **+5** | `PaywallLiveBridgeTests` +5 (StoreKit through the shipped subscription service); `RedesignOnboardingContainerPinTests` rewritten in place, net 0 |
| Settings re-link | `dd37e17` | **+1** | `LinkFailureCopyTests` +1 (the onboarding witness sequence on both bank re-link paths, Dwolla-era failure lines removed); `RedesignLinkFlowModelTests` net 0 |

2506 + 5 + 6 + 25 + 5 + 1 = **2548**, matching the measured total exactly —
`Executed 2548 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-19-redesign-flag-release/conversion-logs/full.log`, run on an erased
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`. Focused classes ran first
(`MoneyPathDigestPinTests`, `BankConnectionServiceTests`, `LinkAccountsLiveBridgeTests`,
`LinkAccountsPolicyTests`, `LinkFailureMapperTests`, `SignInErrorCopyTests`,
`RedesignLinkFlowModelTests`, `RedesignOnboardingContainerPinTests`, `PaywallLiveBridgeTests`,
`ReleaseFixtureBoundaryPinTests`, `RedesignTabsFlowPinTests`, `RedesignTokenPinTests`): 111
executed, 0 failures. The floor stays the measured **executed** number (2548), not a passed count
that excludes skips, per the convention above.

## 2026-09-19 — `MIN_IOS_TESTS` 2548 → 2568 (Release flip, shield line, witness rule fixes, text ceiling, sign-in; measured)

Task 4 close-out of the "redesign flag goes on in Release" plan
(`.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-brief.md`). Base for this measurement is
`d4ed3f8` (2548, the conversion gates' floor). Every delta below is a **`func test` count** taken
with `git grep -c "func test" <rev> -- TitheTests`, summed across the whole directory at each
commit and diffed against the previous commit — the measure the brief asked for, not an estimate.
`d4ed3f8` reads 2554 by this measure (the grep over-counts relative to the executed floor of 2548
because it also matches non-`XCTestCase` helper methods named `testX`; the two numbers are not
expected to agree in absolute terms, only in their deltas, which is all this table uses).

| change | commit | tests | what it holds |
|---|---|---|---|
| Release flag flip (register §T) | `e5e2b66` | **+1** | `RedesignFlagPinTests`, rewritten for the project-level Release configuration |
| P-48 — shield line says when it lifts and nothing else (FD-121(a)) | `48d2a89` | **+1** | `ShieldCopy.foreignSubtitle(endsAt:)` |
| FD-123(a) — same-day transfer recognised, one day of grace | `b82c614` | **+7** net | `TitheTests/WitnessRuleTests.swift`: 21 → 28 `func test` (`git show --stat` shows 78 insertions / 3 deletions in that one file). **8 added** (`testACreditDatedBeforeTheGraceFloorNeverSettles`, `testTheGraceFloorIsOneCalendarDayBeforeTheExitsUTCDay`, `testExitThreePMEasternTransferTheSameAfternoonSettles`, `testExitNinePMEasternTransferThatSameEveningSettles`, `testExitElevenThirtyPMPacificTransferThatSameNightSettles`, `testATransferDatedTwoDaysBeforeTheExitNeverSettles`, `testATransferOnTheMembersSeventhDayStillSettles`, `testATransferOnTheNinthDayNeverSettles`), **1 replaced** (`testACreditBeforeTheObligationExistedNeverSettles` removed, superseded by the new-rule form above) |
| Text ceiling — the app-wide Dynamic Type ceiling is the default size | `e826538` | **+1** | `AccessibilitySizeFallbackPinTests` |
| FD-123(c) — one witness call resolves every outstanding obligation before the cursor advances | `ef24b7c` | **+4** | `WitnessCheckServiceTests`: `testThePayloadCarriesEveryOutstandingObligationWithThePrimaryFirst`, `testWithNoOtherObligationsTheListIsJustThePrimary`, `testOthersSelectsOnlyTheMemberOwnUnsettledMoneyObligationsOldestFirst`, `testTheListIsBoundedSoOneCallCannotGrowWithoutLimit` |
| FD-123(b) — confirm on your word once the witness window has passed | `47f6f83` | **+7** | `ObligationPolicyTests`: `testTheWindowBoundaryIsExactlyTheOneTheStateUses`, `testAttestIsAllowedOnceTheWindowHasPassedEvenWhereTheWitnessCanOperate`, `testAnUnclaimedObligationPastTheWindowCanAlsoBeAttested`, `testAttestIsStillRefusedInsideTheWindowWhereTheWitnessCanOperate`, `testCanAttestStillAnswersForCapabilityAlone`, `test_attestIsVisibleOnceTheWindowHasPassedWhateverTheCapability`, `testAttestIsAllowedOnceTheWindowHasPassedEvenWithAWorkingWitness` |
| P-49 — the lapsed line names both ways out | `819dda5` | **+0** | `ObligationScreensPinTests`: one existing assertion's expected string changed in place; no `func test` line added or removed |
| Sign-in — the panel draws only the control that works (FD-124(a)) | `4093eaf` | **−1** net | Two went: `testSignInPanelPrimaryCTAIsStillANoOp` (`OnboardingFinalScreensPinTests.swift`, the dead-CTA pin the removed controls made moot) and `testTheOnlySub44InteractiveControlCarriesAnExpandedHitRegion` (`RedesignDesignLinterTests.swift`, Rule 6's tap-target lint — its only subject, the password-reveal hit region, no longer exists, so the corpus now carries no automated tap-target coverage). One came: `test_theSignInPanelDrawsNoControlThatDoesNothing` (`OnboardingFinalScreensPinTests.swift`), the direct replacement for the first. Net 2 removed, 1 added = **−1**. |

2548 + 1 + 1 + 7 + 1 + 4 + 7 + 0 − 1 = **2568**, matching the measured total exactly —
`Executed 2568 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-19-redesign-flag-release/task-4-logs/full.log:9105-9106`, run on an
erased `21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`. The arithmetic
matched the measured total on the first computation and needed no reconciliation — the ledger's
own running estimate (`progress.md`: "Task 4 MEASURES", 2568) agreed. The floor is the measured
**executed** number (2568), not a passed count that excludes skips, per the convention above.
Backend: `122 passed, 122 total` (`cd backend/functions && npm test`), against the unmoved floor
of 104 — this plan raised no backend floor.

## 2026-09-19 — `MIN_IOS_TESTS` 2568 → 2565; `MIN_BACKEND_TESTS` 104 → 130 (D-B2; three backend conversions; measured)

Founder rulings, verbatim: "D-B2 yes, drop Identity" (Task 1) and "approved D-B2, FD-D-B2-a yes,
convert drop Identity" (Task 2 unblocked; register §T addenda 4 and 10).
`.superpowers/sdd/2026-09-19-schedule-terms-d-b2/`. Base for this measurement is `4bf8949` (2568,
unmoved by that commit's one added digest-pin row).

**iOS.** Task 1 (`f93db7a`) removed the schedule editor's Method picker and Amount field —
never read since FD-119 made a scheduled block adopt on the member's standing terms — and retired
the five tests whose subject went with them, replacing them with one source-scan pin:

| change | commit | tests | what it holds |
|---|---|---|---|
| Task 1 — editor loses its per-block terms | `f93db7a` | **−4** | `TitheTests/OnboardingStoreTests.swift` **−3** (`test_scheduleEditor_typedAmount_admitsTwoHundred_raisesNineToFloor`, `test_scheduleEditor_prefill_preservesStoredFiveAndZero_clampsCapOnly`, `test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent` — pinned the deleted `clampTypedAmount`/`clampPrefilledAmount`/`amountAfterTypedEdit` helpers); `TitheTests/RedirectOrderTests.swift` **−2** (`testScheduleEditorRedirectPickerDerivesItsLabelsFromTheFounderBank`, `testScheduleEditorPickerTagsStayThePersistedCaseNames` — pinned the deleted `redirectOptions` table); `TitheTests/ScheduleAdoptionTests.swift` (class `ScheduleIngestTests`) **+1** (`testTheScheduleEditorWritesNoPerBlockTerms`, mutant `db2-editor-terms-return` — a source-scan pin that the editor's file text contains neither `redirectMethod`, `redirectAmount` nor `REDIRECT`) |
| Task 2 — redesign Home upcoming cell quotes no per-block price | `5960ede` | **+1** | `TitheTests/RedesignHomeMappingTests.swift` **+1** (`test_theUpcomingCellQuotesNoPerBlockPrice`, mutant `db2-upcoming-note-returns` — pins both that `RedesignHomeMapping.content` renders an empty `upcomingNote` when `Sources.upcoming` carries a nil amount/path, and that `HomeView.swift`'s redesign arm no longer contains the literal `amount: $0.stake`) |

2568 − 4 + 1 = **2565**, matching the measured total exactly —
`Executed 2565 tests, with 4 tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`;
`.superpowers/sdd/2026-09-19-schedule-terms-d-b2/logs/gate-full-suite.log`, run on lane simulator
`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3` (not yet erased for this
intermediate run; the erased-simulator run is the session's final gate, below). Focused suites
`OnboardingStoreTests`, `RedirectOrderTests`, `ScheduleIngestTests` and `RedesignHomeMappingTests`
all passed inside that same run. The floor stays the measured **executed** number (2565), not a
passed count that excludes skips, per the convention above.

**Backend.** No file this plan touched changes a backend test — the 104 → 130 climb happened
earlier the same day, in three FD-123/FD-122 conversions this plan's floor had not yet caught up
to: `b82c614` (FD-123(a), same-day transfer recognised) states "Backend 112/0" in its own commit
message (104 + 8); `ef24b7c` (FD-123(c), one witness check resolves every obligation) states
"Backend 122/0" (112 + 10); `8d864fc` (FD-122(b)/D-B2's Identity drop) states "Backend 130/0"
(122 + 8). Verified against `git show --stat` for each commit and against a live
`cd backend/functions && npm test` run this session: `Test Suites: 10 passed, 10 total. Tests:
130 passed, 130 total.` 104 + 8 + 10 + 8 = **130**, matching both the three commits' self-reported
counts and today's measured run.

## 2026-09-19 — floor 2565 → 2578 (the whole-plan review's fix wave, measured)

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| W-1 — the production witness closure, the Settings outcome gate and the obligations cap are pinned | `0eb5d97` | **+3** | `SettlementWitnessTests`, `LinkFailureCopyTests` (tightened in place), `WitnessCheckServiceTests` |
| W-2 — the redesign link steps state why a link failed | `f2e5450` | **+8** | `RedesignLinkFlowModelTests` and the two screens' source pins |
| W-2 round 2 — a failure line never follows the member to another step | `83c032b` | **+2** | `RedesignLinkFlowModelTests` |

2565 + 3 + 8 + 2 = **2578**, matching the measured total exactly — `Executed 2578 tests, with 4 tests
skipped and 0 failures`, `TEST SUCCEEDED`, run once on an ERASED lane simulator
(`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`) at `83c032b` by the D-B2
verifier (`.planning/redesign/d-b2-schedule-terms/VERIFICATION.md`, commit `3ec93fe`). The per-commit
deltas are the fix wave's own counts on its branch, which was cut from a base of 2568: +3 (W-1) → 2571,
+8 (W-2) → 2579, +2 (the restore control) → 2581 measured there, +2 (W-2 round 2) → 2583. The restore
control has NOT landed, so its +2 is excluded here; the lane's base was 2565 after D-B2, hence
2565 + 3 + 8 + 2 = 2578, which is what the erased-simulator run measured. *(Sentence corrected the same
day: the first wording of this entry garbled the branch arithmetic.)* The restore-purchases control (`3433151`, +2) waits on the founder (FD-29); when it
lands the floor moves again with its own entry. Ship check not re-run for this entry: no production
behaviour outside the redesign link screens changed since the last PASS (`7afd056`); the next plan's
gate re-runs it.

## 2026-09-19 — floor 2578 → 2597 (savings kill switch converted, restore purchases landed, measured)

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| Kill switch (FD-29 "convert kill switch, FD-29 yes") | `924fa1b` | **+16** (landed uncompiled) | `KillSwitchPathFilterTests` |
| Kill switch project-file fix (compiles the above; adds the tripwire) | `f157eef` | **+1** | `RedesignFlagPinTests.test_everyTestFileIsListedInTheProject` |
| Restore purchases on the redesign paywall (FD-29; Guideline 3.1.1) | `c9510da` | **+2** | `ConvergencePinTests` |

2578 + 16 + 1 + 2 = **2597**, matching the measured total exactly — `Executed 2597 tests, with 4
tests skipped and 0 failures (0 unexpected)`, `TEST SUCCEEDED`, run once on an ERASED lane
simulator (`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`) at `f157eef`.

`924fa1b`'s 16 tests (`TitheTests/KillSwitchPathFilterTests.swift`) landed with no
`Tithe.xcodeproj/project.pbxproj` entry — the conversion's patch had been cut as a diff of `Tithe/`
and `TitheTests/` only, so the file compiled into no target and every `-only-testing:` run against
it silently reported `** TEST SUCCEEDED **` having executed zero of its tests. The gate runner
caught it by counting executed tests per focused class rather than trusting the exit code. `f157eef`
adds the four pbxproj lines (taken unmodified from `proposal/kill-switch-redesign`, `0251432`) and a
tripwire, `RedesignFlagPinTests.test_everyTestFileIsListedInTheProject`, that fails on any
`TitheTests/*.swift` file the project does not list in a `Sources` build phase — so this exact
failure mode cannot recur silently. Two pre-existing orphans, `SessionHistoryTests.swift` and
`SettingsViewTests.swift`, are allow-listed inside the tripwire (recorded for the founder in
`FOUNDER-OPEN-DECISIONS.md`); the allow-list may only shrink. First actually-run green:
`KillSwitchPathFilterTests` 16/0, `RedesignFlagPinTests` 4/0, verified by both the controller and
the gate runner on the lane simulator.

Focused classes (all executed > 0 tests, all green, same run as above): `KillSwitchPathFilterTests`
16, `ConvergencePinTests` 19, `RedesignFlagPinTests` 4, `RedesignTabsFlowPinTests` 15,
`RedesignHomeFlowPinTests` 4, `ReleaseFixtureBoundaryPinTests` 11, `MoneyPathDigestPinTests` 1,
`RedirectOrderTests` 5, `RedesignLinkFlowModelTests` 24.

Backend floor unchanged at 130 in this wave — see the backend test run below.

## 2026-09-20 — floor 2597 → 2659 (pre-release fixes plan + its whole-plan fix wave, measured)

| Contributor | Range | Δ | Notes |
|---|---|---|---|
| Base measured before the plan's first task | at `95096af` | **+1** over the floor | the plan's Task 1 measured 2598, one above the 2597 floor; the extra test predates the plan |
| Pre-release fixes plan, Tasks 1–8 (`.planning/plans/2026-09-20-pre-release-fixes.md`) | `95096af..49e7f21` (33 commits) | **+52** | privacy manifests per target, sign-in auth states, paywall unreachable state, Philanthropy wording, habits write failures, notification / empty-selection / refusal fixes, the 44pt tap-target sweep, witness diagnostics. Per-task counts are in the plan's SDD ledger; several tasks ran in worktrees on different bases, so the per-task deltas do not sum cleanly and are NOT reconstructed here. The combined tree was measured at 2650. |
| Whole-plan review fix wave (F1, F5–F12, the parked sign-in retry line) | `303cffc..f239fe8` (8 commits) | **+9** | sign-in Back not disabled while working; retry clears its error; flag-site prose back to 32; two weak pins tightened; rating-pill accessibility shape; `@autoclosure` ledger read; guarded `isAuthorized`; private witness log; repeat announcements |

2597 + 1 + 52 + 9 = **2659**, matching the measured total — `Executed 2659 tests, with 4 tests
skipped and 0 failures (0 unexpected)`, from `bash scripts/ship-check.sh` on an ERASED iPhone 17
(`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`) at `f239fe8`. **Ship check: PASS** — iOS 2659/0, backend
130/130 (10 suites), Release build, amount-clamp literals. The implementer's own full-suite run on
the lane simulator (`21BBED78-…`) read the same 2659/0/4.

The 4 skips are the four `XCTSkip`s in `SubscriptionServiceTests.swift:151,162,176,187`: the
StoreKit purchase path has no automated coverage. That is a standing fact, not a regression, and
it is why the 2026-09-24 hardware walk carries the purchase steps.

Not run by this gate, stated so nobody reads PASS as covering it: `backend/firestore-rules-tests`
(needs Java and the Firebase emulator; the founder runs `npm run test:rules` from `backend/`).

## 2026-09-20 — floor 2659 → 2660 (the grain layer is hidden from VoiceOver, measured)

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| `GrainLayer` carries `.accessibilityHidden(true)` (FD-86; readiness score dimension 4) | `ba68296` | **+1** | `RedesignDesignLinterTests.test_theGrainLayerIsHiddenFromAccessibility` |

2659 + 1 = **2660**, matching the measured total — `Executed 2660 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator
(`21BBED78-8619-4DEC-863D-BC0822AC0764`, DerivedData `tithe-redesign-p3`) at `ba68296`. The pin was
watched failing before the fix (that run is the mutant: the modifier absent). Ship check not
re-run for this entry: one accessibility modifier on a decorative layer, no pixel, no string, no
behaviour; the last PASS is `f239fe8` and the next plan's gate re-runs it. Not proven here, and
only hardware can: that VoiceOver's stop count on Home actually falls (09-24 walk).

## 2026-09-20 — floor 2660 → 2664 (FD-124 leftovers Tasks 3 and 4, measured)

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| FD-124(g): the pre-sign-in funnel leaves a trace (launch config, beats, every sign-in outcome; codes and domains only, never a personal value) | `3a5759d` | **+2** | `OnboardingFunnelTests.test_theLaunchConfigOutcomeAndEveryOnboardingBeatAreRecorded`, `SignInThresholdTests.test_everySignInOutcomeIsRecordedAndNoPersonalValueEverIs` |
| FD-124 minor: the manifesto's undrawn Previous button is hidden from VoiceOver on the first beat | `4d3c6dc` | **+2** | `RedesignCorpusAccessibilityTests` (not announced on beat 0; announced on beat 1) |

2660 + 2 + 2 = **2664**, matching the measured total — `Executed 2664 tests, with 4 tests skipped
and 0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator at `4d3c6dc`
(the first attempt was a runner hang before connection, not a result; the simulator was restarted).
The implementer's run in its worktree read the same 2664. Tasks 1 and 2 of that plan wait on the
founder (P-51; the resume behaviour). Ship check not re-run: log lines and one accessibility
modifier, no pixel, no string; last PASS `f239fe8`.

## 2026-09-20 — ship check PASS at `6fe1deb` (floor unchanged at 2664)

Re-run because the last PASS (`f239fe8`) predated `ba68296`, `3a5759d` and `4d3c6dc`. Erased
iPhone 17 (`EA1F7DA0-EAC3-40C8-B3C0-CEEEEFA70EEC`): iOS `Executed 2664 tests, with 4 tests skipped
and 0 failures`, backend 130/130, Release build, amount-clamp literals. The tree it ran on was
`6fe1deb`; `046dfb3` after it is a documents-only commit.

## 2026-09-20 — floor 2664 → 2699 (Fitness start + Health, the deletion alert; founder: "FD-103 a, P-57 yes")

| Contributor | Commits on the lane | Δ | Notes |
|---|---|---|---|
| FD-103 option (a) + FD-108, staged then landed (`staged/fitness-start-and-health`, six commits, three independent review rounds) | `2638a3b`..`983d7ac` | **+34** | the start gate as one pure decision; the commit step re-checks on both flag arms; Health re-probed on appear and per step; numbered requests drop a superseded grant or denial whole. Branch measured 2698 on base 2664. |
| FD-132 / P-57: a failed account deletion is shown (`staged/deletion-failure-is-shown`) | `45083af`, `44ac7e73` | **+1** | branch measured 2665 on base 2664 |

2664 + 34 + 1 = **2699**, matching the measured total — `Executed 2699 tests, with 4 tests skipped
and 0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator at `45083af`
plus the P-57 comment change (the first attempt was a runner hang before connection, not a result;
simulator restarted). Flag sites still 32. Ship check follows this entry.

**Ship check PASS at `b24e0c7`** (2026-09-20, erased iPhone 17): iOS 2699/0/4 skipped, backend
130/130, Release build, amount-clamp literals.

## 2026-09-20 — floor 2699 → 2705 (the paywall's Terms/Privacy row and the no-trial disclosure; founder: "paywall option A, P-55 yes")

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| FD-130(c): Option A links row + P-55, Option B removed | `6be61257` | **+6** | `PaywallTermsLinksTests` (executed 6, confirmed in the log — the class is registered with four project-file lines) |

2699 + 6 = **2705**, matching the measured total — `Executed 2705 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator at `6be61257`'s tree
(two earlier attempts were runner hangs before connection, not results). Flag sites still 32.

**Ship check PASS at `080c44d`** (2026-09-20, erased iPhone 17): iOS 2705/0/4 skipped, backend
130/130, Release build, amount-clamp literals.

## 2026-09-20 — floor 2705 → 2713 (a paywall card only for a product that loaded; founder: "convert one-product paywall")

| Contributor | Commits | Δ | Tests |
|---|---|---|---|
| FD-129(a) / FD-136: `visiblePlans`, selection resolved off a missing plan, no fallback price in the disclosure | `cd15dc8` | **+4** | `PaywallTermsLinksTests` (pure statics) |
| Review fix round: the pill is enabled only when the SELECTED plan loaded; the `.onChange` wiring is pinned | `882e56d` | **+4** | `PaywallTermsLinksTests` |

2705 + 4 + 4 = **2713**, matching the measured total — `Executed 2713 tests, with 4 tests skipped
and 0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator at `882e56d`.
The lane's code is byte-identical to the reviewed branch (`git diff HEAD staged/paywall-one-product
-- Tithe TitheTests` is empty). Register §T addendum 15. Ship check follows the next landing (the
notice-first / P-58a branch edits the same file and is being prepared).

## 2026-09-20 — floor 2713 → 2723 (paywall: notice first, P-58a / P-59a; founder: "notice first, P-58a P-59a")

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| Store-unreachable order (notice, "Try again", then the links row); "Choose your plan." / "Subscribe" only when products have loaded and the member has no trial | `8effe89` as landed | **+10** | `PaywallTermsLinksTests` — the four-case truth table as pure statics, the order pin, the wiring pin |

2713 + 10 = **2723**, matching the measured total — `Executed 2723 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator. Option (b) was
never built. The eligible paywall is byte-identical to before (`cmp`, the implementer's captures);
the Release configuration builds. Flag sites in `Tithe/`: 32 (the implementer's "37" included
matches inside `TitheTests/`). Register §T addendum 15; copy register rows P-58a, P-59a.

**Ship check PASS at `1d11640`** (2026-09-20, erased iPhone 17): iOS 2723/0/4 skipped, backend
130/130, Release build, amount-clamp literals. Covers the one-product paywall and notice first /
P-58a / P-59a. `eb345ec` after it is a documents-only commit.

## 2026-09-20 — backend floor 130 → 153 (founder: "convert witness cooldown, convert totals cap, convert invite keys")

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| Witness refresh cooldown (FD-127(4)) | `168a397` | **+12** | `refreshCooldown` pure tests + `witnessCheck` wiring; one standing pin amended in place, dated (the cooldown changes back-to-back call timing) |
| Community totals cap (FD-127(7)) | `1fb4670` | **+11** | `consequenceAmountBounds`, `onConsequenceRecord` |
| Invite keys server-managed (FD-129(b)) | `0aa9ed0` | 0 here | two EMULATOR tests in `backend/firestore-rules-tests/` — NOT RUN by this gate (Java + emulator); the founder runs `npm run test:rules` |

130 + 12 + 11 = **153**, measured after each conversion (`Tests: 142 passed`, then `Tests: 153
passed`, 13 suites). Register §T addendum 16. **Nothing is deployed**: `backend/functions/
DEPLOYED.md` gets its stamp when the founder deploys.

## 2026-09-20 — floor 2723 → 2726 (onboarding resumes at the path screen; founder: "resume onboarding yes")

| Contributor | Commits | Δ | Tests |
|---|---|---|---|
| FD-124(e): a relaunch before sign-in opens at the path screen when a path is stored | `30e48d7`, `db3e715` | **+3** | `OnboardingStoreTests` (branch measured 2667 on base 2664) |

2723 + 3 = **2726**, matching the measured total — `Executed 2726 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator at `1c48c40`.
Register §T addendum 17. Ship check follows the next landing (UX fix wave 1, in review).

## 2026-09-20 — floor 2726 → 2738 (UX audit fix wave 1: eleven usability fixes, no string, no gated file)

| Contributor | Commits on the lane | Δ | Notes |
|---|---|---|---|
| `.planning/plans/2026-09-20-ux-audit-fix-wave-1.md`, one task, eleven items (U-2, U-3, D14/B-23, D15, U-7, D18, D12, D11, D13, U-5, U-6) + the review's two minors | `a700303`..`ba9391e`, then the review fix | **+12** | branch measured 2735 on base 2723; task review (sonnet): Spec ✅, APPROVED; lane code byte-identical to the reviewed branch before the two minors |

2726 + 12 = **2738**, matching the measured total — `Executed 2738 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator. Screens at rest:
the implementer's before/after captures differ only in a fixed strip at the OS home indicator
(`y` 2583-2598 px), shown to be the system's own rendering by masking and by an isolation run;
the reviewer rates that argument plausible, not proven, for `homeActive` and `linkChecking`: on
the device walk.

**Ship check PASS at `d96088c`** (2026-09-20, erased iPhone 17): iOS 2738/0/4 skipped, backend
153/153, Release build, amount-clamp literals. Covers onboarding resume, the three backend
conversions (§T addendum 16) and UX audit fix wave 1.

## 2026-09-20 — floor 2738 → 2744 (a reversed Fitness step-away costs no break; founder: "convert fitness break count")

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| FD-139(a): the weekly break is given back when the member chooses "Keep reclaiming" from the settle decision | `024bf624` | **+6** | `SessionServiceTests` (behavioural, driving `SessionService` against the App Group; three named mutants killed on the proposal branch) |

2738 + 6 = **2744**, matching the measured total — `Executed 2744 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `TEST SUCCEEDED`, full suite on the lane simulator (the first attempt
was a runner hang before connection, not a result). The two files are byte-identical to the
reviewed commit `e47b944`. Register §T addendum 18.

**Ship check PASS at `fa6aa4a`** (2026-09-20, erased iPhone 17): iOS 2744/0/4 skipped, backend
153/153, Release build, amount-clamp literals. Covers the Fitness break give-back (§T addendum 18).

## 2026-09-21 — floor 2744 → 2751 (VoiceOver fix wave; founder: "go VoiceOver wave and announce the exit gate")

| Contributor | Commit | Δ | Tests |
|---|---|---|---|
| G1: the settle deck is one adjustable element | `1aad99da` | **+2** | `RedesignDesignLinterTests`: `test_theSwipeDeckAdjustedIndexMovesOneCardAndClamps` (behavioural, the pure index rule), `test_theSwipeDeckIsAdjustableForVoiceOver` (source pin) |
| G2, G3: dial ticks and the carried track hidden | `c3858c33` | **+1** | `test_theDialTicksAndCarriedTrackAreHiddenFromVoiceOver` (source pin) |
| G4: a fact row is one stop | `bc0239da` | **+1** | `test_theFactCellRowIsOneVoiceOverStop` (source pin) |
| G5: Settings switches take their row's label | `dd5b3ac1` | **+1** | `test_settingsSwitchRowsAreNamed` (source pin, range-based per row) |
| G6: onboarding announces each screen change | `4fdcdd41` | **+1** | `test_onboardingAnnouncesEachScreenChange` (source pin) |
| G7: the exit chain announces each gate | `1daec5a8` | **+1** | `test_theExitChainAnnouncesEachGate` (source pin; seen failing before the modifier existed) |

2744 + 7 = **2751**, matching the measured total — `Executed 2751 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `xcresulttool` totalTestCount 2751 / passed 2747 / skipped 4 / failed 0,
full suite on the ORIGINAL Mac's lane simulator (iPhone 17 `3B1D3859`, iOS 26.2, Xcode 26.2, text
size `large`). Six of the seven are text scans, not executed behaviour: only a device with
VoiceOver on proves the result (Leg I steps added the same day). Each was mutation-verified on
`staged/voiceover-fix-wave` (implementer's report; the controller re-ran G7's RED and GREEN
itself). The twelve fixture screens that draw the changed components are byte-identical before and
after (`cmp`, two different builds confirmed by binary timestamp and symbol check). Register §T
addendum 19.

## 2026-09-21 — floor 2751 → 2753 (review fixes to the VoiceOver wave, inside the same grant)

| Contributor | Δ | Tests |
|---|---|---|
| A combined Settings switch row flips through an explicit accessibility action (reviewer: a synthetic tap lands on the row's empty centre; `LedgerView.swift:557-562` is the precedent) | **+1** | `test_settingsSwitchRowsFlipThroughAnExplicitAction` (source pin, two assertions) |
| The exit cover's announcement is checked against the live phase at post time (reviewer: the post could land while the cover is being dismissed) | **+1** | `test_theExitChainAnnouncementIsGuardedByTheLivePhase` (source pin, two assertions) |

2751 + 2 = **2753**, matching the measured total — `Executed 2753 tests, with 4 tests skipped and
0 failures (0 unexpected)`, `xcresulttool` 2753 / 2749 passed / 4 skipped / 0 failed, original Mac's
lane simulator. All four assertions seen failing under their named mutants (controller's run),
then restored from byte copies. Both remain device-only questions in the end: Leg I S15 (e), (f).
Independent review of `10f23033..1daec5a8` (swift-reviewer): no Critical or High; these were its
two Mediums. Register §T addendum 19 covers them (the same two surfaces it granted).

## 2026-09-22 — floor 2753 → 2776 (the blanket-grant batch; founder: "proceed with all recommended decisions", register T addendum 21)

| Contributor | Lane commit | Tests |
|---|---|---|
| VoiceOver second wave, seven step-driven flows announce screen changes (G8) | `a01c59b7` | `RedesignDesignLinterTests.test_theStepDrivenFlowsAnnounceEachScreenChangeToVoiceOver` |
| Home's obligation cards say the gift's words (P-64a/65a/66a final) | `f71dfcaf` | `HomeCopyPinTests.test_homeObligationCopyIsPathAware`, `RedesignHomeMappingTests.test_obligationIsGiftFollowsTheSurfacedRecordsMethod` |
| Link complete draws the member's own account (P-68 final) | `bbe8ee84` | `BranchesPinTests` ×2 |
| Knob: the slider's arrow; a tap teaches the drag and never confirms | `8b0681f3`, `c8a31fdb` | `RedesignDesignLinterTests` ×2 |
| FD-142a: crash data declared linked | `75834ddd` | `RedesignFlagPinTests` (coupled pin) |
| A2: a bank link is recorded only after the exchange succeeds | `ba6d5790` | `LinkAccountsLiveBridgeTests` ×2 |
| UX audit group 2: U-1, U-4, U-8, U-9 (squash) | four commits | their pins, as staged 2026-09-20 |
| UX audit group 3: U-12 (+ its calendar-day fix), FD-130(b) option 1 | three commits | their pins, as staged 2026-09-20; **U-10 and U-13 NOT landed** (U-10 conflicted with the same-day link-complete change and the paywall file; U-13 has no chosen label) |

Measured total **2776 executed / 4 skipped / 0 failed** (`xcresulttool` 2776 / 2772 / 4 / 0), original
Mac's lane simulator, text size `large`. The per-item deltas above sum to the measured number only
as a whole: the two audit groups were cut from older bases and their pin counts were not re-derived
one by one here; the floor is the measured total, as the gate requires, not an estimate. No gated
file changed in the batch (`git diff --name-only 22b03f13..HEAD` against the gated list: none).

## 2026-09-22 — floor 2776 → 2783 (U-10 rebased and landed under the same grant, register T addendum 21)

| Contributor | Lane commit | Δ | Tests |
|---|---|---|---|
| U-10: a pill can say it is working; P-61 "Working" as a VoiceOver value (final); `canStartPurchase` re-entry guard on the paywall model | `9be62ea1` | **+7** | `TithePrimitivesPinTests`, `RedesignPaywallFlowModelTests`, `RedesignLinkFlowPinTests`, `RedesignFixPlanAPinTests` (as on `staged/ux-audit-group-3`, rebased by hand over the same-day link-complete change) |

2776 + 7 = **2783**, matching the implementer's full-suite run on the rebase worktree (`Executed 2783 tests,
with 4 tests skipped and 0 failures`); the controller's own full run on the lane is the ship check below.
`PaywallScreen.swift` still carries no `#if`; flag sites 32; no gated file.


## 2026-09-23 — floor unchanged at 2783 (app icon + build 30, register T addendum 23)

| Contributor | Lane commit | Δ | Tests |
|---|---|---|---|
| The founder's blue mark as the app icon (iPhone and Watch); `CURRENT_PROJECT_VERSION` 29 → 30 | `1ff8c6c5` | 0 | none (asset and build-number only; no test references either) |

Ship check PASS at `1ff8c6c5`: iOS 2783 executed / 4 skipped / 0 failed, backend 153/153, Release build. Archive `Tithe-2.0-30-1ff8c6c5.xcarchive`.


## 2026-09-28 — floor 2783 → 2786 ("approved. land all", register T addendum 28)

| Contributor | Lane commit | Δ | Tests |
|---|---|---|---|
| Manifesto out; the thesis is the cold open with no back arrow (addendum 26) | `bd47a488` | +1 | +3 / −2 `func test` in `TitheTests` |
| Community placeholder, P-69 to P-72 on the tab (addendum 25) | `33165f3d` | +2 | +2 / −0 `func test` in `TitheTests` |
| Handoff tokens: ground, surface, ink, hairlines to zero, new glass/quiet/red/rouge (addendum 27) | `5ba21680` | +0 | +0 / −0 `func test` in `TitheTests` |
| Nine stale pins in three classes moved to the ruled values; `testHairlineIsInkAtFifteenPercent` renamed `testHairlineDrawsNothing` | `112ef764` | +0 | +1 / −1 `func test` in `TitheTests` |

2783 +3 = **2786**. First ship check on the merged lane FAILED (7 tests: pins on the pre-handoff palette in `CoreLoopDesignTokenTests`, `RedesignTokenPinTests`, `WorthyHabitsPinTests`, classes the tokens branch's targeted run did not include). Second ship check PASS at `112ef764`: iOS 2786 executed / 4 skipped / 0 failed, backend and Release build clean. `PaywallScreen.swift` carries no `#if`; flag sites 32; no gated file touched.


## 2026-09-28, later — floor 2786 → 2785 (ruling 3 of the founder's rulings file, register T addendum 29)

| Contributor | Lane commit | Δ | Tests |
|---|---|---|---|
| Revert of the manifesto-removal merge `bd47a488` on the founder's ruling "01–05 stay. Do not land `staged/remove-manifesto`" | `cf0e65d7` | −1 | −3 / +2 `func test` in `TitheTests` (the merge's +1, undone) |

2786 −1 = **2785**. A lowering, with its reason: the branch was landed under "approved. land all" at 08:0x and un-landed under the rulings file that arrived after; the tests that leave are the ones that branch added. Ship check on `cf0e65d7` recorded in STATUS.


## 2026-09-28, evening — floor 2785 → 2801 (email sign-in, register T addenda 29, 33, 34)

| Contributor | Branch commit | Δ | Tests |
|---|---|---|---|
| The email path's pure register, its copy, and the three `AuthService` entry points | `7f5342e6` | +6 | `EmailAuthRegisterTests` (6); four named mutants die |
| The sheet G2e, email on the threshold and on the gate, glass and quiet-tone pills, the DEBUG emulator switch; A8 reversed (`testTheOnlyShippedAuthRouteIsApple_A8` renamed `testTheShippedAuthRoutesAreAppleThenEmail_A8Reversed`, net 0) | `7a6f2459` | +9 | `EmailAuthSheetPinTests` (9) |
| What the emulator walk found: a visit starts clean | `42cd08d9` | +1 | `EmailAuthSheetPinTests.test_everyVisitAndEveryNewAddressStartsClean` |

2785 +16 = **2801**, the count the suite executed on the branch (`Executed 2801 tests, with 4 tests skipped and 0 failures`). The controller first wrote 2802 (an arithmetic slip: 17 counted for 16) and the gate refused it; corrected here before any commit carried the wrong number. `PaywallScreen.swift` carries no `#if`; flag sites 32; no gated file touched.



## 2026-09-29 — floor 2801 → 2875 (step 2: Home and the tab shell, register T addenda 36, 37)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Step 2, Tasks 1 to 12 and the final review's fix wave, 35 commits `830678ba..5a4af827` on `staged/step2-home-shell`: the drawn tab bar, dark-only, H9 rank, date header, destination resolver and her strings, per-state photographs, H1 and the D3 gate, H2/H2b v2 and B4 as a sheet, H3 to H12, Where it redirects, pill label 17 Medium, disabled pill at 55%, time left rounding up | `5a4af827` | +74 | new pins across `TabShellAccessibilityTests`, `HomeScreensPinTests`, `HomeCopyPinTests`, `RedesignHomeMappingTests`, `RedesignObligationFlowPinTests`, `FocusEnforcementTests`, `HomeViewTests`, `TithePrimitivesPinTests` and others; tests retired with the native tab bar's tile and writer (R10a/R10b, superseded by D1) replaced on the drawn bar |

2801 +74 = **2875**, the count the suite executed on the branch (`Executed 2875 tests, with 4 tests skipped and 0 failures`). `PaywallScreen.swift` carries no `#if`; flag sites 32; no gated file touched.


## 2026-09-30 — floor 2875 → 2876 (the days-left line on H2; exit-time gifts read Verified; register T addenda 40, 41, 42)

| Contributor | Branch commit | Δ | Tests |
|---|---|---|---|
| The days-left line on the H2 card too; H2b draws none (`11fe01c5`); a gift given at exit reads Verified (`504445e2`) | `1424afa8` | +1 | `HomeScreensPinTests` +1 (H2b draws no line); the card pin and `test_theWindowLineIsOnTheCardAndInTheSheet` inverted; the exit-gift pin renamed to Verified |

2875 +1 = **2876**, the count the suite executed on the branch (`Executed 2876 tests, with 4 tests skipped and 0 failures`). Flag sites 32; no gated file touched.


## 2026-09-30 — floor 2876 → 2937 (step 3, the session loop; register T addenda 44 to 47)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Step 3 built on two branches and merged (`0d121e0f`): photos; S1, S1h, S2, S3, S5, S6; the exit chain's destination; E1 to E9; M1, M2, M8 (founder conversions); compound goals; B4 additions; B7; U3; U7; the result relay; the final review's fix wave. `ab5b7afd..7d5dc2a5` on `staged/step3-setup` | `7d5dc2a5` | +61 | new pins across SessionLoopPinTests, RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests, RedesignObligationFlowPinTests, RedesignObligationMappingTests, SessionServiceTests, LinkedAccountStoreTests, HomeCopyPinTests, BrandFontTests and others; tests of retired code (the shield dial's progress, carryValue, hidesUnlockOptions, redirectLabel, the shipped fitness node gate) replaced or retired with dated notes |

2876 +61 = **2937**, the count the suite executed on the branch (`Executed 2937 tests, with 4 tests skipped and 0 failures`). Flag sites 32; the only gated changes are the converted M2 (SessionService) and M8 (SettlementService, digest moved in the same commit).


## 2026-09-30, night — floor 2937 → 2951 (step 3 picture fixes; register T addendum 48)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Her picture review: S5 foot and photo on short phones, Health-unverified to E9, S3 refusal at 16, sentence lines at 16, E1 tiles from the hero, E7 tracks paired, E6 unit, seeds, the Health expression mirror, labels-only pin, and T11 (every sheet and cover obeys the 100% text cap). `b7db39e5..92bad0f7` on `staged/step3-setup` | `92bad0f7` | +14 | pins in RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests, SessionLoopPinTests and the type-ceiling scan |

2937 +14 = **2951**, the count the suite executed (`Executed 2951 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `92bad0f7`: backend 153/153, Release build. Flag sites 32; no gated file.


## 2026-10-01 — floor 2951 → 3004 (U2, M4, P-165; register T addenda 45, 51, 53, 54)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| M4 earn-back restore (T1 to T3, T3b, M4F); U2 paused shield and End now (T4 to T6, U2F); the P-165 gift headline (T7); E7 unreadable (T7b, U2F); the whole-branch review fixes (FR). `02181ae6..465bb5ed` on `staged/u2-m4` | `465bb5ed` | +53 | SessionServiceTests, FitnessConsequenceTests, SessionLoopPinTests, RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests and others |

2951 +53 = **3004**, the count the suite executed (`Executed 3004 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `465bb5ed`: backend 153/153, Release build. Flag sites 32. Gated edits only in `SessionService` and `FitnessConsequenceService`, each named by the plan and covered by addenda 45, 51, 53 and 54.


## 2026-10-02 — floor 3004 → 3024 (her U2/M4 handoff: U2, E7, E8c; register T addenda 56, 57)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| U2 as her handoff draws it, the inline-app-name spike (off), E7's first-read signal and its reading / no-goal / timeout frames, E8c redrawn, accessibility and payments fixes, the SE photo give-way. `8ebdd856..8d82465d` on `staged/u2m4-handoff` | `8d82465d` | +20 | RedesignSessionLoopFlowPinTests, RedesignSessionLoopMappingTests, SessionLoopPinTests, FitnessConsequenceTests and others |

3004 +20 = **3024**, the count the suite executed (`Executed 3024 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `8d82465d`: backend 153/153, Release build. Flag sites 32; no gated file.
## 2026-10-02 — floor 3004 → 3026 (Philanthropy coming soon; register T addenda 55, 57)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Philanthropy drawn "Coming soon" and not selectable at launch: the launch constant, the resolver, the fork, S2, the Settings switcher, the recommendation card, S1 routing, the schedule/watch/calendar guards, the setup backstop, DEBUG capture aids, and the accessibility fixes. `8c6ff00b..5494a6bf` on `staged/philanthropy-soon` | `5494a6bf` | +22 | KillSwitchPathFilterTests, CalendarServiceTests, RedesignSessionLoopFlowPinTests and others |

3004 +22 = **3026**, the count the suite executed (`Executed 3026 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `5494a6bf`: backend 153/153, Release build. Flag sites 32; no gated file.


## 2026-10-02 — floor 3026 → 3046 (lane: her U2/M4 handoff and Philanthropy coming soon, both landed; register T addendum 58)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Merge `c7f4b31b` (her handoff, +20 over 3004) and merge `c8f66ba3` (Philanthropy coming soon, +22 over 3004) on `redesign-2026-09` | `c8f66ba3` | +20 over the higher branch floor 3026 | both branches' suites, combined |

3004 + 20 + 22 = **3046**, the count the lane suite executed (`Executed 3046 tests, with 4 tests skipped and 0 failures`). Lane ship check PASS at `c8f66ba3`: backend 153/153, Release build. Flag sites 32.

## 2026-10-03 — floor 3046 → 3064 (C-5: the app hears the witness's answer for every obligation a check carried; register T addendum 60)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| C-5 T1 to T4 and the review round, `a18941a8..c41fbb49` on `staged/c5` | `c41fbb49` | +18 | WitnessCheckServiceTests (+5), ObligationPolicyApplyOtherTests (+6), SettlementLiveAttestTests (+7) |

3046 + 18 = **3064**, the count the suite executed (`Executed 3064 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `c41fbb49`: backend 173/173, Release build. Flag sites 32. Gated files changed on her words "approve the C-5 plan": ObligationPolicy, SettlementService (digests moved in the same commits); WitnessCheckService joined the digest pin (D2).

## 2026-09-30 — floor 2876 → 2903 (Apple token revocation; register T addendum 49)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Apple re-confirms at deletion, the same-account check, the token revoke before the `deleteAccount` callable, the pure alert seam, one deletion at a time, the DEBUG `SettingsSeed` (`17ae7de2..f09842d0` on `staged/apple-revoke`) | `f09842d0` | +27 | `AppleTokenRevocationTests` and additions in `SettingsPinTests` |

2876 +27 = **2903**, the count the suite executed (`Executed 2903 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `f09842d0`: backend 153/153, Release build. No gated file, no `backend/` change, flag sites 32.

## 2026-10-07 — floor 3064 → 3091 (lane: Apple token revocation landed onto C-5 and S-1; register T addendum 64)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Merge `8044be9d` (Apple token revocation, +27 over its base 2876) on `redesign-2026-09` at floor 3064 | `8044be9d` | +27 | SettingsPinTests (AppleTokenRevocationTests and others) |

3064 + 27 = **3091**, the count the lane suite executed (`Executed 3091 tests, with 4 tests skipped and 0 failures`). Lane ship check PASS at `8044be9d`: backend 178/178, Release build. Flag sites 32. No gated file.

## 2026-10-09 — floor 3091 → 3097 (P-182 to P-185 in the app, and build 32; register T addenda 65, 66)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| Merge `39f9e2dc` (`staged/copy-p184`: P-184 E7 reading line, P-185 watch dimmed line, the watch caption wraps, P-182/P-183 marked FINAL) and `eb5ab52c` (build 32, no test change) | `eb5ab52c` | +6 | RedesignSessionLoopMappingTests (+4), KillSwitchPathFilterTests (+2) |

3091 + 6 = **3097**, the count the lane suite executed (`Executed 3097 tests, with 4 tests skipped and 0 failures`). Lane ship check PASS at `eb5ab52c`: backend 178/178, Release build. Flag sites 32. No gated file.

## 2026-10-09 — floor 3097 → 3099 (the opening 01–05 and 09 How it works, her board; register T addenda 67–69)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| `staged/opening` `895678ee..46eb42f3`: the opening rebuilt, 06–08 cut, 09 rebuilt, the holistic review's fixes | `46eb42f3` | +2 net | 12 prototype-opening pins and 1 prototype-09 pin retired with reasons; 15 added (OnboardingStatementBeatsPinTests, NavChromeGeometryPinTests, RedesignCorpusAccessibilityTests, ResequenceRoutingTests) |

3097 + 2 = **3099**, the count the suite executed (`Executed 3099 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `46eb42f3`: backend 178/178, Release build. Flag sites 32. No gated file. The first ship check on this branch (at `895678ee`) FAILED the floor (3092 < 3097) and was not answered by lowering it.

## 2026-10-11 — floor 3099 → 3109 (fidelity program Wave 2 on `staged/capture-and-tripwire`; STAGED, unlanded)

| Contributor | Branch | Δ | Tests |
|---|---|---|---|
| `staged/capture-and-tripwire` `ef5a3ae8..447348c5`: the router's node for the live intake, every debug seam classified, `capture-live.sh` held to those classes, the Release-reachability tripwire | `447348c5` | +10 | DebugScreenRouterPinTests 18 → 22 (+4), ConvergencePinTests 19 → 25 (+6); none retired |

3099 + 10 = **3109**, the count the suite executed (`Executed 3109 tests, with 4 tests skipped and 0 failures`). Ship check PASS at `447348c5`: backend 178/178, Release build. Flag sites 32. No gated file. The number was set to the arithmetic figure before the run and the run executed exactly it; each of the ten new tests is named as passed in the gate's own log. Each was also seen to fail first, before the implementation or on a swap mutant (the fidelity plan, "Mutants"). Correction to a commit message on this branch: `f259955f` says ConvergencePinTests gained 6 in that commit; it gained 5 there and 1 in `447348c5`.

**Re-measure when this lands.** Session A (`staged/entitlement`, TOS-004) lands first and adds tests to `ConvergencePinTests` too, so the lane's number after both is higher than either branch's. If its P3 has landed, the tripwire will also name one allowlist entry to lower (`PaywallView`, 1 → 0): lower it in the landing commit, never raise the others.

**LANDED 2026-10-11** (register §T addendum 71): merge `82620de1`. Lane ship check PASS there: `Executed 3109 tests, with 4 tests skipped and 0 failures`; backend 178/178; Release build; flag sites 32. The floor stays 3109. **Correction to the paragraph above, dated:** this landed before Session A, not after. The re-measure, and the `PaywallView` line if P3 is in it, therefore fall to Session A's landing.
