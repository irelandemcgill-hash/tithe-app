# Tithe — Self-Transfer Consequence Flow
### Design brief + open questions for feedback

**Prepared for:** Lead app designer
**Status:** flow logic locked; screen sequence drafted; open design questions below.
**Timing:** this activates **weeks after** our August launch (savings is dark at launch), so there is genuine room to get it right — this is not a fire drill.

---

## 1. Why the flow is changing

Tithe's **Future path** (the "save your money" consequence) used to work invisibly: a member breaks a focus session early, and Tithe automatically moves their chosen amount ($10–$100) from their checking to their savings via an ACH processor. Silent, automatic, painless.

Two things changed that:

- **Our ACH processor (Dwolla) became unviable at our stage** — acquired mid-2026, their terms moved to an enterprise floor ($5k/month minimum) that doesn't fit a launching consumer app.
- More importantly, we realized **the silent auto-debit was the weaker product.** A painless background transfer isn't a consequence you *feel*.

**The new model:** the member moves their own money, between their own linked bank accounts, **themselves** — and Tithe simply *verifies* it happened (read-only, via Plaid). **Tithe never touches the money.** This turns the consequence from an invisible debit into a deliberate act the member performs at the moment of temptation. For a product whose entire thesis is *meaningful friction, chosen on purpose*, that's a feature, not a compromise.

---

## 2. The core decision (locked): "attest with teeth"

We considered three ways to gate the member's return to their blocked apps:

| | Approach | Verdict |
|---|---|---|
| **A** | **Hard gate** — apps stay locked until we confirm the transfer landed | ✗ **Rejected.** Bank transfers aren't visible to us for hours (same bank) to days (different banks). A hard gate punishes the *compliant* member — locked out of their phone for their bank's posting speed. |
| **B** | **Attest, then unlock** — member taps "I moved it," apps unlock, we verify in the background | ~ **Too soft.** A lie-able button, tapped from the couch. The friction evaporates. |
| **C** | **Attest with teeth** | ✓ **CHOSEN.** The unlock control only *arms* after the member has been sent to their bank. Unlock on return; verify in the background; a false attestation carries a real, visible standing cost. |

**The heart of it — the "arming rule":** the confirmation control is **dead until the member taps to go to their bank.** Coming back from the bank is what arms it. You cannot slide your way back into your apps without leaving to do the errand. **The friction is the errand** — the leaving, the doing — and it lands in real time, at the moment of temptation, not weeks later as an abstract penalty.

*Also locked: there is **no "I'll do it later" escape.* The only two paths at the consequence moment are **do the transfer** or **stay in the session**. Nothing unlocks on a promise.

---

## 3. The flow, step by step

1. **Break the session** *(exists today)* — member taps "Step away," or hits the app-block shield and chooses to unlock.
2. **The pause** *(exists today)* — "What are you choosing right now?" The deliberate-friction beat. Unchanged.
3. **The instruction** *(new)* — their real accounts, named and masked: "Move $40 from [their bank] ••4821 to [their bank] ••3390." A best-effort **Open [Bank]** button, with the written instruction as the source of truth. *(The confirmation slider is present but disarmed here.)*
4. **The errand** *(new)* — the member goes to their bank, moves the money, returns to Tithe. **Returning arms the slider.**
5. **Attest** *(new)* — "I moved it" (slide to confirm). Apps unlock.
6. **Unlocked** *(new)* — brief confirmation. Verification runs quietly in the background from here.

---

## 4. The constraint that shapes everything: Plaid is data, not navigation

**This is the single most important thing to design around.** Plaid **cannot** open a bank's app to a pre-filled transfer screen — it is a data layer (it tells us which accounts the member has, and later confirms money moved), **not** a navigation layer. So the "go to your bank" hand-off is:

- A **best-effort "Open [Bank]" button.** We know the member's bank from the account they linked, so we deep-link where we can — but it lands on the bank app's **home screen**, not a transfer form. The member navigates to transfers themselves.
- A **written instruction as the source of truth** beneath the button: the amount, the from/to accounts (masked), and a copy button.

**This imperfection is intentional.** A seamless one-tap transfer would rebuild the silent auto-debit we're deliberately leaving behind. The errand needs to feel like an errand.

*(Bank names are fully dynamic — whatever institution the member actually links. Any "Chase/Ally" you see in the mocks is placeholder.)*

---

## 5. The screen sequence (draft copy — your feedback wanted)

Copy is drafted in the Tithe register (observational, spare, never coaching) and is **not final** — our CMO owns the final pass. React freely.

**① The pause** *(exists)*
> **What are you choosing right now?**
> You're about to trade this hour for something you didn't plan for. That's allowed — just make it on purpose.
> `[ Continue anyway ]`   ·   Stay Focused

**② The instruction** *(new — slider DISARMED)*
> *Your rate*
> **$40**
> [their bank] ••4821 → [their bank] ••3390
> Move it yourself to end the session. Nothing unlocks until you do.
> `[ Open [Bank] ]`   ·   Copy transfer details
> `▷ Slide once you've moved it` *(inert)*

**③ Returned — slider ARMED** *(new)*
> **Did you move the $40?**
> [their bank] ••4821 → [their bank] ••3390
> `▷ I moved it →` *(active)*
> *If it doesn't arrive, it stays on your ledger.*

**④ Unlocked** *(new)*
> **Your apps are back.**
> We'll confirm the $40 landed. If it doesn't, you'll see it on your ledger.
> *Verifying quietly · nothing else to do*

---

## 6. After the unlock: the four verification states

The member unlocks on attestation; we then verify the real money movement in the background. Four outcomes:

- **Settled** — we saw the matching transfer land. Ledger entry closes. The clean path.
- **Unsettled** — the window lapsed and we never saw the transfer. Not framed as "failed" — it sits in the member's standing, the way an owed amount does. (Persistent non-settlement can eventually gate new sessions — see open question 5.)
- **Unverifiable** — the member's bank connection broke mid-window (needs re-linking). **Distinct from unsettled** — we must never punish a member for their bank's outage. Prompts a re-link.
- **Mismatch** — a transfer landed, but not the right amount (e.g. $30 of $40). Surfaced for the member to reconcile — never auto-punished.

---

## 7. What's already decided (your guardrails)

- **Option C, pure** — friction is the errand; no "do it later"; nothing unlocks on a promise.
- **No screenshot uploads.** (Considered and rejected — a transfer-confirmation screenshot is trivially forgeable, redundant against the real Plaid verification, and would make Tithe a collector of sensitive bank-account images. Not worth it.)
- **Verification is read-only Plaid data;** Tithe never initiates or holds the money. Identity/SSN collection is being *removed* from this path (a data-minimization win).
- **Brand law holds:** Tithe voice (the app notices; it never coaches), no engagement bait (no likes, streaks, urgency, dark patterns), and we reuse existing components — the attestation slider is meant to echo the existing redirect slider's weight.

---

## 8. Open questions — where your eye helps most

These are the design decisions we'd genuinely value your feedback on:

1. **The attestation gesture.** Reuse the existing slide-to-confirm, or is there a stronger commitment gesture for "I moved my own money"? This is the weight-bearing moment.
2. **The instruction screen composition (②).** What leads — the amount, the route, the action? How do the "Open [Bank]" button and the written instruction share hierarchy so the button feels like a courtesy and the instruction feels like the truth?
3. **The open-bank hand-off + no-app fallback.** When we *can* deep-link, tapping "Open [Bank]" is our proof the member went. When we can't (web-only bank, or app not installed), the path is "Copy transfer details" — and we can't detect that they went. How do we make that path still *feel* like the errand?
4. **The "ceremony" for the no-detect case.** Instead of screenshots, we're considering an optional zero-data **dwell ritual** — reveal the details, a real un-skippable pause, a deliberate confirm. Does that read as meaningful ceremony, or as friction-theater? Worth designing, or drop it?
5. **Standing.** How should *unsettled* standing surface to the member? (We reuse the existing unsettled-ledger + dashboard line.) And if/when it eventually gates new sessions, what should that gate feel like? (Our lean: V1 is display-only — show standing, don't block sessions yet.)
6. **The four states (§6).** Especially: how do *unverifiable* (bank hiccup, not their fault) and *mismatch* (wrong amount) surface **without feeling punitive**? The unverifiable-vs-unsettled distinction matters a lot for fairness.
7. **The unlocked moment (④).** Is "your apps are back, we'll confirm it landed" the right note — or does the reassurance-that-verification-is-happening need more or less presence?

---

## 9. What we need to move forward

| Answer needed | Owner |
|---|---|
| Feedback on the screen sequence (§5) + the open questions (§8) — especially the attestation gesture, the instruction screen, and the no-detect ceremony | **You (lead app designer)** |
| Ratify standing as **display-only for V1** (no session-gating until we see real behavior) | Founder |
| Final copy pass on the drafted screens | CMO |
| Confirm the no-money-transmission read (member moves their own money; we only verify) + privacy update for the new verification data | Outside counsel *(in flight)* |
| Build the verification engine once the above land | Engineering *(deployable behind a kill-switch; zero launch risk)* |

---

## 10. Out of scope for this feedback

So we don't rabbit-hole:

- **Launch timing** — the app ships in August regardless; this feature turns on later.
- **The processor/vendor commercial situation** — resolved direction; not a design input.
- **The backend verification mechanics** (how we match transfers, webhooks, timing windows) — engineering owns these.
- **Whether to build this at all** — decided. This brief is about *how the member experiences it.*

---

*A visual version of this flow (annotated screens + the decision tree) exists as an interactive page — the founder can share it directly if a visual reference would help.*
