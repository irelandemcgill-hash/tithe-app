# Proposal: Terms/Privacy links + the ineligible-member disclosure on the Release paywall

FD-130(c). Branch `proposal/paywall-terms-links`, worktree
`/Users/irelandmcgill/Tithe/.claude/worktrees/agent-a35224e024cb40a54`. Nothing here is landed;
`plan.md` is what landing the recommended option would touch.

## The problem (verified in code)

Release renders `PaywallScreen` (`Tithe/Screens/Redesign/PaywallScreen.swift`), reached from
`RedesignOnboardingContainerView.swift:198-200,273-281`. Before this patch it carried **no Terms
or Privacy link anywhere**. App Review Guideline 3.1.2 expects both reachable from a purchase
screen. The pre-redesign `Tithe/Screens/Paywall/PaywallView.swift:308-323` already has both,
opening `TermsOfServiceView`/`PrivacyPolicyView` in sheets from `:93-100`.

Separately, `SubscriptionService.isEligibleForTrial` (`Tithe/Services/SubscriptionService.swift:127,204-219`)
was read only by the pre-redesign paywall. `PaywallScreen`'s footnote unconditionally opened with
"Fourteen days free." (`:150` pre-patch), regardless of whether StoreKit will actually grant an
intro offer to this member.

## What this patch builds

Both are staged behind explicit inputs on `PaywallScreen` — no `SubscriptionService.swift` edit,
no new service call inside the screen (money-path hard gate; `SubscriptionService.swift` is
read-only per the dispatch). `RedesignPaywallFlow.swift` supplies both from the environment's
`subscriptionService`, the same way it already reads `subscriptionService.isSubscribed`.

### The two layout options (both built, for the pick)

Both reuse the two shipped labels verbatim — `"Terms of Service"` / `"Privacy Policy"`
(`PaywallScreen.swift:313-314`, sourced from `PaywallView.swift:309,323`) — composed from
`TitheQuietTextButton` (`Tithe/Components/Redesign/AuditContentBlocks.swift:29-59`), the same
primitive "Restore purchases" already uses on this screen. No hand-rolled button, no shadow, no
middle dot; the two links are separated by layout (18pt internal padding on each side, ≈36pt
visual gap in Option A) per `CLAUDE.md`'s "separate concepts with layout."

**Option A — `underDisclosure`** (`PaywallScreen.swift:288-296`): one row, directly beneath the
compliance disclosure, in the scrolling content — not the pinned CTA footer. Always drawn
(gated on the layout choice alone, never on `productsAvailable`), so it survives the
store-unreachable state too.

- `captures/eligible-optionA.png`
- `captures/ineligible-optionA.png`

**Option B — `footerBeneathCTA`** (`PaywallScreen.swift:267-273`): stacked, in the pinned footer,
beneath "Restore purchases" — literally two more calls to the same control, unmodified.

- `captures/eligible-optionB.png`

### Recommendation: Option A

Option B gives "Terms of Service" and "Privacy Policy" the same 44pt-tall, full-width visual
weight as "Restore purchases" — a control a member actually acts on. That over-states two minor
legal links relative to the screen's one committed action (`CLAUDE.md` Do-NOT 6: keep the screen
calm; the CTA is the one thing that should read as an action). Option A keeps them at the size and
weight of a footnote — which is what they are — and never crowds the pinned CTA group. It also
degrades better: in the store-unreachable state (`storeNotice`), Option A's row sits with the
other disclosure text while the CTA/Restore group is disabled/dimmed below; Option B would put two
live, tappable links directly beside a greyed-out Restore control, which reads inconsistently.

### P-55 — the ineligible-member disclosure (PROPOSED, never final)

`PaywallScreen.footnoteText(price:period:isEligibleForTrial:)` (`PaywallScreen.swift:198-202`):

```
"Fourteen days free. Then \(price) \(period), renewing until you cancel. Cancel any time in Settings."   // eligible (unchanged)
"\(price) \(period), renewing until you cancel. Cancel any time in Settings."                              // P-55, ineligible
```

Confirmed on device: `captures/ineligible-optionA.png` shows
"$79.99 a year, renewing until you cancel. Cancel any time in Settings." with no "Fourteen days
free" anywhere. This is marked PROPOSED (P-55) everywhere in the patch — it is not in the copy
register and is not final.

## The truth problem this does NOT fix — a founder decision

`PaywallScreen.Copy.headline` = `"Fourteen days, then you decide."` (`PaywallScreen.swift:299`)
and `Copy.cta` = `"Start the trial"` (`:300`) are **both `final`** in the copy register
(`.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv` rows 500-501). Both still
render, unchanged, on the ineligible capture (`captures/ineligible-optionA.png`) — a member who
just read a disclosure with no trial in it is still told the screen's headline is about a
fourteen-day trial and the button says "Start the trial." Per `CLAUDE.md`, rewriting a `final`
string is never an engineer's or agent's call — this is surfaced, not changed, and needs the
founder's word before it goes further (`plan.md` Task 3).

## What only hardware can prove

This was captured on iPhone 17 Pro (simulator `E8ABAB3C-B453-4E75-99E2-B8084043B39E`), Debug
build, fixture-seeded `isEligibleForTrial`/`linksLayout` (no real StoreKit product, no App Store
sandbox). Only a signed device build against a real (or StoreKit-sandbox) product config can prove:
Guideline 3.1.2 compliance as Apple's own reviewer reads it, that `isEligibleForTrial` actually
goes `false` for a real returning subscriber in production (the ruling in `plan.md` Task 3 depends
on this), and that the two sheets present correctly under real memory/App Review conditions rather
than the DEBUG fixture route.

## Captures

All in `.planning/proposals/2026-09-20-paywall-terms-links/captures/`, labelled in
`captures/README.md`: simulator (not device), Debug configuration, text size 100%, fixture data
(`ScreenFixtures`/`-titheSeed*` launch args, no real StoreKit product).

- `eligible-optionA.png` — eligible member, Option A (recommended)
- `eligible-optionB.png` — eligible member, Option B
- `ineligible-optionA.png` — ineligible member, Option A (also shows the headline/CTA truth problem)

## Tests

`TitheTests/PaywallTermsLinksTests.swift`, 6 tests, all passing; registered in `Tithe.xcodeproj`
(`test_everyTestFileIsListedInTheProject` tripwire satisfied). All three named mutants (`plan.md`)
were introduced by hand, run once, confirmed to fail their pin, then reverted and the suite
rebuilt green before the final captures and this patch were cut:

1. Drop the `guard isEligibleForTrial else { return compliance }` branch →
   `test_ineligibleMemberNeverReadsFourteenDaysFree` failed (`XCTAssertEqual` mismatch, "Fourteen
   days free..." where the ineligible sentence was expected).
2. Drop one `TitheQuietTextButton(title: Copy.privacy...)` call site from the footer stack →
   `test_bothLegalLinksExistVerbatimInBothLayouts` failed ("1" is not equal to "2").
3. Gate Option A's row on `productsAvailable` too → `test_optionARowIsNotGatedOnProductsAvailableOrTheFootnote`
   failed on both assertions.

Full suite (post-revert, clean): **2665 executed, 4 skipped, 0 failures** (`xcodebuild test`, same
simulator/derived data as above).
