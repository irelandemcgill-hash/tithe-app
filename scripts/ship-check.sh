#!/usr/bin/env bash
# One command that answers: is this build shippable on the automated invariants?
# The human half lives in .planning/PRE-SHIP-CHECKLIST.md — this script does not
# and cannot judge those.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Clear stale logs so a failed tee (e.g. permissions) can't leave a prior
# run's clean-looking output on disk for the grep checks below to read.
# Per-run log paths: concurrent gates once clobbered each other via fixed
# /tmp names (2026-08-12 incident). The gate lock serializes runs; unique
# paths make even a lock violation non-destructive.
LOG_IOS="/tmp/tithe-$$-ios-tests.log"
LOG_BACKEND="/tmp/tithe-$$-backend-tests.log"
LOG_RELEASE="/tmp/tithe-$$-release-build.log"
rm -f "$LOG_IOS" "$LOG_BACKEND" "$LOG_RELEASE"

# iPhone 17, deliberately. The founder runs the app on iPhone 17 Pro; a running
# app instance holds the Firestore LevelDB lock and crashes a concurrent test run.
SIMULATOR="${TITHE_SIM:-iPhone 17}"
DEST="platform=iOS Simulator,name=$SIMULATOR"

# A dedicated DerivedData, deliberately NOT Xcode's default for this checkout.
# 2026-08-09: the default instance served phantom "There is no XCFramework found"
# errors on incremental Release builds — files verifiably on disk, XCBBuildService
# state poisoned by a day of concurrent worktree builds and mid-build kills, and
# the poison survived full DerivedData deletion because daemon/global state is
# keyed to the path. A cold-then-incremental probe in an isolated path was green
# both times. Isolating the gate from the GUI's instance costs one cold build the
# first time and removes the shared-state failure class permanently. CI is
# unaffected (fresh runner either way). Override with TITHE_DD if needed.
DERIVED_DATA="${TITHE_DD:-$HOME/Library/Developer/Xcode/DerivedData/tithe-shipcheck}"
# COMPILATION_CACHE_ENABLE_CACHING=NO: -derivedDataPath does NOT isolate the
# shared compilation cache — a concurrent worktree's uncommitted sources poisoned
# a gate with symbols that exist nowhere in the gated tree (2026-08-13 incident:
# 554/5 false FAIL citing a sibling lane's file). Hermetic verdicts require it.
XCB=(-derivedDataPath "$DERIVED_DATA" COMPILATION_CACHE_ENABLE_CACHING=NO)

# Test-count floors.
#
# A suite that runs nothing reports "Executed 0 tests, with 0 failures" — a line
# that looks clean and proves nothing. That state is reachable by accident: a
# scheme's TestAction entry flipped to skipped="YES", a stray -only-testing left
# in a command, a future .xctestplan that omits a target, a jest config whose
# testMatch stops matching. This lane exists *because* a green suite once proved
# nothing, so the gate refuses a suite that quietly shrank.
#
# These are FLOORS, not exact counts. Adding tests never requires editing this
# script; removing them fails loudly and forces a deliberate decision. Lower a
# floor only in the same commit that deletes the tests, and say why.
#
# Known limit: xctest's "Executed N tests" counts XCTSkip-ped tests in N, so the
# iOS floor catches tests that were never *scheduled* — not a test that skips
# itself at runtime. That case shows up in the "with K tests skipped" clause the
# summary line prints alongside the count.
# 2026-08-09 merge: 666 (surface-lane T1) + 5 (HealthReadVerificationFreshnessSeamTests) = 671
# 2026-08-09 surface-lane T2 (reclaimed hero, R4): +30 = 701
#   17 LedgerNarrativeTests   — the reclaimed figure, the movement units, the delta rule
#    3 DashboardLedgerOrderTests — #36b, the R3 three-peer order
#    5 LedgerDisplayStateTests   — #36d, unreadable outranks empty
#    5 ConsequenceStoreTests     — #36a, the shared predicate + the single-decode read
# 2026-08-09 review follow-up: +1 = 702 (whole-minute focus totals reach the hero
#   intact — the focusHours round trip rendered exactly 65 minutes as "1h 4m")
# 2026-08-10 onboarding-purge (the phantom "Complete." on a fresh install): +5 = 707
#    2 ScenePhaseReconcileSeamTests — the founder's full mid-session key shape
#      purged when onboarding is incomplete, and its control (the same keys past
#      onboarding still auto-complete, which is what forbids "purge always")
#    2 WatchStartSeamTests           — BlockedApps.selectionIsUsable's onboarding
#      term, and its control
#    1 SessionCompleteCopyTests      — "1 minute" / "25 minutes" agreement
# 2026-08-10 onboarding-purge review follow-up: +2 = 709 (the calendar entry
#   point — CalendarService.triggerIfAllowed never reads BlockedApps, so the
#   onboarding term had to move to the startSession chokepoint; refusal + control)
# 2026-08-10 Family Controls error surfacing (task #41): +14 = 723
#   FocusAuthorizationFailureSeamTests — the FamilyControlsError → bucket mapping
#   (8-case table + 3 mutant guards + non-FC control), the log diagnostics that
#   make a device walk reproducible, and the copy pins that keep the four buckets
#   saying four different things. The throw → lastFailure wiring stays review-only:
#   AuthorizationCenter.shared is a non-injectable system singleton.
# 2026-08-10 review closeout: +3 = 726 (FocusAuthorizationPrompt.next — the
#   session-setup alert's state transition, extracted from the view when the Bool
#   re-arm was found droppable mid-dismiss. Pure, so it is table-tested; the
#   SwiftUI presentation it feeds stays review-only.)
# 2026-08-10 design-coherence lane (type consolidation, H6): +7 = 733
#   BrandFontTests grew from 1 test to 8 when the app's three type helpers were
#   consolidated onto one layer. The new ones pin that layer: the four face
#   constants resolve to BUNDLED faces and carry their exact PostScript names
#   (incl. the genuinely-truncated "NeueHaasDisplay-Mediu"); all 65 tokens across
#   the ramp resolve to one of those faces at their shipped size and text style;
#   the four deliberate Font.system ICON tokens are pinned so that exemption
#   cannot quietly grow; the deprecated AppFont/FocusHomeType names still reach
#   the canonical namespace; the FocusHome size->TextStyle ramp is pinned on both
#   sides of every boundary; and the three role names that COLLIDE between the two
#   fixed ramps are asserted to stay DISTINCT, since flattening them would
#   silently resize ~130 call sites.
#   Mutation-verified: pointing TitheTypography.bodySmall at Font.system(size: 16)
#   fails testEveryTypeTokenResolvesToABundledBrandFace on NamedProvider vs
#   SystemProvider — the exact silent-fallback the audit called the "gave up on
#   typography" tripwire.
# 2026-08-10 design-coherence review closeout: +4 = 737
#   The growth guard the previous entry CLAIMED did not exist: the table was
#   compared to a hardcoded copy of its own length, which caught deleted rows and
#   was blind to ramp additions (a reviewer added a Font.system token and the
#   suite stayed green). TitheTypography now carries a token REGISTRY next to its
#   declarations, and the suite walks it:
#    1 testCharacterizationTableCoversExactlyTheRegistry — a registered token with
#      no characterization row fails; adding a row forces naming a bundled face
#    1 testIconExemptionListIsExactlyTheFourSymbolTokens — the Font.system
#      exemption asserted BY NAME so it cannot grow by accident
#    2 testColourRolesResolveIn{Light,Dark}Mode — resolved-RGBA pins for all ten
#      colour roles from the raw-literal sweep, both modes. Characterization pins
#      for the design-landing period: when the founder's screens change a value,
#      UPDATE the expectation in the same commit. A drift should be a red test.
#   Mutation-verified: registering a Font.system token fails the coverage test
#   (["bodyTiny"] != []); shifting moduleCardFill dark #2D2824 -> #2D2825 fails
#   the dark pin with the exact hex diff. Residual, stated in both the design file
#   and the test: a token added and never registered still evades — statics do not
#   enumerate in Swift, so adjacency is the mitigation, not a proof.
# 2026-08-11 spec-alignment lane (UI spec deltas B1/B2/B4/B5/B8/B9): +7 = 744
#   Copy pins moved rather than grew for B2, B5, B8 and B9 — those are deliberate
#   updates to existing assertions. The additions are all mutation-verified:
#    4 LedgerNarrativeTests    — the reclaimed block stacks rather than joining on
#      a middle dot; the delta chip names the month it ACTUALLY compared against
#      (incl. across a year boundary, which a "current month minus one" cannot
#      produce) and tracks its fixture; the week case keeps the relative word
#    3 SessionCompleteCopyTests — the terminal headline is the session's own
#      duration in the house format, and the partial line reads both figures
#   Mutation-verified: reading the wrong window edge for the month renames every
#   monthly chip ("from June" for a May comparison); restoring " · " to the
#   separator fails the stacking pin; printing elapsed on both sides of the
#   partial line fails on "1h 35m of 1h 35m".
# 2026-08-11 spec-alignment closeout: +2 = 746
#   MiddleDotBanTests — the product-wide source sweep for UI spec §8.2's hard
#   rule. The lane it closes swept the rule by grepping the GLYPH and declared
#   the app clean; PresetsManagementView wrote the same character as the ESCAPE
#   "\u{00B7}" and shipped "45 min · 3 apps" on every saved-preset row. The guard
#   lexes every Swift file under the shipping source roots into code/comment/
#   string zones and rejects both spellings outside comments, so the rule is
#   guarded where it actually applies instead of on four strings of one surface.
#    1 testNoMiddleDotReachesAnyShippingUIString — the sweep itself
#    1 testTheSweepDetectsBothSpellingsAndSparesComments — the lexer's own pins:
#      both spellings caught, nested block comments and a "//" inside a string
#      handled, interpolation re-entered and exited
#   Mutation evidence is the bug itself: on the tree before the one-line fix the
#   sweep failed naming "Tithe/Screens/PresetsManagementView.swift:64 — middle
#   dot, written as an escape", and passed after it, with all 11 legitimate
#   comment hits untouched in both runs.
# 2026-08-12 design-implementation Slice A (token bridge + tab shell): +10 = 756
#   TitheTabsThemeTests — characterization pins for the web→Swift bridge of the
#   founder's comp ("Tithe Tabs.dc.html"). The bridge carries 28 colour roles
#   (25 adaptive + 3 photo-override) and only four have call sites in this
#   slice; the other 24 are what Slices B–F
#   consume, and an unused token is precisely the one that drifts unnoticed.
#    2 testThemeRolesResolveIn{Paper,Espresso}Mode — resolved-RGBA pins for all
#      25 adaptive roles in BOTH modes, keyed to THEME's own names so the table
#      diffs against the comp by eye
#    1 testPhotoOverrideRolesAreIdenticalInBothModes — the three tab-bar-over-
#      photograph values, pinned as NON-adaptive (THEME applies them in both)
#    1 testR8CanonicalAnchorReplacedTheCompsWarmEspresso — ruling R8 is the one
#      place the bridge does NOT transcribe the comp literally (THEME's #2B1F14 /
#      rgba(43,31,20,α) family carries the canonical #1E1515 / rgba(30,21,21,α),
#      alphas preserved), so a future agent handed the comp again and
#      re-transcribing it faithfully fails here and is sent to read the ruling
#    2 testEveryTabSymbolResolvesToARealSFSymbol / testTabSymbolMappingIsThe... —
#      a wrong SF Symbol name renders a BLANK tab rather than throwing; and the
#      comp→symbol mapping is pinned by name and order because two of the five
#      changed and both went to the founder (Clarity sparkles→waveform by
#      founder ruling from a rendered comparison — chart.bar was the review-era
#      stand-in — and Settings person.crop.circle→slider.horizontal.3,
#      founder-confirmed)
#    2 testTabLabelUIFont... — UITabBarAppearance takes a UIFont, and
#      UIFont(name:) returns nil for an unbundled face, which would silently drop
#      the bar's labels to the system face; plus the UIKit font and its SwiftUI
#      twin (TitheTypography.tabLabel) asserted to stay one role
#    2 testTabBarAppearanceCarriesTheCompTreatment / testAllThreeLayout... — what
#      the appearance actually produces in both modes (tint, hairline, idle vs
#      active, face, the comp's 0.06em kern), and that the inline/compact layouts
#      were configured too, not just the stacked one an iPhone pass exercises
#   BrandFontTests stays at 12 tests: `tabLabel` was added to the ramp registry
#   and to the characterization TABLE, which the existing tests walk.
#   Mutation-verified: paper `ground` #FAF8F0 -> #FAF8F1 fails the paper pin with
#   the exact hex diff; espresso `tabIdle` 0.68 -> 0.69 fails the espresso pin AND
#   both appearance assertions, which is the evidence that the token is what
#   actually reaches the shipped bar rather than a parallel value.
# 2026-08-12 monthly-standard lane (founder ruling R7): +19 = 765
#   The member-set monthly standard — the §8.13 module rebuilt as a real
#   feature. The app once shipped a Home progress bar against a "60-hour
#   standard" that no setting and no member ever chose; it was deleted in the
#   reclaimed-hero rebuild, and most of this coverage exists so it cannot come
#   back by a different route.
#    8 OnboardingStoreTests — the storage half: an absent key reads as UNSET
#      rather than as `double(forKey:)`'s silent 0; the band clamps on save and
#      on load in both directions (0 and -40 to the floor, 10,000 to the cap);
#      whole-hour rounding; nil-clears-to-unset, which is what "remove my
#      standard" means; the task-#42 deletion-inventory purge; and the dial's
#      step lattice, extracted from the view so it can be tabled.
#   11 LedgerNarrativeTests — the computation: nil standard produces NO module
#      even with a full month of real focus behind it; the parameter defaults
#      to absent so a call site that forgets it cannot fabricate; §8.13's
#      worked example (42 / 60 hours, 18h remaining); truncation rather than
#      rounding at 59h 59m; the exactly-met form; the OVER case, where
#      `progress` stays uncapped and only `displayProgress` clamps; nil for
#      every period except .month; the module and the hero counting the same
#      seconds; the singular hour noun at the floor; a bar that rounds to zero
#      refused; and the register sweep over all three remainder forms plus the
#      Settings chrome.
#   Mutation-verified: returning a module for a nil standard (any substituted
#   figure — the policy floor, the comp's 60, a rounded average of the member's
#   own hours) fails testMonthlyStandardIsNilWhenTheMemberHasNotSetOne, which is
#   the fabricated-60-hours bug itself; rounding reclaimed seconds instead of
#   truncating fails the 59h 59m pin on "60 / 60 hours" / "Standard met";
#   clamping `progress` at the source fails the over case on 1.0 vs 1.1166;
#   dropping the `period == .month` term renders a monthly bar against a week;
#   and swapping the `object(forKey:)` guard for a bare `double(forKey:)` fails
#   the empty-store read with 0.0 instead of nil.
# 2026-08-12 monthly-standard review closeout: +1 = 766
#   The cap end of `MonthlyStandard.make`'s belt. The constructor's doc claimed
#   it holds if a future caller bypasses the store's clamp, but only the zero
#   end was guarded — make(standardHours: 10_000, ...) sailed through and
#   rendered "10 / 10000 hours". `make` now clamps into MonthlyStandardPolicy's
#   band on both ends.
#    1 LedgerNarrativeTests — testMonthlyStandardClampsAnOutOfBandBarToThePolicyCap:
#      10,000 in renders against 300 (figures, remainder, and fraction all pinned).
#   Mutation-verified: removing the band clamp fails the pin on the raw 10,000
#   ("10 / 10000 hours", standardHours 10000 != 300).
# 2026-08-12 MERGE NOTE: tabs-foundation (+10) and monthly-standard (+19+1)
#   landed on the same base of 746. A merge that takes either side's floor
#   silently lowers the gate; the floor is the SUM of both lanes' deltas:
#   746 + 10 + 20 = 776. The gate run on the merge commit must land exactly
#   here.
# 2026-08-12 imagery slots (founder ruling R9): +22 = 768
#    8 ImageryTruthOrderTests    — the fallback chain, every rung and every
#      descent into it: remote wins and is cached; a failed download, bytes
#      that do not decode, and an unreachable manifest each fall to the cache;
#      a cold cache falls to the bundled default; prime() resolves every slot
#      with no network; a 4-row table asserts the ORDER rather than the
#      branches; refresh() is debounced to one manifest read per window.
#    3 ImageryManifestTests      — the console-edited document: a well-formed
#      field (whitespace included, because that is what a paste looks like),
#      12 malformed shapes that must yield nil rather than crash, and the
#      field name matching the slot name the founder actually types.
#    4 ImagerySlotRegistryTests  — every slot has a contract; every bundled
#      default resolves out of the asset catalog (the same tripwire posture as
#      testBundledSeedDecodesAllEightPieces); the contract's aspect/focal/
#      scrim/default values pinned literally.
#    6 ImageryScrimTests         — the legibility guarantee as pure maths: the
#      ramp holds at or above the measured AA floor (0.62, the alpha at which
#      cream #FAF8F0 on espresso #1E1515 clears 4.5:1 over a WHITE photograph)
#      everywhere content is allowed to sit, sampled at 1000 points per scrim.
#    1 ImageryCachePurgeTests    — account deletion removes the cache
#      directory, and doing it twice does not throw.
#   Mutation-verified, three mutants, each reverted by inverse edit:
#     M1 remote fails -> publish blank instead of descending to the cache:
#        killed by 6 tests.
#     M2 cache cold -> publish blank instead of descending to the bundled
#        default: killed by 4 tests.
#     M3 rungs reordered so the cache is consulted before the remote (a
#        rotation never reaching a member with a warm cache): killed by
#        testTruthOrderPrefersRemoteThenCacheThenBundled — "remote ok, cache
#        warm: expected remote", got cached. M1 and M2 are the blanking
#        mutants R9 exists to forbid; M3 is the one that fails silently.
# 2026-08-12 imagery-slots closeout (review: the system rendered nothing while
#   claiming it shipped): +10 = 778. welcomeBackdrop is now MOUNTED on
#   Screen1_Thesis — the first live call site — and homeHero is honestly
#   REGISTERED, NOT MOUNTED (Slice B), with fetching gated per-slot. The
#   truth-order fixtures moved to welcomeBackdrop for that reason. Additions:
#    5 ImageryTruthOrderTests    — an unmounted slot costs ZERO fetches and
#      publishes no resolution; the debounce window is literally 30 minutes;
#      a failed manifest fetch does not start the window (offline retries
#      every foreground — deliberate); a byte-identical re-download keeps the
#      resolution's content identity stable (the cross-fade key, so no alpha
#      dip for a non-change); corrupt cached bytes are EVICTED on decode
#      failure, then descend to the bundle.
#    3 ImageryDownloadCeilingTests — the per-image ceiling now bites BEFORE
#      buffering (collectWithinCeiling is generic so this is testable without
#      a network): declared oversize refused reading 0 bytes; undeclared
#      oversize aborted mid-stream having consumed <= ceiling; exact-ceiling
#      body delivered intact.
#    1 ImageryScrimTests          — the AA floor recomputed from the LIVE
#      palette constants (espresso800, heroTextPrimary, AppColor.cream), not
#      trusted from the comment, with a tightness check so a palette ruling
#      breaks the suite instead of silently invalidating 0.62. (The comment's
#      hand figures were corrected: 4.41/4.72, not 4.45/4.76.)
#    1 ImagerySlotRegistryTests   — the mount inventory as a literal: exactly
#      welcomeBackdrop is mounted today. (Also: the vacuous aspect test that
#      only asserted CGFloat Equatable was replaced by one pinning the ratio
#      as load-bearing contract data; net count unchanged by that swap.)
#   Mutation-verified, ten mutants, each reverted by inverse edit:
#     M1  resolveAll iterates allCases ignoring `mounted`: killed by
#         testAnUnmountedSlotCostsZeroFetches (homeHero URL downloaded).
#     M2  declared-length refusal dropped: killed — 9 bytes consumed, not 0.
#     M3  buffer-whole-then-check (the reviewed bug): killed — 10,000 bytes
#         consumed, not <= 65.
#     M4  legibilityFloor 0.62 -> 0.50: killed by the live-palette recompute
#         (3.21:1 and 3.14:1 against 4.5).
#     M5  refreshInterval widened to a year: killed (31536000 != 1800).
#     M6  lastManifestFetch stamped unconditionally: killed — the offline
#         foreground stopped retrying (1 fetch where 2 were required).
#     M7  content identity minted per resolve (UUID): killed — byte-identical
#         refresh changed identity.
#     M8  corrupt-cache eviction skipped: killed — removals [] and the bytes
#         still on disk.
#     M9  homeHero flipped to mounted: killed by 3 tests (inventory pin,
#         contract pin, zero-fetch cost).
#     M10 ratio-blind Geometry equality: killed — aspect(1.5) == aspect(4/3)
#         waved through.
# 2026-08-12 MERGE NOTE (2 of 2): imagery-slots (+22+10) joins tabs-foundation
#   (+10) and monthly-standard (+19+1), all off base 746. Sum of every lane's
#   delta: 746 + 10 + 20 + 32 = 808. The gate on this merge commit must land
#   exactly here; taking any one branch's literal silently lowers the gate.
# 2026-08-12 design-implementation Slice C (Schedule tab states): +5 = 761
#   ScheduleStateCopyTests (in ScheduleServiceTests.swift — same domain, and no
#   file-system-synchronized groups makes a new file pbxproj surgery) — the
#   Schedule tab's four-state register (spec §19; comp `scheduleState`).
#    1 testDisplayStateTable — the pure selection function's whole truth table:
#      unreadable > permission-needed > empty > normal
#    1 testCalendarPermissionMissingTable — sync-on + short-of-.fullAccess is
#      the missing fact; sync-off never is, whatever the OS says
#    1 testEmptyAndUnreadableSentencesAreDistinctAndPinned — "no schedules" and
#      "can't read them" pinned verbatim and asserted distinct (from each other
#      AND from Ledger.unreadable, a different store)
#    1 testPermissionStateSharesTheSettingsCopySource — the tab state's title
#      and action ARE CopyBank.CalendarSync's denied constants; only the
#      tab-specific body line is new, pinned beside them
#    1 testRuleLineGrammarTable — comp ruleLine register: nil for no enabled
#      schedules (§2.3), singular/plural verb, no Oxford comma, and the comp's
#      exact three-name line reproduced
#   Mutation-verified, 8 mutants, each applied/observed/reverted by inverse
#   edit: (1) empty<->unreadable arm swap dies naming "the empty<->unreadable
#   collapse (audit history)" in BOTH directions; (2) permission arm deleted
#   dies on both permission rows; (3) syncEnabled conjunct dropped dies on the
#   sync-off rows; (4) is/are swapped dies on all three grammar rows; (5)
#   Oxford comma inserted dies on the two- and three-name pins; (6) empty-list
#   sentence instead of nil dies on the §2.3 pin; (7) unreadable sentence set
#   to the empty title dies on distinctness AND the verbatim pin; (8) truncated
#   scheduleTabDeniedBody dies on its pin.
# 2026-08-12 Slice C review closeout (permission-needed demoted to a banner): +1 = 762
#   The reviewer's ruling: this tab renders SwiftData schedules, calendar access
#   governs a different feature, so the takeover blanking a working board was an
#   incomplete comp adaptation. displayState collapsed to THREE screen states
#   (unreadable > empty > normal — the empty<->unreadable both-directions mutant
#   still dies) and the permission fact now feeds one derived banner flag,
#   ScheduleMonthView.showsCalendarPermissionBanner, rendered as a persistent
#   non-dismissible banner above the board in normal AND empty.
#    1 testCalendarPermissionBannerTable — the banner fact's whole table (shown
#      in normal+empty when the permission fact holds, never otherwise, absent
#      in unreadable — documented choice) plus the sync-off row composed
#      through isCalendarPermissionMissing
#   testDisplayStateTable shrank to the three-state contract (same test, count
#   unchanged); testPermissionBannerSharesTheSettingsCopySource re-pins the
#   body line, which grew the second exit ("or turn off Sync with Calendar in
#   Tithe's Settings") for the member who revoked access deliberately.
#   Mutation-verified: (a) empty<->unreadable arm swap dies in both directions;
#   (b) syncEnabled conjunct dropped dies in the truth table AND the composed
#   banner row; (c) banner suppressed in .empty dies on the empty row of the
#   banner table; (d) second-exit clause truncated from the body dies on its pin.
# 2026-08-12 MERGE NOTE (3 of 3): schedule-states (+5+1) branched at the
#   Slice A merge (base 756) and lands on a branch already carrying
#   monthly-standard and imagery. Sum of every lane's delta over base 746:
#   746 + 10 + 20 + 32 + 6 = 814. The gate on this merge commit must land
#   exactly here.
# 2026-08-12 flow-splash lane (board comp "Tithe Splash", D2/C7): +7 = 815
#   SplashViewTests — the splash's two pure decisions, pinned away from the view:
#    4 the 800ms indicator rule (SplashIndicatorRule) — a fast launch shows NO
#      indicator, with the comp's strict > boundary pinned at exactly 800ms;
#      reveal at 801ms with fill measured from the REVEAL, not from boot; the
#      2.6s ramp sampled at a quarter and half; and a full track that leaves
#      rather than lingers, clamped so a late reader never sees 3.5 bars.
#    3 the boot handoff (SplashHandoff) — past onboarding the splash HOLDS until
#      the Keychain auth restore answers (currentUser == nil is ambiguous there);
#      the two synchronous gates (.ephemeral store, onboarding incomplete)
#      never wait on it — those are D2's fast launches; and the hold is BOUNDED
#      (review closeout): the app's only fail-closed gate releases at the 3s
#      ceiling onto Gate 2's sign-in rather than hanging on a restore that
#      never answers, with the ceiling itself pinned so it cannot quietly grow.
#   Mutation-verified, seven mutants, each reverted by inverse edit: dropping
#   the 800ms gate turns the indicator on at 0s and fails the fast-launch test
#   by name; > -> >= fails the same test at exactly 0.8; 2.6 -> 26 fails both
#   ramp samples; dropping the clamp fails the late read on 3.538 != 1.0;
#   handoff ignoring the restore fails the returning-member hold; dropping the
#   ephemeral short-circuit fails the synchronous-gates row; dropping the
#   watchdog term fails the fail-closed-hold test by name.
# 2026-08-12 MERGE NOTE (flow-splash x Slice C): integration landed Slice C
#   (+6, floor 820 off the 814 this lane carried mid-flight) after this lane
#   branched. A merge commit's floor is the SUM of every lane's delta off the
#   shared 808 base: 808 + 7 + 6 = 821 — taking either branch's literal
#   silently lowers the gate.
# 2026-08-12 MERGE NOTE (4): flow-splash (+6+1) branched pre-Slice-C off the
#   3-lane base. Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 = 821. Gate on this merge commit must land
#   exactly here.
# 2026-08-12 R10a/R10b active-tab tile + option-C labels: +4 = 780
#   TitheTabsThemeTests grew from 10 to 14:
#    1 testAppearanceCarriesTheTraitAdaptiveTile — the R10a tile is installed,
#      trait-adaptive, .alwaysOriginal, at TabBar.tileSize (this pin caught a
#      real bug in review: scale-free trait registration degraded the 64×34pt
#      tile to 192×102pt).
#    1 testTileFillAndStrokeCarryTheRulingInBothModes — tile pixels sampled
#      through the appearance object, flattened over each mode's bar composite.
#    1 testIdleTitlesAreHiddenAndActiveTitlesVisiblePerR10b — clear idle /
#      tabActive active titles across all three layout appearances, both modes.
#    1 testTabTitleHelperRendersTheTitleOnTheActiveTabOnly — the SwiftUI half
#      of R10b (empty idle title strings; iOS 26 ignores the appearance half).
#   The pre-existing role-pin table walks also grew three R10a rows
#   (tabActive, tabActiveTileFill, tabActiveTileStroke) — rows, not tests.
#   Mutation-verified (5 mutants, each killed): tabActive espresso +1 unit;
#   tile fill espresso alpha 0.07→0.08; tile stroke paper +1 unit (forced the
#   exact/±1 tolerance split in the pixel test); idle title clear→tabIdle;
#   title helper ignoring isSelected.
# 2026-08-12 R10a/R10b review closeout (C1 + minors): +3 = 783
#   1 TabShellAccessibilityTests.testEveryTabBarItemExposesANonEmptyAccessible-
#     NameInBothSelectionStates — review C1's mandatory pin. The commit above
#     claimed ".accessibilityLabel keeps VoiceOver names"; review PROVED the
#     modifier never reaches the UITabBarItem (five placements, all inert), so
#     with R10b's empty idle titles four of five tabs had NO accessible name
#     (WCAG 4.1.2 on primary navigation). The fix is TabBarItemAccessibility-
#     Writer (TitheTabShell.swift), which writes the live items directly; the
#     pin hosts the REAL TitheTabShell in a UIHostingController (the review
#     probe's shape) and asserts every UITabBarItem's accessible name in both
#     selection states of an idle→active flip.
#   1 TabShellAccessibilityTests.testTagAndIsSelectedIndexAgreeOnEveryTab —
#     review M3: each tab's .tag(n) and its `isSelected: selectedTab == n`
#     are independent literals; the table walks all five selections against
#     the live bar and requires the R10b title to land on exactly the
#     selected item.
#   1 TitheTabsThemeTests.testTileFillEspressoIsExactlyCardFillEspresso —
#     review M1: the bridge doc's "cardFill's espresso construction EXACTLY"
#     made true in the suite, not just in prose.
#   testAppearanceCarriesTheTraitAdaptiveTile also grew the review-M2
#   assertions (2× variants registered, dark variant's scale) — lines, not
#   tests.
#   Mutation-verified (4 mutants, each killed — table in the DONE report):
#   label-setting walk removed from TabBarItemLabelerView.apply() (four of
#   five tabs lose their accessible name — the reviewer's probe result,
#   reproduced by the pin); Clarity's isSelected index swapped 2→3 (M3 table
#   fails in both directions); the 2 deleted from
#   makeSelectionIndicatorImage's scales loop (nearest-match hands 2× traits
#   the 3× raster); tabActiveTileFill espresso alpha 0.07→0.08 (kills M1's
#   coupling assertion alongside the role pin).
# 2026-08-12 MERGE NOTE (review I3): integration is at 814; this lane's delta
#   off the 776 base is +7 (R10a/R10b +4, review closeout +3). A merge that
#   takes either side's floor literal silently lowers the gate; the merged
#   floor is the SUM of integration and this lane's delta: 814 + 7 = 821,
#   never either literal. The gate run on the merge commit must land exactly
#   there.
# 2026-08-13 MERGE NOTE (5): active-tile (+4+3) branched pre-splash off the
#   3-lane base (776). Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 + 7 = 828. Gate on this merge commit must
#   land exactly here; taking any branch literal silently lowers the gate.
# 2026-08-12 flow-manifesto (flow board 03, five-beat manifesto): +17 = 831
#   ManifestoTests.swift — the surface's pure seams; the view (cross-fade,
#   beat-in rise, layout) stays review-only per the house convention.
#    4 ManifestoCopyTests — every beat sentence verbatim (founder-authored;
#      transcription drift is a copy defect); the D3 RULED closer ("You
#      already know what it's worth. Now reclaim it.") pinned FOR and the
#      comp's typo'd fallback pinned AGAINST; beat 5's three lines AS the
#      R3 method order (Future → Fitness → Philanthropy); Skip / Continue /
#      "Set the terms" (D5 clears the wording for this surface).
#    8 ManifestoFlowTests — the comp's per-sentence weights (500/400) and
#      the | / || gap notation as one table; each beat on its OWN R9 slot in
#      order; Skip lands on the FINAL beat; advance walks 0..4 and clamps;
#      previous clamps at 0 where the chevron does not exist; tap-any-dot
#      jumps and clamps; the CTA morphs (outline "Continue" -> filled cream
#      "Set the terms") only on the last beat; dot geometry 22x5@1.0 vs
#      5x5@0.34 with "Beat N of 5" labels.
#    4 ManifestoSlotContractTests — the five D12 slots share the manifesto
#      contract (fill, center focal, own bundled default, .manifestoWash,
#      MOUNTED); the wash never thins below the board's 0.56 anywhere (1000
#      samples) and is FLAT 0.56 through the copy field; the ramp's bottom
#      is the comp's separate bottom gradient folded exactly (0.802 at the
#      edge, linear through 0.681 at the band's midpoint); the AA-LARGE
#      guarantee recomputed from the live palette (28pt white beat copy over
#      the 0.56 wash on a pure-white photograph), with the 17pt closer's
#      shortfall vs AA-normal bounded on BOTH sides so the recorded judgment
#      cannot silently go stale.
#    1 ManifestoOnboardingScreenTests — .manifesto frozen at rawValue 22
#      (tail append), self-chromed, no config progress bar. Flow WIRING is
#      deliberately absent: NEEDS_CONTEXT (no sign-in -> permissions edge
#      exists in the current flow) — see the lane report.
#      [2026-08-13: the NEEDS_CONTEXT hold was superseded by founder ruling
#      D14 — the manifesto is wired onto the sign-in -> permissions edge;
#      see the flow-resequence entry (933) below. History kept as written.]
#   Mutation-verified, 6 mutants (M1-M6 in the file header), each applied,
#   observed killing the named test, reverted by inverse edit: the closer
#   reverted to the comp's typo; beat-5 lines shuffled; skipTarget 0; the
#   wash ramp zeroed (the unguarded-image mutant); the CTA morph dropped;
#   a beat slot registered unmounted.
# 2026-08-13 flow-manifesto review closeout (APPROVE + D17): +1 = 832
#   D17 (founder): the closer renders at the BEAT copy size — 28pt, sentence
#   case, weight 400 (supersedes the comp's 17px; wash stays 0.56). At 28pt
#   the closer is WCAG LARGE text, so the two-sided legibility tripwire in
#   testTheBeatCopyClearsAALargeOverTheWorstPhotograph now reads it against
#   the large-text threshold (3.426:1 >= 3.0 passes AA-large; still pinned
#   below 4.5 so a change that clears AA-normal outright flags the stale
#   record instead of passing silently).
#    1 ManifestoSlotContractTests — testTheCloserRendersAtTheBeatSizePerD17:
#      the size is contract (below 24pt the closer stops being large text
#      and the classification the tripwire asserts becomes false).
#   Also in the closeout, review items: .contentShape(Rectangle()) on the
#   dots and the back chevron so the pinned 44/48pt targets are the real hit
#   regions (SettingsView:1235 precedent); PressOpacityStyle on all four
#   controls; the manifestoWash judgment record now names what the recolor
#   discards (the comp's cool blue-grey bottom edge); stray §-tags dropped
#   in favor of R3.
#   Mutation-verified: M7 closer size reverted to 17 — killed by the D17
#   size pin by name, reverted by inverse edit.
# 2026-08-13 MERGE NOTE (6): flow-manifesto (+17+1) branched at 07db6ea
#   (base 814). Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 = 846. Gate must land exactly here.
# 2026-08-12 flow-signin lane (02·Threshold — comp `Tithe Sign In.dc.html`): +8 = 822
#   The sign-in surface restyled to the founder's threshold: the `signinBackdrop`
#   R9 slot (mounted, `.signinThreshold` scrim), the two-route threshold, and the
#   Apple-only panel. What the coverage exists to hold:
#    7 SignInThresholdTests — the A8 GATE (`shippedAuthRoutes == [.apple]`,
#      failing with the ruling's name if anyone ships the comp's email+password
#      form without an A8 reversal); the panel kicker naming the route that
#      opened it; the view-dependent Apple labels ("Create with Apple" /
#      "Continue with Apple", F5) and the preserved signed-in "Continue";
#      the threshold action labels; the about headline verbatim; and the
#      D10-confirmed trial-terms line pinned verbatim ("Fourteen days, then
#      $9.99 a month or $79.99 a year. All are invited. Not all will stay.").
#    1 ImageryScrimTests — the `.signinThreshold` scrim held to the comp it
#      transcribes: flat 0.56 wash, the 300pt bottom gradient's knee at
#      1 − 300/874 = 0.6568, the composited foot 1−(0.44)(0.38) = 0.8328
#      (alphas preserved; colour R8-spirit recolored at the site), and the
#      photographic band's 0.74 boundary already holding the AA floor.
#   Extended in place (count unchanged): the mount inventory is now
#   [.welcomeBackdrop, .signinBackdrop]; the contract pins carry the signin
#   block; the dissolve test pins the new scrim's nil; the floor/monotonic/
#   clamp sweeps walk all three scrims; BrandFontTests characterizes the two
#   new Futura threshold tokens via the existing table walk.
#   Mutation-verified, seven mutants, each applied/observed/reverted by inverse
#   edit: M1 email route shipped (the A8 mutant) dies naming A8; M2 "$8.99"
#   dies on the D10 verbatim pin; M3 kicker arms swapped dies in both
#   directions; M4 pane-blind Apple label dies on "Create with Apple"; M5
#   signed-in Continue dropped dies on both routes; M6 the gradient knee moved
#   to 0.50 dies on the knee pin AND the flat-wash pin (0.6456 != 0.56); M9
#   signinBackdrop unmounted dies on the inventory literal and the contract pin.
# 2026-08-13 flow-signin review closeout (minor 1 of 3): +1 = 823
#   The about panel's Back had silently collapsed onto the auth panel's
#   treatment; the comp differentiates them deliberately (line 70 centred
#   quiet vs line 78 leading, full cream, 1px bottom rule at cream 0.4).
#   The distinction now lives in the pure register
#   (SignInThreshold.backTreatment(for:)) and the view renders from it.
#    1 SignInThresholdTests — testTheTwoPanelsWearTheirOwnBackTreatments:
#      the whole table (create/signIn centred-quiet, about leading-underlined,
#      threshold nil).
#   Mutation-verified: collapsing the about arm onto .centeredQuiet dies on
#   the about row naming the comp's leading underlined form.
# 2026-08-13 MERGE NOTE (7): flow-signin (+8+1) branched at 07db6ea (base
#   814). Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 = 855. Gate must land exactly
#   here. NOTE: the two flow lanes rewrote the same mount-inventory pin;
#   the merge unioned it (testTheMountInventoryIsExactlyTheLiveSlots), so
#   the summed count assumes ONE pin, not two — the union replaced both.
# 2026-08-13 session-reminders lane (founder ruling D16): +19 = 840
#   The 10-minute heads-up for BOTH session types. The scheduled reminder moved
#   5 -> 10 through ONE constant (NotificationService.sessionReminderLeadMinutes)
#   and the dormant zero-caller scheduleCalendarAlert was wired at event
#   ingestion (CalendarService.ingest, called from rescanIfEnabled) behind the
#   same Reminders preference gate, with a stale-alert sweep and a cancel on
#   successful session start.
#   14 SessionReminderLeadTests (NotificationServiceTests.swift) — the constant
#      pinned at 10 naming D16; the shared body verbatim; the schedule trigger
#      at start-10 incl. the midnight rollover; the calendar alert's fire date,
#      one-shot-ness, and shared body; the skip when the lead moment has
#      passed; the Reminders gate on EACH path plus the alerts-cleared-when-
#      off posture; stable-identifier dedup on both paths; the stale-event
#      sweep; and cancelCalendarAlert's single-event scope. All against a
#      NotificationCentering fake with the real center's replace-by-identifier
#      pending semantics (unauthorized `add` errors in the test host, so the
#      real center cannot pin these deterministically).
#    5 CalendarServiceTests — rescan reaches the alert sync when calendar sync
#      is on and not when off; ingest hands EVERY upcoming event to the sync
#      (not just the first the trigger consumes); a successful calendar start
#      cancels its own event's alert; a REFUSED start leaves it pending. The
#      fetch -> ingest line stays review-only (an unsaved EKEvent has a nil
#      eventIdentifier, so the fetch cannot be faked through EventStoreProtocol
#      — same residual as the staging/trigger wiring before this lane).
#   Mutation-verified, four mutants, each applied/observed/reverted by inverse
#   edit: (A) lead 10 -> 5 dies on 4 tests (7 assertion failures) incl. the
#   constant pin naming D16 and both paths' arithmetic; (B) the ingest ->
#   syncCalendarSessionAlerts call removed dies on
#   testRescanReachesTheAlertSync... and testIngestSchedulesTheHeadsUp...;
#   (C) per-call unique identifier (the stacking-on-rescan bug) dies on 6
#   tests incl. the dedup pin; (D) both Reminders gates dropped on the
#   calendar path dies on the gate test and the cleared-when-off test.
# 2026-08-13 session-reminders review closeout (I1/I2/I3 + minors): +3 = 843
#   Three review findings, each of which the first pass's own tests had pinned
#   AS INTENDED, so the fixes replace those pins rather than add beside them:
#   I1 a successful calendar start now sweeps the heads-up of EVERY event its
#      session window covers (was: own event only — a second meeting starting
#      mid-session had its alert fire while shielded, announcing a session the
#      running one already spans). Lifecycle moved to CalendarService.ingest,
#      which alone sees the full event set; triggerIfAllowed now returns
#      whether it started. testSuccessfulStartSweepsAlertsForEveryCoveredEvent
#      replaces the own-event pin AND pins the boundary (an event starting at
#      or after session end keeps its alert); the primitive-scope pin
#      testCancelCalendarAlertRemovesOnlyThatEvent was removed with the
#      behavior it endorsed.
#   I2 turning calendar sync OFF now sweeps pending alerts —
#      CalendarService.disableCalendarSync (flag write + empty-set sync) is the
#      canonical off-switch, wired from SettingsView's toggle and from
#      enableCalendarSync's denied branch; rescanIfEnabled returns before its
#      sweep once the flag is off, so nothing else would ever clear them.
#      testDisablingCalendarSyncSweepsPendingAlerts replaces the no-sweep pin
#      testRescanLeavesAlertsUntouchedWhenSyncIsDisabled.
#   I3 the midnight rollover now moves the WEEKDAY with the hour (Sunday 1
#      wraps to Saturday 7): a 00:05 Monday schedule reminded at 23:55 MONDAY,
#      23h50m late — pre-existing at lead 5, band doubled by D16's 10, and the
#      first midnight test green-lit it by never asserting the weekday. That
#      test now asserts weekday 2 -> 1; +1
#      testScheduleReminderWrapsSundayMidnightToSaturday pins 1 -> 7.
#   Minors: +1 testAMovedEventGetsAFreshTrigger (same eventId, new start ->
#      the pending trigger tracks the NEW time); +1
#      testAnEmptyPassSweepsEveryPendingAlert (the empty pass's clearing
#      EFFECT, which is also the disable path's whole mechanism); +1
#      testAStaleSnapshotCannotSweepANewerPassesAlerts — syncCalendarSessionAlerts
#      now carries a pass-generation guard, because the pending snapshot
#      answers on a background queue and an older pass's late snapshot would
#      sweep a newer pass's just-added alerts as "stale" (the fake center
#      gained deferred-query mode to reproduce exactly that interleaving).
#   FOUNDER-PENDING note (I4) recorded at the staging site in
#      CalendarService.ingest: the happy-path heads-up structural gap and the
#      refusal-case truth basis are with the founder; start-at-detection is
#      not to be redesigned in a lane.
#   Mutation-verified, five mutants, each applied/observed/reverted by inverse
#   edit: (E) covered-window sweep narrowed back to the trigger's own event
#   dies on testSuccessfulStartSweepsAlertsForEveryCoveredEvent; (F) sweep
#   dropped from disableCalendarSync dies on its pin; (G) weekday decrement
#   removed dies on BOTH midnight tests; (H) generation guard removed dies on
#   the stale-snapshot test; (I) a seen-event cache that skips re-scheduling a
#   known eventId dies on the moved-event pin (and ONLY there — the dedup and
#   count pins stay green, which is that pin's whole value).
# 2026-08-13 MERGE NOTE (8): session-reminders (+19+3) branched at 87a4d16
#   (base 821). Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 + 22 = 877. Gate must land
#   exactly here.
# 2026-08-12 flow-permissions lane (board comp "Tithe Permissions", D6/D8/B2/B10): +14 = 828
#   PermissionsSequenceTests (12) — the sequence's pure decisions, pinned away
#   from the view:
#     step order (Screen Time FIRST, then Notifications, then Health) and the
#     Fitness gate (Health asked ONLY when the redirect is Fitness); Back and
#     Later hidden on step 1 (Screen Time is mandatory) and Not now absent
#     there too (B10: the comp's hidden Later is the whole expression of the
#     old "Continue without blocking"); the D8 Health footnote VERBATIM (the
#     code-true read set — steps, active minutes, calories, workouts); the D6
#     Notifications register VERBATIM (props-default reminders register; the
#     "no reminders / no streaks" footnote pinned dead); the step-1 props
#     register; ONE denied copy source per step (Screen Time reuses
#     CopyBank.ScreenTimeFailure.line(for:) across all four buckets); a B2
#     "hold" tripwire over every line the sequence can render; and the done
#     checklist reporting GRANT FACTS (Health row only when asked; the comp's
#     "Shield only" mock never ships).
#   PermissionsRoutingTests (2) — the orphaning: .healthKitPriming and
#     .notifications left the routed flow when their asks moved into
#     PermissionsSequenceView (fitness signIn → fitnessConfig; every path's
#     last setup screen → paywall, and Back from the paywall mirrors it).
#     CharityPickerRoutingTests' picker exit pin was UPDATED (notifications →
#     paywall), count unchanged.
#   Mutation-verified, eight mutants, each reverted by inverse edit — table in
#   the lane report: always-ask-Health; step reorder; Later-on-step-1; D8
#   footnote under-claim; inline denied-line duplicate; fabricated Health row;
#   routing revert signIn→healthKitPriming; routing revert
#   fitnessConfig→notifications. Every mutant killed by a named test.
# 2026-08-13 flow-permissions review closeout (C1/I1/I3/M2): +5 = 833
#   The step-1 lockout escape (C1): escapeLabel reveals a Not now ONLY once a
#     denial is recorded — walked with .restricted, the supervised-device
#     bucket the sim's auto-grant hid (mutant: escape removed → dies by name).
#   Grant-fact checklist (I1): rows carry granted alongside the state word,
#     coupled across the whole truth table; Screen Time reads the live
#     service, never a hardcoded On (mutant: hardcode On → dies).
#   Back entry (I3): entryState opens the DONE checklist, never step 1
#     (mutant: back-entry → step 1 → dies), plus the named-case
#     previousScreen(.appSelection) contract.
#   Done register pinned incl. the "Ready" kicker (M2).
#   Mutation-verified: three new mutants + M1 (health gating) re-run as the
#   regression sentinel — table in the closeout report.
# MERGE NOTE (flow lanes, same day; arithmetic corrected 2026-08-13 review):
#   flow-splash's LITERAL is 815 because it was cut mid-flight off the 808
#   base (808 + 7); its DELTA over the shared 814 base — which already
#   contains Slice C's +6 that 815 also counts — is +7. A merge commit's
#   floor is the shared base plus every lane's delta: e.g. flow-permissions x
#   flow-splash lands at 814 + 19 + 7 = 840, NEVER either branch's literal —
#   taking a literal silently lowers the gate (flow-splash x Slice C
#   precedent above). flow-manifesto / flow-signin add their own deltas the
#   same way.
# 2026-08-13 MERGE NOTE (9): flow-permissions (+14+5) branched at 07db6ea
#   (base 814). Sum of all lane deltas over base 746:
#   746 + 10 + 20 + 32 + 6 + 7 + 7 + 18 + 9 + 22 + 19 = 896. Gate must
#   land exactly here.
# 2026-08-12 home-rebuild B1 (§8.21 state resolver): +5 = 813
#    5 HomeStateResolverTests — the Home page's ruling, as a table. The
#      precedence table covers EVERY adjacent pair (1 shieldFailure ›
#      2 outstandingAction › 3 active › 4 startingSoon › 5 reclaimed ›
#      6a transferPending › 6b transferSettled › 7 upcoming › 8 idle);
#      unreadable/empty are states of the RECORD, returned only when no
#      operational state holds (an active session still renders over an
#      unreadable ledger); unreadable outranks empty when both hold (the
#      empty↔unreadable confusion is audit history); carried fitness
#      standing is a section, not a page state, and moves nothing; and the
#      three engine-gated transfer inputs (§8.8–§8.10) are pinned as FALSE
#      CONSTANTS behind TransferEngineGate — states table-tested via the
#      resolver, honestly unreachable in production until the self-transfer
#      engine lands. Flipping a gate constant fails the pin, which is the
#      tripwire that the engine landed or someone faked its output.
#   Mutation-verified, five mutants, each reverted by inverse edit:
#     M1 precedence arms 1↔2 swapped: killed by the table row "critical
#        failure outranks an outstanding action" (outstandingAction !=
#        shieldFailure).
#     M2 resolver ignores ledgerUnreadable (arm deleted): killed by 2 tests
#        (idle != unreadable; empty != unreadable on the both-hold row).
#     M3 TransferEngineGate.transferPending flipped to true: killed by the
#        unreachability pin (XCTAssertFalse + transferPending != idle).
#     M4 unreadable↔empty arms swapped: killed by
#        testUnreadableOutranksEmptyWhenBothHold ("an unreadable record is
#        not an empty record").
#     M5 arms 6a↔6b swapped: killed by the table row "awaiting verification
#        outranks the settled celebration" (transferSettled !=
#        transferPending).
# 2026-08-12 home-rebuild B2 (§8.22 component set): +8 = 821
#    8 HomeCopyTests — the Home component set's pins, three families:
#      COPY (testHomeCopyPinsExactly — all 30 CopyBank.Home strings verbatim
#      from the comp incl. the R5 CTA "Take Your Tithe";
#      testReusedSentencesStayReused — the three sentences Home reuses
#      instead of re-minting: Ledger.unreadable, Reclaimed.emptyLine,
#      MonthlyStandard.rowLabel; testFormatStringsJoinTheWayTheViewsRenderThem).
#      TYPE (testEyebrowAndMicroLabelTiersAreFuturaPerR6 — eyebrow and
#      micro-label resolve to the bundled Futura face, R6, plus the new
#      parametric Focus.accent rides the shared style curve).
#      HONESTY (testNoStandardModuleWithoutAMemberSetStandard — §8.13's
#      nil-in-nil-out gate, the fabricated-60-hours class stays dead;
#      testStandardBarAgreesWithThePrintedFiguresAtTheBoundary — the §2.3
#      forward note: at 59h59m of a 60h standard displayProgress is 0.9997
#      but the bar draws reclaimedHours/standardHours = 0.9833, a visible
#      sliver beside "1h remaining"; testDestinationsRenderInTheR3Order-
#      RegardlessOfInputOrder — R3 enforced by the section, not hoped from
#      the caller; testDestinationNamesComeFromTheOneLabelSource).
#   Mutation-verified, six mutants, each reverted by inverse edit:
#     M1 barFill returns displayProgress: killed by the 59h59m boundary
#        (0.99972 != 0.98333, and the visible-sliver bound).
#     M2 standardDisplay fabricates "0 / 60 hours" for nil: killed by the
#        XCTAssertNil (§8.13 — a module appeared without a member standard).
#     M3 ordered() returns its input unsorted: killed twice (shuffled full
#        set and the two-path subset both render out of R3 order).
#     M4 eyebrow repointed Focus.accent(12) → Focus.medium(12): killed by
#        the R6 construction-equality pin (NamedProvider mismatch).
#     M5 primaryCTA rewritten to "Set the terms": killed by the copy pin
#        (R5 supersedes §8.3).
#     M6 HomeDestination.name bypasses the label source (rawValue): killed
#        on all three paths ("Your Future" != "Future", etc.).
# 2026-08-13 home-rebuild B3 (HomeView wiring + dashboard retirement): +9 = 830
#   (Merge note: this lane's floor line is the running SUM of the base plus
#   every merged lane's deltas — a merge must land on the sum of both sides'
#   deltas, never on either side's absolute floor alone.)
#   9 HomeViewTests — the wiring's pure seams, no render pass:
#     testHeroKindMapsEveryResolverStateOneToOne — the 1:1 state→hero table,
#       plus a uniqueness sweep (two states may never share a hero).
#     testRecordSectionIsAbsentExactlyForEmptyAndUnreadable — §8.18/§8.19.
#     testEngineGatedInputsReadOnlyTheGateAcrossEveryLiveSignal — the three
#       transfer inputs equal TransferEngineGate's constants across a 2^5×4
#       grid of every other live signal, + B1's M3-equivalent re-run through
#       makeInputs (at rest → .idle, never a transfer state).
#     testInputSourceMapDrivesTheDocumentedStates — each documented source
#       drives its §8.21 state; incl. the P0-3 row (a fitness consequence is
#       NOT a running focus session) and the expired-debt standing row.
#     testMetricModelNeverFabricatesAStandardThroughTheFullWiring — §8.13
#       end to end: narrative → metric model → standardDisplay, nil stays nil.
#     testDestinationsRenderOnlyUsedPathsInNativeUnits — §8.14: zero paths
#       absent, movement in native units, money labeled with its window.
#     testUpcomingResolutionFindsTheNearestEnabledRelevantOccurrence — §8.4:
#       enabled-only, nearest-first, 24h relevance, 60m imminence boundary,
#       Future-only stakes, relative-day words.
#     testStandingCardsAreHonestAboutTheDebtWindow — §8.7/R2: delivered ÷
#       owed from the debt's own arithmetic, both compound metrics carded,
#       closed window or zero gap cards nothing.
#     testUnsettledLineMovesWithItsRules — Ruling A moved intact; unreadable
#       outranks any amount ("$0 unsettled" over undecodable records is the
#       §8.6 lie).
#   Mutation-verified, nine mutants, each reverted by inverse edit:
#     M1 heroKind(.shieldFailure) → .idle: killed by the 1:1 table.
#     M2 makeInputs wires transferPending ← ledgerUnreadable: killed by the
#        grid rows where ledgerUnreadable is true.
#     M3 metricModel fabricates MonthlyStandard.make(60h) for nil: killed by
#        the end-to-end nil pin.
#     M4 showsRecord answers true for .unreadable: killed by the §8.19 row.
#     M5 destinations emits a card at $0 (>= 0): killed by the all-zero
#        isEmpty pin.
#     M6 nextUpcoming drops the isEnabled filter: killed by the
#        disabled-today-would-win row.
#     M7 standingCards ignores the debt window (guard drops now < endDate):
#        killed by the closed-window row.
#     M8 unsettledLine's unreadable branch removed: killed twice (amount
#        line and nil where the unreadable sentence belongs).
#     M9 makeInputs conflates isActive with isRunningFocusSession: killed by
#        the P0-3 row (.fitnessConsequenceActive must resolve .idle).
# 2026-08-13 home-rebuild B4 (the one honest Home insight, §8.16): +7 = 837
#   7 HomeInsightTests — LedgerNarrative.beforeNoonInsight (pure: sessions
#   in, Insight? out) and the HomeView.showsInsight mount gate:
#     testBeforeNoonInsightRequiresAMeaningfulSplit — the plan's seed test:
#       ≥10 sessions AND ≥60% before-noon share → headline + COMPUTED
#       sub-line verbatim; a 2-session month → nil, no placeholder (§8.16).
#     testInsightDetailCarriesTheComputedFigureNotAConstant — two months,
#       two figures ("9h…" / "14h 30m…"); no constant satisfies both.
#     testShareIsComputedOverTheMonthsWholeFocusTime — the denominator is
#       before + after (the hero's own seconds): 5h/9h = 56% → nil, and the
#       failure message names the wrong-denominator arithmetic; 6h/10h at
#       exactly 10 sessions renders (both bars inclusive).
#     testTenSessionsIsTheFloor — 9 sessions at a 100% share → nil; empty
#       history → nil (§2.3: behavioral conclusions are never fabricated).
#     testSessionsSpanningNoonSplitAtTheBoundary — 09:00–13:00 splits 3h/1h
#       (36h figure printed); ten 11:00–13:00 sessions read 50% → nil. Kills
#       whole-session classifiers in both directions.
#     testInsightCountsOnlyThisMonthsRealSessions — .interrupted excluded,
#       prior-month sessions excluded, and .week/.quarter periods → nil
#       (the sentence says "this month"; §8.13's own period-gate rationale).
#     testInsightNeverRendersOnARecordlessState — showsInsight == showsRecord
#       across all 11 states, both directions: no insight in .empty or
#       .unreadable, and B4 widens none of B3's page logic.
#   Mutation-verified, four mutants, each reverted by inverse edit:
#     M1 Insight.minimumSessions 10 → 3: killed twice (the 9-session floor
#        row and the interrupted-sessions row both render).
#     M2 share denominator → (total − beforeNoon): killed by the 5h/4h row
#        (125% renders where 56% must not) and the 50%-spanning row.
#     M3 showsInsight hardcoded true: killed by the .empty equality row.
#     M4 detail fabricated as the constant "18h 34m reclaimed before noon
#        this month.": killed on four rows — every computed figure disagrees.
# 2026-08-13 home-rebuild closeout (review Important-2): +2 = 839
#   2 HomeViewTests — the last two inline state gates extracted as pinned
#   pure funcs, so the header's one-switch claim is table-tested end to end:
#     testEmptyCountLineRendersExactlyForEmpty — showsEmptyCountLine true
#       for .empty alone across all 11 states (§8.18).
#     testUpcomingContextRendersExactlyForActiveAndUpcoming — the Act III
#       upcoming card's gate is .active/.upcoming and nothing wider (§8.4).
#   Mutation-verified, one per gate, each reverted by inverse edit:
#     M1 showsEmptyCountLine arm widened to include .idle: killed on the
#        idle row (a count line fabricated for an account with history).
#     M2 showsUpcomingContext .upcoming dropped (arm flipped): killed on
#        the upcoming row (the default entry loses its §8.4 context).
# 2026-08-13 MERGE NOTE (10, FINAL of the design wave): home-rebuild
#   (+5+8+9+7+2) branched at 36c2398 (base 808). Sum of all lane deltas
#   over base 746: 746+10+20+32+6+7+7+18+9+22+19+31 = 927. Gate must land
#   exactly here.
# 2026-08-13 flow-resequence (founder ruling D14): +6 = 933
#   6 ResequenceRoutingTests (in ManifestoTests.swift — the un-orphaning is
#   the manifesto's story, and no file-system-synchronized groups makes a new
#   file pbxproj surgery) — onboarding re-sequenced to the flow board's order:
#   … audit → signIn → manifesto → familyControls (permissions) →
#   appSelection → method setup → paywall.
#     2 spine walks — the WHOLE forward and Back order as walked tables, all
#       three method paths, so any single re-routed edge fails with the
#       screen names in the message (Back walk also proves no dead branch —
#       .notifications / .healthKitPriming / .kycCollection — is visited).
#     1 signIn → manifesto (never straight to permissions), every method.
#     1 manifesto advances to .familyControls (the pre-D14 hold-in-place
#       orphan arm is the named mutant) and Backs to .signIn with the
#       back flag set (the threshold's forward-skip suppressor).
#     1 familyControls Back → manifesto, not the pre-D14 .theDeal.
#     1 both audit exits (Continue via nextScreen, Skip via
#       skipAlgorithmAudit's direct assignment) land on .signIn in lockstep.
#   PermissionsRoutingTests updated in place (net 0): the fitness branch pin
#   moved from signIn → fitnessConfig to appSelection → fitnessConfig; the
#   paywall-is-never-skipped pin kept unchanged as the class of record.
#   Mutation-verified (4 mutants, each applied/observed/reverted by inverse
#   edit — table in the lane report): manifesto skipped, manifesto
#   re-orphaned, familyControls Back → theDeal, fitnessConfig →
#   .notifications (paywall skipped).
# 2026-08-13 calendar-timing lane (founder ruling D19): +12 = 939
#   Calendar sessions start AT THE EVENT TIME, not at detection. Detection now
#   stages the D16 heads-up (unchanged) AND registers the event-time start with
#   the SAME DeviceActivityCenter machinery schedule-based sessions ride (a
#   Pattern-3 one-off interval, "tithe.calendar.session.{start}.{eventId}");
#   the monitor extension engages the shield when the event begins, and the
#   SessionService chokepoint starts the in-app session on the first rescan
#   pass inside the live window (foreground or the ~15-minute BG cadence),
#   sized now -> event end. The early-start window is gone: no member loses
#   up to 15 pre-event minutes. All in CalendarServiceTests:
#    1 testTriggerRefusesAnEventThatHasNotBegun — D19's belt at the trigger
#      itself (REPLACES testTriggerDuration_futureStart_coversUntilEventEnd,
#      which pinned the retired early start as intended; count-neutral swap)
#    1 testTriggerDuration_lateStart_coversTheRemainderOfTheWindow — a late
#      chokepoint start covers the remainder, never the event's own length
#    1 testDetectionDoesNotStartASessionForAFutureEvent — dies if
#      start-at-detection returns through ingest
#    1 testIngestStartsTheSessionThroughTheChokepointOnceTheEventBegins —
#      injected clock; the start IS startSession (source recorded .calendar)
#    1 testADeletedEventCancelsItsRegisteredStart — the start follows the
#      alert's lifecycle (cancel on rescan, stable identifier)
#    1 testAMovedEventReRegistersItsStartAndAnUnmovedOneDoesNotStack — the
#      D16 dedup discipline extended to starts
#    1 testRescanIsANoOpWhenCalendarSyncIsOff — inherited m1: the pin deleted
#      with the I2 closeout's bug-blessing test, restored
#    1 testAlertSweepAlwaysIncludesTheStartedEventsOwnAlert — inherited m2:
#      the zero-length edge the coverage predicate can never claim
#    1 testHeadsUpAndEventTimeStartCoexistUntilTheEventBegins — the D19
#      point: the ping fires at T-10, the start at T; nothing eats the ping
#    1 testStartActivityNameRoundTrips — the (event, start-time) identity in
#      the activity name, dotted EventKit IDs included; foreign names nil
#    1 testReconcileStartsTable — register-new / keep-unchanged / cancel-
#      vanished / never-touch-foreign / no-zero-length, one table
#    1 testReconcileNeverCancelsAStartThatHasAlreadyFired — stopping a live
#      interval delivers no intervalDidEnd and strands its shields (audit-P1
#      class); with testDisablingCalendarSyncCancelsRegisteredFutureStarts
#      (below) pinning the disable side of the same rule
#    1 testDisablingCalendarSyncCancelsRegisteredFutureStarts — I2's
#      discipline extended: sync off sweeps alerts AND future starts
#   Mutation table in the lane report: 7 mutants (start-at-detection revert;
#   candidate never fires; cancellation dropped; sync-off guard dropped;
#   own-alert sweep demoted to the coverage predicate; detection-time alert
#   cancel restored; fired-start cancellation unleashed), each applied,
#   observed killing the named tests, reverted by inverse edit.
# 2026-08-13 calendar-timing review closeout (I1/I2 + minors): +4 = 943
#   I1 the calendar interval no longer steals shield ownership from a live
#      SCHEDULE window: sessionIsActive is false while a backgrounded schedule
#      shields, so the isActive-only deference let a synced meeting take
#      ownerActivity and its end clear the schedule's shields hours early.
#      The deference/teardown predicates moved to ShieldIntervalArbitration in
#      ManagedSettingsStore+Tithe.swift — a file compiled into BOTH the app and
#      DeviceActivityMonitorExtension — so the extension executes exactly what
#      the suite pins.
#      1 testCalendarStartDefersToARunningSessionAndAScheduleOwnedShield
#   I2 sub-15-minute events register an interval padded to the DeviceActivity
#      minimum (max(end, start+15min)) — pre-padding they got neither shield
#      nor dependable session, a coverage regression from the pre-D19 early
#      start. The in-app session still sizes now -> event end; the padded
#      interval's late end is inert by ownership arbitration.
#      1 testAShortEventRegistersThePlatformMinimumButTheSessionEndsWithTheEvent
#      1 testAPaddedIntervalEndClearsNothingASessionOrScheduleOwns (the traced
#        interaction: session owner refuses the padded name; nil owner is the
#        legacy clear of an already-emptied store)
#   Minors: calendarPendingEvent staged from the start CANDIDATE, never a
#      merely-detected future event (RedirectRecommendationEngine reads it as
#      current context) — pinned inside the existing detection test; malformed
#      calendar-prefixed names (ours alone, unexpirable) are swept:
#      1 testReconcileSweepsMalformedCalendarPrefixedNames
#   Mutation-verified: 4 new mutants + mutant G re-run as regression sentinel
#   — table in the closeout report.
# 2026-08-13 MERGE NOTE (11): integration is at 933 (D14 re-sequence's +6
#   landed after this lane branched at b2fcc1b, base 927). This lane's delta
#   is +16 (+12 D19, +4 closeout). A merge that takes either side's literal
#   silently lowers the gate; the merged floor is the SUM of integration and
#   this lane's delta: 933 + 16 = 949. The gate on the merge commit must land
#   exactly there. On THIS branch the gate lands exactly 943 (927 + 16).
# 2026-08-13 MERGE NOTE (12): calendar-timing (+12 D19 +4 closeout) branched
#   at b2fcc1b (base 927); D14 (+6) landed on integration afterward.
#   933 + 16 = 949. Gate on this merge commit must land exactly here.
# 2026-08-13 amount-cap lane (founder ruling F2a, re-ruled): +5 = 954.
#   The cap rises $100 → $200. Five pins, all mutation-verified:
#      1 test_titheAmountPolicy_capIsTwoHundred_withNoServerMirrorToday
#      1 test_titheAmountPolicy_clamp_admitsTwoHundred_andRaisesNineToFloor
#      1 test_scheduleEditor_typedAmount_admitsTwoHundred_raisesNineToFloor
#      1 test_scheduleEditor_prefill_preservesStoredFiveAndZero_clampsCapOnly
#      1 test_saveLoad_titheAmount_atRaisedCap
#   RULING PROVENANCE (review Important 3): the register entry this lane
#   implements, .planning/SPEC-DELTA-REGISTER-2026-08-11.md:221-225, was
#   CORRECTED at 22e9274 (on ui-ux-audit-polish). The pre-correction text on
#   set-terms-era history still commands a client+server two-file pin. This
#   lane implements the CORRECTED ruling; if you are reading the old entry,
#   it is stale regardless of merge order.
#   NOTE on the cap pin: F2a as first ruled required the backend's
#   MAX_TRANSFER_AMOUNT to move in the same commit. That symbol, and the whole
#   Dwolla rail it guarded, was deleted 2026-08-06 (7c93a00). No callable
#   accepts an amount today; the one server surface that reads one at all,
#   onConsequenceRecord (index.js:694-718), validates only positivity and
#   feeds community stats — it enforces no ceiling. So the cap is client-only
#   by ruling, not by oversight. The $200 server ceiling is a landing
#   requirement of the self-transfer rail (D1); when it ships, the cap pin
#   becomes a real two-file invariant.
#   LOAD vs INPUT (review Critical): the editor clamps prefill to the CAP ONLY
#   and typed input to BOTH bounds. Raising the floor must never rewrite a
#   stored stake — a $5 schedule stays $5, a 0 (the no-stake sentinel behind
#   HomeView:480) stays 0. Do not collapse the two clamps back into one.
#   Mutants: cap→100 killed 4; editor literal min(max(v,1),100) restored
#   killed the typed pin alone (policy pins stayed green, proving it is
#   independently load-bearing); prefill routed through the full clamp killed
#   the prefill pin alone. Table in the lane report.
# 2026-08-13 typed-edit lane: +1 = 955
#   test_scheduleEditor_typedEdit_isIdempotent_soAFieldRewriteIsNotConsent —
#   the cap review's one open residual. TextField(value:format:) may re-commit
#   its parsed value through the binding on focus loss even when the member
#   typed nothing; amountAfterTypedEdit refuses to treat a write-back carrying
#   the value already stored as an edit, so that write cannot be raised to the
#   floor. Mutation-verified: dropping the guard (always clamp) fails both
#   XCTAssertNil cases; inverting to guard incoming == current fails all four
#   assertions (the two nil cases AND both changed-value cases, since flipping
#   the condition flips the whole truth table).
# 2026-08-13 audit-persistence lane (founder ruling G2, task #42): +11 = 965.
#   AuditFlowView.swift:182 told members "Your audit is saved" while nothing
#   saved anything. This lane makes it true: AuditResult (the value),
#   AuditResultStore (App Group JSON, PresetStore shape), save-on-completion
#   at the .noted transition with ratings normalized against deselected
#   platforms, restore-on-re-entry gated to .intro only, and the deletion
#   purge on the LIVE Delete Account path (OnboardingState.reset() — NOT
#   OnboardingStore.clear(), which has zero production callers; a Task 1
#   review caught the original plan pinning only the dead path). All 10 new
#   tests in AuditResultStoreTests.swift + 1 in OnboardingStoreTests.swift,
#   mutation-verified:
#      1 testAResultRoundTripsEveryPieceOfMemberInput — 4-element rating
#        fixture hitting the -1 unset sentinel AuditFlowView actually writes
#      1 testAResultKnowsWhetherItHasAnythingToRestore — isRestorable's guard
#        mutated to `{ true }` unconditionally; an empty result must never
#        masquerade as a saved audit
#      1 testAnEmptyStoreReturnsNilNotAnEmptyAudit — load()'s guard arm
#        mutated to `?? AuditResult.empty`
#      1 testACorruptBlobLoadsAsNilNotAnEmptyAudit — load()'s DECODE arm (the
#        other half of the same nil contract) mutated to `?? .empty`; the
#        guard-arm test alone stayed green against this exact mutant
#      1 testSavedResultLoadsBackIdentically — save() mutated to encode
#        `.empty` regardless of the argument; re-verified for this floor
#        raise (no mutant recorded in the lane's own commits): applied,
#        killed only this test, reverted by inverse edit
#      1 testClearRemovesTheAudit — clear() mutated to a no-op; also
#        re-verified for this floor raise, same protocol — kills this test
#        AND testDeletingTheAccountPurgesTheSavedAudit (below), reverted
#      1 testPersistenceKeysAreFrozenToTheDisplayStringsMemberDataIsKeyedBy —
#        AuditResult is keyed by AuditContent's display strings AND
#        statement POSITION; mutation-verified a platform rename, a
#        two-element statement reorder, and a fifth-statement append, each
#        independently caught
#      1 testRestoreHappensOnlyAtTheStartAndOnlyWithRealContent — dropping
#        `step == .intro` from shouldRestore fails on the mid-flow row
#      1 testNormalizedRatingsDropsEntriesForDeselectedPlatforms — dropping
#        the filter from normalizedRatings leaves a deselected platform's
#        stale rating in the save
#      1 testDeletingTheAccountPurgesTheSavedAudit — removing
#        `AuditResultStore().clear()` from OnboardingState.reset(), the LIVE
#        Delete Account path (SettingsView.swift:436), fails it naming task
#        #42; this is the test the original task plan would have shipped
#        WITHOUT, since it pinned OnboardingStore.clear() (zero production
#        callers) instead
#      1 test_clear_removesSavedAuditResult (OnboardingStoreTests.swift) —
#        removing `AuditResultStore().clear()` from OnboardingStore.clear()
#        fails it; kept in sync for that store's own test suite even though
#        clear() itself is dead code (candidate task #42 finding — SEE ALSO
#        SessionStore.clear() and PresetStore.clear(), same dead-code shape,
#        reported but NOT fixed in this lane)
#   The two-inventory deletion pin (testDeletingTheAccountPurgesTheSavedAudit
#   / test_clear_removesSavedAuditResult) has its mutant applied separately
#   to each of the two purge call sites, per house convention — a single
#   shared mutant would not prove the LIVE path is covered.
# MERGE 2026-08-13: floors are the SUM of both lanes' deltas over the
#   merge-base 954 — typed-edit +1, audit-persistence +11 — never either
#   side's literal. 954 + 1 + 11 = 966.
# 2026-08-13 clarity-intention lane (Clarity Slice 1, founder ruling: Clarity is
#   the behaviour-design layer): +38 = 1004. Two new suites, IntentionTests (21)
#   and ScheduledOccurrenceTests (17).
#   Intention + IntentionStore: the member's own sentence plus a window/weekday
#   commitment. Store keeps FULL history (a single slot would have overwritten a
#   retired intention the moment a new one was authored — caught in review before
#   any code was written), refuses an intention no window can ever match, and
#   REFUSES TO WRITE over a history it could not decode (SessionStore.swift:121
#   precedent). Mutants: single-slot overwrite killed the history pin; dropping
#   the blocker guard killed the refusal pin; the unreadable-history guard
#   removal killed both assertions of its own pin.
#   ScheduledOccurrence + OccurrenceEvaluator: threshold-free outcome rule.
#   .interrupted resolves to .kept — a crash or an incoming call is not the
#   member ending early, and recording it as such would blame them for something
#   they did not do (§2.2). OccurrenceMerge: settled history is NEVER rewritten
#   (the P0-3 shape). OccurrenceReconciler: enumeration excludes the watermark
#   day by ADVANCING BEFORE APPENDING — a prescribed `<`/`<=` mutant proved inert
#   and was replaced with the check-then-advance mutant that actually kills it.
#   Spring-forward produces NO occurrence (§2.3 absence over invention);
#   Calendar.date(from:) does not return nil for a skipped clock time, so the
#   hour re-read is load-bearing and must not be simplified away.
#   Deletion purges all of it on OnboardingState.reset() — the LIVE
#   account-deletion path, not OnboardingStore.clear(), which has zero
#   production callers (task #42).
#   The capture card (373ae0e) was REVERTED in 4758caf by founder ruling: both
#   its CTAs were no-ops with no screen to route to. It adds no tests.
# 2026-08-13 witness lane (Slice 1 of the Witness — founder ruling H: the member
#   moves their own money; Tithe verifies read-only and never initiates,
#   transmits, holds, or instructs): +21 = 987.
#   NOTE this lane branched BEFORE the clarity-intention merge, so its baseline
#   is 966, not integration's 1004. On merge the floor is the SUM of both
#   deltas over the merge-base: 966 + 38 (clarity) + 21 (witness) = 1025.
#   WitnessRule decides whether a credit observed in the member's linked savings
#   account IS the transfer that settles a specific obligation. Pure — no
#   network, no persistence, no UI.
#   Pinned, each mutation-verified:
#     - Plaid's sign convention is INVERTED: negative is money IN. Flipping it
#       would witness a WITHDRAWAL as a payment.
#     - accountID must equal the destination. Plaid returns transactions for
#       EVERY account on the Item, so a credit into CHECKING of the right amount
#       would otherwise settle a savings obligation the member never paid.
#     - cent-exact amount; window [incurredAt, +windowDays], boundary inclusive;
#       windowDays = 7 is FOUNDER-TUNABLE in one place.
#     - earliest qualifying credit wins.
#     - alreadySpent checks BOTH transactionID and pendingTransactionID —
#       proven independently load-bearing in both directions, because the posted
#       form of a spent pending sighting carries a different id and would
#       otherwise settle a second obligation.
#     - pending->posted reconcile: .updated / .withdrawn / .unchanged, so one
#       transfer is never witnessed twice, and a posted amount that contradicts
#       the sighting withdraws the match (the integrity-bound pattern
#       SettlementService already uses).
# MERGE 2026-08-13: floors are the SUM of both lanes' deltas over the
#   merge-base 966 — clarity-intention +38, witness +21 — never either
#   side's literal. 966 + 38 + 21 = 1025. The witness lane branched
#   BEFORE the clarity merge, which is why its own floor read 987.
# 2026-08-13 deletion-purge lane (task #42, founder ruling: nothing survives
#   account deletion): +6 = 1031.
#   SettingsView:445 promised "session history, and all associated data" while
#   OnboardingState.reset() cleared ~15 of 68 App Group keys by hand-written
#   enumeration — its own comment admitted "anything member-typed that is not
#   listed here survives deletion." The RED run named 15 survivors, including
#   tithe.session.history (the phrase in the dialog), tithe.preset.presets,
#   tithe.onboarding.destinationName, all three tithe.ledger.* keys reset()
#   never touched, and a runtime-built tithe.schedule.<uuid> key.
#   AppGroupPurge sweeps every tithe.-prefixed key read from the LIVE suite,
#   never from a list. An enumeration cannot be right here twice over: it drifts,
#   and it cannot NAME dynamic tithe.schedule.<id> keys at all.
#   Pins, each mutation-verified:
#     - an INVENTED key (tithe.some.future.feature) is purged. Regressing to an
#       enumeration kills this and the dynamic-key pin together.
#     - non-tithe. keys survive: a UserDefaults suite inherits global-domain
#       values, so an unfiltered sweep would reach outside the app's own data.
#     - reset() end-to-end leaves ZERO tithe. keys. Moving the sweep to the
#       first line of reset() resurrected exactly the 7 keys backed by didSet
#       observers — the ordering is load-bearing, not stylistic, and that list
#       is the proof.
#   remainingTitheKeys() subtracts the REGISTRATION domain. A fresh empty suite
#   reports 6 tithe.* keys (audio, haptics, 4 notification toggles) that
#   TitheApp/NotificationService register process-wide; without that filter the
#   emptiness assertion could never pass even against correct code — a red that
#   proves nothing. The removal sweep stays unfiltered: removeObject on a
#   non-persisted key is a harmless no-op.
# 2026-08-22 witness-slice-4 lane (Slice 4 of the Witness — the consequence
#   moment under Ruling H: the commitment, the teeth, the check, attestation).
#   Floors measured BY EXECUTION on lane tip 75e20b0 (base 494ee27 carried
#   1031/18, which were already below the executed counts of the merged
#   Slices 2-3 — recorded here, not re-derived): iOS 1093 executed
#   (4 skipped at runtime), backend 99.
#   iOS +62: ObligationPolicy (state from facts, one clock, the gate, Ruling C,
#   public-total rule, transitions), SessionGate (both entry points refuse),
#   ConsequenceRecord witness facts, WitnessCheckService decode,
#   SettlementWitness (claim/check/apply/attest/maintenance, fresh-transform,
#   no re-bill), CommitmentCopy (pinned verbatim; founder gate on wording).
#   backend +81: witnessCheck refresh flag, capability, reconcile
#   updated/withdrawn, write-before-cursor, noDestination, recordConsent
#   accept-set; plus Slices 2-3 tests never floored.
# 2026-08-24 witness-slice-5 lane (Slice 5 of the Witness — surfaces: the
#   three parked hero comps wired to the real lifecycle; lapsed/charity/
#   unlinked/attested cards; the gate's refusal-by-absence; the honest
#   break-moment line; ledger lifecycle captions).
#   Floors by EXECUTION on lane tip: iOS 1115 (4 skipped at runtime),
#   backend 99 (untouched this lane).
#   iOS +22 net: ObligationSurface (12), ObligationCopy (4), live-attest +
#   billed-stamp (5+1 in witness suites), resolver/HomeView rewires; minus
#   nothing floored — SavingsConsequenceServiceTests deleted was NEVER
#   registered (0 pbxproj entries; green-by-absence, not a floor change).
# 2026-08-28 vocabulary migration (design law: "owed"/"window" banned member-
#   facing; prototype-locked strings adopted). Two commitment-variant pins
#   consolidated into one universal pin (+watchLine pin, -window-in-commitment
#   pin): net -1, floor 1115 -> 1114 in the same commit that changes the tests.
# 2026-08-29 telemetry-key migration (ConsequenceTelemetry's July 2026 keys —
#   lastFiredKey + the per-event/method local counters — rekeyed under the
#   "tithe." prefix so AppGroupPurge's prefix sweep covers them on account
#   deletion, with a one-time read-old/write-new/delete-old migration).
#   iOS +6: prefix pin, purge sweep, additive counter merge, localCount read
#   migration, rearmed gating across migration, and purge-without-prior-
#   telemetry-call (silent-failure-hunter CRITICAL: the purge itself now
#   migrates first, so coverage never depends on a lazy call site having
#   fired) — all in ConsequenceTelemetryTests.
#   Floor 1147 -> 1153 in the same commit that adds the tests.
# 2026-08-29 CommunityFeedTelemetry rekey (the sibling gap the entry above
#   flagged: localKey "telemetry.communityFeed.viewed" carried no "tithe."
#   prefix either, so the purge sweep missed it AND isFirstVisit — which is
#   localCount == 0 — misread a pre-rekey member as brand-new after update).
#   iOS +5 in CommunityFeedTests: prefix pin, purge sweep, additive merge on
#   record, localCount read migration, and purge-without-prior-telemetry-call
#   (the purge migrates first, same structural guarantee as above).
#   Floor 1153 -> 1158 in the same commit that adds the tests.
# 2026-08-30 core-loop rebuild (T1-T12): full suite re-baselined via
#   xcresulttool test-results summary (authoritative, not grep) — 1295 total
#   (1291 passed, 4 skipped, 0 failed). Floor 1147 -> 1295.
# 2026-08-30 core-loop fix wave (route screen grounds through TitheDark
#   tokens + shared radial): +7 CoreLoopDesignTokenTests hex pins for the
#   new gateGround/photoGround/radial-stop tokens — xcresulttool test-results
#   summary — 1302 total (1298 passed, 4 skipped, 0 failed). Floor 1295 -> 1302.
# 2026-08-30 merge core-loop into ui-ux-audit-polish: both lanes' tests join
#   one tree; floor re-baselined from the MERGED suite's xcresulttool total
#   xcresulttool on the merged tree: 1313 total (1309 passed, 4 skipped, 0 failed).
MIN_IOS_TESTS=1562
MIN_BACKEND_TESTS=99
# 2026-08-31 merge keychain-purge: lane's Keychain-deletion tests join the tree;
#   merged run: 1317 total (1313 passed, 4 skipped, 0 failed). Floor 1313 -> 1317.
# 2026-08-31 audit-deltas (T1-T3: manifesto CTA, ledger tone neutralization,
#   fitness exit label): +4 pins — testTheCTAMorphsOnlyOnTheFinalBeat and
#   testChromeStringsArePinned were rewritten in place (no count change);
#   NEW: testOutcomeToneColorsAreNeutralizedPerTheAug30Audit,
#   testNoOutcomeToneEverResolvesToDestructive,
#   testCreamLadderTonesNeverResolveToSuccess (LedgerViewTests), and
#   testGoBackButtonReadsKeepReclaiming (FitnessExitDecisionCopyTests).
#   xcresulttool test-results summary on the tree at cdf3f81: 1321 total
#   (1317 passed, 4 skipped, 0 failed). Floor 1317 -> 1321.
# 2026-08-31 onboarding-redesign (T1: theDeal headline, the recorded miss):
#   +4 pins, all NEW — TheDealHeadlineCopyTests.testHeadlineIsPinnedVerbatim,
#   testHeadlineCapitalizesTheValueNoun, testHeadlineNeverUsesBannedVocabulary,
#   testScreen6CUsesTheCopyBankHeadline (new file OnboardingRedesignCopyTests.swift).
#   T2 (eight imagery slots) added zero test methods — it extended two
#   existing ImagerySlotRegistryTests methods (the order pin and the
#   contract-values pin) with more assertions, not new cases. xcresulttool
#   test-results summary on the tree at 82a3fa6: 1325 total (1321 passed,
#   4 skipped, 0 failed). Floor 1321 -> 1325.
# 2026-08-31 onboarding-redesign (T3: StatementScreen scaffold): +13 pins,
#   all NEW, new file StatementScreenTests.swift — StatementMetrics anchor-
#   fraction defaults (incl. "a fraction, not a pixel constant" — the §8
#   refusal, guards against a raw 583 literal replacing 583/874);
#   StatementScreen construction + injected-metrics override (the "node
#   metrics injectable per screen" pin); the AX5 dynamicTypeSize
#   .isAccessibilitySize/ScrollView source-scan pair — one of these is this
#   task's named mutant (AX branch removed from StatementScreen.body ->
#   testStatementScreenBranchesOnAccessibilitySizeIntoAScrollView dies,
#   verified live, reverted byte-identical); EditorialImageView/ExitGateGrain
#   reuse pins; StatementStep/StatementStepsList ordering, incl. the "never
#   resorted" source-scan. xcresulttool test-results summary on the tree at
#   06b0bc3: 1338 total (1334 passed, 4 skipped, 0 failed). Floor 1325 -> 1338.
# 2026-08-31 onboarding-redesign (T3 fix round 1, code-review MEDIUM-2):
#   +4 pins, all NEW — testStatementHeadlineTrackingDefaultsToNilWhenNotInjected,
#   testStatementHeadlineAcceptsAnInjectedTrackingOverride,
#   testStatementSubTrackingDefaultsToNilWhenNotInjected,
#   testStatementSubAcceptsAnInjectedTrackingOverride (StatementScreenTests.swift)
#   — pin the new optional `tracking:` override on StatementHeadline/StatementSub
#   (nil default, byte-for-byte unchanged rendering for existing call sites;
#   applied via .tracking() only when set, matching SessionCompleteView.swift:83's
#   precedent for this same TitheType.statement38 role). xcresulttool test-results
#   summary on the tree at 0bf7804: 1342 total (1338 passed, 4 skipped, 0 failed).
#   Floor 1338 -> 1342.
# 2026-08-31 onboarding-redesign (T4: thesis/problem/tagline on the statement
#   scaffold): +16 pins, all NEW, new class StatementTrioCopyTests
#   (OnboardingRedesignCopyTests.swift) — CopyBank.Thesis/Problem/Tagline
#   verbatim pins (headline/sub/cta) + banned-vocabulary sweeps + the
#   capitalization-law pin on Tagline's "Tithe"; source-scan pins that each
#   rebuilt screen actually composes through StatementScreen/StatementHeadline/
#   StatementSub and the CopyBank symbols (not a raw literal or the retired
#   GhostPill/AppText chrome) — testScreen2RendersBothTheHeadlineAndTheSub
#   ThroughCopyBank is this task's named mutant (Screen2_Problem's
#   StatementSub(CopyBank.Problem.sub) line removed -> dies, verified live,
#   reverted byte-identical); routing-wiring pins (state.advance()/goBack()
#   unchanged, thesis has no back call). T4 also flipped
#   problemBackdrop/taglineBackdrop from mounted:false to mounted:true in
#   ImagerySlot.swift (ImagerySlotTests' two mounted assertions + the mount-
#   inventory literal retargeted in place, zero new test methods there).
#   xcresulttool test-results summary: 1358 total (1354 passed, 4 skipped,
#   0 failed). Floor 1342 -> 1358.
# 2026-08-31 onboarding-redesign (T5: howItWorks/pathConcrete/theDeal to
#   node grammar): +22 pins, all NEW, new class
#   HowItWorksPathConcreteTheDealCopyTests (OnboardingRedesignCopyTests.swift)
#   — CopyBank.HowItWorks verbatim pins (headline/3 steps/cta) + the
#   CRITICAL path-agnostic sweep testHowItWorksNeverNamesAPath (this task's
#   named mutant: a path name re-added to howItWorks's copy -> dies —
#   verified live with a literal "Save, Move, or Give" reintroduction into
#   step2, reverted byte-identical) + a source-scan pin the screen carries
#   no per-method card component/state reference at all;
#   CopyBank.PathConcrete/TheDeal method-aware PURE FUNCTIONS
#   (sub(for:)/cells(for:)) tested directly against all three TitheMethod
#   cases plus the defensive nil fallback — no render pass needed; source-
#   scan pins confirming each screen composes through StatementScreen/
#   CopyBank and theDeal reuses the commitReview FactCell/card-background
#   treatment verbatim (the brief's explicit "reuse that cell treatment"
#   instruction); routing-wiring pins (state.advance()/goBack() unchanged
#   on all three). T5 also flipped howItWorksBackdrop/pathConcreteBackdrop/
#   theDealBackdrop from mounted:false to mounted:true in ImagerySlot.swift
#   (ImagerySlotTests' three mounted assertions + the mount-inventory
#   literal retargeted in place, zero new test methods there), and
#   retargeted RedirectOrderTests.testHowItWorksRowsFollowTheRuling (the
#   removed Screen5B_HowItWorks.rows/HowRow symbols no longer compile) into
#   testHowItWorksNoLongerCarriesAPerPathList — same file, zero new test
#   methods, coverage preserved per the never-delete-a-pin rule.
#   xcresulttool test-results summary on the tree at (this task's commit):
#   1380 total (1376 passed, 4 skipped, 0 failed). Floor 1358 -> 1380.
# 2026-08-31 onboarding-redesign (T6, two commits):
#   Commit 1 (review follow-up, controller ruling from T5's review): extracted
#   the back-chevron/CTA/reveal boilerplate duplicated across five
#   StatementScreen consumers into Tithe/Components/StatementChrome.swift
#   (StatementChrome/StatementBackButton/StatementContinueCTA), retargeting
#   Screen1_Thesis/Screen2_Problem/Screen4_Tagline/Screen5B_HowItWorks/
#   Screen6B_PathConcrete onto it — zero visual change (StatementContinueCTA's
#   `isEnabled` defaults to `true`, rendering identically to every existing
#   call site). +4 pins, all NEW, in StatementScreenTests.swift:
#   testStatementChromeOnBackDefaultsToNilWhenNotInjected,
#   testStatementChromeAcceptsAnInjectedOnBackClosure,
#   testStatementContinueCTAIsEnabledDefaultsToTrue,
#   testStatementContinueCTAAcceptsInjectedIsEnabledOverride.
#   Commit 2 (the fork, OB-3): Screen6_Redirect rebuilt as three selection
#   cells composited over forkBackdrop (mounted:true), replacing the shipped
#   SilverCard/mist feed — CopyBank.Fork (locked verbatim, incl. the Aug 30
#   audit's routed fitness line "Your Tithe is repaid in movement.");
#   headline/sub still render through StatementHeadline/StatementSub (the
#   node's own `stmt` derivation); an AX5 ScrollView fallback the fork does
#   NOT inherit for free (it does not go through StatementScreen) but needs
#   MORE than any StatementScreen consumer (sub + three cells above the CTA).
#   selectedMethod write path unchanged (cell tap -> state.selectedMethod,
#   Continue gated on it, action state.advance() — same as shipped); the
#   savings kill-switch filter carried forward. +15 pins, all NEW, class
#   ForkCopyTests (OnboardingRedesignCopyTests.swift): verbatim copy pins
#   (headline/sub/cta/three cell lines) + a banned-vocab sweep; THE ORDER PIN
#   testForkCellsAreInFutureFitnessPhilanthropyOrder (this task's named
#   mutant — a two-entry swap in Screen6_Redirect.cells was verified live to
#   kill both this test AND RedirectOrderTests.testOnboardingPathCardsFollow
#   TheRuling, reverted byte-identical); a cell-carries-its-own-line pin;
#   source-scan pins for the direct-EditorialImageView/NOT-StatementScreen
#   mount, the StatementHeadline/StatementSub reuse, the selectedMethod write
#   path, the Continue gate + advance call, the back-navigation call, the
#   savings filter, and the AX5 branch (incl. that both layouts share
#   contentColumn/continueCTA rather than duplicating). RedirectOrderTests'
#   two Screen6_Redirect.allCards/PathCard pins RETARGETED onto cells/
#   PathCell (same two methods, zero new test methods, coverage preserved —
#   never-delete-a-pin). ImagerySlotTests' forkBackdrop mounted-flag assertion
#   and the mount-inventory literal RETARGETED in place (zero new test
#   methods). Text-safety proven on-simulator at 402x874 with the dev-default
#   backdrop and showThirds (screenshot saved to .superpowers/sdd/2026-08-31-
#   onboarding-redesign-plan/task-6-fork-screenshot.png): both cell states
#   (selected light-card / unselected dark-card-over-photo) read clearly
#   against the photograph, and tapping Fitness live-verified the
#   selectedMethod write enabling Continue.
#   xcresulttool test-results summary: 1399 total (1395 passed, 4 skipped,
#   0 failed). Floor 1380 -> 1399.
# 2026-08-31 onboarding-redesign (T7): audit flow restyle + the WANTS
#   question. Step 0 (controller ruling from T6's review): AX5 simulator walk
#   of the fork, screenshot-only (no taps) — PASS with NO code change
#   (screenshot saved to .superpowers/sdd/2026-08-31-onboarding-redesign-plan/
#   task-7-ax5-fork-01.png): headline/sub/all three cells fully visible, no
#   clipped text, Continue reachable at AX5 via the existing ScrollView
#   fallback. Step (a) RATE_OPTS ruling: KEEP the shipped 4-statement x
#   Never/Rarely/Sometimes/Often ratings engine (AuditResult.ratings:
#   [String: [Int]]); the node's RATE_OPTS (3-option single pick per
#   platform) is a data-model rewrite this task is not authorized to make —
#   only AuditResult.wants is. Adopted only the ratings screen's locked
#   headline ("What did it give back?"). Full evidence + both option lists
#   in CopyBank.Audit's own doc comment and task-7-report.md.
#   AuditResult.wants: [String] added ADDITIVE (custom Codable init(from:)
#   with decodeIfPresent, since Swift's synthesized Decodable does NOT fall
#   back to a default for a missing key) — commitments field frozen,
#   AuditContent.commitments frozen alongside it (both still pinned by the
#   Task 2 persistence-key-freeze test). AuditFlowView restyled onto
#   TitheDark/TitheType (migrating off AppColor/AppFont/AppText, Task 4's
#   precedent): intro (flat gateGround statement, no photo — hand-rolled AX5
#   ScrollView fallback since it doesn't go through StatementScreen),
#   platforms/ratings/the WANTS step (new AuditChoiceRow/
#   AuditDarkSegmentedRating dark checklist components), noted (photo
#   statement through StatementScreen/StatementChrome, auditNotedBackdrop
#   mounted true). auditNoted echo-builder (AuditFlowView.notedEchoLine(for:))
#   is a pure function, wants (canonical AuditContent.wants order, never tap
#   order — AuditFlowView.orderedWants derives it the same way
#   orderedSelected already does for platforms) -> the member-facing sub
#   line; empty wants renders the neutral tail alone (skip path). Retake
#   flow: restoreIfNeeded() now also hydrates selectedWants from saved.wants
#   — the SAME AuditFlowView is the retake surface for this model (no
#   separate retake screen exists for it; AuditPlatformSelectionView/
#   AuditQuestionView/AuditCommitmentView/AuditRetakeView were checked and
#   belong to an entirely different reflective-questionnaire system,
#   AuditService/SchemaV4.AuditResponse — a spec-vs-code correction recorded
#   in task-7-report.md, left untouched). +31 pins, all NEW: 10 in
#   AuditResultStoreTests.swift (wants round trip, the legacy-decode named
#   mutant, empty-defaults-to-[], store round trip, 6 echo-builder pins
#   incl. the echo-ignores-wants named mutant target and the skip-neutral
#   case) + 21 in new class AuditFlowCopyTests (OnboardingRedesignCopyTests.
#   swift): verbatim copy pins, banned-vocabulary sweep, the WANTS
#   persistence-key freeze (list + echo-phrase map), and source-scan pins for
#   the WANTS/noted wiring, canonical-order save, commitments-saved-empty,
#   the retake restore line, and the retired-light-token sweep. Both named
#   mutants verified live: echo ignoring wants (5 failures) and legacy
#   decode dropping commitments (3 failures, incl. the named test) — both
#   reverted, reran green.
#   xcresulttool test-results summary: 1430 total (1426 passed, 4 skipped,
#   0 failed). Floor 1399 -> 1430.
# 2026-08-31 onboarding-redesign (T8: cold start + app selection to node —
#   ReAuthorizationModalView/Screen8_AppSelection restyled onto TitheDark/
#   TitheType, keeping FocusAuthorizationService's Screen Time wiring and the
#   FamilyActivityPicker interaction byte-identical; SplashView carries no
#   changes, already built to comp in an earlier slice). +17 pins, all NEW:
#   1 controller-ruling backfill (AuditFlowCopyTests.
#   testAuditIntroSkipIsPinnedVerbatim, an exact-match pin for
#   CopyBank.Audit.introSkip that was previously covered only by the
#   banned-vocab sweep) + 16 in new file ColdStartAppSelectionCopyTests.swift
#   (ReAuthorizationGateCopyTests: 10 — the dedicated reauthorizeHeadline/Sub
#   verbatim pins, banned-vocab sweep, a non-collateral-damage guard proving
#   the SHARED ScreenTimeGate.headline/.body (SessionSetupView's own alert
#   copy) are untouched, source-scan pins for the node's ground/grain and
#   the dedicated copy, a service-wiring-unchanged pin (requestAuthorization/
#   isMembershipRevoked/lastFailure/openSettingsURLString all present), the
#   WIRING-FLAG pin proving no "Not now" dismiss control was wired and the
#   CTA stays "Enable Access", the retired-adaptive-background-token guard,
#   and the cold-start-ordering source-scan against TitheApp.swift's real
#   Gate 4 predicate; AppSelectionCopyTests: 6 — CopyBank.AppSelection
#   verbatim pins + banned-vocab sweep, the dark-ground/node-copy source-scan,
#   the FamilyActivityPicker-wiring-unchanged pin, and the retired-light-
#   token sweep). xcresulttool test-results summary: 1447 total (1443
#   passed, 4 skipped, 0 failed). Floor 1430 -> 1447.
# 2026-08-31 onboarding-redesign (T9: Future + Philanthropy rails to node
#   grammar): +16 pins, all NEW, new file FuturePhilanthropyRailsCopyTests.swift
#   — FutureRailCopyTests: 4 (destination/source headline verbatim pins,
#   sub capitalization-fix pins, the capitalization-law sweep across all
#   five new strings, banned-vocab sweep); PhilanthropyCopyTests: 3
#   (headline verbatim, sub capitalization-fix, banned-vocab sweep);
#   AmountHeadlineRegressionTests: 2 — protects the 2026-07-31 founder
#   ruling that keeps Screen9_Amount's headline "What's it worth?" rather
#   than adopting the node's locked headline (this task's hard constraint
#   scoped that adoption to "visual treatment only"; flagged for founder
#   review in task-9-report.md) + a TitheAmountPolicy-still-deferred-to pin;
#   LinkAccountsCopyAdoptionTests: 5 — CopyBank.FutureRail adoption
#   source-scan, the WitnessConsent-still-CopyBank-only pin (this task's
#   named mutant lives here: CopyBank.WitnessConsent.cta temporarily
#   reworded -> WitnessConsentCopyTests.testTheFounderLinesArePinnedVerbatim
#   died, reverted byte-identical, verified live), the commitment-checkbox-
#   wiring-unchanged pin, the 62fc293 token-fetch-error-arm survival pin,
#   and the skip-button-still-routes-through-OnboardingState pin;
#   CharityPickerCopyAdoptionTests: 2 — CopyBank.Philanthropy adoption
#   (scoped to the Screen9C_CharityPicker struct body specifically, since
#   MethodSwitcherSheet in the same file legitimately keeps the shipped
#   "Choose your cause." literal, out of this task's scope) + the fork
#   struct undisturbed pin. xcresulttool test-results summary: 1463 total
#   (1459 passed, 4 skipped, 0 failed). Floor 1447 -> 1463.
# 2026-08-31 onboarding-redesign (Task 10: fitness rail single-unit model,
#   OB-2, + engine migration). Controller rulings R-T10-1 (force-migrate the
#   legacy steps+minutes compound goal-config record to steps-primary,
#   minutes retired; hard boundary — never rewrite an active/open
#   consequence record, verified by two tests that construct one on the
#   SAME suite the migration runs against and prove it decodes back
#   byte-for-byte identical) and R-T10-2 (Screen11_FitnessConfig splits
#   into fitGoal/fitTarget as ONE OnboardingScreen case with internal
#   two-step navigation — zero routing-spine change;
#   ResequenceRoutingTests left untouched, verified green). +23, all NEW:
#   FitnessGoalMigrationTests (6) — legacy migration + persistence,
#   idempotency, guard precision (does not over-fire for a steps-only
#   legacy member or a Build-24 member's explicit secondary), the two
#   hard-boundary ledger-untouched tests; OnboardingStoreTests (+8) —
#   FitnessGoalPolicy.range/step/defaultTarget per-unit pins (named mutant:
#   "range floor wrong per unit" — killed live, mutated+reverted) and
#   saveSingleUnitFitnessGoal's write-path correctness (named mutant: "unit
#   dropped from consequence record" — killed live at its write-side root
#   cause); FitnessConsequenceTests (+2) — the same "unit dropped" mutant
#   re-verified at the full engine boundary across all four units, and the
#   "mid-session unit integrity" interrogation pin (a config change while a
#   session is already polling does not retroactively alter what that
#   session measures); FitnessConfigCopyTests (+7, in
#   OnboardingRedesignCopyTests.swift) — verbatim copy pins, banned-
#   vocabulary + explicit "window" sweep, and source-scans confirming the
#   CopyBank symbols are used, R-T10-2's no-new-OnboardingScreen-case rule
#   holds, and writes go only through the single-unit save path.
#   xcresulttool test-results summary: 1486 total (1482 passed, 4 skipped,
#   0 failed). Floor 1463 -> 1486.
# 2026-08-31 onboarding-redesign (T11: startingSchedule reveal hybrid +
#   celebration statement, OB-1): +22 pins, all NEW —
#   StartingScheduleBuilderTests (+6): earliestStartHour(in:) — empty draft
#   -> nil, single-block, minute-aware tie-breaking, same-day two-block
#   ordering, day-independence, and the named-mutant target
#   (testEarliestStartHourMatchesTheWorkdayAnchorNotSeven, workday's anchor
#   is 10 — a hardcoded "always 7" derivation must fail it; verified live,
#   reverted byte-identical). OnboardingRedesignCopyTests.swift, new class
#   StartingScheduleRevealAndCelebrationCopyTests (+16): the reveal's
#   node-grammar headline/sub/CTA pins + the retired-CMO-lock-string
#   guard + source-scan of StartingScheduleFlowView.swift; the celebration
#   headline/CTA pins, the reclaimLine(startHour24:) pure-function pins
#   (nil no-draft fallback, the node's own "at 7" example, and the full
#   12-hour boundary sweep 0/8/12/13/18/23), and source-scans of
#   Screen14_Celebration.swift confirming the StatementScreen scaffold and
#   the absence of the brand-reserved OB-4 line and the retired "Welcome."/
#   "Begin" literals. xcresulttool test-results summary on the tree at
#   e3227211: 1508 total (1504 passed, 4 skipped, 0 failed). Floor 1486 -> 1508.
# 2026-08-31 onboarding-redesign (T13: ratings screen to the node's
#   single-pick UI, K.5): +15 pins, all NEW — AuditFlowCopyTests (+9): the
#   3 verdict capsule labels verbatim, the ratingsHeadline wiring source-scan,
#   the structure pin killing the shipped ratingIndex pager and requiring a
#   one-screen ForEach(orderedSelected)/AuditVerdictCapsules wiring, the CTA-
#   never-gated-on-verdict-completeness resolution (scoped to ratingsStep
#   alone), the named-mutant target (testAuditFlowViewSavesVerdictsAtThe
#   WantsStepSaveCall — dropping platformVerdicts: from the save call fails
#   it; verified live, reverted byte-identical), and the retake-hydration
#   source-scan. AuditResultStoreTests (+6): normalizedVerdicts' drop-
#   deselected-platforms rule, the AuditVerdict rawValue persistence-key
#   freeze, the fresh round-trip, the legacy-decode named mutant (a
#   post-Task-7 record with "wants" but no "platformVerdicts" key must
#   decode with wants/commitments/ratings/selectedPlatforms intact and
#   platformVerdicts == [:]), the AuditResult.empty default, and the saved-
#   record round-trip. Also 1 NEW call-site pin (controller ruling, Task
#   11's review, this task's STEP 0) in StartingScheduleRevealAndCelebration
#   CopyTests: Screen14_Celebration's reclaimLine if-let brace-matched to
#   assert no `else` fallback renders when nil (named-mutant target,
#   verified live — an added else branch fails it — reverted byte-identical).
#   xcresulttool test-results summary on the tree at 32af1e7: 1523 total
#   (1519 passed, 4 skipped, 0 failed). Floor 1508 -> 1523.
# 2026-09-01 Task 16 (paywall rebuild to node's two-card grammar, §L.1):
#   +9 PaywallCopyTests in OnboardingRedesignCopyTests.swift — verbatim copy
#   pins, kept-dynamic-footnote pin, no-hardcoded-price-literal source scan,
#   card-order named-mutant guard (verified: a Monthly-then-Annual swap
#   fails it, reverted byte-identical), migration-off-deprecated-system pin,
#   screen-interrogation pin (purchase-in-flight/restore/offline/AX5).
#   xcresulttool test-results summary on the tree: 1537 total (1533 passed,
#   4 skipped, 0 failed). Floor 1528 -> 1537 (this task's own +9 net-new;
#   the prior 1523 -> 1528 bump landed in an external session's Task 15,
#   already reflected in the constant above but not logged here).
# 2026-09-01 Task 17 (copy corrections batch — amount/fitTarget/
#   linkChecking/exitPending, §L.1): +4 pins, all NEW —
#   FitnessConfigCopyTests.testTargetSubIsPinnedVerbatim and
#   testFitTargetRendersBothTargetSubAndChangeableNoteAsSeparateTextCalls
#   (OnboardingRedesignCopyTests.swift, the two-strings-both-present named
#   mutant target — targetSub/changeableNote collapsed into one string
#   dies it); FuturePhilanthropyRailsCopyTests.testSourceSubIsRetargeted
#   ToTheNodesCredentialsLine (split out of the pre-existing subs pin, not
#   a net-new surface but a net-new test method);
#   CoreLoopCopyTests.testEarlyExitDecisionViewKeepGoingButtonIsSentence
#   CaseNotUppercase (source-scan for absence of .textCase(.uppercase)/
#   .tracking(...)/minHeight: 60 on the Keep going button). The Amount
#   headline pin (FuturePhilanthropyRailsCopyTests.testAmountScreenHeadline
#   IsUnchangedByTheRestyle) was RETARGETED in place, not added — same
#   method, opposite assertion (guards the new CopyBank.OnboardingRedesign
#   Amount pair instead of the superseded 2026-07-31 literals). Step 0
#   (T16 review fix) extended testNoHardcodedPriceLiteralsInScreenOrCopy
#   Bank to actually scan CopyBank.OnboardingRedesignPaywall's own source
#   block, as its name always promised — zero new test methods (existing
#   test extended), reports (not deletes) a second, unrelated, already-
#   ruled hardcoded-price string it found outside that scope
#   (CopyBank.SignIn.aboutBody, D10-ruled, pinned in SignInThresholdTests/
#   LinkFailureCopyTests). xcresulttool test-results summary on the tree:
#   1541 total (1537 passed, 4 skipped, 0 failed). Floor 1537 -> 1541.
# 2026-09-01 Task 18 (sessionComplete verification + ctaLabel17/title34Bold
#   typography wave, §L.1/§L.2): +15 pins, all NEW — 4 characterization pins
#   in CoreLoopDesignTokenTests (ctaLabel15-unchanged, ctaLabel17,
#   title34Bold, sessionCompleteHeadline38 — face/size/tracking); 8 in
#   CoreLoopCopyTests (sessionComplete Done-button + headline retarget,
#   CommitUnlockView/ActiveSessionView Tabs-owned boundary pins x2,
#   EarlyExitDecisionView Keep-going retarget, ExitConfirmView primary/
#   secondary split, StatementContinueCTA retarget, CommitReviewView
#   headline retarget); 3 in OnboardingRedesignCopyTests (Screen6C_YourTithe
#   CTA retarget, Screen13_Paywall CTA retarget, Screen13_Paywall headline
#   retarget). CORRECTED 2026-09-01 (Task 18 review, Finding 2): this entry
#   originally said "9 in CoreLoopCopyTests"/"2 in OnboardingRedesignCopyTests"
#   — a per-file arithmetic slip (4+9+2 also sums to 15 by coincidence, which
#   is why it wasn't caught by the floor check); direct `grep -c` on the
#   diff confirms 4+8+3=15, matching the floor bump exactly. The
#   sessionComplete photo-mount pin (testSessionCompleteViewMounts
#   TheSessionCompleteGroundSlot) was EXTENDED with a dated §L.2 doc-comment
#   note, not duplicated — it already asserted exactly what this task's
#   part (a) needed. xcresulttool test-results summary on the tree:
#   1556 total (1552 passed, 4 skipped, 0 failed). Floor 1541 -> 1556.
#   Named mutant (ctaLabel17 weight Face.medium -> HelveticaNeue-Bold
#   reverted) verified live to kill testCtaLabel17FaceSizeTrackingCharacterization.
# 2026-09-02 Task 18 review fix round (Finding 1, MEDIUM): statement38's
#   real direct consumers, EarlyExitDecisionView/exitPending and
#   ExitConfirmView/exitConfirm (not commitUnlock, which never used it —
#   the "two consumers" doc-comment claim was inherited from statement38's
#   own stale comment, uncorrected until this round), verified against
#   their own nodes (node-exitPending.html/node-exitConfirm.html, both
#   data-dc-tpl="79": font-weight:700;font-size:34px;letter-spacing:-0.03em)
#   turned up the identical weight/size defect Task 18(a) fixed for
#   sessionComplete. Retargeted both headlines statement38 -> title34Bold
#   (34px matches exactly) with two new named tracking constants
#   (exitPendingHeadline34, exitConfirmHeadline34, both -0.03*34). Does NOT
#   touch statement38 itself or the StatementHeadline fan-out (11+ screens,
#   deliberately out of scope — the re-gate walk's job). +3 pins, all NEW —
#   1 tracking characterization (CoreLoopDesignTokenTests), 2 source-scan
#   retarget pins (CoreLoopCopyTests, one per screen). xcresulttool
#   test-results summary on the tree: 1559 total (1555 passed, 4 skipped,
#   0 failed). Floor 1556 -> 1559. ctaLabel17 mutant re-verified live to
#   still kill its pin on the post-fix tree, then reverted byte-identical.
# 2026-09-02 Task 19 (manifesto off the June suede): ManifestoView.swift's
#   chrome retargeted off its suede-era comp-cream constant and private
#   SuedeGrain-tiling pass onto the statement-world TitheDark grammar
#   (ExitGateGrain, TitheDark.ink, the ctaLabel17 primary-pill convention);
#   the .manifestoWash scrim contract, all beat copy, sequencing, and the
#   R-V2-1 "Continue" ctaFinal pin are untouched (judgment documented at
#   ManifestoView.swift's own file header). +3 pins, all NEW, in
#   ManifestoChromeRestyleTests — a ground/chrome-token source-scan (no
#   suede token survives the file), a chrome-token pin (the restyled file
#   actually reads the named statement-world tokens), and a retired-grain
#   pin. xcresulttool test-results summary on the tree: 1562 total (1558
#   passed, 4 skipped, 0 failed). Floor 1559 -> 1562. Named mutant M8
#   (`TitheSuedeBackground` reintroduced into ManifestoView.swift) verified
#   live to kill testNoSuedeGroundTokenRemains, then reverted byte-identical.

FAILED=0
note() { printf '\n=== %s ===\n' "$1"; }
fail() { printf '  FAIL: %s\n' "$1"; FAILED=1; }

note "iOS tests ($SIMULATOR)"
xcodebuild test -scheme Tithe -destination "$DEST" "${XCB[@]}" 2>&1 | tee "$LOG_IOS" | grep -E "Executed [0-9]+ tests, with" | tail -2
ios_status="${PIPESTATUS[0]}"

# Anchor to the ONE summary that describes the whole run.
#
# The log carries ~55 "Executed N tests, with ..." lines — one per test class plus
# two run-level summaries. A bare `grep -q "...0 failures"` therefore matches as
# long as *any single class* passed, which is true in almost every failing run.
# xctest emits the run-level summary on the line immediately after the
# "Test Suite 'All tests' passed|failed at ..." result line; that is the only one
# worth reading.
ios_summary="$(grep -A1 -E "^Test Suite 'All tests' (passed|failed) at " "$LOG_IOS" \
  | grep -oE "Executed [0-9]+ tests, with .*" | tail -1)"
ios_count="$(printf '%s\n' "$ios_summary" | sed -nE 's/^Executed ([0-9]+) tests.*/\1/p')"

if [ "$ios_status" -ne 0 ]; then
  fail "iOS test run exited $ios_status"
fi
if [ -z "$ios_summary" ]; then
  fail "iOS tests produced no 'All tests' summary — the run did not finish"
else
  printf '%s\n' "$ios_summary" | grep -qE "and 0 failures" \
    || fail "iOS tests reported failures — $ios_summary"
  [ "${ios_count:-0}" -ge "$MIN_IOS_TESTS" ] \
    || fail "iOS suite executed ${ios_count:-0} tests, below the floor of $MIN_IOS_TESTS — tests were skipped or removed"
fi
grep -E "error: " "$LOG_IOS" | head -5  # informational only — does not affect the verdict

note "Backend tests"
(cd backend/functions && npm test --silent) 2>&1 | tee "$LOG_BACKEND" | tail -5
# Same idiom as stages 1 and 3. Without this, a non-zero exit from anything jest
# does not own — a failing `posttest` hook, a crash after the summary is printed —
# leaves "Tests: 18 passed" on disk and the gate calls it clean.
backend_status="${PIPESTATUS[0]}"
backend_summary="$(grep -E "^Tests: " "$LOG_BACKEND" | tail -1)"
backend_count="$(printf '%s\n' "$backend_summary" | sed -nE 's/.*[^0-9]([0-9]+) total.*/\1/p')"

if [ "$backend_status" -ne 0 ]; then
  fail "backend test run exited $backend_status"
fi
if [ -z "$backend_summary" ]; then
  fail "backend tests produced no summary line — jest did not finish"
else
  printf '%s\n' "$backend_summary" | grep -qE "[0-9]+ failed" \
    && fail "backend tests reported failures — $backend_summary"
  [ "${backend_count:-0}" -ge "$MIN_BACKEND_TESTS" ] \
    || fail "backend suite ran ${backend_count:-0} tests, below the floor of $MIN_BACKEND_TESTS — tests were skipped or removed"
fi

note "Release build"
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" "${XCB[@]}" -quiet 2>&1 | tee "$LOG_RELEASE" | grep -E "error: " | head -5
build_status="${PIPESTATUS[0]}"
if [ "$build_status" -ne 0 ] || grep -qE "error: " "$LOG_RELEASE"; then
  fail "release build has errors"
fi

# Amount-clamp literal guard (F2a review, Minor 7). The editor's clamps are
# unit-tested through named helpers, but a literal written back INLINE in the
# view body would bypass those helpers and go uncaught. This closes that hole.
# `^[^/]*` skips comment lines, which quote the retired literal deliberately.
note "Amount clamp literals"
if grep -nE '^[^/]*min\(max\(' Tithe/Screens/Schedules/ScheduleEditorView.swift; then
  fail "ScheduleEditorView contains an inline min(max(...)) amount literal — route through TitheAmountPolicy (F2a)"
fi

note "VERDICT"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."
  exit 0
else
  echo "FAIL — do not ship. See failures above."
  exit 1
fi
