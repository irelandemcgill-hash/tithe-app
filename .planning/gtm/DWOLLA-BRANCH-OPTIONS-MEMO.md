# Dwolla-Branch Options Memo — Gate 1, the Jul 25 decision

**Status: DRAFT prepared early (2026-07-06). Final version due Fri Jul 24 EOD per
`LAUNCH-RUNBOOK-5WEEK.md` §2 Gate 1 — refresh the "verify before finalizing" checklist at the
bottom before treating any fact here as current on Jul 24.**

**This memo presents options; it does not decide. The Jul 25 call is Ireland's alone.**

> **⚠️ Update 2026-07-09 — the Gate-1 lean has shifted toward branch (a) (launch savings-dark).**
> New facts since this draft: (1) Dwolla was acquired by NMI (announced 2026-05-19), which
> explains the sales silence and injects integration-timeline risk; (2) the 2026-07-09 NMI
> call produced goodwill but **no owner and no timeline** — the rep is relaying our follow-up
> email internally to find an approver. (3) The alternative-rail search narrowed hard: Plaid
> Transfer and Moov are both OUT (don't support same-owner me-to-me), Sila is parked on Evolve
> sponsor-bank risk, Astra is the last untested candidate. See `RAIL-BAKE-OFF.md`.
> **Practical read for Jul 25:** treat "Dwolla production access in hand" as the *unlikely*
> case, not the base case. Base case = **branch (a), savings-dark**, with savings flipping on
> post-launch the day a rail (NMI/Dwolla, or Astra) clears — which the kill-switch already makes
> a config toggle, not a build. The Jul 25 call is now mostly "confirm savings-dark launch copy
> is locked," not "which branch." Keep monitoring the NMI relay + fire the Astra qualifying note
> in the meantime; nothing about launch depends on either resolving.

---

## Required first line: the charity rail is fully Every.org, with no Dwolla dependency.

Verified in shipping code 2026-07-06: the `.cause` consequence opens Every.org's own checkout
via browser handoff (`Tithe/Services/DonationService.swift` line 80); the KYC and bank-link
screens are gated to the savings path only (`Tithe/OnboardingState.swift` lines 78–79); and as
of the same day, sign-up no longer creates a Dwolla customer for anyone — Dwolla is touched
exclusively by the savings flow (`AuthService.swift` deferral, commit-logged). The counsel pack
and the Jun 3 Dwolla checklist were corrected to match.

**Therefore branch (a) is genuinely CHARITY + FITNESS — not fitness-only.** Two of the three
consequence types survive a Dwolla slip untouched.

## Kill-switch feasibility (runbook Week-1 Tue item 4 — answered early: YES)

`.future`/savings availability can be gated **server-side with no binary change**:

- **Client:** the app already links FirebaseFirestore (no new dependency). A single config
  document (e.g. `config/launch` → `savingsEnabled: Bool`) read at onboarding + dashboard
  controls whether the savings path is offered. Default-off fallback if unreachable.
- **Backend (the actual switch):** `createDwollaCustomer` and `initiateDwollaTransfer` refuse
  when the flag is off — money stops server-side even on stale or hostile clients.
- **Effort:** ~half an eng day + tests. Runbook already reserves Fri Jul 10 to build it.
- **Consequence:** once shipped, Jul 25 becomes a **config decision, not a build decision** —
  and branches (a) and (c) share the same binary.

> **Update 2026-07-06 — BUILT, ahead of the Jul 10 slot.** Backend gates live in
> `createDwollaCustomer` + `initiateDwollaTransfer` (refuse with `failed-precondition` when
> off), `getLaunchConfig` callable added, iOS mirror (`LaunchConfigService`) hides the savings
> card in onboarding, cached for offline. Suite 405/0/4. **Remaining: a backend deploy**
> (founder-run, per `backend/PRODUCTION-CUTOVER.md` process) — until deployed, the app behaves
> exactly as shipped today (flag-absent = enabled). To throw the switch after deploy: set
> `savingsEnabled: false` on Firestore doc `config/launch` in the Firebase console.

## The three branches (if Dwolla production access is not in hand Jul 25)

### (a) Arrive Aug 10 as charity + fitness; savings dark

- **Member sees:** two consequence paths at onboarding; savings absent (flag off — hidden, not
  visible-but-locked).
- **Requires by the Jul 28 freeze:** kill-switch shipped (Jul 10 slot) · onboarding copy pass
  for the two-path fork · App Review notes + App Store description scrubbed of savings claims ·
  marketing posture adjusted (the money-to-yourself hook is the brand's sharpest edge — CMO
  input needed on how the launch story reads without it).
- **Reversal:** config flip the day approval lands, plus a "savings arrives" announcement beat
  (which is itself a usable marketing moment).
- **Main risk:** launch positioning loses its most differentiated promise; day-one members who
  wanted savings churn before the flip.

### (b) Slip arrival

- **Member sees:** nothing on Aug 10.
- **Requires:** no build work; full re-plan of the freeze→submit→approve chain and every dated
  GTM artifact (grid, emails, landing).
- **Main risk:** it trades a known date for an unknown one — the slip has no defined end
  because Dwolla's timeline is exactly the thing we can't get. Burns announced-date momentum
  and the waitlist's energy.

### (c) Submit as planned; flip savings live post-launch on approval

- **Identical binary and freeze-requirements to (a).** The difference is posture, not code:
  the launch story keeps savings as an arriving flagship ("savings unlocks [when approved]"),
  and the flip happens whenever approval lands — possibly day one (an Aug 6–9 approval makes
  (a) and (c) converge entirely).
- **App Review note:** the savings/KYC flow exists in the binary but is flag-gated at review
  time — the review notes must explain the gate and provide the demo path so a reviewer never
  hits a dead end (`03-APP-REVIEW-NOTES.md` covers the framing).
- **Main risk:** publicly promising a feature whose enable date we don't control.

## What this actually reduces to

(a) and (c) are **one engineering decision (build the kill-switch — already answered feasible,
already scheduled) and one positioning decision (does launch marketing carry savings or not)**.
(b) is a different animal — it re-opens every date. If the kill-switch ships Jul 10 as
scheduled, nothing about this choice needs to be made before Jul 25, and an approval landing
any day before then makes the whole memo moot.

## Verify before finalizing on Jul 24

- [ ] Dwolla status that morning (and anything the Jul 6 escalation email produced — named
      contact? committed date?)
- [ ] Kill-switch: built 2026-07-06 (early) — verify it's DEPLOYED, and test both states
      against production (flag false → savings card absent + Dwolla callables refuse; flag
      true/absent → today's behavior)
- [ ] Charity flow re-verified end-to-end on device (runbook device-QA pass)
- [ ] Counsel Q1 answer (or preliminary read) in hand — it can independently change the
      real-money posture regardless of Dwolla's timing
- [ ] CMO read on the (a)-vs-(c) launch-story question, so Jul 25 is a pick, not a debate
