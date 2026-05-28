# Tithe UI/UX Audit: The Margot Standard

*Full-app brand alignment audit, May 27 2026*
*Filter: "Does this feel like something Margot chose, or something done to her?"*

---

## Executive Summary

**48 screens and components audited. 0 structural failures. 1 systemic copy problem.**

The app's architecture, interaction design, and visual system are genuinely excellent. The progressive disclosure, the slide-to-confirm friction, the single-word CTAs, the immersive session screen, the restrained animations — these are all Margot-grade decisions. No screen needs to be redesigned.

The problem is almost entirely in **one file**: `CopyBank.swift`. This 244-line file powers rotating quotes across the app's most important surfaces — the active session screen (which users stare at for 25+ minutes), the session complete screen, the fitness progress messages, and the dashboard. The voice direction comment says "Higher Self — composed, unhurried, direct." The actual copy reads like a life coach's Instagram.

**Fix CopyBank, fix the app.**

---

## Severity Summary

| Severity | Count | Definition |
|----------|-------|------------|
| CRITICAL | 8 | Would make Margot delete the app |
| HIGH | 18 | Feels off-brand, erodes trust |
| MEDIUM | 22 | Minor tonal issue |
| LOW | 12 | Nitpick |

---

## The Three Problems

### Problem 1: CopyBank is a Life Coach (CRITICAL)

`CopyBank.swift` contains approximately **40 user-facing strings**. Of those, roughly **25 are motivational, self-help, or patronizing** — the exact register Tithe's positioning rejects.

**Worst offenders (CRITICAL — remove or rewrite):**

| String | Location | What's Wrong |
|--------|----------|-------------|
| "This is the version of you that follows through." | blockScreenGreetings | Self-help "versions of you" framing |
| "Right now, you're becoming who you want to be." | blockScreenGreetings | Motivational poster |
| "Discipline is just love in action." | blockScreenGreetings | Self-help aphorism |
| "Every minute here is a vote for your best self." | blockScreenGreetings | Atomic Habits paraphrase |
| "The finish line is in sight. You've got this." | fitnessEncouragement | Generic motivational — every wellness app says this |
| "One last push. Your future self is proud." | fitnessEncouragement | Presumptuous + motivational |
| "You did it. That discipline is yours to keep." | sessionComplete | "You did it" is what you say to a child |
| "Session complete. Your future self just got stronger." | sessionComplete | Self-help Instagram |

**The pattern:** CopyBank uses second-person motivational address ("you're becoming," "you've got this," "you're proof of that") where it should use observational, factual, or quietly authoritative copy. The voice should be the app noticing, not the app coaching.

**What Margot-grade copy sounds like:**
- "Your attention is the most valuable thing you own." (already in CopyBank — one of the few that works)
- "What you protect today compounds tomorrow." (already in CopyBank — works)
- "Noted." / "Logged." / "On the record." / "That time is yours."

### Problem 2: The Word "Streak" (HIGH)

"Streak" appears in **5 user-facing contexts**:
1. Dashboard: "X-day streak. Keep it going."
2. SessionHistoryView: "STREAK" summary label
3. AggregateStatsView / CopyBank: "Active Streaks" community stat
4. Notification priming: "Streak milestones when you hit them."
5. SettingsView: "Streaks" notification toggle
6. CopyBank.streakMilestones dictionary (6 motivational milestone strings)

"Streak" is the signature mechanic of Duolingo and Snapchat. It is the single most gamified word in consumer apps. Every instance tells Margot this app was built for someone else.

**Fix:** Replace all user-facing instances with "consecutive days" or "active days." The underlying data model can keep `streak` as a variable name — the fix is purely in the copy layer.

### Problem 3: Scattered Tonal Breaks (MEDIUM-HIGH)

Beyond CopyBank, approximately **15 strings across individual screens** break the register:

**HIGH severity:**

| Screen | String | Issue | Suggested Fix |
|--------|--------|-------|---------------|
| SignInView | "Let's make it official." | Buddy-buddy fintech tone | "Sign in to continue." or just logo + button |
| QuizScreen2 | "Where does the weight land?" | Therapy intake framing | "Where does your attention go?" |
| UpsellModalView | "you've reclaimed X hours" | Implies user is a victim | "you've spent X hours with Tithe" |
| UpsellModalView | "If you stay" (projection header) | Retention anxiety, guilt-trip | "Over time" or "What this becomes" |
| Screen 9B | "You're all set." | Most generic string in the app | "Linked." (matching "Named." pattern) |
| SessionCompleteView | "You still showed up. That matters." | Patronizing reassurance | Remove prefix, keep consequence fact |
| SessionCompleteView | "You still showed up." (x3 variants) | Repeated motivational cushioning | Let the consequence statement stand alone |
| SessionCompleteView | "The work still counts." | Reassuring — Margot doesn't need this | "Your fitness goal is logged." |
| ConsequenceConfirmation | "Stay accountable." | Life coach instruction | "Recorded." or "Logged to your ledger." |
| HabitsView | "Pick up where you left off." | Netflix/Kindle language | "Nothing yet today." or just show the count |
| EarlyExitDecisionView | "You've used X of 3 chances." | "Chances" is game vocabulary | "X of 3 exits this session." |
| FitnessExitDecision | "Your body was meant to finish what your mind started." | Wellness poetry | "Two options forward." |
| Screen 9 (Amount) | "Make it count." | Imperative motivational headline | "Your tithe." or "The right amount." |
| Screen 12 (Notifications) | "Streak milestones when you hit them." | Gamification in priming | Remove or rename concept |
| HabitCategory | "Financial Wellness" | Corporate HR wellness language | "Finances" or "Money" |

---

## What Works (Do Not Touch)

These screens and patterns are already Margot-grade:

- **Screen 4 (Tagline):** "For those who know what their attention is worth." — strongest line in the app
- **PaywallView:** "Not everyone stays. You should." — second strongest line
- **PaywallView:** "Accept my invitation." CTA — perfect register
- **ActiveSessionView (structure):** Deepest dark, nothing competing, 2px progress bar, text-only exit button. This is what Margot's apartment feels like.
- **Screen 8 (App Selection):** "Name what's been taking more than it gives." + "Named." confirmation
- **Screen 7 (Family Controls):** "Tithe needs your permission to hold the door." — architectural metaphor done right
- **Screen 14 (Celebration):** "Your attention has a home now, [Name]." — warm without celebrating
- **LedgerView:** Pure data, no commentary, no judgment. Infrastructure.
- **TrialBannerCardView:** "Your trial ends in X days." + quiet "View plans" link. No urgency.
- **Community empty state:** "This is a members' table." / "Invite someone worth sitting with."
- **WorthyHabitPrompt:** "Do something worthy." with period, not exclamation. Invitation, not instruction.
- **All greeting patterns:** "Good morning." with period. No exclamation point anywhere in the app.

---

## Fix Plan: Priority Order

### Tier 1: CopyBank Rewrite (fixes ~60% of all findings)

Rewrite `CopyBank.swift` entirely. This single file change fixes the active session screen, session complete screen, fitness progress, dashboard quotes, redirect messages, streak milestones, and community stat labels.

**Voice rule for new copy:** Observational, not motivational. The app notices. The app does not coach. Every string should pass the test: "Would a considered person find this patronizing?"

### Tier 2: Screen-Level String Fixes (fixes ~30% of findings)

Approximately 15 individual string replacements across 10 files. No structural changes, no layout changes — pure copy edits.

### Tier 3: Structural Refinements (fixes ~10% of findings)

- UpsellModal frequency: once per trial window, not once per launch for 4 days
- Pre-selected annual plan: start with no selection
- Session complete haptic: `.light` impact instead of `.success` celebration
- EarlyExitDecisionView chevron: `.regular` weight instead of `.bold`

---

## Metrics

- **Total screens audited:** 48
- **Screens that PASS clean:** 24 (50%)
- **Screens with WARN (fixable):** 24 (50%)
- **Screens that FAIL (need redesign):** 0
- **Estimated strings to rewrite:** ~40
- **Files to touch:** ~12
- **Core file (CopyBank.swift):** 1
