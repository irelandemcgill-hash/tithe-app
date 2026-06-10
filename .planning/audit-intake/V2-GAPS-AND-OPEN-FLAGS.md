# v2 Onboarding Audit — Gaps & Open Flags

**The master "anything the audit missed" list.** Everything the v2 Onboarding Copy handoff did NOT address, plus every tension surfaced while applying the clean swaps. Companion to `ONBOARDING-COPY-V2-RECONCILIATION.md` (which holds the build plan + per-screen status).

**Governing rule (founder, 2026-06-09): compliance/feature safety first.** Nothing on this list is cut without explicit sign-off. Default is KEEP.

---

## A. App screens the v2 spec did NOT address — all KEEP

The spec is an idealized onboarding narrative; the built app has more. None of these appear in the handoff. **All retained.**

| # | Screen | File(s) | Why it exists | Decision |
|---|--------|---------|---------------|----------|
| A1 | **Sign in with Apple** | `Screen3_SignIn` | Firebase Auth — account is required | **KEEP** (compliance/auth). Placement via flowchart (spec says "no account yet" up front but never shows it). |
| A2 | **Algorithm Audit (full flow)** | `AuditOnboardingView` + `AuditPlatformSelectionView`, `AuditQuestionView`, `AuditCommitmentView`, `AuditCheckInView`, `AuditDetailView`, `AuditHistoryView`, `AuditRetakeView` | The product's signature differentiator; sits at enum position `algorithmAudit` (after method choice, before sign-in) | **KEEP** — has its own copy (`CopyBank.AlgorithmAudit`). The single biggest omission from the spec. |
| A3 | **Intent — "What are you reclaiming?"** | `Screen5_Intent` | Multi-select declared intents → `declaredIntents` | **KEEP** (founder-confirmed). |
| A4 | **KYC / SSN collection** | `Screen9A_KYCCollection` | Verified Dwolla customer (savings/Future path) | **KEEP** (compliance). v2-voice copy to be drafted → CMO/legal. |
| A5 | **Link accounts + ACH authorization** | `Screen9B_LinkAccounts` | Plaid link + Nacha/Dwolla debit authorization | **KEEP** (compliance). Placement (here vs. spec's early "Connect account" at 05.5) via flowchart. |
| A6 | **Fitness config** | `Screen11_FitnessConfig` | Steps/calories benchmark | **KEEP** (decision: standalone, or fold into Connect Health). |
| A7 | **Notifications priming** | `Screen12_NotificationsPriming` | Notification permission | **KEEP**. |
| A8 | **Paywall** | `Screen13_Paywall` | Trial/subscription | **KEEP** — separate surface, gets its own copy doc. NOTE: current CTAs ("begin the practice", "Accept my invitation") conflict with v2's CTA rules (no first-person, "Continue/Begin" only) — flag for the paywall copy pass. |
| A9 | **Starting Schedule** | `Schedules/StartingScheduleFlowView` | End-of-onboarding draft schedule | **KEEP** — reveal copy already LOCKED; intake copy placeholder pending CMO (task #75). |

### A-extra — needs identification (possible orphan)
- **Values Quiz** — `Quiz/ValuesQuizContainerView`, `QuizScreen1_WhatMatters`, `QuizScreen2_StressSources`, `QuizScreen3_Pace`, `QuizScreen4_Results` (`QuizViewModel`). Present in the codebase but **not in the `OnboardingScreen` enum** and not in the spec. Confirm: is it in the live flow, invoked from somewhere (audit?), or legacy? Don't want it silently stranded.

---

## B. Covered by the spec but queued (NOT missed)

Spec 12–16 + Home are addressed by the handoff; they're a **separate copy batch** (method-aware, multiple files), held until you choose to run it:
ActiveSession (12) · Exit Warning (13) · Exit Confirm (14) · Home/Dashboard · History (15) · Receipt (16).

---

## C. Swap-level flags (from the 7 applied screens)

| # | Screen | Flag | Needs |
|---|--------|------|-------|
| C1 | 02 Problem | Stat changed 96 → **205 times/day** (locked copy). | Confirm citation/source before launch. |
| C2 | 07 Permission | Kept the **3-strike legal disclosure** ("Why this matters" sheet) despite spec's "no defensive language" note. | Confirm retain. |
| C3 | 10 Connect Health | Kept the **"What Tithe reads" privacy sheet** despite spec's minimalism. | Confirm retain. |
| C4 | 08 Select Apps | iOS `FamilyActivityPicker` is system-controlled → spec's "Search apps" placeholder + per-app "Goes quiet…" selected-state **can't be applied**. Two-state (pre/post-picker) is required by iOS. Post-picker confirm copy ("Set." / "X will go quiet.") is **my draft, not in the handoff**. | CMO sign-off on the drafted post-picker copy. |
| C5 | 09 Your Tithe | App uses a **slider**, so spec's "Amount per session break" input label + "$0" placeholder are N/A. | Confirm slider is fine (vs. numeric entry). |
| C6 | 11 Ready | Dropped name personalization per spec. Method-aware summary uses fallbacks for `[account]`/`[cause]` until the destination is linked. | Confirm fallback wording acceptable. |
| C7 | CTA casing (Screen7/10/14 custom buttons) | Render **uppercase** via `.textCase(.uppercase)` → "CONTINUE"/"BEGIN"/"CONNECT HEALTH". Spec shows sentence case. | Design-layer decision (applies across buttons), not copy. |

---

## D. Spec-internal inconsistencies (confirm wording)

- **D1 — "leave early" in Screen 04 body.** Spec 04 body says "Choose where your attention goes **if you leave early**." This violates the spec's own retired-terms rule ("leave early" → "step away"). Confirm corrected wording before building 04.
- **D2 — "session" introduction.** Global rule: introduce "session" only after the mechanic is explained, never assumed. Spec 04 introduces it ("Set a session"). Confirm that placement is the intended first use.
- **D3 — path label "Philanthropy."** Spec renames "Causes"/"A Worthy Cause" → **Philanthropy**. Will be a **display-only** rename (see Part F) — `TitheMethod.cause` rawValue stays.

---

## E. App surfaces entirely outside this doc (future copy audits)

The handoff is onboarding + core loop only. These shipped surfaces have copy that v2 hasn't touched and will each need their own audit pass eventually:
Settings · Schedules (list + editor) · Habits (`HabitsView`, `AddHabitSheet`, `WorthyHabitPrompt`) · Presets · Community (has prior CMO-approved copy) · Ledger / Session History · Legal (ToS / Privacy / consent) · Calendar chooser.

Global voice ripple ("focus" → "attention", em-dash/exclamation/emoji purge, "leave early" → "step away", "move ring" → "fitness goals") reaches several of these. I can run an **unambiguous safety sweep** (em-dash / exclamation / emoji only) app-wide now on request; the semantic "focus"→"attention" rewrite waits for each surface's audit.

---

## F. Persistence / correctness guardrails (no decision — I enforce these)

- **Enum rawValues are frozen.** `TitheMethod` (`future`/`cause`/`wellbeing` = "Your Future"/"A Worthy Cause"/"Your Wellbeing") and `DestinationType` (`savings`/`investments`) are `String`-rawValue `Codable`, persisted via `OnboardingStore`, and **drive money routing**. All label renames happen at the display/computed layer only — never the rawValue.
- **New screens → manual pbxproj registration** (no synchronized groups in this `.xcodeproj`).

---

## Rolled-up open questions (for when we resume after the flowchart)
1. ~~ACH/account-connect placement~~ — **RESOLVED 2026-06-09 (UX best practice):** sign-in deferred to just before the money setup; link + ACH authorization stay at Screen9B (Future path). All compliance screens kept.
2. ~~Fitness config: standalone vs. fold~~ — **RESOLVED 2026-06-09 (UX best practice):** KEEP as its own screen (one primary action per screen; permission grant ≠ quantitative input).
3. **Values Quiz** (A-extra) — in the flow, or legacy?
4. Confirm flags C1–C7 + D1–D2.
5. When to run the **core-loop/home batch** (Part B) and the app-wide **em-dash/exclamation/emoji safety sweep** (Part E).
