# Onboarding Copy v2 — Reconciliation & Plan

**Source:** `Tithe_Onboarding_Copy_UX_Handoff_v2.pdf` (LOCKED v2, June 2026, Ireland McGill).
**Approach (locked 2026-06-09):** clean swaps now + this doc for the structural/compliance pieces. Build to spec screen-by-screen after each decision below.

> ### COPY TIGHTENING R2 — founder on-device pass (2026-06-11)
> Founder feedback after the TestFlight build-4 walkthrough: Path Made Concrete (`Screen6B`) and The Deal (`Screen6C`) read "way too wordy / hard to read." tithe-copywriter drafted Lean/Leanest cuts (`COPY-TIGHTENING-R2-DRAFTS.md`); founder approved the recommended set. **These tightened lines are now the source of truth — they supersede the v2-doc verbatim for these two screens.** Applied (all three paths each):
> - **Path Made Concrete** — mechanic/preamble lines tightened; strong headlines kept. Savings L2 → "Step away early and that amount moves into your own savings or investments." ("your own" mandatory — keeps it me-to-me). Philanthropy L3 → "Real, receipted, and yours to redirect." (founder edit: "direct"→"redirect", our brand verb; "real, receipted" preserved for compliance).
> - **The Deal** — term 1 "Before you begin, you make a commitment." → "First, you make a commitment." (all paths); term 2 lists compressed; **two prior flags from the 2026-06-09 note now RESOLVED:** (c) Future term 3 tense fixed → "the account you'll connect." (was "you've connected", ran ahead of flow); fitness close **"Tithe holds the line." → "You earn your way back."** (broke POV + faked an "Either way" fork that doesn't exist on the no-money fitness path).
> - Compliance held on every cut (savings me-to-me, philanthropy recipient + "real receipted", fitness moves no money). Logo-as-close idea declined (would break one-of-three consistency). Build green.
>
> ### DECISIONS UPDATE — 2026-06-09
> - **Compliance-first:** KYC (Screen9A), ACH authorization (Screen9B), and Sign-in (Screen3) are all **KEPT**. No compliance screen is cut. Exact placement (e.g. account-connect at 05.5 vs. link at 9B) to be settled by the incoming **UI flowchart**.
> - **Intent screen "What are you reclaiming?" (Screen5):** **KEEP** — not cut.
> - **Expanded method-choice (04/05/05.5/06) + sign-in deferral:** **BUILT — green — 2026-06-09.** New screens `Screen5B_HowItWorks`, `Screen6B_PathConcrete`, `Screen6C_TheDeal`; `Screen6_Redirect` reworked into "Choose your path"; `OnboardingScreen` enum + routing updated; sign-in moved onto the common path after Select apps (branch now happens at sign-in). **Copy flags for tithe-cmo:** (a) Screen 04 uses "step away" / "see it through" where the locked doc literally wrote "leave early" / "stay focused" (applied the doc's own retired-terms rules); (b) 05.5 CTAs are "Continue" — the doc's "Connect account" / "Connect Health" assumed connection happened there, but our locked flow connects later in dedicated screens; (c) The Deal (Future) keeps "the financial account you've connected" though connection happens *after* this screen — tense runs ahead of the flow.
> - Full "anything the spec missed" list lives in **`V2-GAPS-AND-OPEN-FLAGS.md`**.
>
> ### PATH ORDER — founder ruling (2026-06-10)
> Everywhere the three paths are listed: **1. Fitness · 2. Savings/Future · 3. Charity/Philanthropy.**
> Applied to the only two ordered listings in the app (How it works cards, Choose-path cards) and the
> reconciled flow chart (04/05 chips + 05.5 variants). All other surfaces are method-aware single-path
> displays; `TitheMethod.allCases` is not used for UI ordering anywhere.
>
> ### ROUTING REVIEW — swift-reviewer logic pass (2026-06-09)
> Verdict WARN → both HIGHs fixed same day, build green. Forward/backward traces for all 3 methods verified correct; no compliance bypass; KYC always post-auth; method-switching leaves no stale routing.
> - **H2 fixed:** Back from Family Controls re-entered a skipped audit → added `previousScreen` case: familyControls → theDeal (reviewer's suggested target `.appSelection` was wrong — that's *forward*; corrected to `.theDeal`).
> - **H3 fixed:** sign-in's `onAppear` auto-advance made Back bounce forward forever once authed → added `OnboardingState.lastNavigationWasBack` (state-level — local `@State` can't work, the container's `.id(currentScreen)` recreates the view per navigation); authed users arriving via Back now see the screen with a plain "Continue" CTA instead of the Apple button.
> - **M1/M2/M3/L1 fixed:** stale sign-in header + Gate 1 comments updated; dead `configScreens` array removed; container switch reordered to match the enum.
> - **L2 deferred:** renaming `Screen3_SignIn` (file is position 11 now) — skipped deliberately (pbxproj churn); revisit in a cleanup pass.
>
> ### PLACEMENT DECISIONS — UX best practice via /ui-ux-pro-max (2026-06-09)
> 1. **Sign-in → deferred to just-in-time.** Moved later — immediately before the stake / money setup (after Select apps, before Your tithe / KYC). HIG "let people explore before committing"; the only hard dependency (auth-before-KYC) is satisfied. Applied to the flowchart.
> 2. **Algorithm Audit → KEEP original (pre-commit) placement** (after "The Deal"). Founder chose conviction-building over the Day-1 move. No change.
> 3. **Fitness goals → KEEP as its own screen** (after Connect Health). One primary action per screen — a permission grant and a quantitative benchmark are different concerns; it is the fitness path's "Your tithe."
> 4. **Paywall CTA → drop first-person.** Replace "Accept my invitation" / "begin the practice" with clear forward-motion + terms by the button ("Start free trial", or on-voice "Begin" + "14 days, then $X/mo · cancel anytime"). Final wording → tithe-cmo. Build change queued (not yet applied).

---

## Part 1 — APPLIED (clean copy swaps, build green ✅)

Inline edits to the screen files (onboarding copy is not in CopyBank). Copy only; structure preserved except where noted. Ready for visual review.

| Spec | App file | Notes / flags |
|---|---|---|
| 01 Welcome | `Screen1_Thesis` | headline + sub swapped; added "No account needed yet." microcopy |
| 02 Problem | `Screen2_Problem` | 96→**205** (factual claim — confirm source); restructured 3-line → 4-block (headline/sub/body1/body2 "two-line poem") |
| 03 Intent *(tagline)* | `Screen4_Tagline` | **already exact match** — no change |
| 07 Permission Priming | `Screen7_FamilyControlsPriming` | "One quick step." + body. **Kept** "Why this matters" sheet (3-strike legal disclosure) + "Not now" escape despite spec's minimalism note |
| 07b Denied Recovery | `Screen7` deniedRecoveryView | "No access, no commitment." + body + path microcopy "Settings → Screen Time → Tithe → Allow". **Kept** "Continue without blocking" escape (don't trap users) |
| 08 Select Apps | `Screen8_AppSelection` | title + body swapped; open-CTA "Name them"→"Choose apps"; post-picker "Named."→"Set." / "X apps will go quiet." |
| 09 Your Tithe | `Screen9_Amount` | "Set your tithe." + body; added helper "Enough to sting…" (italic) + default note |
| 10 Connect Health | `Screen10_HealthKitPriming` | headline + minimal body; CTA "Connect Apple Health"→"Connect Health". **Kept** "What Tithe reads" sheet (privacy detail) |
| 11 Ready | `Screen14_Celebration` | "Welcome." + method-aware stake summary + body "Everything is set. Take your Tithe." + CTA "Lock in"→"Begin". Dropped name personalization per spec |

### Flags raised by the clean swaps (your call, low urgency)
- **02 — "205 times a day"** is a factual stat (was 96). Confirm the citation before launch.
- **07 / 10 minimalism vs. disclosure:** spec wants these screens stripped of detail. I kept the **3-strike legal disclosure** (Screen7 "Why this matters") and the **health-data privacy detail** (Screen10 "What Tithe reads") because they're compliance/transparency, not decoration. Confirm you want them retained.
- **08 picker reality:** spec's "Search apps" placeholder + per-app "Goes quiet during your commitment." selected-state **can't be applied** — iOS `FamilyActivityPicker` is system-controlled (no custom search/row copy). The two-state (pre/post-picker) flow is an iOS requirement; the post-picker confirm copy ("Set." / "X will go quiet.") is **my draft, not in the handoff** → needs CMO sign-off.
- **09 input model:** spec's "Amount per session break" input label + "$0" placeholder assume a text field; the app uses a **slider**. Slider kept; those two elements N/A.
- **CTA casing:** custom buttons (Screen7/10/14) render uppercase via `.textCase(.uppercase)`, so "Continue"/"Begin" show as "CONTINUE"/"BEGIN". Spec shows sentence case. If v2 wants sentence-case CTAs, that's a **design-layer** change across buttons — flag for the design pass, not copy.

---

## Part 2 — Global voice rules (app-wide ripple)

Honored **within** the screens edited above (e.g. removed an em-dash in Screen7). The rest is an app-wide sweep, scoped per surface as each audit lands:
- "focus" → "attention"/"intention" (block-screen greetings, Community labels, dashboard)
- em-dash / exclamation / emoji audit (unambiguous — can run a safety pass now if you want)
- "leave early" → "step away"; "session" discipline; "move ring" → "fitness goals"
- Path labels: **Future / Philanthropy / Fitness** (display-only — see Part 5)

---

## Part 3 — STRUCTURAL decisions (need your call before I build)

1. **Method-choice expansion — the big one.** Spec turns the single `redirect` screen (Screen6) into **four**: 04 How It Works (3 explainer pills) → 05 Choose Your Path ("What Do You Value?", 3 selectable descriptions) → 05.5 Your Path, Made Concrete (per-path, branches: Future→"Connect account", Fitness→"Connect Health", Philanthropy→continue) → 06 The Deal (method-aware "Here's the deal."). 
   - **Build cost:** ~3 new view files + new `OnboardingScreen` enum cases + conditional routing (incl. per-path 05.5/06) + pbxproj registration.
   - Note: spec 04 body says "if you **leave early**" — contradicts the retired-terms rule ("step away"). Spec-internal inconsistency; confirm wording.
2. **"What are you reclaiming?" intent screen** (`Screen5_Intent`, multi-select) — **not in the spec**; appears deliberately cut. Confirm removal (enum case + routing + the `declaredIntents` state it writes).
3. **`fitnessConfig`** (`Screen11`, steps/calories benchmark) — not in spec (spec's fitness path is just "Connect Health"). Keep as-is, or fold the benchmark into Connect Health?
4. **Algorithm Audit, notifications, paywall, starting-schedule** — not in this doc. Keep current copy (each has/keeps its own surface).

---

## Part 4 — COMPLIANCE (cannot cut — needs a copy decision)

The spec's Future path omits legally-required screens. These **stay**; the only question is wording.
- **KYC / SSN** (`Screen9A_KYCCollection`) — required for a verified Dwolla customer. Not in spec. I'll draft v2-voice copy for your + CMO + legal sign-off.
- **ACH debit authorization** (`Screen9B_LinkAccounts`) — Nacha/Dwolla-required. Spec connects "account" early (05.5) but never shows the authorization. The actual link + authorization currently live at Screen9B (after amount). Decide: keep linking at 9B, or move account-connect to 05.5 per spec (bigger flow change)?
- **Sign-in placement** — spec says "No account needed yet" (Welcome) but never shows a sign-in screen. The app requires Sign in with Apple (`Screen3_SignIn`, currently after the audit). Where does v2 put it?

---

## Part 5 — PERSISTENCE SAFETY (guardrail — I'll just do this)

Label renames (savings→Future, "A Worthy Cause"→Philanthropy, causes→Philanthropy) will be **display-only**. `TitheMethod`/`DestinationType` are `String`-rawValue `Codable` enums persisted via OnboardingStore and they drive **money routing** — changing rawValues would break stored data and mis-route transfers. Renames happen at the label/computed layer only.

---

## Part 6 — CORE LOOP + STEADY STATE (queued copy batch)

Spec 12–16 + Home are copy swaps too, but **method-aware and spread across multiple files**, so they're a distinct batch after the onboarding set:
- 12 Active Session → `ActiveSessionView` (stake echo, "Step away", "Done. Nothing moved.")
- 13 Exit Warning → `EarlyExitDecisionView` / `FitnessExitDecisionView` (method-aware, "Either way, the decision is yours")
- 14 Exit Confirm → `ConsequenceConfirmationView` (clear register, "You set this consequence…")
- Home → `DashboardView` (time-based greetings, tab labels Home·Session·History·Settings)
- 15 History → `SessionHistoryView` / `LedgerView` ("Where it went.")
- 16 Receipt → consequence/receipt view ("What moved.")

---

## Part 7 — Full per-screen status

| Spec screen | App target | Status |
|---|---|---|
| 01 Welcome | Screen1_Thesis | ✅ done |
| 02 Problem | Screen2_Problem | ✅ done |
| 03 Intent (tagline) | Screen4_Tagline | ✅ matched (no change) |
| 04 How It Works | *(new)* | ⏳ decision (Part 3.1) |
| 05 Choose Path | redirect/Screen6 (rework) | ⏳ decision (Part 3.1) |
| 05.5 Path Made Concrete | *(new, per-path)* | ⏳ decision (Part 3.1) |
| 06 The Deal | *(new)* | ⏳ decision (Part 3.1) |
| 07 Permission Priming | Screen7 | ✅ done |
| 07b Denied Recovery | Screen7 | ✅ done |
| 08 Select Apps | Screen8 | ✅ done (picker caveats) |
| 09 Your Tithe | Screen9 | ✅ done |
| 10 Connect Health | Screen10 | ✅ done |
| 11 Ready | Screen14 | ✅ done |
| — Intent "reclaiming" | Screen5 | ⏳ confirm cut (Part 3.2) |
| — Sign in | Screen3 | ⏳ placement (Part 4) |
| — KYC | Screen9A | ⏳ compliance copy (Part 4) |
| — Link + ACH auth | Screen9B | ⏳ compliance copy (Part 4) |
| — Fitness config | Screen11 | ⏳ keep/fold (Part 3.3) |
| 12–16 + Home | core loop / steady state | 🔜 queued batch (Part 6) |

---

## Decisions I need next (in priority order)
1. **Part 4 compliance** — confirm KYC/ACH/sign-in stay, and whether account-connect moves to 05.5. (Highest stakes — money/legal.)
2. **Part 3.1** — green-light the 4-screen method-choice rebuild (or condense).
3. **Part 3.2** — confirm the "What are you reclaiming?" cut.
4. **Part 1 flags** — the 205 stat, the kept disclosures (07/10), the Screen8 post-picker draft copy, CTA casing.
5. Want the **core-loop/home batch (Part 6)** next, or the structural build first?
