# Onboarding — Quiz / Audit Agent

You're joining the **Tithe** iOS app to fine-tune the **Algorithm Audit** (and, if confirmed
in scope, the separate **Values Quiz**). This doc is everything you need to be effective
without prior context. Read it fully before touching code.

---

## 1. Your mission & scope

**In scope** (fine-tuning the Algorithm Audit):
- **Interface / UX & flow** — layout, transitions, screen-to-screen flow, empty/loading/result states.
- **Question content & copy** — the audit questions, answer options, results/commitment copy.
- **Scoring / results logic** — how answers map to the commitments the audit generates.

**Out of scope (do NOT touch — other workstreams own these):**
- Payments / money rail: anything under `backend/`, `BankConnectionService`, Plaid/Dwolla,
  `SubscriptionService`, Screen13 paywall.
- The brand/visual identity migration and the typography system itself (`TitheDesignSystem.swift`)
  — you *use* the tokens, you don't redefine them.
- A separate brand-voice copy migration is in flight on the main working branch. Don't
  rewrite global app copy; stay within the audit/quiz surfaces.
- The **Values Quiz** unless the owner (Ireland) confirms it's in your scope — see §6.

**Definition of done:** changes scoped to the audit (and confirmed quiz) files; build green;
existing tests stay green; design-token + voice discipline preserved (see §4, §5).

---

## 2. How to work (branch isolation)

You work in the same repo but on **your own branch**, to avoid colliding with the
voice/branding/payments work on the main working branch (`ui-ux-audit-polish`).

```bash
cd /Users/irelandmcgill/Tithe
git checkout ui-ux-audit-polish        # the current working branch (has latest audit code + design system)
git pull                                # if a remote exists
git checkout -b audit-tuning            # your isolated branch
```

Keep your commits scoped to the audit/quiz files listed in §7. Do not `git add -A`
broadly. Coordinate the merge with Ireland; don't merge to main yourself.

---

## 3. What Tithe is (context)

Tithe is **presence infrastructure** — a paid iOS app ($9.99/mo, $79.99/yr) that makes
distraction expensive and attention the default. Three surfaces:
1. **Priced attention** — real financial/fitness consequences (Dwolla, HealthKit) when a
   focus commitment breaks. Family Controls redirects the apps the user flagged.
2. **Algorithm Audit** — *your surface.* A quiz that surfaces how the apps the user actually
   uses are engineered to keep them there; the output is a set of self-chosen commitments.
3. **Invite-only community** — ambient presence, no feed.

Emotional core: **sovereignty and clarity.** The user is the author; Tithe executes what
they already decided. It does not coach or nudge.

---

## 4. Codebase conventions (high-discipline — match them)

- **SwiftUI + SwiftData**, iOS native. Multi-version schema (`SchemaV1…V3`) with a
  migration plan (`Tithe/Models/`, `TitheMigrationPlan.swift`). The Audit models live in
  `SchemaV1`; habits/quiz in `SchemaV3`.
- **Design tokens are mandatory — zero raw values.** All type via `TitheTypography`, all
  color via `TitheColors`, all animation via `TitheAnimation`, radius via `TitheRadius`,
  opacity via `TitheOpacity` (all in `Tithe/Design/TitheDesignSystem.swift`). Never write
  `Font.custom(...)`, raw hex, or magic `cornerRadius(16)` in a view. The codebase is 100%
  token-compliant today; keep it that way.
- **Typography is two-tier:** Figtree for the display tier (display/headline/title/CTA),
  Inter for the text/data tier (body/labels/captions + all numbers). You get this for free
  by using the `TitheTypography` tokens — just don't hardcode fonts.
- **Copy lives in `Tithe/Utilities/CopyBank.swift`** (enum `AlgorithmAudit`) for the
  audit's chrome strings. The *question* text lives in `AuditQuestionBank.swift` and the
  *commitment* text in `CommitmentGeneratorService.swift` (editorial-heavy, separate review).
- **Accessibility is already wired and must stay:** `reduceMotion` is respected (auto-advance
  is disabled under it; skeleton shimmer falls back to fixed opacity), VoiceOver labels/hints
  throughout, Dynamic Type. Use `TitheAnimation.motion(_:reduceMotion:)` for any new animation.

---

## 5. Brand voice (you'll be editing copy — follow this)

Canonical source (on Ireland's machine, may be outside this repo):
`~/Desktop/Tithe/strategy/03_account_strategy.md` §3 and `04_execution_doc.md` §III.
The essentials, inlined so you have them:

- **Standard grammar and capitalization.** (An old all-lowercase rule was retired.)
- **Two registers, chosen by stakes:**
  - *Warm register* — most of the audit: intro, platform selection, results/commitments.
    Warm, peer-level, lightly playful, intimate. "Your own inner voice on a clear day."
    Authority without condescension.
  - *Clear register* — any money/consequence/error moment: spare, plain, serious, no wit.
    (Most of the audit is warm register; it doesn't move money.)
- **The audit questions specifically** are *observational and uncomfortably specific* — they
  hold up a mirror to the user's own behavior without judging. "Do you notice…", not "You
  shouldn't…". Factual, quietly authoritative, never preachy.
- Dry, sparing wit (one beat, never goofy) is fine in the warm register.
- Productivity/wellness words (focus, optimize, intentional, etc.) are allowed **with
  intention** — deliberate, not reflexive. Avoid startup hype and the word "launch."
- No emoji; no exclamation points; em dashes only in long-form essays, not app copy.

---

## 6. The two surfaces (don't conflate them)

### A. Algorithm Audit — YOUR PRIMARY SURFACE
A diagnostic quiz. Flow: **platform selection → questions → commitments → "Noted."**
- Entry points: onboarding (optional, skippable), Settings retake, dashboard card, and a
  30-day / behavior-triggered check-in.
- Output: per-platform **commitments** the user selects and can mark complete over time.
- Persistence: `SchemaV1` (`AlgorithmAudit`, `AuditResponse`, `AuditCommitment`,
  `PlatformAudit`); aggregate completion is mirrored to a Firebase function (no PII).

### B. Values Quiz — SEPARATE, confirm before touching
A habit-matching quiz (What matters → stress sources → pace → recommended habits),
launched only from Settings. Persists `SchemaV3` (`HabitQuizResponse`, `WorthyHabit`) via
`HabitRecommendationEngine`. **This is a different feature from the Audit.** Only work on it
if Ireland confirms it's in your scope.

---

## 7. File map

### Algorithm Audit
| File | Role |
|---|---|
| `Tithe/Screens/AuditOnboardingView.swift` | 3-step container (platform → questions → commitments); skip; interruption recovery |
| `Tithe/Screens/AuditPlatformSelectionView.swift` | Step 1: multi-select platforms (Instagram, TikTok, YouTube, X, Snapchat, Facebook, Reddit) |
| `Tithe/Screens/AuditQuestionView.swift` | Step 2: one 4-option question at a time; auto-advance (disabled under reduceMotion); back-navigation restores answers |
| `Tithe/Screens/AuditCommitmentView.swift` | Step 3: generated commitments, toggle to include/exclude; skeleton loading |
| `Tithe/Screens/AuditRetakeView.swift` | Retake wrapper (fullScreenCover) for post-onboarding |
| `Tithe/Screens/AuditDetailView.swift` | Completed-audit detail; per-platform Q&A + commitment completion toggles |
| `Tithe/Screens/AuditHistoryView.swift` | List of completed audits ("X of Y commitments kept") |
| `Tithe/Screens/AuditCheckInView.swift` | 30-day / behavior-trigger check-in modal |
| `Tithe/Screens/DashboardAuditCard.swift` | Dashboard card: no-audit / due / current states |
| `Tithe/Services/AuditService.swift` | Lifecycle, persistence, interruption recovery, behavior triggers, Firestore mirror |
| `Tithe/Services/AuditQuestionBank.swift` | **The 28 questions** (7 platforms × 4), context strings, response options |
| `Tithe/Services/CommitmentGeneratorService.swift` | **Scoring/results logic** — maps responses → commitments (per-platform map; "Never" skipped, "Often" → more, cap 3) |
| `Tithe/Utilities/CopyBank.swift` (enum `AlgorithmAudit`) | Audit chrome copy (intro, titles, response labels, check-in, history) |
| `Tithe/Models/SchemaV1.swift` | `AlgorithmAudit`, `AuditResponse`, `AuditCommitment`, `PlatformAudit` |

### Values Quiz (separate — see §6)
| File | Role |
|---|---|
| `Tithe/Screens/Quiz/ValuesQuizContainerView.swift` | Container (fullScreenCover from Settings) |
| `Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift` … `QuizScreen4_Results.swift` | The 4 steps |
| `Tithe/Screens/Quiz/QuizViewModel.swift` | State, validation, save |
| `Tithe/Services/HabitRecommendationEngine.swift` | Recommendation/persona logic |
| `Tithe/Models/SchemaV3.swift` | `WorthyHabit`, `HabitCompletion`, `HabitQuizResponse` |
| `Tithe/Tests/QuizViewModelTests.swift` | Existing quiz tests (Audit has none yet — an opportunity) |

---

## 8. Build, run, test

```bash
cd /Users/irelandmcgill/Tithe

# Build (scheme: Tithe)
xcodebuild build -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -quiet

# Test
xcodebuild test -project Tithe.xcodeproj -scheme Tithe -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -quiet
```
- Exit code 0 = pass. `-quiet` hides the per-test summary; exit 0 means build succeeded and
  no test failures.
- The audit flow is gated behind onboarding/sign-in in a fresh sim. To iterate on the UI
  quickly, prefer SwiftUI `#Preview`s on the individual audit views, and add unit tests for
  `AuditService` / `CommitmentGeneratorService` (none exist yet) to validate scoring logic
  without driving the full app.

---

## 9. Guardrails recap
- Stay on your branch; scope commits to §7 files.
- Use design tokens — never raw fonts/colors/radii/opacity.
- Keep accessibility (reduceMotion, VoiceOver, Dynamic Type) intact.
- Match the v2 voice (§5): warm register for the audit; questions stay observational, never judgmental.
- Don't touch payments, the design-system definitions, or global copy.
- Build + tests green before handing back. Coordinate merges with Ireland.
