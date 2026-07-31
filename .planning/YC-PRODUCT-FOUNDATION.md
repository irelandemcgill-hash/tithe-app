# Tithe — product foundation for the YC application

**Prepared 2026-07-27.** Built by reading the shipping code, not the strategy docs. Every mechanic below cites the file that implements it, so nothing in the application rests on a claim we can't open and point at. Where something is asserted rather than demonstrated, it says so.

Purpose: the founder's direction is that the application lead with **product mechanics, behavioral insight, and evidence** rather than cultural commentary. This is the substrate for that.

---

## 1. The mechanism in one paragraph

A member picks a set of apps, a block of time, and a dollar rate. During the block those apps are shielded at the OS level (Apple Family Controls). If they break the block early, the rate is not forfeited to Tithe or to a stranger — it moves to a destination the member chose in advance: **their own savings**, **a charity they picked**, or it is **earned back through physical movement**. Tithe never takes custody of that money and takes no cut of it. Revenue is the subscription, only.

The load-bearing design decision is in the second half of that paragraph, and it is the thing to lead the application with.

---

## 2. Onboarding — the commitment is constructed here, not configured

Order verified in `OnboardingState.swift:444-491` (routing), not the container's case list — the two disagree, and the router is authoritative.

`thesis → problem → tagline → howItWorks → redirect → pathConcrete → theDeal → algorithmAudit → familyControls → appSelection → signIn → amount → [kyc → linkAccounts] → [healthKit → fitnessConfig] → notifications → paywall → startingSchedule → celebration`

Four things about this sequence are worth an investor's attention:

**Account creation is deferred to step 11 of 18.** `signIn` sits after the member has chosen a path, completed the Algorithm Audit, granted Family Controls, and selected apps. Screen 1 says "No account needed yet." The member invests before they are asked to identify themselves — the ordering treats signup as a cost to be paid late, not a gate to be passed early.

**The fork is a real fork.** `redirect` sets `TitheMethod` (`.future` / `.cause` / `.wellbeing` — `OnboardingState.swift:38-41`), and the remaining flow is method-dependent: savings routes through KYC and bank linking, fitness routes through HealthKit priming and goal configuration, charity routes straight to notifications. Three genuinely different products share one shell.

**The Algorithm Audit is the behavioral core, and it sits *before* the paywall.** `AuditService.swift` runs a per-platform question flow (4 questions per selected platform) and generates commitments from the answers. It is not a quiz that produces a score — it produces the member's own stated commitments, which become the schedule.

**The schedule is generated from *declared* signal, never *measured* signal.** This is a locked ruling in `StartingSchedule.swift`, and it is the most investor-legible refusal in the codebase: measurement-based generation "would be the algorithm calling the algorithm manipulative." An engagement-optimized product would obviously use measured behavior here. Tithe is structurally forbidden from it.

---

## 3. The commitment mechanism, precisely

`ConsequenceService.swift:34-45` is the dispatcher. On early exit it routes by method:

| Destination | Implementation | Status at Aug 10 launch |
|---|---|---|
| `.cause` — a charity the member picked | `DonationService` → Every.org hosted flow via deep link | **Live** |
| `.wellbeing` — earn it back with movement | `FitnessConsequenceService` + HealthKit verification | **Live** |
| `.future` — the member's own savings | `SavingsConsequenceService` | **Dark at launch** (see §4) |
| none set | recorded as `.owed`, no dispatch | — |

Two implementation details that matter more than they look:

- **The donation path has a five-minute timeout** (`ConsequenceService.swift:67-70`). If the member leaves for Every.org and doesn't return, the consequence is auto-recorded as `.owed` rather than silently vanishing. The debt survives the member abandoning the flow.
- **A duplicate-trigger guard** prevents one broken session recording two consequences. Money paths get idempotency; this was built, not assumed.

**The enforcement ladder** (`FocusAuthorizationService.swift:126-140`): revoking Family Controls authorization *during an active session* increments a strike. Three strikes revokes membership. Strikes reset at each session start, so this punishes the specific evasion — killing the OS permission mid-block to escape a shield — not ordinary use. That is the one hole a determined member could otherwise walk through, and it is closed.

---

## 4. The savings rail — the most important thing to get right in the application

This will be read as either a red flag or a competence signal depending entirely on how it's told. The facts, from `RAIL-BAKE-OFF.md`:

- Tithe built savings on **Plaid (link) + Dwolla (move)** in June.
- **Dwolla was acquired by NMI in May 2026** and onboarding was disrupted mid-integration.
- The two obvious replacements were tested against one written qualifying question — *do you support same-owner me-to-me ACH where you are the money transmitter of record?* — and both failed: **Plaid Transfer excluded** by Plaid's own documentation ("does not support… transfers between two accounts held by the same person"), **Moov excluded in writing** by Moov.

The response was not to wait for a vendor. It was to **re-architect so that no vendor sits on the critical path**: the member moves their own money in their own banking app, and Tithe verifies it landed via Plaid Transactions. Tithe never initiates, never instructs an institution, never custodies. (`FUTURE-PATH-SELF-TRANSFER.md`; counsel confirmation is open as Q26.)

Consequences worth stating plainly in the application:
- **KYC and SSN collection were removed from the member-facing path entirely** (`DECISIONS-2026-07-07.md:175-179`) — a data-minimization win that fell out of the re-architecture.
- Savings ships behind a **server-side kill switch that defaults to false** (`LaunchConfigService.swift:36-38` — only an explicit `savingsEnabled: true` enables it). Money stops even on stale clients.
- **The app launches on time with two of three destinations live.** The third activates post-launch with zero vendor dependency.

The honest framing: a vendor failure that would have delayed most companies' launch instead produced a simpler architecture, less regulatory surface, and less user data collected. That is a stronger answer than "nothing went wrong."

---

## 5. Behavioral insight — the refusals are the thesis

The founder's note asks for behavioral insight over cultural commentary. The most credible version of that is not an argument about attention economics; it is the list of things this product **refuses to do**, each of which is enforced in code and each of which an engagement-optimized competitor would do without thinking.

| Refusal | Where it lives | Why it's non-obvious |
|---|---|---|
| **No streaks, in any form** | Decided and enforced (task #95) | The single most standard retention mechanic in the category. Opal's own reviews say streaks make the emotional work feel performative. |
| **The app notices; it does not coach** | `CopyBank.swift:11`, `PatternsEngine.swift:5-8` | Behavioral data is reflected back with *zero downstream action*. No nudges, no recommendations generated from measurement. |
| **Declared signal only for anything that escalates commitment** | `StartingSchedule.swift` locked ruling | The app may not use what it measured about you to raise the stakes on you. |
| **Tithe takes no cut of the consequence** | `SavingsConsequenceService`, self-transfer architecture | Structurally removes the profit-motive suspicion every stakes app faces. |
| **Money goes to the member's own future** | `TitheMethod.future` | Inverts the standard commitment-device design. |

That last one is the actual product thesis, and it's worth stating as a mechanism rather than a value:

> Every shipping competitor's stake is a **loss to a third party** — a stranger, an anti-charity, or the app's own account. That is structurally a fine. Tithe's default routes the money into the member's own savings. Two things follow. The "I'll just eat the loss" rationalization gets harder when the loss is your own money moving to your own account. And the suspicion that the app *wants* you to fail disappears, because Tithe earns nothing when you do.

**Several competitors need the failure — financially or through engagement metrics. Tithe doesn't.** That's the line, and it's defensible because it's structural rather than cultural: a competitor can't copy it without unwinding their own revenue model.

---

## 6. Evidence inventory — what's proven, claimed, and unknown

The application's credibility depends on not blurring these three.

**Demonstrated, verifiable today**
- Build 2.0 (20) live on TestFlight; purchase flow (monthly + annual, StoreKit 2, 14-day trial) verified end to end on hardware
- 545 iOS tests passing, 0 failing, 4 skipped; 48 backend tests covering money-rail and calendar-disconnect paths
- Both subscription products live in App Store Connect; Paid Apps agreement executed
- Charity and fitness consequence paths fully live
- Server-side kill switch verified; 21 backend functions + Firestore rules deployed
- Two vendor exclusions confirmed **in writing** (Moov direct; Plaid by published documentation)

**Claimed, thin, must be stated as thin**
- 10–25 people have the TestFlight build installed; *a subset* have completed at least one session
- A handful said verbally they'd subscribe at launch — **nothing in writing**
- Public waitlist live since July 24; **signups currently 0** (`YC-FOUNDER-ANSWERS.md:110`)

**Unknown — and this is the real hole**
> **Nobody has yet broken a session and moved real money.** The central behavioral claim — that a self-directed stake changes break rates versus a third-party stake — is **untested**. There is no cohort data, no break-rate comparison, no retention curve.

That gap is the first thing a sharp partner will find. Naming it first is worth more than burying it: *"Here is the experiment launch is designed to run, here is the number that would falsify the thesis, and here is when we'll have it."* Pre-launch companies get funded on the quality of the question they're about to answer. Pretending to have answered it is what gets rejected.

---

## 7. What this changes about the draft

The existing `YC-APPLICATION-DRAFT.md` is in better shape than the founder's note implies — it is already specific and already honest about pre-revenue status. The changes the new direction implies:

1. **Lead the "what does your company do" answer with the mechanism**, not the cultural read on attention. The paragraph in §1 above is the shape.
2. **Promote the refusals (§5) into their own answer** — they are the most convincing evidence of behavioral judgment, and they're all verifiable.
3. **Tell the Dwolla story as an architecture decision**, not an obstacle survived. The removal of KYC/SSN is the detail that proves it was a real improvement rather than a rationalization.
4. **Move the untested-thesis admission (§6) forward** rather than letting it be discovered. Pair it with the specific metric launch will produce.
5. **Cut the market-sizing and attention-economy framing** to the minimum the form requires. It's the weakest material and every applicant has it.

**Still blocked on the founder:** every Tier 1 answer in `YC-FOUNDER-ANSWERS.md` — why *you* noticed this problem, what you built before, why you're the person to do it. Those decide the application and nothing in this document substitutes for them.
