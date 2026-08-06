# Tithe — Self-Transfer Consequence Flow

> ## ⚠️ PARTIALLY SUPERSEDED — 2026-08-06
>
> This brief remains the flow of record for everything not listed here. Three review
> voices ran against the engineering plan built from it and the founder ruled four
> premises. **Daniel: read this box before the sections it names.**
>
> | This brief says | Now |
> |---|---|
> | **§101** — V1 standing is "display plus presence, **no gate**" | **Superseded.** An unsettled obligation **blocks starting a new session** (ruling P2). Standing surfaces now gate, so their job changed: they must make the path to settling obvious, not merely present. |
> | **§5③ / §7** — the amount is hidden; member states it from memory; reveal after one miss | **Superseded** (ruling P3). Screen ③ **shows the amount** as a quiet reference line and still requires the member to type it. Rationale: the answer space is 19 values ($10–$100 in $5 steps, `OnboardingStore.swift:9` + `Screen9_Amount.swift:107`), the brief already revealed it on the second attempt, and "Copy transfer details" puts it on the clipboard — so the test handed over its own answer key twice while landing hardest on honest members who blanked, in a product whose members self-select for attention difficulty. The deliberate written act survives; only the secrecy is gone. |
> | **§1** — "we realized the silent auto-debit was the weaker product" | **Reframed** (ruling P1). The honest statement: we chose the option enforceable at our stage; it carries a real salience benefit and a real deterrence cost, and we buy the deterrence back with the P2 tooth. |
> | **§6 / §8.3** — four states, "surfaced for the member to reconcile" | **Still true, but reconcile now names a real surface.** `mismatch` gets both figures and two actions (accept the real amount / dispute); `unverifiable` reads as Tithe's problem and offers relink. A fifth, member-invisible status `abandoned` covers the member who leaves and never returns — previously they would have accrued standing for choosing to stay in the session. |
> | **§7** — "the honest exit is always present" | **Was not true in the composition.** Screen ② listed only Open Bank, Copy details, and a static line. It now carries a "Stay in the session" control, and screen ① names the amount so the member is not committing before they know the price. |
> | **§5②** — the return line | Now states the contract: *"Return here and tell us the amount."* A memory test you are not told about is a gotcha. |
> | **§P2 (prior doc)** — "attestation control (non-gesture a11y path)" | **Restored.** v2 dropped it. The existing `SlideToAct` hangs its VoiceOver action on an *adjacent* button, which screen ③ does not have — shipped as-is, the only commit action would be invisible to VoiceOver and require an 85%-of-track drag from anyone with a tremor or Switch Control, while their apps are locked. |
>
> **Timing also changed:** the build is deferred until 30 days of real completion data
> after launch (ruling P4). There is more room to get this right, not less.
>
> Full detail, including 12 engineering defects: [`PLAN-SELF-TRANSFER-ENGINE.md`](PLAN-SELF-TRANSFER-ENGINE.md) §10.

### Design brief v2 — supersedes v1 in full

**Prepared for:** Lead app designer
**Status:** flow logic and mechanics locked. Screen composition and state tone are yours.
**Timing:** this activates weeks after launch. Savings is dark at launch. There is genuine room to get it right.

---

## 1. Why the flow is changing

Tithe's Future path used to work invisibly. A member breaks a focus session early and Tithe automatically moves their chosen amount from checking to savings through an ACH processor. Silent, automatic, painless.

Two things changed that. Our processor became unviable at our stage. More importantly, we realized the silent auto-debit was the weaker product. A painless background transfer is not a consequence you feel.

The new model: the member moves their own money, between their own linked accounts, themselves. Tithe verifies it happened afterward, read-only, via Plaid. Tithe never touches the money. The consequence becomes a deliberate act the member performs at the moment of temptation. For a product built on meaningful friction chosen on purpose, that is a feature, not a compromise.

One more thing v1 undersold. Every completed errand deposits money into the member's own savings or brokerage. **The consequence makes the member richer.** The ledger is where that accumulates and displays, which makes the ledger a first-class surface in this flow, not an afterthought.

## 2. The core mechanic, locked

We cannot observe the member inside their bank. iOS tells us four things only: they tapped, they left, time passed, they returned. Everything in this flow is built honestly on that instrument.

So the flow does not try to verify the errand in the moment. **It prices it.** The arming rule works like this:

- On the instruction screen, there is **no confirmation control at all**. Nothing to slide, nothing to fake.
- When Tithe goes to background, a silent clock starts. The threshold is 20 seconds, server-configurable, invisible to the member.
- Returning **before** the threshold shows the instruction screen again, unchanged and uncommented. The app notices. It never scolds.
- Returning **after** the threshold moves to attestation: the member states the amount they moved **from memory**, then slides to confirm. Apps unlock.
- Verification runs afterward in the background against real Plaid transaction data.

The deep link to the member's bank is a courtesy that saves a navigation step. It is not evidence of anything, and the flow never treats it as evidence. This means the deep-link path and the copy-details path (web-only banks, app not installed) run on **identical rules**. There is no separate ceremony for the no-detect case. The backgrounding clock is the ceremony, and it applies to everyone equally.

Also locked: there is **no "I'll do it later" escape**. The two paths at the consequence moment are do the transfer or stay in the session. Nothing unlocks on a promise.

## 3. The flow, step by step

1. **Break the session** *(exists today)*. Member taps "Step away," or hits the shield and chooses to unlock.
2. **The pause** *(exists today)*. "What are you choosing right now?" Unchanged.
3. **The instruction** *(new)*. Their real accounts, named and masked. Amount leads. Open [Bank] and Copy transfer details sit beneath as equal courtesies. The written instruction is the source of truth. No slider on this screen.
4. **The errand** *(new)*. Member leaves, moves the money, returns. The silent clock governs what happens next.
5. **Attest** *(new)*. Member enters the amount from memory, then slides. Apps unlock.
6. **Unlocked** *(new)*. Brief confirmation. Verification runs quietly from here.

## 4. The constraint that shapes everything: Plaid is data, not navigation

Plaid cannot open a bank app to a pre-filled transfer screen. It is a data layer, not a navigation layer. The Open [Bank] button lands on the bank's home screen at best. The member navigates to transfers themselves.

This imperfection is intentional. A seamless one-tap transfer would rebuild the silent auto-debit we are leaving behind. The errand needs to feel like an errand.

Bank and account names are fully dynamic, rendered from whatever the member actually linked. The destination may be a savings account or a brokerage account. Copy never says "savings" as a fixed noun. It renders the member's real account name. Any specific institution you see in mocks is placeholder.

One engineering constraint you should know about, corrected from an earlier draft: if the member's bank app sits inside their blocked set, tapping Open [Bank] would hit our own shield mid-flow. Apple's screen-time system makes an automatic exemption impossible — blocked apps are opaque tokens, and we cannot tell which token is the bank. **Resolved (founder, 2026-07-22):** an optional one-time "point at your bank app" step at destination setup mints the token we exempt while an errand is open; members who skip it get the built-in fallback — Open [Bank] opens the bank's website instead. Nothing for you to design in the consequence flow itself; the small setup surface (the picker step and its skip state) will come to you as a separate, minor brief.

## 5. The screen sequence

Copy is drafted in the Tithe register and is not final. The CMO owns the final pass. React freely.

**① The pause** *(exists)*
> **What are you choosing right now?**
> You're about to trade this hour for something you didn't plan for. That's allowed. Just make it on purpose.
> `[ Continue anyway ]` · Stay Focused

**② The instruction** *(new)*
> *Your redirect*
> **$40**
> [their bank] ••4821 → [their account name] ••3390
> Moving it is how the session ends.
> `[ Open [Bank] ]` · Copy transfer details
> *Return here once you've moved it.*

No slider here. The closing line is static text, not a control. This is deliberate: a visible control that does nothing reads as broken before it reads as meaningful, and it spends the slider's meaning on an inert object.

**③ Attestation** *(new — shown only after the member has left and returned past the threshold)*
> **How much did you move?**
> ••4821 → ••3390
> `[ amount field ]`
> `▷ I moved it`
> *If it doesn't arrive, it stays on your ledger.*

The amount is not displayed anywhere on this screen. The member states it from memory. Someone who typed it into their bank forty seconds ago has it cold. Someone who did not must actively assert a specific figure. Entry must match to unlock. After one miss, reveal the figure rather than trapping them. Number pad, whole dollars, no currency symbol in the field, no autofill, no remembered value.

The order is fixed: written act first, slide last. The slide is the only gesture in Tithe that means "this is done," and it stays terminal here, same weight as the redirect slider.

**④ Unlocked** *(new)*
> **Your apps are back.**
> We'll confirm the $40 landed. If it doesn't, you'll see it on your ledger.
> *Verifying quietly · nothing else to do*

## 6. After the unlock: verification and the four states

The member unlocks on attestation. We verify the real movement in the background inside a bounded window. Four outcomes:

- **Settled.** The matching transfer landed. Ledger entry closes. The clean path.
- **Unsettled.** The window lapsed with no matching transfer. Not framed as failed. It sits in the member's standing the way an owed amount does.
- **Unverifiable.** The bank connection broke mid-window. Distinct from unsettled. We never punish a member for their bank's outage. Prompts a re-link.
- **Mismatch.** A transfer landed at the wrong amount. Surfaced for the member to reconcile, never auto-punished.

Unsettled and mismatch surface on next open or before the next session. Never as a cold push notification arriving hours later with no context.

**Standing, locked for V1: display plus presence, no gate.** Standing appears on the ledger, the dashboard line, and on the shield before the member commits to a new session. That is the point of maximum salience, and it costs the member nothing when our signal is wrong. Sessions are never blocked in V1. Whether standing ever gates sessions is a V1.1 decision made against real settlement data, not a design input now. *(Engineering note: the shield is Apple's fixed template — standing renders there as a text line, not free-form design.)*

**Reversals:** a member could move the money and move it back the same evening. We watch for a matching return only inside the same verification window we already poll, log it internally, and do nothing member-facing. No penalty, no reopened obligation, no new data collection. The structural defense lives at setup instead: the destination recommendation below.

**Destination setup:** a destination at a different institution is marked recommended, the same quiet pattern as the annual plan on the paywall. Presented, marked, never argued. Same-institution remains allowed.

## 7. What is already decided, your guardrails

- The arming model in section 2, exactly as written. Backgrounding clock, silent threshold, recall entry, terminal slide.
- No screenshot uploads. Considered and rejected. Forgeable, redundant against Plaid, and it would make Tithe a collector of bank-account images.
- Verification is read-only Plaid data. Tithe never initiates or holds money. Identity and SSN collection are removed from this path.
- No "later" path, no unlock on a promise.
- Brand law holds. The app notices, it never coaches. No engagement bait, no streaks, no celebratory unlocks, no urgency. The attestation slide carries the same weight as the redirect slider.
- Two of Nielsen's heuristics are violated on purpose. Recall over recognition on screen ③ is the friction working, not a usability gap. The absence of undo and of an escape path is the product thesis, and the honest exit (stay in the session) is always present. Please do not fix either.

## 8. Open questions, where your eye helps most

Fewer than v1, because most were mechanics and are now locked. These are genuinely design:

1. **Screen ② composition.** Amount, route, action: what leads? How do Open [Bank] and the written instruction share hierarchy so the button feels like a courtesy and the instruction feels like the truth?
2. **The attestation moment (③).** The mechanic is fixed: recall entry, then slide. The feel is yours. How does an empty amount field read as a question rather than a test? How does the screen hold weight without hostility?
3. **The four states.** Especially: how do unverifiable (bank hiccup, not their fault) and mismatch (wrong amount) surface without feeling punitive? The unverifiable-versus-unsettled distinction carries the fairness of the whole system.
4. **Standing presence.** Unsettled renders on the shield and pre-session as presence, not a gate. What does that presence look like at $40? At $240? It should get heavier without ever becoming a lecture.
5. **The unlocked moment (④).** Is "your apps are back, we'll confirm it landed" the right note, or does the quiet-verification reassurance need more or less presence?
6. **The early return.** A member who comes back before the threshold sees screen ② again, unchanged. Is unchanged enough, or does the screen need any acknowledgment that they left? Our lean is fully silent.

## 9. What we need to move forward

| Answer needed | Owner |
|---|---|
| Feedback on screen composition and the six questions above | **You (lead app designer)** |
| Final copy pass on all drafted strings, including the "Your redirect" label ruling and the dynamic destination noun | CMO, via CopyBank |
| Confirm the no-money-transmission read plus the privacy update for window-bounded verification | Outside counsel *(in flight)* |
| Shield-during-errand: build the setup-time bank-app picker + errand-window exemption, web fallback for skippers (§4 — decided) | Engineering *(+ a minor setup-surface brief to you later)* |
| Verification engine, threshold as server config, deployable behind a kill switch | Engineering |
| Threshold tuning against TestFlight return-time data | Founder, post-TestFlight |

## 10. Out of scope for this feedback

- Launch timing. The app ships regardless. This feature turns on later.
- The processor situation. Resolved direction, not a design input.
- Backend verification mechanics: matching, webhooks, windows. Engineering owns these.
- Whether standing ever gates sessions. V1.1, data-dependent.
- Whether to build this at all. Decided. This brief is about how the member experiences it.

---

*A visual version of this flow exists as an interactive page — the founder can share it directly if a reference would help.*
