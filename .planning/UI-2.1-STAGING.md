# UI Redesign — Staged for 2.1 (not the Aug 1 launch build)

**Decided 2026-07-24 (founder).** The next UI iteration ("much better than what exists now, not final," Figma proto `H2DK0rqI9cU6TEibEmNPrp`) does **not** go into the Aug 1 submission build. It builds on a branch targeting **2.1, the first post-launch release**.

## Why
1. **"Not final" = integrate twice.** A pre-final pass integrated now gets redone when it's final — throwaway churn landing during the frozen RC week.
2. **Consistency is the real risk.** Half-migrated (new dashboard, old session screens) looks more broken than a coherent current UI. ~30 screens can't be migrated cleanly and re-QA'd in 8 days.
3. **Polish is not worth the date.** App feature-complete; nothing in a reskin justifies slipping Aug 1 → Aug 10, which would cascade into the YC-interview and launch windows.

The design-system rule that governs this: **coherence across the whole flow beats per-screen polish.** Ship the launch as one consistent thing; land the redesign as one consistent thing.

## What the launch build keeps (unchanged)
- Current UI (the June-15 `Tithe UI 2.0` direction, already in builds 19/20).
- Build 20 line → RC Jul 28–29 → QA Jul 29–30 → submit Aug 1.
- **App Store screenshots captured from the CURRENT build** so the store matches what ships Aug 10. Do not shoot the store from the unshipped redesign.
- Build 20 is the YC external-TestFlight; **not touched** for the redesign. The better UI shows up in the YC demo video (founder-controlled), as intent — not in TestFlight.

## Sequencing (respects the YC + submission crunch)
1. **Now / cheap, zero launch risk:** founder exports the new frames as PNGs → I do a readiness review (which screens are drop-in vs. still-exploring, token/brand consistency, a11y + touch-target + contrast pass against the ui-ux-pro-max checklist) and produce a screen-by-screen integration plan.
2. **After Aug 1 submission is in:** branch off the launch line, integrate as a coherent whole, full DEVICE_TEST_CHECKLIST pass, ship as 2.1 a few weeks post-launch. Holding the build work until after submission keeps it from competing for founder review attention during YC (Mon) + RC + QA.

## Open input needed
- **PNG exports of the Figma frames.** The proto link is login-gated; it can't be fetched, so I can't assess readiness until the screens are in a form I can see (PNG folder or dropped into chat).

## Explicitly declined by this decision
- Full integration into the Aug 1 build.
- The surgical "first-run + dashboard only into launch" exception — 2.1 gets the whole redesign, coherent, rather than a partial migration into the launch flow.

---

# Readiness review — 19-board set (`app screens - wireframe/`, reviewed 2026-07-24)

**Fidelity:** Genuine high-fidelity direction, not wireframes. Editorial photography, condensed-bold display face, consistent TITHE wordmark, and a **semantic-ground system that's the strongest thing here**: skye = daily/neutral surfaces (dashboard, schedule, community, profile), cream/paper = reflection & audit & priming, espresso = shield & settlement outcomes, rouge = the redirect/exit moment. Color carries meaning, not decoration. This is a real step up and worth building toward.

**But explicitly not final:** placeholder copy ("subtitle text goes here," "lorem ipsum"), placeholder art ("Image", "*CHARITY NAME*"), an **Explorations** board, and **two grounds (skye vs cream) still being A/B'd for the same surfaces** (dashboard, clarity).

## Must-fix before any build (correctness, not polish)

1. **The entire Future/savings money path is designed against the OLD Dwolla model.** Recurring across connect-priming, redirect confirmation, settlement ("IT MOVED… moving to savings"), Profile, and onboarding: *"Tithe moves your rate from checking to savings"* and *"Switching to Future requires identity verification."* The ratified self-transfer architecture (Decisions #23–27) is the opposite: **the member moves their own money, Tithe never touches it, and KYC/identity verification is eliminated.** These screens describe a product we no longer ship. The Future path needs re-designing around member-executed transfer + after-the-fact verification (the slide-to-confirm-and-we-move-it model is wrong). This is the single biggest reason the redesign can't be a quick reskin — and confirms 2.1, not launch.

2. **Community violates locked brand law.** The Community board has a **like/heart affordance** on the content card and a **calendar/week-strip treatment**. Both are ruled out: Decision #19 (feed-only — no likes, no leaderboard, no profiles) and the founder's own standing note that *Community must not read as a calendar*. Remove the like control; drop the week-strip. Also still on lorem ipsum + "Coming Soon."

## Smaller correctness flags (placeholder-grade, fix in the build spec)
- Path-select board shows **"Future / Philanthropy / Philanthropy"** (duplicate — should be Fitness). Copy-paste bug; the onboarding board has it correct.
- Fitness setup shows **Active Minutes = 20**, below the locked **30-min floor** (`FitnessGoalPolicy` 30–180). Steps 8000 is correct.
- Schedule calendar reads **"November 2025"** (→ 2026); Community card dated **"23 Jan 2024."**
- Tab bar labeled **"Settings"** — app consolidated to **"Profile."**
- Profile exposes **4 accent themes (Blue/Green/Purple/Orange) + a Dark-mode toggle.** Dark mode is currently gated (#98, on Daniel's dark palette) and 4 themes is net-new scope. Needs a decision; not a launch item.

## Carry into the build spec (a11y / interaction)
- **Slide-to-confirm** is the new exit gate — needs an accessible alternative (VoiceOver can't drag) and a ≥44pt target; must preserve the consequence-confirmation VoiceOver work already shipped (task A5).
- **White text over editorial photography** (onboarding, paywall, reflection) — verify a scrim keeps body copy ≥4.5:1; several captions sit over busy mid-tone areas.
- Sub-copy on rouge/espresso grounds looked light in places — contrast-check body text, not just headlines.

## Readiness by surface (→ the 2.1 build order)
| Surface | State | Work to build |
|---|---|---|
| Onboarding manifesto (5-up) | Strong, near-ready | Real photo, final copy, contrast scrim |
| Shield (quotes) | Strong | Wire to existing quote pool; polish |
| Paywall / trial | Strong | Matches live pricing; real assets |
| Dashboard | Strong direction | **Pick skye vs cream**; kill placeholder copy; wire chart |
| Clarity / Audit | Strong | **Pick palette**; real photography |
| Schedule | Good | Fix year; wire to calendar suite |
| **Future / savings path** | **Redesign** | Re-architect around self-transfer (must-fix #1) |
| **Community** | **Redesign** | Remove like + calendar strip (must-fix #2) |
| Profile | Good | Resolve dark-mode/themes scope |

## Decisions this surfaces for the founder
- **Skye vs cream** as the primary daily ground (dashboard/clarity are drawn both ways). → **RESOLVED below.**
- **Dark mode + accent themes** in or out for 2.1. → still open.
- Whoever owns the Future-path redesign works from the **self-transfer** flow of record, not these boards' money copy. → **We own it; corrected copy below.**

---

# STATUS 2026-07-26 — Focus Home core loop BUILT + verified (2.1 candidate)

The Claude Design import (`Focus Home.dc.html`, option 4a "Dashboard — locked") is implemented in SwiftUI and rendered. **Six screens** exist as throwaway proofs in the worktree, behind the `TITHE_DESIGN_PROOF` DEBUG host:

| Case | Screen |
|---|---|
| `F` / `F2` | Dashboard (blue-50), top + scrolled |
| `S` | Session dial (espresso — deviates from the design's light ground; see spec §6) |
| `U` | Unlock — the design's composition, real brand photography |
| `UE` | Unlock — editorial masthead, no imagery (**my recommendation**) |
| `M` | Settled ("It moved.") |

Renders: `scratchpad/proof-FINAL-*.png` + `proof-AX-dashboard-large.png`. Deck montage: `~/Desktop/Tithe-2.1-Core-Loop.png`.

**Defects found and fixed (measured, independently recomputed):**
| Element | Was | Now |
|---|---|---|
| Muted text tier | `#9C8A8A` — 3.00:1 **FAIL** | `#766868` — 4.87:1 PASS |
| Week-bar "future" segments | 1.15:1 — invisible | ≥3:1, visible |
| Chart redirect series | 1.21:1 — unreadable | legible second series |
| Dynamic Type | **none** (launch blocker) | centralized `relativeTo:` + caps, AX-verified |
| Unlock composition | 36% of screen in two voids | letterhead structure |

**Verified personally, not taken on trust:** rouge exists only in explanatory comments (zero in code); every `Font.system` is an SF Symbol icon, never content type; `AppDesignSystem.swift` byte-identical live vs worktree; nothing committed; live checkout clean.

**Open:** founder picks `U` vs `UE` (I recommend `UE`); designer ratifies the deviation list ([`DESIGN-DEVIATIONS-FOR-DESIGNER.md`](DESIGN-DEVIATIONS-FOR-DESIGNER.md)); the session light-vs-dark question (spec §6) is coupled to the unlock choice.

**Not in the Aug 1 build.** This is the 2.1 lane. A TestFlight user today still sees the current UI.

---

# Consequence-screen proof thread — PAUSED 2026-07-25 (founder returning with guidelines)

Explored the consequence moment as live SwiftUI proofs in an **isolated worktree** (`agent-a28111952a9f8d40a`). Zero money/session logic touched, nothing merged, main checkout (`ui-ux-audit-polish`) untouched — the pause costs nothing and does not affect the RC or YC.

- **Validated:** espresso ground + **cream** amount (red measured ~2.9:1, read as alarm not luxury) + self-transfer copy ("you move it…").
- **Layout — 4 compositions rendered, not yet ratified:** B2 lower-third · V1 top-anchored · V2 center · **V3 editorial-masthead**. My recommendation is **V3**: a hairline masthead (wordmark + top-right status + rule) turns the empty top into "letterhead," and is a **reusable pattern for every cover/moment screen** (shield, settlement, consequence). Founder paused before locking it.
- **Standard written:** [`TITHE-UI-STANDARDS.md`](TITHE-UI-STANDARDS.md) — the always-on layout/type/spacing gate.
- **Dropped:** grain/vignette atmosphere (too subtle to matter at safe levels; deprioritized).
- **Resumable state:** worktree + `TITHE_DESIGN_PROOF` host + throwaway clean sim (`1C691EA9-85C5-427F-B0F4-5FB1D820369B`) still standing; screenshots in scratchpad (`proof-A/B/B2/B3/V1/V2/V3`). Nothing to redo — resume from here. Teardown on request.

---

# Direction LOCKED (founder, 2026-07-24) — the corrected 2.1 spec

The Figma boards are a **template we're free to improve**, not a spec to follow literally. These corrections are ours to implement in the 2.1 build; the launch build is untouched.

## Palette — resolved
- **Cream / light-brown is retired as a ground.** Every screen drawn cream/paper → **espresso** (`#241C20`). Affected: the Audit ritual (beat sequence), the account/cause/health priming cards, the reflection screens, and the cream variants of dashboard & clarity.
- **Skye blue is the default ground** for everything else. Daily/utility surfaces stay skye: dashboard, schedule, community, profile, clarity home/goals/patterns.
- **Espresso** also stays where it already is: shield, settlement outcomes.
- **Rouge** kept as the **single exception** — the redirect/exit confirmation moment only (the app's one alert state). *Founder may collapse this to skye → then the system is just skye + espresso.*
- Net system: **skye (default) + espresso (dark/ritual) + rouge (the one redirect moment)**. No cream ground.

## Wordmark — replace the "TITHE" text placeholder
- The boards show a plain text "TITHE" label top-center. Swap for the **actual mark**: the **loop monogram** as the small in-app watermark (top of screen), and the **serif TITHE wordmark** for the big brand moments (onboarding manifesto, paywall). Both exist as SVG from the landing-page work (`logo-letter.svg` = wordmark; homepage header = monogram) and get bundled as SwiftUI assets in the 2.1 build.

## Money-path copy — corrected to the self-transfer model (must-fix #1, now owned)
The boards' Future-path copy describes the retired Dwolla model. Corrected strings:

| Screen | Was (wrong — Dwolla model) | Now (self-transfer accurate) |
|---|---|---|
| Connect-accounts priming | "Tithe moves your rate from checking to savings when your attention redirects." | "You move your own money, checking to savings, the moment a session breaks. Tithe never touches it. Link both accounts once so we can confirm the transfer landed." |
| Redirect confirmation (rouge) | "Your rate moves from checking to savings." + slide-to-confirm implying Tithe moves it | "Move your rate from your checking to your savings, then confirm here." Primary: **[Open my bank]** (opens banking app to home; cannot pre-fill). Then attest "I moved it" to unlock. Tithe verifies, never moves. The slide gesture may stay as the *attestation* gate, not an authorization. |
| Settlement — savings | "IT MOVED. $2.00 is moving to savings." | "ON ITS WAY. You moved $25 to your savings — we'll confirm it landed within a few days." + settled state "IT LANDED. $25 reached your savings." + unverified state "STILL PENDING. We haven't seen $25 reach your savings yet. It's logged — no fee, nothing owed to us." (Never "you owe Tithe.") |
| Profile / Future row + confirm modal | "Switching to Future requires identity verification and linking two accounts." | "Switching to Future links your checking and savings so Tithe can confirm your transfers. No identity check. Tithe never moves or holds your money." **"identity verification" deleted — KYC was eliminated in the pivot; the line was false.** |
| Amounts (all boards) | "$2" / "$2 per session" | Below the **$10 floor**. Use floor-compliant examples ($10–$200 since ruling F2a; $25 used above). |

## Community — corrected (must-fix #2, now owned)
- **Remove the like/heart control.** Decision #19: no likes, no leaderboard, no profiles. (Share-outward of an editorial piece is defensible; a like is not. Keep share only if it shares the article outward, not as a social signal — confirm.)
- **Remove the calendar/week-strip.** Founder standing note: Community must not read as a calendar. That's the Schedule tab's job.
- **Structure:** feed of Tithe-authored editorial pieces (title + date + image) + the aggregate "N practicing this week" count. No user-generated content. This matches the Community light V1 already built server-side (feed-only, 8 pieces seeded — task #104).
- Replace "Coming Soon" + lorem ipsum with the real seeded editorial.

## Smaller corrections folded in
- Path-select duplicate "Philanthropy / Philanthropy" → **Future / Philanthropy / Fitness**.
- Fitness setup "Active Minutes 20" → respect the **30-min floor** (`FitnessGoalPolicy` 30–180).
- Calendar "November 2025" → 2026; Community card "23 Jan 2024" → real dates.
- Tab bar "Settings" → **"Profile"**.

## Still open (founder, when you surface from YC/launch)
- **Rouge**: kept for the redirect moment, or collapse to skye (→ pure skye + espresso)?
- **Dark mode + 4 accent themes** (Profile board): in or out for 2.1? (Currently gated, #98.)
- **Share control** in Community: keep as outward-share, or remove entirely?
