# End of Day — July 6, 2026 (Fable session overview)

**For Ireland. Everything below is committed and pushed on `ui-ux-audit-polish`.**
Final suite state at my last gate: **417 tests · 0 failures · 4 skipped** (started the day at
340). Two Claude sessions worked in parallel today under your evening blanket grant; this
document covers **this session's** work and points to the other's. 46 commits landed on the
branch today across both.

---

## The day in one paragraph

Morning: your six confirmations executed — the approved fix batch, destination naming wired
display-only, bank test seams, the App Store name locked, and **TitheWatch built and verified
live on a paired simulator**. Afternoon: the charity-rail question settled from code
(Every.org only), **Dwolla data-sharing deferred to the savings path** on your approval, the
counsel pack reconciled and extended, four risk documents drafted, the **kill-switch built**
(later deployed by the parallel session — verified live, fail-open). Evening, under the
blanket grant: a six-hat expert review of the whole company, and everything buildable from it
shipped the same night.

---

## Part One — open action items, closed tonight

**deleteAccount is counsel-Q2-ready (both halves).** The unambiguous half is fixed: the
Google Calendar OAuth token (`integrations`) now dies with the account, matching the drafted
privacy promise; `counters` and the orphaned `transferLookup` routing docs are swept too. The
Nacha half is now a **one-boolean flip**: an ACH retention-hold seam copies transfers +
consents to a marked retention area before purge when enabled — default off, preserving
shipped behavior until counsel answers.

**Money-rail hardening (from tonight's payments-hat sweep, all founder-gated → authorized).**
Four verified risks closed:
- *Wrong-account hazard after re-link* — re-linking a bank appends records; four different
  code paths picked one arbitrarily, so a funding source could be created from a dead account
  or a balance check could read the stale one. All four now deterministically pick the newest.
- *Dedupe hole on webhook-healed transfers* — healed records now carry the session ID, so the
  duplicate-transfer check can see them.
- *Status regression* — a slow poll can no longer overwrite a webhook's final
  processed/failed status with a stale "pending."
- *Gate consistency* — NaN amounts rejected explicitly; the third Dwolla callable
  (funding-source creation) now honors the kill-switch like the other two.

**Dispositions:** #69 (investments graceful failure) closed — shipped in June, re-verified
and further hardened tonight. #50 (Starting Schedule) deliberately left alone — the parallel
session was actively working that exact territory tonight; collision would have cost more
than a day. Orphan cleanup resolved as a no-op (files already gone; `Screen5_Intent` stays,
still referenced).

**Note on deploys:** the parallel session deployed all functions to production under your
grant (kill-switch verified live returning fail-open). **My backend fixes landed after that
deploy** — one more `firebase deploy --only functions` picks them up.

## Part Two — the six-hat review: what each expert found

Full reports live in the session transcript; every claim was file:line-verified. The essence:

- **Growth:** zero funnel instrumentation existed — the launch cohort's D1/D7 was about to be
  unmeasurable forever. The invite share text was generic. No ratings engine. Post-trial push
  cadence (4 weekly for 30 days) is structurally a win-back sequence — **needs your re-read**
  (flagged in the monetization log). Screenshot caption 6 claims "Invite-only." — the app is
  paywall-gated; that's an App Review 2.3 exposure (**flagged in LISTING.md with truthful
  alternatives**).
- **Product:** the receipt's "Back to history" button didn't go to history; the dashboard's
  unsettled line documented itself as tappable but wasn't; the "what is this time for?" field
  exists in the data model but no screen captures it; the promised settlement confirmation
  notification doesn't exist; a session kept on the wrist evaporated without acknowledgment.
- **Payments:** the four fixes above, plus two items routed onward: the KYC `retry` dead loop
  (needs a full-SSN question answered by Dwolla/counsel before code), and post-settlement ACH
  *returns* being invisible to the member (posture question for counsel first).
- **Finance:** two different paywalls with different defaults were live at once — the annual
  mix your pricing model depends on was random. The investor overview stated the Plaid-cost
  decision as made; the decision log says deferred (**both now reconciled/flagged**). The
  Apple-refund-vs-settled-transfer edge case has no owner.
- **Legal:** three genuinely new counsel questions (now **Q23–Q25 in the pack**): per-debit
  authorization language at the exit moment, an 18+ ToS floor with no in-app attestation, and
  Every.org's own donor-data handling. Plus a fact-check: the ToS describes the slide gesture
  as "confirming the transfer," but the slide carries no authorization text (the *next* screen
  restates amount + destination).
- **CMO:** firm recommendation for the Jul 25 branch — **go quiet on savings (a), never
  market it as "arriving" (c)**; "savings arrives soon" is structurally a countdown, and the
  un-cloneable claim ("money to your own savings") must be true the moment someone checks.
  Blessed the subtitle ("You set the stake. It holds." — recorded as working pick, your final
  call stands), loosened the Aug 28 caption, endorsed "Request an invitation."

## What shipped from the review (tonight, suite-gated)

1. **ActivationMilestones** — write-once funnel timestamps (onboarding completed, first
   session recorded/completed), local + Firestore mirror. The three deciding metrics become
   measurable for the launch cohort.
2. **ReviewPromptGate** — the native rating ask, brand-lawful by construction: only after 3+
   kept sessions, only 72+ hours clear of any consequence, once per version, never near money.
3. **Invite grammar** — the share text is now "*[Name] thinks you belong here.*" (the
   canonical member-proposal sentence). Lands whenever community re-ships from behind the
   parallel session's coming-soon flag.
4. **Annual-first, everywhere** — Screen13 now matches PaywallView: annual first and
   pre-selected, monthly one tap away at full price. Order and default only; zero copy edits.
5. **Honest surfaces** — the dashboard's unsettled line actually opens Tithe History now (44pt
   target, VoiceOver hint), and the receipt's "Back to history" does what it says.
6. **The wrist's terminal beat** — a session that runs its full course on the watch shows one
   word, "Kept.", for six seconds. Breaking early never shows it. No confetti, ever.
7. **Docs:** counsel pack Q23–Q25 + exit-moment fact-check row + index addendum; branch-(a)
   shadow variants for the listing, Email 3, and the what's-new line (so Jul 25 can never
   cause an RC-week copy scramble); monetization-log addendum; investor-overview caveat.

## Deliberately NOT done, and why

- **Session-intent capture (#84)** and anything touching `SessionService` — the parallel
  session owned that file all evening (SchemaV4, priority lock). Highest-leverage next build.
- **KYC-retry fix and ACH-return surfacing** — both need counsel/Dwolla answers first
  (Q23-adjacent + the routed questions); code before posture would be guessing.
- **Watch complication** — real value, but it's a new extension target; not worth starting at
  this hour of a 46-commit day. Spec'd in the watch brief.
- **The exit-moment authorization line** — staged as a counsel question (Q23) instead of
  shipped copy; money-surface language doesn't go live unblessed.
- **No sends, no deploys by this session** — the counsel email waits for Jul 13 and your
  placeholders; deploys stay human-run (the parallel session ran tonight's).

## Your decision queue (consolidated, in priority order)

1. **Redeploy functions** once more to pick up tonight's rail fixes (5 min).
2. **Post-trial push cadence** — re-read the 4-weekly sequence against brand law before the
   Jul 28 freeze (monetization-log addendum has the framing).
3. **Screenshot caption 6** — pick a truthful line (options in LISTING.md).
4. **Subtitle** — CMO blessed "You set the stake. It holds."; say the word and it's final.
5. **Branch-(a) shadow copy** — one read of `LISTING-BRANCH-A-SHADOW.md` + the Email-3
   variant now saves RC-week panic later.
6. **Jul 13**: counsel cover email (placeholders, then send — pack now carries 25 questions).
7. Standing watches: Dwolla escalation reply, Moov intake response.

*QA results (landed after this doc was first written):* **ship-shaped on sim except one HIGH
defect — and that defect is now fixed.** The sweep passed cold launch, all three consequence
cards, the core loop with Live Activity, the Every.org handoff presenter, the ledger
aggregate, and dark rendering. The HIGH finding: at the largest accessibility size,
ExitConfirmView clipped BOTH actions off-screen — a member at AX5 could neither confirm nor
decline on the money screen. **Fixed same night** (scroll container that changes nothing at
standard sizes; verified at AX5 on-sim, suite 417/0/4). Two follow-ups remain on the device
checklist: the Every.org amount-pre-fill needs one manual Donate tap on hardware (Phase
8.3/8.4), and the path-selection CONTINUE pill slightly occludes the third card at rest (LOW,
scrollable — left for a designed pass, not a midnight patch).*
