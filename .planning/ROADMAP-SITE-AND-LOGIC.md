# Roadmap — site + app logic

*Written 2026-07-30. Originally misdated "July 28"; renamed and corrected.*

**Two tracks. Track A has a noon deadline (site is linked in the submitted YC application). Track B is bigger and matters more for the Aug 1 submission.**

Working assumption: you start ~7:30am. Track A needs roughly 3 hours of my time and ~35 minutes of yours. It fits before noon **if the pre-flight is done first** — most of Track A is blocked on it.

---

## STATUS — updated 2026-07-30

- ✅ **Contrast repair** live and verified (1.71:1 → 10.29:1 on four classes)
- ✅ **All three false claims** corrected, published, verified in the rendered DOM
- ✅ **Webflow permission** granted; site restored after a password-protection incident
- ⬜ Imagery swap — blocked on founder pairings
- ⬜ Marquee keep/cut — blocked on founder phone test
- ⬜ Community wording, Worthy Habits name, stats, stale headline — founder calls

**STANDING RULE (2026-07-30): stage only. Do not publish without explicit founder consent for that publish.** Recorded in CLAUDE.md.

---

## PRE-FLIGHT (largely cleared)

**1. ~~Grant Webflow edit permission~~ — ✅ DONE.** Five Webflow tools are allow-listed. Note: publishing is now gated on explicit consent per the standing rule above, not on tooling.

**2. Answer four product questions** (details in §A4). Roughly one line each:
- What is Community, publicly, right now?
- What do we call Worthy Habits now that it lives inside Clarity?
- Keep or cut the three unsourced stats?
- Confirm the stale headline replacement.

**3. Open the site on your actual phone** and scroll it once, slowly, then once fast. This is the single most valuable 3 minutes of your morning — see §A3.

---

# TRACK A — the website, to noon

### A0 · Baseline snapshot · me · 10 min
Capture the current live state at 320 / 768 / 1440 before any changes, so every later claim is provable and anything can be reverted. The contrast fix from last night is already live and verified (1.71:1 → 10.29:1).

### A1 · Copy corrections · ✅ **DONE — live and verified 2026-07-30**
Three strings, all factually false today. Exact replacements are written and ready in `SITE-AND-LOGIC-TRIAGE.md`:

| # | Where | Problem |
|---|---|---|
| 1 | Savings tab | describes the **retired Dwolla auto-transfer** model |
| 2 | FAQ "Is my money safe?" | same false mechanic |
| 3 | FAQ "What data does Tithe access?" | claims nothing leaves the device — untrue with Firebase/Firestore/Crashlytics |

Highest-risk item on the site. Do this first regardless of what else slips. Item 3's final wording still deserves a counsel pass alongside tasks #58 / #103, but the corrected version is strictly less wrong than what is published now.

### A2 · Replace the template stock imagery · me 45–60 min · **needs your pairings (10 min)**
**The replacements already exist.** Six real Tithe photographs are uploaded to Webflow and five are unused while template stock renders in their place.

Available: `Tithe Hotel Shot.png`, `burl and tiger.png`, `1 copy.png`, `2 copy.png`, `9.png` (plus `Lamb Blue Dress.png`, already the hero).

Eleven visible stock images need decisions. Ranked by damage:

| Priority | Stock file | Role | Recommendation |
|---|---|---|---|
| **1** | `full-img.avif` | full-bleed parallax, How It Works (1429×814) | swap — highest visual real estate |
| **2** | `full-img2.avif` | full-bleed parallax, The App (1429×814) | swap |
| **3** | `figures1/2/3.avif` | three-up, 759×864 each | swap all three |
| 4 | `promo-img1/2.avif` | CTA, ~170×200 — also on `/join` | swap or remove |
| 5 | `adv-img1/2/3.avif`, `img-1/2.avif`, `card-3-img.avif` | small supporting | likely **remove** rather than swap |

I have every asset ID on both sides; the swap itself is mechanical. **What I need from you is the pairing** — I cannot see the photographs, and choosing which frame carries "How it works" is a taste call, not an engineering one. Ten minutes with the Webflow asset panel, or tell me "use Hotel Shot for the first, 2 copy for the second, and remove the small ones" and I'll execute.

### A3 · Motion decision · you 3 min, then me 30 min if we cut
**Do not skip this.** Last night I nearly recommended tearing out the scroll animations based on screenshots that turned out to be wrong — the preview pane was returning flat-blue images that did not match the live DOM. The page renders correctly.

The open question is whether the **horizontal marquee** on the giant section titles (`.hiw-title_wrap`: absolutely positioned, `overflow:hidden`, scroll-driven transform) reads as intentional now that the text is legible, or as chaos.

**Your phone answers this in 3 minutes.** Scroll slowly, then fast, then tap a nav anchor to jump.
- Reads deliberate → leave it. Ship the rest.
- Reads broken → I remove the marquee and the pinned scroll-scrub. Budget 30 min plus verification, and it is riskier than it sounds: both sections are driven by embedded `<script>` blocks with absolutely-positioned children, so this is surgery, not a CSS toggle.

### A4 · Product-truth corrections · you 20 min, me 15 min
Four items I deliberately did not guess at:

**Community.** The records contradict each other — task #104 says "feed-only per Decision #19"; the YC draft says "no feed, no profiles, nothing user-generated." The site currently says *"Not a feed."* One of these is wrong and I won't describe a shipped feature from conflicting sources. **One sentence from you settles it.**

**Worthy Habits.** Presented as a standalone feature; it folded into Clarity (task #79). Needs a public name.

**The three stats** (`$71B`, `23MIN`, `730DAYS`) — unsourced. Same exposure as the Fortune stat we cut earlier: fine until someone knows the real number. Source them or cut them.

**Stale headline.** The site still runs *"For Those Who Know What Their Attention Is Worth"* — the exact line we replaced in-app yesterday for repetition. Suggest reusing the shipped replacement.

### A5 · Verify and publish · me 30 min
Responsive pass at 320 / 768 / 1440, contrast re-audit across the whole page (not just the four classes fixed last night), `/join` included, then publish to both domains and confirm live. Before/after screenshots to you.

**Noon definition of done:** nothing on the site is false, no template stock imagery remains in primary positions, all text meets WCAG AA, and the page reads as ours. That is achievable. The full luxury-standard rebuild is not, and should be scheduled separately — see §C.

---

# TRACK B — app logic, afternoon

This is the more consequential work. Both specialist agents died on your **monthly spend limit** before returning anything, so last night's findings are mine from reading code directly. I'll run this myself rather than respawning expensive parallel agents.

### B1 · Simulator walkthrough, all three paths · 90 min
Fresh onboarding on Future, then Cause, then Wellbeing. Start a session, break it early, walk the consequence flow to its end on each. Screenshot every screen. The specific question: **what did you hit on your phone that made the logic feel wrong?**

Leading hypothesis, to confirm or kill:
> Your demo build force-enables savings (uncommitted `LaunchConfigService` change, DEBUG-only), but `SavingsConsequenceService` runs `.mock` under DEBUG — and that mock simulates the **retired Dwolla auto-ACH model**. So breaking a Future session demonstrates a mechanic the company no longer uses.

### B2 · Money-path trace vs architecture of record · 60 min
Every divergence between the code and `FUTURE-PATH-SELF-TRANSFER.md`, marked CONFORMS / DIVERGES / CONTRADICTS-ITSELF. Known starting points:

1. **KYC still routed.** `nextScreen(after:)` sends `.future` → `kycCollection` → `linkAccounts`, but `DECISIONS-2026-07-07.md` (~line 175) records KYC/SSN as **removed from the member path** under self-transfer. If Screen9A still asks for identity data, that is both a bad demo and a data-minimisation regression.
2. **No self-transfer UI exists.** Grepped for the open-bank / attest flow: zero hits.
3. **`investments` case** in `OnboardingState.swift` — possible half-wired fourth destination (tasks #69/#70 both open). Reachability check.
4. **Ledger states** — can a consequence land somewhere the UI describes untruthfully?

### B3 · Consolidated findings · 30 min
One severity-ranked document. P0 = member-visible money claim false or money state wrong. Each finding gets repro steps, `file:line`, and the doc it contradicts. Labelled **founder-gated** vs **safe-to-implement**, so you can approve a batch rather than adjudicate line by line.

### B4 · Your call on scope · 15 min
What gets fixed before the Aug 1 submission versus what rides a later build. My recommendation: fix anything that makes the app *state something false about money*; defer everything cosmetic.

---

# C · The real website rebuild — schedule, don't improvise

Patching cannot reach the Apple / The Row / Aesop bar you set. What is live is a Webflow template whose scroll effects, stock imagery, and slider mechanics fight the brand. Track A gets it to **true, legible, and clearly ours** — necessary and defensible, but not the standard.

A genuine rebuild is 2–3 focused days: still type, no marquee, no scroll-jacking, real photography only, one editorial idea per screen, generous vertical rhythm. Worth booking deliberately once the app logic is settled and the Aug 1 submission is in.

---

# Decisions register — what I need from you

| # | Decision | Blocks | Effort |
|---|---|---|---|
| 1 | Webflow edit permission | **all of A1, A2, A5** | 2 min |
| 2 | Image pairings (which photo where) | A2 | 10 min |
| 3 | Marquee: keep or cut (phone test) | A3 | 3 min |
| 4 | What Community is, publicly | A4 | 5 min |
| 5 | Worthy Habits' public name | A4 | 2 min |
| 6 | Stats: source or cut | A4 | 5 min |
| 7 | Headline replacement confirmed | A4 | 2 min |
| 8 | Track B fix scope before Aug 1 | B4 | after B3 |

**Nothing in Track A can start without #1.** If you only do one thing before your first coffee, do that.

---

# Standing constraints

- **Spend limit was hit last night.** I'll work solo rather than fanning out agents, and stay economical.
- **Uncommitted work in the repo:** the SwiftData recovery path, the screen-3 copy change, and the DEBUG savings-enable change. None committed or pushed. The savings-enable change should probably **not** ship to TestFlight as-is.
- **Aug 1 App Review submission and Aug 10 launch are unchanged.** Track B protects those dates; Track A protects the YC impression. If they collide, Track B wins after noon.
