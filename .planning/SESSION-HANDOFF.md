# Session Handoff → Main Tithe App Build

**Written:** end of the Settlement-polish + Starting-Schedule + payments-hardening session.
**For:** the next session picking this up.
**Tree state at handoff:** clean, build green, 282 tests passing, `main` @ `a2769b7`. Scheme on Debug.

---

## TYPOGRAPHY — Inter locked + integrated (2026-06-01)

**Decision:** interface/body font = **Inter**, locked after CMO + UI/UX cross-functional review. Recorded in-code at the `TitheTypography` section of `TitheDesignSystem.swift`.

**Why Inter (not the earlier Figtree lean):** the premise changed mid-decision — ALL current fonts are PLACEHOLDERS (not real brand faces), and only the *interface* font is being chosen now (the display font is a separate, later branding decision that Inter will pair with). With no brand equity to preserve and pairing-flexibility paramount, Inter won on pure UX: best small-size legibility, Dynamic Type, tabular figures, i18n, and maximal neutrality (safest partner for a TBD display face).

**What's integrated (commits `adc597a` decision record, `a2769b7` integration):**
- `Inter_18pt` Regular/Medium/SemiBold/Light bundled in `Tithe/Fonts/` (OFL), registered in `Info.plist` UIAppFonts, wired into the project. PostScript names: `Inter18pt-Regular/-Medium/-SemiBold/-Light` (verified by parsing the name table).
- Used the **18pt optical cut** (right for 11–18pt UI text; not the 24/28pt display cuts).
- Body + Label + Caption tokens → `Inter18pt-Regular` — a faithful 1:1 swap of the single-weight placeholder.

**⚠️ OPEN — Ireland to specify exact weights per application LATER.** Current state is Regular everywhere (deliberate: keeps the device legibility test clean, no weight-hierarchy conflation). Medium/SemiBold/Light are bundled but **not yet referenced** — they're waiting on Ireland's detailed per-application weight spec (which token/surface gets which weight). Do NOT guess the weight hierarchy; wait for Ireland's direction.

**Still placeholder:** display/accent faces (RomeluVomelu, RoyaleCouture-Serif, LuxuriousScript) — pending the branding team's DISPLAY-font decision (that's the CMO's desk).

**Needs device verification:** run the app and check (a) legibility of Inter at 11–15pt incl. largest Dynamic Type in dark mode; (b) whether money/ledger amounts now render with **tabular figures** (Inter supports `tnum`; existing `.monospacedDigit()` calls should finally apply — if amounts still shift, wire tnum explicitly).

---

## TL;DR

Code is in good shape. The one thing that genuinely matters before trusting the money path: **Plaid + Dwolla have never been verified to actually run live.** We fixed real bugs in them and deployed, but every "test" so far is either unit tests (mock mode) or code inspection. The sandbox fallbacks are designed to *hide* the exact failures we'd want to catch. Closing that verification gap is the highest-value next step.

---

## What shipped this session (newest first)

| Commit | What |
|--------|------|
| `9cf3c17` | **Payments fixes** — persist Plaid `account_id` (CRITICAL, was production-breaking), Dwolla idempotency key, removed dead Plaid `initiateTransfer` export. Deployed to prod. |
| `6a64cb2` | App Store review notes — resolved Plaid sandbox/production demo inconsistency |
| `4caebee` | App Store review notes — corrected: **Dwolla** is the transfer rail, not Plaid |
| `869c6ac` | **Starting Schedule Phase 1 step 1** — pure builder + models, 18 tests |
| `a4ce1e3` | Worthy Habits copy decision — kept all current copy |
| `502e272` | (Settlement) inline rail-failure messaging in FulfillSheet |

Also: ran App Store listing copy via `tithe-cmo` → saved to `.planning/app-store-listing-draft.md`. Ran a code-level design-system audit (findings below, deferred).

---

## 🔴 THE BIG OPEN ITEM — Plaid/Dwolla unverified

**Status:** code correct by inspection, deployed, builds green, 282 unit tests pass — but **no live sandbox transaction has ever succeeded**, and there's **zero automated coverage** of the Cloud Functions. The savings consequence (real money rail) has never run end-to-end.

**Why it matters:** sandbox fallbacks mask failures. A green sandbox run can be the mock-token fallback succeeding while the real Plaid/Dwolla call fails. "It looked like it worked" is not evidence.

**Provider split (confirmed in `backend/functions/index.js`):**
- **Plaid** = account linking + verification only (no money movement)
- **Dwolla** = the ACH transfer rail (`initiateDwollaTransfer` is what the app calls)

**Verification attempt this session was blocked** by simulator friction: Settings app crashes on Apple-ID revoke, `createDwollaCustomer` is gated on `isNewUser` (needs a fresh account), bank-linking was skipped (savings method wasn't selected), and the StoreKit paywall blocks progress in a sim Release run.

**Recommended path to actually verify:**
- **A — Physical device** (cleanest): Sign-in-with-Apple, StoreKit sandbox, Plaid Link all behave on real hardware.
- **B — Backend integration script**: call the deployed functions directly with a real auth token; tests the money path + the `account_id` fix, skips iOS UI friction.
- **C — QA-mode launch-arg toggle**: force live mode + skip paywall so the simulator stops fighting. (Build once, reuse forever.)

**The tell:** after a sandbox pass, `firebase functions:log | grep -i "mock"`. Any `[Tithe] Using sandbox mock…` line = the real call failed and sandbox masked it.

---

## Payments fixes detail (`9cf3c17`)

- **account_id (CRITICAL):** Plaid `account_id` was never captured or stored, but Dwolla funding-source creation + identity match both need it. Broke funding sources in production; sandbox masked it. Fixed end-to-end: PlaidLinkView captures `account.id` → threaded through Screen9B/SettingsView → BankConnectionService → backend persists on the plaidItem doc.
- **Idempotency:** `initiateDwollaTransfer` sends `Idempotency-Key` (stable per session) — no duplicate ACH on retry.
- **Dead export removed:** required `firebase deploy --force` (done).
- **Deferred (low priority, NOT done):** swap plain `Error` → `HttpsError` for clean client codes; decide whether to enforce Identity Match before production.

**Env state:** `DWOLLA_ENV=sandbox`, `PLAID_ENV=sandbox` (Plaid flipped this session). `backend/functions/.env.bak-pre-plaid-flip` left as backup — delete once confirmed. Verify *deployed* env via Cloud Console (Functions → initiateDwollaTransfer → Variables); `firebase functions:config:get` does NOT read Gen-2 env.

---

## Starting Schedule Phase 1

**Shipped (`869c6ac`):** pure builder + models. `StartingSchedule.swift` + `StartingScheduleBuilder.swift`, 18 tests. Locked CMO rulings enforced in code: "considered starting point" (≤2 blocks/day, ≤2h/day, never all-day) and anti-escalation (audit intensity does NOT scale the schedule).

**Remaining (steps 2–5):** intake UI (3 questions — CMO wording needed), reveal/review surface (locked copy `a place to start.`), post-audit routing + Settings re-run entry, acceptance through `ScheduleService`. Then Phase 2 (DeviceActivityReport mirror). Source: `.planning/features/starting-schedule.md`.

---

## Design-system audit (deferred by Ireland)

Healthy mature system — 10/10 color discipline, comprehensive adaptive tokens. Three drift findings, **deferred, do not action without new instruction**:
1. Opacity scale doesn't match usage (most-used `0.5` ×25 isn't a token).
2. Card radii not standardized (raw 14/16 not in `TitheRadius`; Settlement LedgerView added raw 16/12/4).
3. 50 `.font(.system)` need SF-Symbol-vs-Text verification.

Visual layer (hierarchy/depth/motion) NOT assessed — needs `/ios-design-review` on device.

---

## Awaiting Ireland (none block each other)

1. **Verify Plaid/Dwolla** end-to-end (the big one above).
2. **Apple FC Distribution approval** — still gates TestFlight upload. Check-in scheduled 2026-06-03.
3. **App Store listing decisions** — 7 open questions in `.planning/app-store-listing-draft.md`.
4. **Founding-member marketing motion** — list, notes, TestFlight curation.
5. **Delete** `backend/functions/.env.bak-pre-plaid-flip`.

---

## Clean next actions, in order

1. **Verify Plaid/Dwolla** — physical device or backend script (recommended over re-fighting the simulator).
2. **Starting Schedule Phase 1 steps 2–5** — intake UI etc. (needs CMO wording for the 3 questions).
3. **App Store listing decisions** — clear the 7 open questions.
4. **TestFlight export + upload** — when Apple approves (~Jun 3).
5. Design-system drift — only if/when you want polish; deferred for now.

---

## Watch-item (still live)

Settlement-as-loophole: if post-launch data shows frequent fulfilling without improving session-completion, the fix is friction at the *break decision*, not the fulfill flow. Metric to watch; nothing to build now.

---

## SESSION CLOSE — 2026-06-02 (UI/UX audit + typography day)

**Branch:** `ui-ux-audit-polish` (NOT merged to main; no git remote configured → no PR yet).
**State:** build + full test suite green; working tree clean.

### Shipped today (commits on `ui-ux-audit-polish`, newest first)
- `f858d9c` **Two-tier type system** — Figtree display tier (SemiBold display, Medium
  headline/title/CTA) + Inter text/data tier (body/labels/captions/subtitles + ALL
  numbers; tabular figures for money) + Inter Italic script. SUPERSEDES the earlier
  "Inter everywhere" call.
- `a66a22e` (superseded) Inter everywhere + removed legacy faces (RomeluVomelu,
  RoyaleCouture Serif/Sans, LuxuriousScript) — font files unbundled.
- `e800bbf` Paywall stuck-after-purchase fix (advance when already entitled).
  VERIFIED live in sim — user reached dashboard.
- `9c04adf` / `8f16c40` / `6f27377` / `71acece` UI/UX audit pass: reduce-motion
  wiring (~46 sites + OnboardingState), contrast fixes, VoiceOver labels, 44pt
  targets, radius + opacity token sweeps, Active Session timer ring, dashboard
  "N hours present" line (gated ≥5 sessions/≥1h), setup helper line.

**Typography source of truth = `TitheDesignSystem.swift` → TitheTypography.** All type
flows through tokens (zero `Font.custom` elsewhere). Bundled: Inter 5 faces +
Figtree SemiBold/Medium. (`Inter_18pt-Light` bundled but unreferenced — droppable.)

### Tomorrow — prioritized
1. **Apple FC Distribution check-in (TIME-SENSITIVE).** Was scheduled ~Jun 3. If
   approved → TestFlight export + upload (task #44 blocker).
2. **Plaid/Dwolla end-to-end verification** — still the #1 risk; money rail never
   verified live (physical device or backend script).
3. **Typography on-device pass** — two-tier across screens not yet seen: script-italic
   quotes (Active Session, session-complete), dashboard/ledger, largest Dynamic Type,
   dark mode.
4. **Pinned sim captures** — timer ring (UI-8), setup line (UI-10), presence line
   (UI-9, needs 5+ sessions/1h) live.
5. Lower: App Store listing 7 questions; Starting Schedule Phase 1 steps 2–5 (needs
   CMO wording); 20 deferred opacity stragglers; drop unreferenced Inter Light;
   set up git remote → PR; delete `backend/functions/.env.bak-pre-plaid-flip`.
