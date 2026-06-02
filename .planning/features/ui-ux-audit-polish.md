# UI/UX Audit + Polish Pass

**Origin:** `/ios-design-review` benchmark (2026-06-02). Internal audit (3 explore passes) +
external benchmark against saved `~/Desktop/UI References` (Headspace, Tiimo, Pillowtalk,
How We Feel, plus Timer/Set/Home/Onboarding thematic folders).

**Headline finding:** Tithe's visual layer is strong and deliberately austere — the opposite of
Headspace/Tiimo. No redesign. Work = close two real WCAG AA failures, retire token drift, and add
four small on-brand textures the references surfaced.

**Confirmed non-adoptions (protect the brand):** no mascot/illustration, no emoji-as-taxonomy,
no confetti/affirmation, no warm saturated gradients, no streaks/points/mood-scoring, no progress
bar on philosophy onboarding screens, no Pillowtalk color-picker.

---

## Track 1 — Accessibility (WCAG AA failures — real, fixable)

- **UI-1 Reduce-motion helper.** Add `TitheAnimation.motion(_:reduceMotion:)` → returns `nil`
  when Reduce Motion is on, so `withAnimation` no-ops. Centralizes compliance; mirrors the
  pattern already in `TitheScreenWrapper`. Anti-regression: future animations use it by default.
- **UI-2 Wire bare animations.** ~46 `withAnimation(...)` calls bypass reduce-motion across
  Screen3_SignIn (104-112), DashboardView (293-304 entrance), LedgerView (214/222/524+ toasts),
  SettingsView (478 toggles), ActiveSessionView (quote rotation), + onboarding screens. Add
  `@Environment(\.accessibilityReduceMotion)` and route each through UI-1. (E1 was only half done.)
- **UI-3 Contrast fails (regression of B2).** `DashboardView:648` `secondaryText.opacity(0.5)`
  → ~2.7:1 dark. Paywall captions at 0.4/0.5. Replace opacity-on-text with a solid AA token.
- **UI-4 VoiceOver labels.** Icon-only buttons missing labels: PresetsManagementView:76/85
  (pencil/trash), OnboardingContainerView:54 (back), audit any others.
- **UI-5 Touch targets.** PresetsManagementView edit/delete buttons may be <44pt — frame to 44.

## Track 2 — Token discipline (maintainability)

- **UI-6 Opacity literals → tokens.** 81 raw `.opacity(x)`. Scale doesn't cover real values
  (0.2/0.5/0.7/0.8 have no token). Decision: extend `TitheOpacity` to cover real usage, migrate
  exact matches, leave genuinely decorative one-offs flagged. Do AFTER UI-3 (text fixes first).
- **UI-7 Radius drift → tokens.** 9 raw `cornerRadius()` (4/12/14/16/18/24). Add
  `TitheRadius.xxs=4`, `card=16`, `cardEmphasis=18`; standardize 14→16. Migrate the 9 sites.
- **Retire false finding:** the "50 `.font(.system)`" deferred item is a non-issue — all 50 are
  on `Image(systemName:)` (SF Symbols), which is correct. No action; close it.

## Track 3 — On-brand visual adds (benchmark-sourced, all four approved)

- **UI-8 Active Session timer ring.** Faint monochrome circular progress ring around the 72pt
  timer; optional subtle completion cue. Most-cited gap (Stoic, MyDyson, Tiimo 200.png).
  Austere execution. `ActiveSessionView.swift`.
- **UI-9 Dashboard bridge line.** One quiet factual line under the greeting tying intent→history
  ("1 session, 25 min this week" / "Next session 2:30"). Needs data-availability check + CMO copy.
  `DashboardView.swift`.
- **UI-10 Setup context line.** One-liner above app-block/duration ("Block these apps during your
  focus window"). Needs CMO copy. `SessionSetupView.swift`.
- **UI-11 Reflection check.** Verify the shipped Session Completion ritual (D1) reads as quiet
  reflection, not celebration; align to How We Feel's calm 3-question pattern. Review + tune.

## Held for separate handling
- **Notification opt-in** — onboarding asks for push permission nowhere. Real gap, but functional
  + needs CMO copy → its own CMO-paired task, not this visual pass.
- **Curved bottom-sheet motion polish** (Headspace) — diffuse, low ROI. Defer.

## Verification
- `xcodebuild` green after each track. Existing test suite (282) stays green.
- Final on-device pass: run `/ios-design-review` live (the benchmark compared reference images to
  Tithe *code*, not the running app — confirm the four visual adds on hardware + Reduce Motion on
  + largest Dynamic Type + dark mode).

## Copy decisions outstanding (route to tithe-cmo)
- UI-9 bridge line wording, UI-10 setup context line wording. — RESOLVED below.

---

## STATUS — COMPLETE (2026-06-02). Build + full test suite green (xcodebuild test exit 0).

- **UI-1/UI-2** ✅ `TitheAnimation.motion(_:reduceMotion:)` helper added; 36 `withAnimation` + 7
  `.animation` modifiers across 17 views wired; 4 `OnboardingState` model calls handled via
  `UIAccessibility.isReduceMotionEnabled`. E1 fully closed.
- **UI-3** ✅ Dashboard quote + Paywall caption no longer stack opacity on text (B2 regression fixed).
- **UI-4** ✅ 5 icon-only buttons labeled. **UI-5** ✅ PresetsManagement edit/delete at 44pt.
- **UI-6** ✅ Opacity scale extended (faint/half/strong/intense); 62 value-preserving literal→token
  swaps (zero visual change). 20 non-exact literals LEFT for a future micro-pass (listed below).
- **UI-7** ✅ 9 radius literals → tokens; added xxs/card/cardEmphasis. False `.font(.system)` finding retired.
- **UI-8** ✅ Active Session timer wrapped in a faint circular progress dial; horizontal bar removed.
- **UI-9** ✅ Built the CMO-sanctioned austere form: "N hours present." under the greeting, gated to
  >= 5 sessions AND >= 1 hour, suppressed when the unsettled-standing line shows. (CMO recommended
  skipping; Ireland chose to build this version.)
- **UI-10** ✅ Setup helper line: "these apps go quiet for the duration." (CMO copy).
- **UI-11** ✅ Verified — completion ritual already reads as quiet reflection, no change needed.

### Remaining micro-pass (UI-6 stragglers — 20 non-exact opacity literals, no token match)
DashboardView:523(0.08),649(0.04),657(0.04); LedgerView:602(0.08); SessionHistoryView:211(0.12);
DashboardAuditCard:158(0.08),169(0.04); AuditPlatformSelectionView:108(0.12); HabitsView:200(0.25);
DashboardHabitCard:210(0.55),216(0.04); AuditQuestionView:180(0.08); QuizScreen4_Results:115(0.25);
QuizScreen1:85(0.1); AggregateStatsView:160(0.1); UpsellModalView:295(0.75); PlanCardView:37(0.9);
TitheSelectionPill:86(0.25); TrialBannerCardView:80(0.85); EarlyExitDecisionView:111(0.12).
These need either added tokens or snapping (a visible change) — deferred as a deliberate decision.

### Still needs on-device verification (not doable from build/tests)
Run `/ios-design-review` live: confirm the timer ring at various Dynamic Type sizes + long durations,
the presence-line gating, Reduce Motion across the newly-wired animations, and dark-mode contrast.
