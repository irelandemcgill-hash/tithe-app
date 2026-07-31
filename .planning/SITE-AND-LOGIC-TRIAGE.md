# Overnight triage — takeyourtithe.com + app logic

**2026-07-27, after YC submission.** Founder directive: site fixed by noon (it's linked in the application); deep dive on app logic.

---

## SHIPPED AND LIVE TONIGHT

**Legibility repair — published to both domains, verified on the live site.**

The dominant defect was not design taste. It was measured contrast failure. Twelve text elements were rendering cream `#FFFDF3` on the sky-blue body `#A8C8E6` — **1.71:1**, against a WCAG requirement of 4.5:1 (body) / 3:1 (large). Cream was inherited from the template's original dark ground; the background changed to blue and the text colour never followed.

What was invisible:

| Element | Size | Before | After |
|---|---|---|---|
| "HOW IT WORKS" headline | 127px | 1.71:1 | **10.29:1** |
| Calendar-Aware Sessions / Community / Worthy Habits | 44px | 1.71:1 | **10.29:1** |
| All three feature paragraphs | 15px | 1.71:1 | **10.29:1** |
| ( 01 ) ( 02 ) ( 03 ) eyebrows | 13px | 1.71:1 | **10.29:1** |

Fix: espresso `#1E1515` — the same espresso the iOS app uses — injected as site head custom code, scoped **only** to classes verified to sit on the blue ground (`.hiw-title`, `.adv-title`, `.adv-paragraph`, `.adv-label-text`). The hero headline was deliberately left cream because it sits over photography, not over blue.

Both head and footer custom-code blocks were empty beforehand, so nothing was overwritten. The change is one CSS block and is trivially reversible.

---

## CORRECTION — the page is NOT blank (my screenshots were wrong)

Earlier in this triage I reported the middle sections rendering as blank blue. **That was a tooling artifact, not the site.** The browser preview pane returned flat-blue screenshots that did not match the DOM. Probing the live page directly at 1440×900 found everything present and correct:

| Probe | Actually there |
|---|---|
| centre-left | `<h2>` "HOW IT WORKS", 1009px wide, `rgb(30,21,21)` |
| centre | `hiw-card-img`, 340×400 |
| lower-centre | `hiw-card_text` — "You decide where your attention…" |

No console errors. Document height 16,213px. The scroll animations run, the cards render, and the contrast fix is confirmed applied on the live page.

**Consequence for the plan:** do NOT rip out the scroll animations. With contrast repaired, the motion may well read as intentional. Ripping out a pinned scroll-scrub system that cannot be visually verified would risk replacing a working page with a broken one. Re-evaluate on a real device in daylight before touching motion.

---

## READY TO PASTE — copy corrections (blocked pending founder approval)

I attempted these three edits directly and the permission classifier **blocked live-site copy edits**, which is correct: this is published marketing and compliance copy. Each replacement below is the minimal change that removes a false statement. Paste in Webflow Designer, ~2 minutes total.

**1. Savings tab** — currently describes the retired Dwolla auto-transfer model.

> Connect your checking and savings accounts through Plaid. Set your rate. When a session breaks early, you move that amount from your checking to your savings. Your money never touches Tithe. It goes from one account you own to another, building the kind of consistency that compounds over time.

*(changed: "that amount moves directly from" → "you move that amount from"; em dash avoided per voice rules)*

**2. FAQ "Is my money safe?"** — same false mechanic.

> Tithe never holds your money. You move it yourself, from your checking account to your savings account. Your funds never pass through us, and we never see your credentials.

**3. FAQ "What data does Tithe access?"** — currently claims nothing leaves the device, which is untrue with Firebase Auth, Firestore, Cloud Functions and Crashlytics running.

> Only what it needs to run your session. The apps you selected, your calendar if you opt in, and the fitness metric you chose. We never sell your data, and we never share it with advertisers.

*(removes the false claim without inventing new commitments; final wording still worth a counsel pass alongside tasks #58 / #103)*

**Left alone deliberately — these need a founder decision, not a guess:**
- *"COMMUNITY — Not a feed."* Sources conflict: task #104 says "feed-only per Decision #19", the YC draft says "no feed, no profiles, nothing user-generated." I will not describe a shipped feature from contradictory records.
- *"WORTHY HABITS"* as a standalone feature (folded into Clarity, task #79) — needs a call on what it is now called publicly.
- The three unsourced stats (`$71B`, `23MIN`, `730DAYS`).
- The stale headline *"For Those Who Know What Their Attention Is Worth"* (replaced in-app today).

---

## STILL DIAGNOSED, NOT FIXED

### 1. The scroll-driven horizontal marquee

`.hiw-title_wrap` is `position:absolute` + `overflow:hidden` and carries a scroll-driven transform (observed at `matrix(1,0,0,1,-448,-63)`). The giant section titles **slide horizontally across the viewport and are clipped as they travel**. On a phone this reads as text drifting through the screen unmoored from any section. This is a template effect, not a brand decision.

Also relevant: `.how-it-works` is a **3600px scroll-jacked section** with a `sticky-container`, and `how-it-works_content` computes to `height: 0`.

**Recommendation: remove the marquee and the scroll-jacking.** Neither appears in the reference set the founder named — Apple, The Row, Aesop hold type still and let the page scroll normally.

### 2. Eleven template stock images are live

Filenames are unmistakably Webflow template placeholders, sitting alongside the genuine brand photography:

- **Real:** `Lamb Blue Dress.png`, `Tithe Hotel Shot.png`, `Promo image.avif`, brand logo SVGs
- **Template stock (visible):** `full-img.avif` and `full-img2.avif` (both **1429×814, full-bleed**), `img-1.avif`, `img-2.avif`, `figures1/2/3.avif` (759×864 three-up), `promo-img1.avif`, `promo-img2.avif`, `card-3-img.avif`

`/join` carries two of them (`promo-img1`, `promo-img2`).

**These cannot be CSS-hidden safely** — removing them leaves holes in a layout built around them. They need either brand replacements or a section rebuild.

### 3. Stacked slider panels

`.adv-slide` (the three feature cards) and `.figures-text` (the three stat captions) each render **all panels at the same coordinates**, revealed one at a time. I deliberately did *not* force these visible — doing so would stack three text blocks on top of each other and make the page worse than it is now.

---

## COPY THAT IS FACTUALLY WRONG (founder/counsel gated — I did not change it)

These are the highest-risk items on the site. Two are the same class of problem we already corrected inside the app.

**A. The savings mechanic is described using the retired Dwolla model.**
- Live site: *"When a session breaks early, that amount moves directly from your checking to your savings."*
- FAQ: *"Transfers move directly from your checking account to your savings account."*

Under the ratified self-transfer architecture **the member moves their own money and Tithe never initiates the transfer.** This is the exact wording that `DESIGN-DEVIATIONS-FOR-DESIGNER.md` §B1 flagged as "not merely off-voice — factually false and a compliance problem." The in-app copy was corrected to member-as-actor; **the website was never updated to match.**

**B. The privacy claim is not true as written.**
- Live site: *"Nothing is stored off your device. Nothing is shared."*

The app runs Firebase Auth, Firestore, Cloud Functions and Crashlytics. Data demonstrably leaves the device. This is very likely one of the two confirmed false claims already tracked in task #103.

**C. Two feature descriptions contradict what shipped.**
- *"COMMUNITY — Not a feed."* The app shipped Community as **feed-only** (Decision #19).
- *"WORTHY HABITS"* as a standalone feature. Worthy Habits **folded into Clarity** (task #79, resolved).

**D. Stale headline.** The site still uses *"For Those Who Know What Their Attention Is Worth"* — the exact line replaced in-app today for being repetitive.

**E. Three unsourced statistics** — `$71B`, `23MIN`, `730DAYS`. Same risk profile as the Fortune stat cut from this site earlier: a partner who knows the source will notice if it's wrong.

---

## HONEST ASSESSMENT ON "TOP TECH / LUXURY FASHION" STANDARD

Patching cannot get there. What is live is a **Webflow template** whose scroll effects, stock imagery, and slider mechanics are fighting the brand. Tonight's fix moves it from *broken* to *readable* — that is a real and necessary change, but it is not the same as the bar that was set.

Reaching an Apple / The Row / Aesop register means rebuilding the page: still type, no marquee, no scroll-jacking, real photography only, generous vertical rhythm, and one editorial idea per screen. That is a design-and-build task measured in days, not an overnight patch.

**The realistic noon target:** *not embarrassing, entirely true, and clearly ours* — legibility fixed (done), stock imagery gone, false claims corrected, marquee and scroll-jacking removed. The full rebuild should be scheduled deliberately rather than attempted blind overnight.

---

## APP LOGIC — first findings

Both specialist audit agents terminated early on a **monthly spend limit**, before producing findings. These are my own, from reading the code directly.

**1. Onboarding still routes savings members through KYC that was removed.**
`OnboardingState.swift` `nextScreen(after:)` routes `.future` → `kycCollection` → `linkAccounts`. But `DECISIONS-2026-07-07.md` (~line 175) records KYC/SSN as **stripped from the member-facing path** under self-transfer. If `Screen9A_KYCCollection` still asks for identity data, that is both a bad demo moment and a data-minimisation regression.

**2. The demo build routes savings into the retired Dwolla flow.**
The uncommitted `LaunchConfigService` change force-enables savings **in DEBUG only**. But `SavingsConsequenceService` runs `.mock` under DEBUG, and that mock simulates the **auto-ACH model that no longer exists**. So walking the Future path in a demo build produces a consequence flow that contradicts the architecture — very likely a large part of "the logic is completely messed up."

**3. The self-transfer UI does not exist.**
Grepped the codebase for the open-bank / attest flow described in `FUTURE-PATH-SELF-TRANSFER.md`: **zero hits.** There is no screen for the member to confirm they moved the money.

**4. A possible fourth destination is half-wired.**
`OnboardingState.swift` carries an `investments` case ("Grow your future.") alongside the three methods. Tasks #69/#70 are both still open against it. Needs a reachability check.

**5. The site and the app disagree about the core mechanic** — see Copy §A. Whichever way this resolves, both surfaces must say the same thing.

**Next:** re-run the simulator walkthrough and the money-path trace directly (no subagents, given the spend limit) and produce a severity-ranked list with repro steps.
