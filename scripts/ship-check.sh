#!/usr/bin/env bash
# One command that answers: is this build shippable on the automated invariants?
# The human half lives in .planning/PRE-SHIP-CHECKLIST.md — this script does not
# and cannot judge those.
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Clear stale logs so a failed tee (e.g. permissions) can't leave a prior
# run's clean-looking output on disk for the grep checks below to read.
rm -f /tmp/tithe-ios-tests.log /tmp/tithe-backend-tests.log /tmp/tithe-release-build.log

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
# Mirrored from integration 9fe2e58.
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
MIN_IOS_TESTS=839
MIN_BACKEND_TESTS=18

FAILED=0
note() { printf '\n=== %s ===\n' "$1"; }
fail() { printf '  FAIL: %s\n' "$1"; FAILED=1; }

note "iOS tests ($SIMULATOR)"
xcodebuild test -scheme Tithe -destination "$DEST" "${XCB[@]}" 2>&1 | tee /tmp/tithe-ios-tests.log | grep -E "Executed [0-9]+ tests, with" | tail -2
ios_status="${PIPESTATUS[0]}"

# Anchor to the ONE summary that describes the whole run.
#
# The log carries ~55 "Executed N tests, with ..." lines — one per test class plus
# two run-level summaries. A bare `grep -q "...0 failures"` therefore matches as
# long as *any single class* passed, which is true in almost every failing run.
# xctest emits the run-level summary on the line immediately after the
# "Test Suite 'All tests' passed|failed at ..." result line; that is the only one
# worth reading.
ios_summary="$(grep -A1 -E "^Test Suite 'All tests' (passed|failed) at " /tmp/tithe-ios-tests.log \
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
grep -E "error: " /tmp/tithe-ios-tests.log | head -5  # informational only — does not affect the verdict

note "Backend tests"
(cd backend/functions && npm test --silent) 2>&1 | tee /tmp/tithe-backend-tests.log | tail -5
# Same idiom as stages 1 and 3. Without this, a non-zero exit from anything jest
# does not own — a failing `posttest` hook, a crash after the summary is printed —
# leaves "Tests: 18 passed" on disk and the gate calls it clean.
backend_status="${PIPESTATUS[0]}"
backend_summary="$(grep -E "^Tests: " /tmp/tithe-backend-tests.log | tail -1)"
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
xcodebuild build -scheme Tithe -configuration Release -destination "$DEST" "${XCB[@]}" -quiet 2>&1 | tee /tmp/tithe-release-build.log | grep -E "error: " | head -5
build_status="${PIPESTATUS[0]}"
if [ "$build_status" -ne 0 ] || grep -qE "error: " /tmp/tithe-release-build.log; then
  fail "release build has errors"
fi

note "VERDICT"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS — automated invariants hold. Now walk .planning/PRE-SHIP-CHECKLIST.md."
  exit 0
else
  echo "FAIL — do not ship. See failures above."
  exit 1
fi
