# Worthy Habits — Feature Handoff

**Date:** 2026-08-31 (corrected same day — see §7/§7a) · **Status:** SHIPPED, founder-protected;
**design now complete** — the Worthy Habits design handoff (22 screens, copy locked) landed
2026-08-31 at `scratchpad/design-drop-2026-08-31/design_handoff_tithe_app/WORTHY_HABITS.md`,
which is the DESIGN AUTHORITY for this feature. This document remains the product/ethos
rationale; where the two disagree on visuals or copy, WORTHY_HABITS.md wins.
**Authority:** founder ruling 2026-08-31 (quotable: "strike task 4 entirely, i do want the
habits feature included") — overriding the Aug 30 design audit's "Habits removed entirely"
line, which is now FLAGGED-NOT-ADOPTED in the spec-delta register.
**Audience:** designers iterating the prototype's Clarity node, engineers touching the
Clarity tab, the CMO for messaging, and any future session tempted to delete this again.

Every claim about current behavior below is verified-in-code with file:line, per the
sourcing rule.

---

## 1. What it is

**Worthy Habits** is the Clarity tab's practice layer: a small set of member-chosen,
member-attested daily actions — the concrete places reclaimed attention goes.

The shipped machinery:

- **A curated library of 22 habits across 7 categories** — Health & Movement, Social &
  Connection, Learning & Growth, Life Admin, Creative Expression, Finances, Spiritual &
  Reflective (`Tithe/Models/HabitCategory.swift:55-91`). Written in brand voice: "Take a
  10-minute walk", "Text a friend you haven't talked to", "Sit in silence for 5 minutes —
  No phone, no music, just be", "Write something. Anything." Direct, small, no pressure.
- **A three-question Values Quiz** — what matters to you (categories), what weighs on you
  (stress sources: work/relationships/health/money/time/sleep/purpose,
  `HabitCategory.swift:101-123`), and your pace (Gentle "A few small things." /
  Moderate "A steady rhythm." / Ambitious "A full practice." → 4/5/6 habits,
  `HabitCategory.swift:127-157`). Screens: `Tithe/Screens/Quiz/` (4 screens + container).
- **A pure recommendation engine** (`Tithe/Services/HabitRecommendationEngine.swift:16-57`):
  filters the library to the member's chosen categories, guarantees one habit per chosen
  category, fills remaining slots by stress-relevance (e.g. money-stress boosts Finances,
  purpose-stress boosts Creative/Spiritual/Learning, `:60-88`), trims to pace count. It
  also derives a quiet **NVA persona signal** (Anchor / Optimizer / Selective / Feed
  Native, `:103-140`) — currently stored, not yet used anywhere member-facing.
- **The Clarity surface**: `DashboardHabitCard` ("Worthy Habits",
  `Tithe/Screens/Habits/DashboardHabitCard.swift:49`) mounted on the Clarity home
  (`Tithe/Screens/AuditHistoryView.swift:194`), showing today's habits with tap-to-mark
  completion, linking into the full `HabitsView` ("Your habits live here." / "Small,
  repeatable actions that compound.", `HabitsView.swift:64-68`) with an "N of M" daily
  count (`:98-102`), per-habit "N days active" (`:281`), and `AddHabitSheet` for adding
  from the library. Settings carries "Manage habits" + "Retake values quiz"
  (`SettingsView.swift:958-977`).
- **Persistence**: SwiftData — `WorthyHabit`, `HabitCompletion`, `HabitQuizResponse`
  (`Tithe/Models/SchemaV3.swift:20,104,122`, carried in the live SchemaV4). A completion
  is one tap, one dated record (`HabitsView.swift:243`).

## 2. Why it exists — the ethos tie

Tithe's thesis is a redirect, not a wall. The manifesto, the fork ("What do you value?"),
and every consequence path say the same thing: attention that was being taken from you
should go somewhere **worthy** instead. The session loop is the *removal* half — it takes
the feeds away for a time you chose, at a price you set. Worthy Habits is the *arrival*
half: the named, member-chosen answer to "reclaimed toward what?"

Without it, Tithe reclaims time into a vacuum. The member ends a session, the shield
drops, and the app has nothing to say about what the recovered hour is *for* — which
quietly concedes that the feeds were the default all along. The habits list is where the
fork's promise ("Your attention protects your health goals") becomes a Tuesday-sized
action. It is the difference between an app that blocks and a practice that redirects.

**On the honest-numbers tension** (the reason the Aug 30 audit proposed removal): the
designer is right that Tithe cannot verify "Read for 10 minutes." The resolution is not
removal but **register**: habits are *attested, never verified* — the same distinction
the witness model already runs ("on your word" vs "reached savings"). Habit completions
are the member's own word, presented as such, never aggregated into any number Tithe
presents as fact, never celebrated, never streaked (streaks are banned vocabulary and
banned mechanics). Tithe's honesty law says *never claim to have seen what you didn't
see* — it does not forbid holding a member's own commitments alongside them. The
commitment pledge itself ("I will move the money myself…") is the same species of
attested promise.

## 3. Brand messaging tie

- **"Worthy" is load-bearing.** The card title "Worthy Habits" echoes the celebration
  line ("Your attention should always go somewhere worthy," `Screen14_Celebration.swift:86`)
  and the brand's core noun. This is the only surface where "worthy" becomes a list the
  member authored.
- **Ownership language throughout** — "Your habits live here." Habits are chosen from a
  library, never assigned; the quiz asks what *you* value, what weighs on *you*, *your*
  pace. No coaching voice, no "you got this."
- **Quiet accounting, not gamification**: "3 of 5", "12 days active" — counts stated
  plainly, in the same register as "Reclaimed, all time." No streak flames, no badges,
  no celebration animation (house animation rules already forbid them).
- **The NVA personas** (Anchor/Optimizer/Selective/Feed Native) are derived here and
  nowhere else — this quiz is currently the brand's only in-app instrument for knowing
  which member archetype it is speaking to.

## 4. What should be included (current contract)

Keep, as shipped: the 7-category library and quiz → recommendation flow; tap-to-attest
daily completion; "N of M today" and "days active" counts; add/remove from the curated
library; Settings management + quiz retake. Constraints that must hold on any iteration:
attested-only framing (no verification claims), no streak mechanics or urgency, no
notifications that nag (a habit is an invitation, not an obligation — obligations are
the money's job), banned vocabulary enforced, counts never fold into verified numbers.

## 5. How members engage (the intended loop)

1. **Discover** — Clarity tab's Worthy Habits card (or Settings → Retake values quiz).
2. **Choose** — the three-question quiz; the engine proposes 4–6 habits; the member
   keeps, swaps, or adds from the library. The member always ends holding a list they
   picked.
3. **Practice** — one tap on the card marks today's completion; the full view shows the
   day's count and each habit's tenure. No reminder pressure; the card is simply there
   when the member opens Clarity.
4. **Revisit** — retake the quiz "whenever your patterns shift" (the audit-noted screen's
   own phrasing); habits age visibly ("N days active") rather than resetting.

The natural session-loop adjacency (not yet wired, see §6): the moment a session ends —
"{duration} reclaimed." — is precisely when a member has fresh time and the app knows it.

## 6. Future capabilities (grounded, in rough priority)

1. **Post-session handoff** — after sessionComplete's "Done", surface one of today's
   unattested habits as a quiet suggestion ("You have the hour. *Read for 10 minutes* is
   on your list."). The reclaimed-time → worthy-action bridge made literal. All plumbing
   exists (session completion seam + habit store).
2. **Design treatment in the prototype** — RESOLVED 2026-08-31: the Worthy Habits
   handoff delivers the full treatment (22 screens: flow, state matrix, and the new
   habits-in-the-terms binding). The design debt this section named is closed.
3. **Persona signal activation** — `derivePersonaSignal` already computes archetype +
   confidence and stores it; candidate uses: imagery-slot selection, copy-register
   tuning, CMO segmentation. Needs a privacy-posture check before anything leaves the
   device (currently local-only).
4. **Fitness-path integration** — a fitness member's earn-back window and their
   Health & Movement habits are the same gesture; the carried-goal surfaces could
   acknowledge habit attestations (attested-only, never counted as goal progress —
   HealthKit remains the verified rail).
5. **Habit-aware starting schedule** — the schedule draft generator
   (`StartingScheduleBuilder`) could name blocks after chosen habits ("Read", "Walk")
   instead of anonymous windows — which would also give the prototype's named-block
   mock ("Deep work") an honest, member-authored source.
6. **Library growth** — the curated library is deliberately small (22) and stays
   brand-written. *(Correction 2026-08-31: the "no user-generated free-text habits"
   constraint that stood here is SUPERSEDED by founder request — custom habits ship
   per WORTHY_HABITS.md §5.08/§6 with guardrails in place of the ban: author-only
   visibility, never aggregated/Community/exported, 60-char cap, register stated
   on-screen. Custom text bypasses the vocabulary sweep and must never render to
   anyone but its author — hard engineering constraint.)*

## 7. New scope added by the 2026-08-31 design handoff

Two founder-requested mechanics beyond this document's original §4 contract, both
design-complete in WORTHY_HABITS.md:
- **Custom habits** (§5.08): member-written, category-tagged, author-only visibility.
- **Habits in the terms** (§6): optional, off by default — past the scheduled end the
  shield holds until every habit is marked; the Tithe amount/path/apps unchanged;
  "End now instead" always available through the ordinary early-exit chain; no penalty,
  no judgment copy. NOTE: this touches the session engine and shield lifecycle — house
  rule requires full reconnaissance + spec before implementation, and the handoff's own
  open question #1 (the shield-hold ceiling iOS will actually permit) needs an
  engineering answer before the hold screen's limit copy can be written.

## 7a. Governance notes

- The Aug 30 audit line proposing removal is recorded FLAGGED-NOT-ADOPTED (spec-delta
  register, entry dated 2026-08-31, with the founder's quotable override).
- The struck removal plan (full deletion enumeration incl. the SchemaV5 migration it
  would need) is preserved at commit `57abe16` should the decision ever be revisited.
- Any future session proposing Habits removal must cite THIS document and obtain a
  fresh founder ruling — the override is standing product direction, not a deferral.
