# TestFlight Build 29 — "The Witness" (2.0 b29)

First build in which Tithe performs the act it is named for. Tithe never
moves money: you move your own money at your bank, and Tithe verifies it
happened — read-only, via Plaid. **This build runs against Plaid SANDBOX:
link the test institutions, not your real bank.**

## What to test

1. **Link (onboarding, Savings path).** Choose Savings or Investments →
   link a sandbox checking account, then a sandbox savings account
   (Plaid sandbox: institution "First Platypus Bank" or any listed;
   credentials `user_good` / `pass_good`). Read the consent screen —
   "Tithe looks. It never touches." — and the commitment line. Tell us
   if any sentence reads like Tithe will move your money. It must not.
2. **Break a session.** Set a small stake, start a focus session, end it
   early. The exit screen should say YOU put the money into your account
   within 7 days — no "settles in 1-3 business days" language anywhere.
3. **The card.** Home should now show the amount you owe with
   "I've made the transfer". You cannot start another session while it
   is owed — confirm the Start entry is simply absent, and that this
   feels like a fact rather than a scolding.
4. **Claim.** Tap "I've made the transfer" without having moved anything
   (sandbox — there is nothing to find). The card should flip to
   TRANSFER PENDING / "Watching for your transfer." and the gate lifts.
   Tap around; confirm no second tap anywhere can fire another check.
5. **Ledger.** The pending row says "watching for your transfer" with no
   fulfill button; older rows unchanged.
6. **Charity + Fitness.** Break a charity session (Give now → Every.org
   round trip should behave exactly as before) and a fitness session
   (no money surfaces at all).
7. **Delete account** (Settings) on a throwaway sign-in, then relaunch:
   nothing of yours should survive.

## What NOT to expect in this build

- A verified settlement: sandbox accounts have no real transfers for the
  witness to find, so cards will stay "watching" until the 7-day window
  lapses. Lapse copy ("The 7 days passed…") is testable only by waiting.
- Community totals moving. That pipeline is deliberately dormant.

## Known gaps (do not report)

- The public marketing/privacy pages lag the app; counsel packet pending.
- Attestation ("Confirm on my word") only appears when a bank structurally
  cannot be watched — you are unlikely to see it with sandbox banks.

---
## Pre-flight results (automated rows, 2026-08-24)

- Legal URLs: terms 200 ✓ · privacy 200 ✓
- Live functions (19) == source exports (19) ✓
- No backend commits since the 2026-08-23 deploy stamp ✓
- ⚠ FINDING: live privacy page carries 4 Dwolla/SSN mentions and predates
  Transactions consent — counsel must see the rewrite before hosting deploys.
  (Terms page clean.)
- Release archive b29: ARCHIVE SUCCEEDED (scratchpad/Tithe-b29.xcarchive;
  founder uploads via Xcode Organizer or exportArchive).
- Launch ops dashboard: https://claude.ai/code/artifact/aafa5388-a4e6-43b7-be2e-e69de66d79d5
