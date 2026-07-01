# Comprehensive Roadmap Checklist — Tithe

> Created 2026-07-01, the same day Bright Studios (Daniel) kicked off the full-app
> redesign. **This is now the current source of truth**, superseding the week-by-week
> plan in `LAUNCH-ROADMAP.md` and the phase tracker in `ROADMAP.md` (both still hold
> useful detail — this doc tells you which parts still apply and adds what they're
> missing). Source documents: the Bright Studios brief (`~/Downloads/Tithe _ Full App
> Design Brief (2).pdf` — Body Brief + Onboarding Flow, 30pp), `LAUNCH-ROADMAP.md`,
> `STATE.md`, `SHIP-READINESS-REVIEW.md`, `DEVICE_TEST_CHECKLIST.md`, and the task
> tracker (#1–92).

**Why this doc exists:** the founder asked what to do while Daniel spends the next
few weeks on screens, so the app is launch-ready the moment his work lands, and so
Worthy Habits + Community keep moving. Answer: three parallel tracks that don't
collide with Daniel's work, plus a small number of decisions only the founder can
make. Everything below is a checkbox — work it top to bottom or jump to a track.

---

## 0. Reality check: the timeline moved

`LAUNCH-ROADMAP.md` targeted a **soft arrival today (July 1)** on the *current*
design. That target is superseded — the founder brought in a professional design
studio for a substantial redesign (new 5-tab IA, rebuilt onboarding, new Clarity
tab, full editorial art direction), and Daniel's brief itself is dated **"July 1,
2026 kickoff."** Arrival now depends on his delivery cadence, not the old date.

- [ ] **Get Daniel's actual delivery schedule** (milestones/dates), so the proposed
      phasing in §7 can be replaced with a real one.
- [ ] Until then, treat arrival as **T + (design weeks) + (integration weeks) +
      (hardening weeks)** — see §7 for a placeholder estimate.

This is good news, not a slip: the three external gates (Dwolla, Apple FC, Google
OAuth) and the money-rail hardening were already the pacing risk, not the design.
Using the design runway to close those gates is the highest-leverage move available.

---

## 1. Decisions needed — small list, unblocks the most

Only the founder can make these. Everything in Track B can proceed in parallel
regardless, but a few downstream items are genuinely blocked until these land.

- [ ] **Light/dark mode — confirm final direction.** The brief specifies dark-default
      with a light/dark toggle (Appearance section, per-mode accent-color imagery).
      The current shipped design system's hard law is the opposite ("one fixed
      warm-light identity, no dark mode"). Founder noted "I made the dark mode edit"
      but the resulting direction wasn't stated back to engineering — confirm which
      way so Track B theming work and Daniel's chrome/background decisions align.
- [ ] **Worthy Habits — where does it live in the new 5-tab IA?** The brief's locked
      nav is Dashboard / Schedule / Clarity / Community / Profile. There is no Habits
      tab, and Habits isn't mentioned anywhere in the 30-page brief. Options: fold
      into Clarity (habits-as-goals), keep as a Dashboard card only (as today), add a
      6th tab, or park post-launch. See Track C for detail — needs a call before
      Daniel designs Dashboard/Clarity so it isn't silently dropped.
- [ ] **Google Calendar — two-way sync, or read-only passive per the brief?**
      Possible scope-cut, flagged for a decision, not decided here. The existing eng
      epic (#59/#60/#61) builds **two-way** sync (Tithe writes focus blocks back to
      Google) as a launch must-have, gated on Google OAuth **verification** — a slow,
      external, weeks-long process (Gate 3). But the brief's own Schedule spec says:
      *"Google Calendar shows as passive read-only context... V1 scope: manual
      schedule building only. Calendar events display as passive context. Suggestion
      algorithm deferred to V1.1."* That's a **read-only** V1, not two-way. If that's
      the real target, the OAuth verification burden may drop to a much lighter tier
      (or disappear from the critical path entirely) — potentially removing Gate 3
      as a launch blocker. Worth a deliberate re-confirm given how much schedule risk
      Gate 3 currently carries.
- [ ] **Progress indicator on onboarding Screens 1–5** — dot indicator vs. none. Brief
      flags this explicitly as an open item requiring founder decision.
- [ ] **Abstract Tithe symbol asset** — founder to provide at kickoff (brief: *"Ireland
      provides asset at kickoff"*). Blocks the Shield redesign (it's the shield's top
      element) and the lamb/shield transition polish.
- [ ] **Confirm the four Pinterest boards + brand moodboard are actually in Daniel's
      hands** — brief calls them the primary visual reference; if not yet shared,
      that's a same-day fix.
- [ ] **Streak mechanic — brief conflicts with a documented brand decision.**
      Found while building the accumulation engine (task #83). The brief specifies
      *"Streak: [N] days of worthy attention"* — a consecutive-day counter. The
      current codebase deliberately retired consecutive-day streak counting
      (`SessionStore.streak`'s doc comment, and `DashboardView`'s "Density row
      removed" note): Tithe's own Algorithm Audit critiques exactly this mechanic
      on other platforms, so running it here was judged philosophically incoherent.
      The engine ships with a `worthyAttentionLine(rollingWindowDays:)` that reuses
      the existing non-gameable 30-day rolling-window metric rather than
      reintroducing consecutive counting — but this needs an explicit founder call,
      not a silent default either way.

Not founder-blocking, but worth naming: **Plaid connection framing copy** ("Your
money stays yours. It just moves." + security note) has *direction locked but full
copy not yet written* per the brief's own Open Items — route to the copywriter/CMO
so it's ready before Track B wires the first-session Plaid flow.

---

## 2. Brief ⇄ current build reconciliation

What Daniel is about to design against what's actually shipped. Use this so nothing
gets designed twice or silently dropped.

| Area | Brief spec | Current build | Verdict |
|---|---|---|---|
| Navigation | 5 tabs: Dashboard / Schedule / Clarity / Community / Profile (locked order) | Different current structure; no unified Clarity/Profile | **Rebuild** — Track B, task tracked |
| Onboarding length | Exactly 10 screens, all 3 paths, no branching | ~20 screens (`OnboardingState.swift`) | **Rebuild** — biggest single reconciliation item, see below |
| Onboarding setup timing | Accounts/permissions/KYC **deferred to first session** | KYC/Plaid/sign-in happen **inside** onboarding | **Rebuild** — new gating logic needed |
| Algorithm Audit | Entry point to the new **Clarity** tab (not onboarding) | Lives inside onboarding (A1–A5 questionnaire) | **Move**, not rebuild — logic exists, relocate + add Goals/Patterns around it |
| Path labels | "Philanthropy" / "Fitness" | Enum: `.cause` ("A Worthy Cause") / `.wellbeing` ("Your Wellbeing") | **Display-copy only** — enum rawValues stay frozen; update visible strings via CopyBank |
| Dark mode | Dark-default + toggle | "No dark mode" hard law | **Decision needed** — see §1 |
| Community | Coming-soon card in V1 (visible, not hidden); full social layer is V2 | Phase 13 fully code-complete (aggregate stats, friends, invites, anti-spoof) | **Mostly done** — V1 needs only the coming-soon card; existing code becomes the V2 foundation |
| Worthy Habits | Not mentioned; no tab for it | Phase 15 fully code-complete (quiz, tracker, session integration) | **Decision needed** — see §1 |
| Money paths (Future/Cause/Wellbeing mechanics) | Matches: Plaid→Dwolla ACH, Every.org, HealthKit | Built and largely hardened | **Aligned** |
| Paywall pricing | $9.99/mo, $79.99/yr ("4 months free"), 14-day trial, day-12/13 upsell, day-15 hard wall | Built (Phase 9) with fallback pricing handling | **Aligned** — verify locked copy strings match exactly |
| Shield | Icon + rotating quote (6, session-scoped) + Stay/Unlock Options buttons + blur-dissolve transition | Built (Phase 5), quote rotation exists | **Mostly aligned** — swap in the brief's 6 locked quotes, verify session-scoped (not tap-scoped) rotation, add blur-dissolve transition polish |
| Unlock flow | 2 new screens per path: redirect confirmation (slide-to-confirm) → consequence activating (path-specific, no CTA, resolves on callback) | Early-exit/consequence flow exists but not in this exact 2-screen structure | **Rebuild** — new screens, existing service layer (Plaid/Dwolla/Every.org/HealthKit callbacks) is reusable |
| Dashboard | Active/idle states, cumulative-hours hero, path-aware secondary stat, streak, weekly chart, "why" subline, incomplete-setup card | Dashboard exists with real stats; several brief elements (projection copy, "why" input, incomplete-setup card) are net-new | **Partial rebuild + net-new features** — Track B |
| Schedule | Weekly strip + schedule cards + per-schedule redirect method/rate + passive Google Calendar context | Starting Schedule Phase 1 in progress (#50); per-schedule redirect is a brief differentiator worth designing intentionally | **In progress, aligns** |
| Profile | Single scrollable screen, 6 sections (Identity/Redirect/Apps/Appearance/Subscription/Account) | Current Settings likely organized differently | **Rebuild** — Track B |
| Photography + lamb mascot | Full editorial art direction (Miu Miu/Céline register), lamb mascot, four texture references | Placeholder imagery only | **Asset pipeline** — Daniel's domain + founder's approval loop, not an eng task |

---

## 3. Track A — Launch hardening (ships the current build; independent of Daniel)

Everything here is real work regardless of what Daniel delivers — a redesigned app
still needs correct money movement, passed compliance, and a clean App Store
submission. Task IDs refer to the tracker.

**External gates (the actual pacing risk):**
- [ ] **Gate 1 — Dwolla production approval.** Applied, approval pending, no ETA
      (external). On approval: production cutover (Plaid prod secret + Dwolla prod
      keys + redeploy + re-verify $1) → founder-run real-money smoke test → real
      money live. Do not rush this once approved.
- [x] **Gate 2 — Apple Family Controls distribution approval** — approved (#46).
      Re-verify it still covers the current build before the next TestFlight upload.
- [ ] **Gate 3 — Google OAuth verification** (#60) — re-scope per §1 before treating
      this as launch-blocking; currently gated on the privacy-policy Calendar clause
      + website going live.

**Money-rail correctness:**
- [x] SEC C1–C3, H1–H5 all resolved in code (#62–68) — Firestore rules, server-side
      amount cap, Plaid webhook signature verification, error mapping. **Not yet
      deployed to production** (correctly gated on Dwolla approval + founder
      authorization).
- [ ] Investments destination — verify end-to-end + graceful failure (#69, in progress)
- [ ] Copy compliance review — investment destination framing (#70, in progress)
- [ ] Legal L7 — publish privacy-policy clauses, counsel-gated (#58)
- [ ] GCal privacy clause + Limited Use disclosure (#61, in progress — depends on §1 re-scope)

**Device QA (can't be verified on simulator):**
- [ ] Run `DEVICE_TEST_CHECKLIST.md` Phase 8 (all 3 consequence paths, real hardware)
- [ ] Run `DEVICE_TEST_CHECKLIST.md` Phase 9 (Starting Schedule)
- [ ] Real-money production smoke test (founder-run, post-Dwolla-approval, ≤$1)
- [x] KYC consent checkbox dark-mode contrast — **verified fixed in code**
      (`TitheConsentRow.onDark`/`.onSuede`, palette-aware); #77 closed. Recommend one
      real-device pass to eyeball it, but no further code work needed.

**Copy + cleanup:**
- [ ] App Store listing copy (#49, in progress)
- [ ] Starting Schedule intake copy finalization (#75)
- [x] ~~Adopt Inter as interface font~~ — **superseded.** Neue Haas Display + Futura
      Cyrillic shipped instead (#51 closed, marked completed with this note).

**Not yet actionable (blocked on Daniel, don't start early):**
- [ ] App Store screenshots — need final screens
- [ ] Final submission — needs a stable build on the *shipped* design, not the
      interim UI 2.0 one currently on `ui-ux-audit-polish`

---

## 4. Track B — Redesign engineering foundation (build now, wire Daniel's screens on delivery)

The brief specifies real logic and data models underneath the visuals — none of it
needs a single pixel from Daniel to build. Doing this now means his Figma drops onto
working plumbing instead of triggering net-new engineering after the fact. Each item
below is tracked as its own task in the tracker (see task list).

**Copy:**
- [x] Port the brief's locked copy into `CopyBank.swift` (#82) — landed as
      `CopyBank.Redesign` (Navigation, Shield, UnlockFlow, Dashboard, Schedule,
      Clarity, Profile, Paywall, Onboarding), all tagged `// deferred` since no
      screen consumes it yet. Verified compiling.

**Data + analytics (the Hook Model's "variable reward" engine):**
- [x] Accumulation + projection-copy engine (#83) — `DashboardAccumulationEngine`
      (pure function over `[FocusSession]`/`[ConsequenceRecord]`, no store
      coupling): cumulative hours, path-aware secondary stat, the 8-threshold
      projection copy. 8 unit tests passing. Streak intentionally reuses the
      existing 30-day rolling-window metric, not a consecutive-day count — see
      the new decision flag in § 1.
- [x] "Why" input (#84) — `FocusSession.sessionIntent` (optional, backward-compatible)
      + `SessionIntentInput` (30-char clamp, dashboard-subline fallback). 9 tests.
      Caught and fixed a real bug along the way: a stored property with an
      inline default value is excluded from Swift's *synthesized* memberwise
      init entirely — needed an explicit init or the field could never be set.
- [x] Clarity/Goals data layer (#85) — `Goal`/`GoalStore` (App Group, mirrors
      ConsequenceStore) + `GoalAttributionEngine` (exact-match session→goal
      attribution, hours/count rollup). 13 tests. Note: the brief doesn't
      specify the matching mechanism ("why" maps to a goal) — implemented as
      exact case-insensitive name match rather than fuzzy text matching, since
      a fuzzy matcher risks silent, unpredictable mismatches. Revisit if
      Daniel's screen expects something else (e.g. an explicit goal picker).
- [x] Clarity/Patterns data layer (#86) — `PatternsEngine`: time-of-day
      (redirect-timing + strongest-timing) and day-of-week cards, 12 tests.
      Two things worth knowing: (1) checked this against Starting Schedule's
      locked CMO ruling against measurement-driven generation — concluded
      Patterns is reflection, not generation, so it's a different case, but
      flagging the reasoning as inferred, not confirmed. (2) The brief's 3rd
      card ("trigger apps") needs shield-attempt-per-app tracking that simply
      doesn't exist in this codebase yet — not approximated with a weaker
      proxy; tracked as new task #96.
- [x] Shield quote pool (#87) — **this one changes live shipping behavior**,
      unlike the rest of Track B. Verified the mechanism was already
      session-scoped (SessionService picks one quote at session start, the
      extension just reads it — no per-tap re-randomization existed to fix).
      Swapped the source pool to the brief's 6 locked quotes. Caught a real
      gap while testing: `SessionService` has TWO `startSession` overloads,
      each with its own separate shield-quote block — only fixed one on the
      first pass; the test suite caught it. Both now consistent.

**Structure:**
- [x] 5-tab IA restructure (#89) — new `Tithe/RedesignRootTabView.swift`,
      **staged, not wired as the live root**. Found the current live app is
      actually 2 tabs (Dashboard, Community), icon-only with no text labels —
      a small pre-existing gap this incidentally fixes. Embeds the real
      Dashboard/Schedule/Community where those already work; Clarity/Profile
      are honest placeholders. Deliberately NOT flipped live: Worthy Habits
      (#79) has no home in this 5-tab IA and isn't in the brief at all —
      shipping this as the real root now could silently drop a working
      feature before that's decided.
- [x] Community V1 "coming soon" card (#91) — built for real (not a
      placeholder like Clarity/Profile — this IS the locked V1 behavior).
      Existing CommunityView (Phase 13, code-complete) is untouched, becomes
      the V2 foundation as-is; swapping back to it later is the V2 cutover.
- [x] Profile consolidation (#90) — **documented the mapping, did not port
      the logic.** SettingsView is 950 lines including money-adjacent bank
      re-linking (optimistic update + revert-on-failure, Dwolla funding
      source creation, ACH revocation) — rewriting that in one autonomous
      pass would break this engagement's standing rule that money-adjacent
      screens get reskinned, never logic-rewritten, without founder review.
      The brief's 6-section Profile is also narrower than today's Settings —
      Schedules/Calendar move to the new Schedule tab, Habits/Audit move to
      Clarity. Found a real gap: Session/Notifications, Legal, and About
      have no home anywhere in the brief's spec — new task #97.
- [x] Fitness unlock screen ring prototype (#88) — found the actual HealthKit
      polling already exists and works (`FitnessConsequenceService`, 30s timer,
      not `HKObserverQuery` as first assumed — same brief goal of "must feel
      real-time," different existing mechanism, no need to rebuild it). Added:
      `FitnessRingProgress` (pure fraction engine, compound-goal aware, 10
      tests), promoted the service's previously-private secondary-goal
      progress to published state (a real gap — only the Shield extension
      could see compound progress before), and `FitnessRingPrototypeView`
      (explicitly labeled non-final, 3 Xcode previews). Also made DEBUG mock
      HealthKit data climb slightly per call so the prototype can actually
      demonstrate a filling ring in the simulator — existing tests unaffected
      (verified: nothing calls it more than once). Flagged: the brief
      describes one ring; this app's compound (2-metric) goal has no brief
      spec for how it should render — built two concentric rings as one
      option, not a locked decision.

**Onboarding rebuild (largest single item — sequence carefully):**
- [ ] Reconcile current 20-screen `OnboardingState` against the brief's locked
      10-screen structure: new screen enum/routing, deferred-setup gating (KYC/Plaid/
      HealthKit/cause-selection move from onboarding to gated first-session prompts),
      Screen 9 "what happens next" confirmation per path. The *state machine and
      gating logic* can be built headless now against locked copy; hold the actual
      screen swap until Daniel's onboarding screens are further along, since this is
      the area his redesign touches most directly.

---

## 5. Track C — Future pillars (Worthy Habits + Community)

**Community — mostly done, small V1 lift:**
- [ ] Ship the V1 "coming soon" card (locked copy: *"Coming soon." / "The community
      layer is on its way. Your history and habits are building toward it."*) —
      small, low-risk, and unblocks the 5-tab restructure immediately
- [x] Confirm existing Phase 13 code (aggregate stats, friends, invites, Firestore
      anti-spoof backend) — code-complete, becomes the **V2** foundation as-is, no
      rework needed until V2 ships
- [ ] Nothing else to build for V1 — resist the urge to polish V2 screens now

**Worthy Habits — decision-gated:**
- [ ] Get the founder's placement decision (§1) — fold into Clarity, keep as a
      Dashboard card, add a 6th tab, or park
- [ ] Once decided: either (a) write a short PRD reconciling it with the brief's
      Clarity/Goals language so it doesn't compete with the new Goals section, or
      (b) if parked, note it plainly in this doc so it isn't silently forgotten
- Current state for reference: Phase 15 is code-complete (quiz, tracker, session
  integration) — this is a placement/IA decision, not a build gap

---

## 6. Working with Daniel — cadence + what he already has

**Already delivered** (strategy folder + repo):
- Designer onboarding brief, app user-flow chart (SVG/PNG), design-token cheatsheet,
  labeled current-state screenshots (25), all four in PDF + editable `.docx`
- His own Bright Studios brief (this doc's main input) — now reconciled against the
  above in §2

**Suggested cadence while he works:**
- [ ] Weekly async check-in (Loom/Figma comments) rather than waiting for a big reveal
- [ ] **Milestone review gates**, matching the brief's own review discipline
      ("Ireland approves every image before it ships"): IA/wireframe review before he
      goes wide on visuals, first-screen visual-direction check-in, mid-point Figma
      review, final handoff walkthrough
- [ ] Resolve the §1 decisions with him directly where they affect his work (dark
      mode chrome, progress-indicator dots) rather than letting him guess
- [ ] Keep this reconciliation table (§2) as the standing reference for "does this
      exist, or is it net-new" so scope conversations have a shared source

---

## 7. Proposed phased timeline (placeholder — replace with Daniel's real dates)

Rough shape only, pending §0's ask for his actual schedule:

- **Weeks 1–3 (now):** Daniel on IA/wireframes → first visual direction. In parallel:
  Track A (external gates, compliance, device QA) + Track B (copy, data layer, nav
  skeleton) proceed independently. Resolve §1 decisions this week.
- **Weeks 3–5:** Daniel deep in screen design + photography. Track B continues;
  onboarding-rebuild state machine lands (screens held for his designs). Dwolla/OAuth
  gates hopefully clearing in this window.
- **Weeks 5–7:** Figma lands → integration sprint (wire real screens to the Track B
  plumbing already built). Full device QA pass.
- **Week 7+:** Hardening, App Store screenshots + listing, submission, review.

Every week Track A/B absorb is a week of design time that doesn't cost launch
schedule — that's the whole point of doing this now.

---

## 8. How to use this document

- Task tracker (`TaskList`) is the live status board; this doc is the narrative +
  reconciliation. When you close a task, it's fine for this doc to go stale on
  granular status — check the tracker for that, this doc for the big picture.
- `LAUNCH-ROADMAP.md` still holds useful external-gate and critical-path detail —
  read it for depth on Gates 1–3.
- `DEVICE_TEST_CHECKLIST.md` for the exact device-QA steps.
- The brief PDF (`~/Downloads/Tithe _ Full App Design Brief (2).pdf`) is the copy
  source of truth for Track B — don't retype strings into planning docs, reference
  the source.
