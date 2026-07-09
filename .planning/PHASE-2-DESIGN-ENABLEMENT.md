# Phase 2 enablement — the code-true screen & state inventory

*2026-07-08. For the UX designer entering Phase 2 (skeleton wireframes, every core screen,
right states, structural lock). Everything below is derived from the shipping code, not from
memory — screens and states listed here EXIST and must be in the structural lock; anything
discovered later re-opens the lock. Companion to `DESIGNER-FEEDBACK-UX-PASS-1.md`.*

---

## 0. One decision to make BEFORE phase 2 starts (founder + designer together)

**Onboarding target length.** The shipping flow is ~20 screens; an earlier design brief
locked a 10-screen flow; reconciling them is an open item (#81). Phase 2 is exactly the
moment to settle it — locking skeletons against the wrong flow length is the most expensive
possible mistake. Decide the target flow first, then wireframe it once.

## 1. Canonical flow map (from the code's own enum, in order)

Thesis → Problem → Tagline → How It Works → **Choose Your Path** (sets the method) →
Path Concrete → The Deal → **Algorithm Audit** (multi-step) → Family Controls priming →
App Selection → Sign In → then the flow BRANCHES by method:

- **Future (savings):** Amount → KYC Collection → Link Accounts → …
- **Philanthropy (charity):** Amount → …
- **Fitness:** HealthKit priming → Fitness Config → …

…all converge → Notifications → Paywall → Starting Schedule → Celebration.

**The branch is the structural heart of onboarding** — three different members see three
different flows. Phase 2 must wireframe all three branches, not one happy path.

**Screens to SKIP (dead/orphaned — do not wireframe):** Screen5_Intent (cut from flow),
the four Quiz screens (orphaned), the standalone Habits views (folded into Clarity by
ruling #79).

## 2. Main app surface census (all exist today)

Dashboard · Session Setup · Active Session · Exit Confirm (money moment; has a fitness
variant) · Session Complete · Receipt · Ledger · Session History · Schedules (list, editor,
starting-schedule flow) · Clarity/Audit suite (dashboard card, onboarding audit, platform
selection, question flow, commitments, detail, history, check-in, retake) · Community
(coming-soon today; light editorial V1 reopened) · Profile/Settings (single scroll) ·
Paywall + Upsell modal + Trial banner · Presets management · Founding-member acknowledgment.

**Platform surfaces that count as screens in phase 2:**
- **Shield** (system-rendered — the 5-slot anatomy from the Pass-1 memo)
- **Live Activity**: Lock-Screen banner + Dynamic Island compact / expanded / minimal
- **Home-Screen widget** ("hours reclaimed")
- **Watch app**: ready (start allowed / start gated) · held (countdown + stake) · "Kept." beat
- App Store screenshot set (phase 3, but reserve it in the plan)

## 3. THE STATE MATRIX — states the code has that wireframes usually miss

This is the section that makes phase 2 finish early instead of late.

**Session machine (7 phases):** idle → setup → active → earlyExitPending → earlyExitConfirm
→ earlyExit → completed. Plus: reconcile-after-relaunch (app killed mid-session resumes
correctly — no special screen, but the active state must render from cold start).

**Paywall:** products loading · loaded · load-FAILED (fallback prices render — design it) ·
purchase pending (button spinner) · purchase failed (alert) · already-subscribed on entry
(auto-advances — no screen, but Back-navigation must not bounce) · trial banner (visible /
dismissed, day-count varies) · trial-expired window · upsell modal (monthly → annual) ·
restore purchases.

**KYC (savings branch):** form idle · submitting · then Dwolla verification statuses that
each need a designed state: **verified · retry (resubmit corrections) · document (upload
requested) · suspended**. These are real, member-visible outcomes.

**Bank linking (savings branch):** choose destination (Savings vs Investments) → link
checking → link destination → complete; each link step has loading / verifying / error;
plus **re-link** (a previously linked bank goes stale — entered from Settings) and
**kill-switch-dark** (see §4).

**Consequence & settlement:** trigger → executing → per-method:
- *Savings:* confirming → confirmed (receipt) · or the transfer fails → **owed** in Ledger
  → re-settle (settling / settled / failed-again).
- *Charity:* hand-off to Every.org in Safari → member completes (settled) **or returns
  without donating → owed** → re-settle re-opens the hand-off. Both endings are real.
- *Fitness:* goal progress ring → met (unlock) · not met → **debt carries forward 3 days**
  (a persistent state the dashboard shows).
- Cross-cutting: the "fulfilled." toast, the unsettled-standing line on the dashboard.

**Permissions & enforcement:** Family Controls not-yet-asked / denied / and the **3-strike
revocation ladder** (member revokes Screen Time permission mid-commitment — strikes 1, 2, 3
each have consequences and copy) · calendar access denied (a recovery sheet with a
deep-link to Settings exists — design its skeleton) · notifications declined (app fully
works without) · HealthKit declined (fitness path must degrade honestly).

**Empty & first-run states:** no schedules yet · no sessions yet · Ledger empty · history
empty · goals empty · **Patterns locked until ~7 days of sessions** (a designed
"not yet" state, not a blank) · audit not yet taken (dashboard card variant).

**Offline / failure:** callables fail with mapped, member-readable error codes — every
async surface needs its failure skeleton (linking, settle, paywall, audit save).

## 4. The savings-dark launch state (launch-critical, invisible in any wireframe)

The app LAUNCHES with the savings rail dark behind a server kill-switch (vendor timing).
Structurally that means: the path picker shows **two** methods (Philanthropy, Fitness)
with Future absent · the dashboard carries the **"Connect your accounts to activate
Future sessions"** nudge (your Pass-1 wireframe — it's launch-relevant, keep it) · when the
rail turns on, Future appears and the nudge becomes the KYC/link entry point. Phase 2
should treat "savings-dark" as a first-class app state, not an edge case.

## 5. Copy contract (structural, not cosmetic)

All member-facing strings live in a locked copy bank (CMO-governed; witness register; no
em dashes; the frozen method display names Future / Philanthropy / Fitness). **Skeletons
should be built with the real strings** — we will supply the full export — because string
length drives structure at accessibility sizes. Placeholder copy in phase 2 = re-layout in
phase 3.

## 6. Accessibility is structural in this app (hard-won this week)

- Any screen whose content can exceed the viewport at accessibility text sizes gets a
  scroll container in the SKELETON (the app just shipped this pattern on sign-in, session
  setup, onboarding, paywall — regressing it is not an option).
- For key screens, deliver the skeleton at TWO sizes: default and AX (largest). Where a
  row can't survive AX horizontally (e.g. paywall plan cards), design the vertical variant.
- 44pt minimum targets are a skeleton-level spec. Selection is never color-only.
- Mark the announcement moments (settle toast, audit saved, watch "Kept.") — they carry
  designed VoiceOver announcements.
- Every transition gets a reduce-motion variant (including slide-to-confirm).

## 7. Component census → phase 3's "reusable systems" should map to these

The code already has a de facto component system; phase 3 lands fastest when the visual
system names map 1:1 onto it: CTA kinds (espresso / denim / red / cream / bone / glass) ·
pill buttons (solid / ghost / cream / quiet) · radio option cards · NoteBlock (key–value
rows) · StakeDial · AuditPill (list select) · plan cards · duration chips · info sheets ·
toasts · progress ring (fitness) · consent checkbox rows (light + dark palettes) · the
announce helper. Tokens exist and are law: color, typography (Neue Haas Display + Futura
Cyrillic accent), spacing, radii, motion curves — we'll hand over the tokens cheatsheet +
brand spec with this doc.

## 8. Process asks (how this finishes early)

1. **Name frames to the code's screen names** (Screen9B_LinkAccounts, ExitConfirmView…) —
   we'll supply the mapping; it makes eng review same-day instead of same-week.
2. **Deliver phase 2 as screen × state grids** (one row per screen, one column per state
   from §3) — the lock is only real when the grid is full.
3. **Review in four clusters** — onboarding → core loop → money surfaces → tabs — instead
   of one big drop; eng + counsel feedback lands while the next cluster is in progress.
4. **Money surfaces get an extra reviewer pass** (exit confirm, KYC, linking, ledger,
   paywall): counsel may add per-debit authorization copy mid-July — reserve the slot.
5. We supply within 48h: the CopyBank string export · a current-state screenshot kit of
   the shipping app · charity + KYC state diagrams.
