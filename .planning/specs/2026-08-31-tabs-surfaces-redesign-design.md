# Tabs & Surfaces Redesign — design spec

**Slice:** TABS-SURFACES (32 nodes of the 99-node embargo matrix — Home's 11 states,
the session-loop remainder, the Obligation group, Schedule, Clarity, Community, and
Settings). Runs PARALLEL with the HABITS slice in separate worktrees under the hard
file border (see §9). Design authority: the served `Tithe Prototype.dc.html` FLOW
registry + the 12 Flow sheets in `scratchpad/design-drop-2026-08-31/design_handoff_tithe_app/`.
Recon: `.planning/TABS-SURFACES-RECON-2026-08-31.md`. Operating model:
`.planning/SLICE-OPERATING-MODEL-2026-08-31.md` (Screen Interrogation seat per screen;
standing bug-hunting reviewer with fix-in-slice mandate; missing-screens protocol).

## 1. What this is

Every node in this slice becomes a full visual build in the TitheDark system.
The gate invariant is VISUAL-SYSTEM FIDELITY, not literal CSS transcription
(founder correction, 2026-08-31): tokens, hierarchy, spacing, and component
grammar match the served prototype (about:blank + cache-buster between
navigations), verified by screenshots at representative devices — but Dynamic
Type, safe areas, device sizes, and native interaction behavior outrank any
literal CSS value they conflict with. Copy, fine print, and
photo assets are swap-clean layers per the founder's embargo directive; the
foundation is what gates. Wiring gaps found by the interrogation seats are fixed
in-slice when they are this slice's plumbing, or flagged with a WIRING-FLAG entry
when they belong to another lane.

## 2. Rulings (binding — register §J, founder 2026-08-31)

- **J.1 fitnessExit:** the comp's 2-card deck ships — "Carry it forward" (two days
  to deliver the movement) / "Keep reclaiming" (return to session). "Give instead"
  (charity) relocates to obDebtSettle. The charity re-route touches consequence
  routing — money-path adjacent — so the plan carries it as a PROPOSAL task whose
  exact routing diff is shown to the founder at plan review before any implementer
  dispatch. Until approved, the deck ships with charity still reachable via the
  shipped route behind the deck (no dead ends).
  **Scope boundary (founder-confirmed 2026-08-31): this ruling touches only the
  FITNESS path's mid-session exit decision. Philanthropy remains a first-class
  consequence path chosen at setup — the fork derives from `TitheMethod.allCases`
  with philanthropy always selectable (Screen6_Redirect.swift:410-412,
  verified-in-code) and J.1 never touches the fork or the philanthropy member's
  consequence flow.**
- **J.2 Community:** the comp's peer-shared-moments feed comes into v1 — the founder
  overrides the round-3 CMO curated ruling. §6 defines the honest v1 minimum.
- **J.3 schedPerm:** full-screen permission takeover; the persistent-banner ruling is
  retired. Ships with the week-view rebuild.
- **J.4 setData:** derivative screen built in-house now. The export row is an honest
  support-mail request in v1 — copy says exactly what happens: a request, fulfilled by
  a person, within the stated timeframe (the word "window" is banned vocabulary; never
  introduce it). **The row is NOT titled "Export everything"** — because v1 fulfillment
  passes through a human, custom habit text is EXCLUDED (its author-only guarantee in
  the Habits spec §3 forbids any non-author eyes, support included). The screen
  enumerates exactly what is included and what is excluded; no data promise overstates
  the behavior. The post-submission automated JSON export is author-direct and MAY
  include custom habit text (author-only is satisfied); that distinction is stated in
  the spec, not on the v1 screen.

## 3. Home (11 states)

`HomeStateResolver` stays the single source of state truth; the rebuild replaces
`HomeView`/`HomeComponents` chrome with the comp's per-state compositions. Per-state
photo mechanic is already live; state→image mapping gets a spot-check against comp
defaults only.

- S-tier (copy/chrome parity): homeIdle (CTA stays "Take Your Tithe" per R5),
  homeEmpty, homeReclaimed, obPending, obVerified, homeUnreadable.
- M-tier: homeActive (chrome only — the habits chip SHELL is Home's; its contents are
  HABITS-owned), obOutstanding, homeFailure (adopt the comp's exact failure copy pair),
  homeSoon (verify nextName/soonTime live wiring — interrogation seat item).
- L-tier: **obDayTen** — `HomeStandingCard` gains an `.alert` case; the Day-10
  escalation card renders and routes to obDebtSettle (§5). This closes the recon's
  Critical WIRING-FLAG.

## 4. Session-loop remainder

- **fitnessExit** (J.1): two-card deck in the exit-chain cover grammar; the reserved
  "Keep reclaiming" copy leaves its comment and ships. Escape hatch remains "Continue
  session" semantics — ordinary exit chain untouched.
- **conseqConfirm:** full rebuild — photo statement screen (bedroom-tithe imagery slot,
  founder-provided asset) routing to obPending. Interrogation item: a targeted test that
  the resolver lands `.transferPending` after dismissal (the derived state should
  self-correct; pin it).

## 5. Obligation group

- **obLapsed:** full-screen escalation per comp (copy already byte-identical in CopyBank).
- **obDebtSettle (NOT-BUILT → build):** the Day-10 destination — "Carry it forward" /
  "Give instead" deck. New screen + the engine path that surfaces it (Day-10 detection →
  HomeStandingCard.alert → route). Engine work is real: the plan gives it its own tasks
  with the escalation-day threshold pinned by test. Charity from here follows the J.1
  proposal.
- **fulfill:** keep FulfillSheet's wiring; adopt the comp's presentation grammar
  (sheet vs screen resolved at plan time against the comp's node CSS — whichever the
  comp draws wins).
- **ledger:** adopt the comp's row vocabulary — Pending / Verified / Settled / On your
  word — plus freshness notes ("Opened N hours ago"). The comp's fifth term "Lapsed"
  is flagged (founder, 2026-08-31) as the judgment outlier: the plan builds the state
  with user-facing copy "Unresolved" as the working candidate, pinned loosely so a
  one-string copy decision can settle it at the gate; "Lapsed" and "debt-settle"
  remain INTERNAL vocabulary only, never rendered. This is where the
  deferred R-V2-2 lands: "Reached" → "Verified" wording WITH the counsel notice
  delivered to tithe-legal-compliance in the same task. Neutralize `achStatusColor`
  (LedgerView:878-889) to the OutcomeTone system (Critical flag closed). Wire the
  counsel-notice trigger or record its WIRING-FLAG disposition explicitly.

## 6. Other tabs

- **Schedule (4 nodes):** rebuild ScheduleMonthView → the comp's WEEK view with hourly
  grid + Rules section. schedPerm = full-screen takeover (J.3). schedEmpty/schedUnread
  per comp. CalendarService read paths unchanged.
- **Clarity (3 nodes) — rescoped per founder correction 2026-08-31:** Clarity is NOT
  an analytics dashboard. The product is an active self-knowledge and planning system:
  surface patterns and triggers → connect them to the member's life goals → help them
  decide what to change → produce an action plan → feed that plan back into future
  Tithes. The v1 FOUNDATION built in this slice is the metrics/chart/splits/history
  layer (ClarityHomeView is 54 lines of static cards today — effectively NOT-BUILT;
  matrix reclass at gate), built against real session-history data with an honest
  empty state gated on actual data volume. But the ARCHITECTURE and NAVIGATION built
  now must preserve the full loop: the screen structure, data model, and routing leave
  explicit, named seams for pattern→goal linkage, change decisions, and action plans
  (documented in the plan as reserved surfaces, not YAGNI'd away). The future Clarity
  DIAGNOSTIC deep-dive is also the designated home for the audit's richer 4-statement
  behavioral instrument (see register §K — the onboarding ratings screen adopts the
  prototype's single-pick UI; the richer model is preserved for Clarity, not retired).
  clarHabits* nodes are HABITS-owned — Clarity's habits section renders a shell only.
- **Community (2 nodes, J.2 override):** the comp's peer-shared-moments feed. Honest v1
  minimum, specced to avoid heavyweight social infrastructure while staying truthful:
  - Members can share a completed-session moment (opt-in, per moment, off by default).
  - Feed shows shared moments + a presence count. No comments, no likes, no follows,
    no profiles beyond first name — that is V2.
  - No custom free text in v1 moments (structured share only) — this ELIMINATES
    FREE-TEXT MODERATION in v1; it does not eliminate trust/safety/privacy work
    (founder correction 2026-08-31). Shared moments + first names are still
    user-generated social data, so v1 specifies: report and hide controls with a
    defined handling path (report → hidden for reporter immediately, queued for
    founder review; repeated reports auto-suppress pending review); unshare (author
    deletes their own moment at any time, effective immediately for all readers);
    account-deletion cascade (deleting the account deletes every shared moment);
    and an exact enumeration of what becomes visible to other members — first name,
    session duration, chosen path label, share timestamp. NOTHING else (no amounts,
    no charity names, no habit content, no custom text of any kind).
  - Backend security boundary, stated precisely: private member records remain
    member-scoped (owner-only reads). Shared moments live in a SEPARATE collection
    readable by any AUTHENTICATED member (that is what makes the feed work) and
    writable only by their author, writes schema-validated to the structured share
    shape. The plan states these rules verbatim in the Firestore rules diff. This is
    new plumbing — the slice's longest pole, sized honestly.
- **Settings (6 nodes):** profile rebuilt to the comp's card-canvas format; setLinked
  gets its own screen shell (logic exists inline); setPresets adds the comp's "New
  preset" entry point (Minor flag closed); setHistory reconciled — shipped extras
  (unreadable state) KEPT, comp chrome adopted; setData per J.4; setDelete becomes the
  comp's dedicated statement screen over the existing `authService.deleteAccount` wiring.

## 7. Imagery

Founder provides all assets via `imagery-finals/` (slot-named). New slots this slice:
bedroom-tithe (conseqConfirm) plus any comp-drawn Home state backdrops not already
mapped. ImagerySlot truth-order machinery extends per the established pattern; dev
defaults render until finals land — swap-clean.

## 8. Testing

House standard (core-loop precedent): TDD per task, named mutants, floors by
xcresulttool only with pinned -resultBundlePath, copy pins for every locked string,
source-scan pins for banned patterns, screenshot evidence at the founder gate for
every rebuilt node at 402×874. Interrogation seats file per-screen flow traces
(empty/unreadable/denied/offline) into the ledger.

## 9. Hard border with HABITS (binding)

TABS-SURFACES owns: Home (all 11 states incl. the habits chip SHELL), session-loop
remainder, Obligation, Schedule, Clarity chrome, Community, Settings EXCEPT the
habitsSection "Manage habits" row (SettingsView.swift:960-964). HABITS owns: that row,
Clarity's habits content, the Quiz, and all hab* nodes. Neither lane edits the other's
files; shared-file needs route through the controller as a Ruling.

## 10. Refusals

- CopyBank.WitnessConsent + commitment pledge: untouchable.
- No money movement, no Dwolla/Plaid/StoreKit logic changes without the J.1 proposal
  approval; the charity re-route is staged, never auto-executed.
- No TestFlight distribution (embargo). Merges are plumbing.
- No new social features beyond §6's minimum without a new ruling.
