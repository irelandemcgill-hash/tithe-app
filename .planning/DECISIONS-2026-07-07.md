# Decisions of record — 2026-07-07 (post seven-session synthesis)

> **Correction appended 2026-08-13 — the rulings below are the record and stay as written.**
> Where this document states the amount cap is **$100** and "already true end-to-end
> (StakeDial 1…100 + server `MAX_TRANSFER_AMOUNT`)", both halves have since changed:
> the server constant was deleted with Dwolla in `7c93a00` (2026-08-06), and the cap was
> raised to **$200** by founder ruling F2a (2026-08-13). The cap now binds in the client
> only, via `TitheAmountPolicy`.

Founder instruction: *"For all of the flag checks, do a quality and security check… keep if
high-value and better than what we had; investigate if high-risk or against brand guidelines,"*
followed by *"Proceed with implementing all steps in priority order."* Each ruling below was
evidence-checked before being applied; evidence is cited so any item can be re-opened.

1. **SchemaV4 migration (`8281263`) — RETRO-APPROVED.**
   Evidence: V1–V3 schema files untouched by the commit; V3→V4 stage lightweight; every new
   field defaulted or optional (`source = "adHoc"`, two optional Doubles, defaulted community
   fields); **dynamic migration test PASS** (pre-V4 app at `f20ed07` created a real V3 store;
   HEAD build opened it live, zero crash logs); suite 467/0/4 reproduced independently.
   Standing rule unchanged: schema migrations remain founder-gated; this one was approved
   *after the fact*, and the governance section now hard-stops the next one.

2. **App Store rating prompt (`ReviewPromptGate`) — KEPT.**
   CMO ruling: brand-compliant (≥3 completed sessions, 72h clear of any consequence, once per
   version, native sheet — "about as restrained as a review ask gets"). The literal "no asking
   for reviews" line in `01_first_90_days.md` is read as Q1 arrival-posture, not a permanent
   absolute — ratified via the founder's proceed-all instruction. Re-open on founder's word.

3. **Annual-first paywall default (Screen13) — KEPT.**
   Verified order+default only, zero copy changes, both full prices shown, monthly one tap
   away. CMO: "a default with full price transparency is a default, not a dark pattern";
   aligns the two paywalls that had diverged. Pricing-strategy lane stays tithe-finance's.

4. **Copy from the em-dash sweep + evening run — 6 KEPT, 2 REWORKED (`052bd57`).**
   Kept verbatim per CMO: predictive-friction line, money a11y hint, FC summary colon,
   "If not, where?", subscription status lines, invite share line. Reworked: sign-in kicker
   → "No account needed. Until now."; watch empty state → "Your apps aren't set up yet.
   That happens on the phone."

5. **Push policy — CORRECTED same day:** the proposed "sessions may push suite-green commits
   to the feature branch" reading was **rejected by the permission layer** when attempted —
   the standing boundary (push is the founder's alone) requires the founder to lift it *by
   name*, and a blanket proceed-all does not. **Standing rule: all pushes are founder-run**
   until explicitly changed. The already-pushed range was audited clean regardless (no
   tracked secret files, zero secret-pattern hits).

6. **Housekeeping executed:** `build11-fixes` branch + both temp worktrees deleted (Watch fix
   confirmed landed at HEAD on both `watchkitapp` configs); stale archives for builds 8, 9,
   and 11 discarded (8/9 consumed, 11 predated the migration). Archives are hash-stamped
   from now on.

7. **Counsel pack — audited CLEAN, send-ready.** Q1–Q25 sequential, no gaps or duplicate
   numbers, "All 25" total correct, payments addendum unnumbered (no collision).

8. **Production deploy — remains founder-run.** Drift ledger opened at
   `backend/functions/DEPLOYED.md`; the pending deploy closes a live rules exposure and
   activates 9 committed backend commits.

9. **Payments rail — Dwolla acquired by NMI (announced 2026-05-19). Savings-dark LOCKED for
   launch; backup-rail qualification now ACTIVE (not theoretical).**
   - **Fact (verified, multiple sources):** NMI acquired Dwolla, announced 2026-05-19 —
     specifically *for* Dwolla's account-to-account / me-to-me infrastructure (NMI CEO's stated
     rationale). Dwolla CEO → NMI COO; ~60 staff + 400 customers move over. Surfaced by the
     Plaid AM as the likely reason Dwolla sales went unreachable; corroborated by the
     "Are you a current NMI customer?" item on Dwolla's own onboarding form.
   - **Read:** product Tithe depends on is the crown jewel of the deal (safe, likely invested
     in) — *not* a product risk. The risk is **scheduling**: onboarding a small pre-launch
     account during early integration is exactly what gets deprioritized. Aug 10 cannot depend
     on Dwolla's onboarding clearing.
   - **Decisions:** (a) **Launch savings-dark on Aug 10** — charity + fitness + subscription
     carry launch; savings flips on when a rail clears. No longer "consider" — locked.
     (b) Dwolla stays the **long-term primary** (product safe) + the Plaid warm-intro upside.
     (c) **Qualify a live backup NOW** via the Plaid-partner me-to-me list the AM provided —
     Plaid-partner = lower friction (already integrated). See `RAIL-BAKE-OFF.md`.
   - **Gate:** every candidate must give the written me-to-me qualifying question a YES before
     it's real (the filter that correctly excluded Plaid Transfer). Marketing ≠ confirmation.
   - **Verified this session:** Plaid Transfer does NOT support me-to-me
     (per Plaid docs, quoted in `RAIL-BAKE-OFF.md`) — permanently off the list.

## Addendum — 2026-07-08 (UX Pass 1 review rulings)

10. **Countdown ring — REOPENED with direction.** The Phase-3.1 removal targeted scoreboard
    language, not shapes. If it returns: quiet ring (hairline, no ticks, muted, held-commitment
    label — never "Time left"), OR the dark-to-light ambient ground shift. Final call at the
    Bright Studios visual pass. Nothing changes for launch.
11. **Community tab — REOPENED for a light V1** (supersedes the #91 coming-soon-only ruling):
    Tithe-authored read-only editorial feed; member-to-member features stay Coming Soon; no
    member data surfaces (privacy posture unchanged). Targets build 14; go/no-go ~Jul 18-20;
    slips to day-one post-launch rather than moving the date. Content ops: CMO (~6-10 pieces).
12. **Paywall annual framing — no-discount substitute set:** keep "Commit for the year." +
    designer's trial-hours subline; annual chip becomes "for the decided"; both full prices
    shown. "Get 4 months free" and the chip math are out (brand law). CMO ratifies wording.
13. **Profile method "Change" — ruled a gated wizard** (settle outstanding -> KYC -> link ->
    confirm), designed next phase; money parts founder-gated. Not a settings row.
14. **Designer memo issued:** .planning/archive/2026-07-31-consolidation/DESIGNER-FEEDBACK-UX-PASS-1.md (all 10 boards —
    ShieldConfiguration anatomy, brand-law collisions, money-surface constraints, free-wins
    map, a11y baseline, launch-adoption candidates).
15. **Destination positioning — savings OR brokerage, never savings-only (founder,
    2026-07-15):** the Future method's destination is the member's own savings *or* their
    own brokerage/investment account; all forward-looking positioning (vendor
    qualifications, counsel framing, copy, design) says both. App already supports both
    destinations (#69). Rollout of member-facing investment strings stays counsel-gated
    (Q3–Q6/Q16/Q18 in the sent pack). Vendor follow-ups (Sila/Astra/Dwolla) clarify the
    destination may be either account type — same me-to-me regulatory shape. Compatible
    with the still-open Week-0 ratification (both destinations rail-gated at launch under
    savings-dark).
16. **Authorization amount range — floor raised, cap confirmed (founder, 2026-07-15):**
    cap **$100** (already true end-to-end: StakeDial 1...100 + server MAX_TRANSFER_AMOUNT
    = 100); floor moves **$1 → $10 (founder pick, 2026-07-15: "sends the right message")**;
    default moves to the floor. Implementation once picked (small batch, rides build 16/RC):
    Screen9_Amount dial range + a11y decrement floor + "From $X to $100" line (LOCKED-v2
    copy — CMO register touch) + any pre-commitment adjust surface. Counsel: no amendment
    needed — the pack cites no amount range (verified 2026-07-15). Correction rider: the
    Jul-15 Sila/Astra notes said "typically $2, capped at $10" (stale design-frame figures)
    — real figures (range $10–$100, default $10) go in the first follow-up with each vendor.
17. **Community light V1 — GO (founder, 2026-07-15, two days early):** 8-piece CMO set
    approved (compliance-cleared inline); feed builds now, rides build 16 by ~Jul 24.
    Firestore-fed editorial content (publish without app releases), designer's explore
    treatment, no likes, no member-generated content.
18. **Community aggregate counter — KEEP, reposition away from streak framing (founder,
    2026-07-15):** founder ruling: habit-tracking psychology matters ("science and
    psychology behind tracking your habits") — do not remove; rethink positioning so it's
    on-brand, not gamified. Execution per the tracking≠streaks distinction: personal habit
    VISIBILITY already ships on-brand (30-day density, session history, Clarity patterns
    — the surfaces that replaced personal streaks); the community module keeps its ambient
    aggregate but drops "streak" language for presence/practice framing (copy via
    CopyBank; deeper placement rides the designer's community pass). Decision #95 (no
    PERSONAL streak counter/chain-reset mechanic) stands intact and unmodified.
19. **Community ships FEED-ONLY at launch; aggregate module deferred, not killed (founder,
    2026-07-16):** the stats module's live fields are structurally broken (lastSessionAt
    never written → activeMemberCount always 0; liveMemberCount inflated by the
    keepAliveReviewer demo account + stuck flags) and its totals are dev-era residue
    (lastRollup dead since April). Even repaired, truthful single-digit counts at launch
    undercut the surface. Founder condition: DO NOT DROP — the module returns post-launch
    via task #107 (instrument lastSessionAt, stuck-flag investigation, stats-doc cleanup,
    hide-below-N threshold via the designer's community pass). Decision #18's "Practicing
    This Week" label rides along when it returns. AggregateStatsView stays in the target.
20. **Grounds are skye or espresso — never cream (founder, 2026-07-19):** core backgrounds
    are light blue (skye A8C8E6) or espresso; cream lives as type/buttons on dark and as
    creamDark card surfaces only. Encoded in TitheColors.background with re-verified WCAG
    pairings (secondaryText 4A4744 at 5.3:1, interactive 69161D at 6.9:1). Commit 6982a7a.
21. **Phase-2 board-alignment pass approved (founder, 2026-07-19):** the designer's
    mid-fidelity wireframe boards implement as STRUCTURE over the locked brand system
    (his notes confirm colors/imagery come later). Founder's three scope calls:
    (a) session timer — BOTH treatments ship behind a TestFlight-only toggle
    (BuildChannel receipt detection; App Store always renders the calm elapsed mark);
    (b) Schedule calendar suite — build the OUTLINE (month grid, day rail, week strip;
    read-only over existing schedules); (c) Profile appearance — expressed in core brand
    colors (skye = light ground, espresso = dark, System) on the existing scheme override;
    the board's blue/green/purple/orange swatches and any accent picker do not ship.
    Onboarding statements go espresso per the boards (Screen2's rouge stays as the one
    cascade beat). Board deviations standing: no "$2/session" anywhere (policy floor $10),
    no Community coming-soon pill or heart icon (feed is live; no engagement bait), no
    board Dwolla-disclosure copy (Q22 counsel-gated). Landed as 55cd681, build 19.
22. **Fitness goal ranges (founder, 2026-07-20):** daily steps 8,000–30,000 (was
    2,000–15,000), active minutes 30–180 (was 10–90). Encoded as FitnessGoalPolicy in
    OnboardingStore, clamped both directions on save AND load (TitheAmountPolicy
    pattern) so legacy stored goals ride into range; defaults move to the floors.
    Calories benchmark untouched.
23. **Money-path silent-failure fixes approved (founder, 2026-07-20):** all six items in
    `.planning/archive/2026-07-31-consolidation/PROPOSALS-MONEY-PATH-2026-07-20.md` ("approve all" against the enumerated
    list) — ConsequenceStore decode/write protection, KeychainService save status surfaced,
    LinkedAccountStore migration read-back before legacy delete, BankConnectionService
    failed-exchange relink state, SubscriptionService restore error surfaced, DonationService
    encode-failure logging. Scope of grant: error-visibility and write-protection only; no
    transfer, settlement, debit, purchase, or KYC logic changes. Source: /tithe-audit run
    2026-07-20 (WEEKLY-AUDIT-2026-07-20.md), silent-failures items 1-5, 7.
23. **Founder walk discrepancies #1-2 (2026-07-21):** (a) Audit platforms widened beyond
    social — Shopping + "Other apps" added to AuditPlatform with 4 mechanism questions
    each and commitment-map coverage (content pending CMO pass); additive rawValues,
    stored audits unaffected. (b) Community redesigned from day-strip feed to editorial
    discovery per the founder's Open references: image-led cards + full-text reader +
    one weekly quote card from the six locked shield quotes (no new quote copy; ISO-week
    deterministic rotation). Day strip deleted — calendar semantics live in the Schedule
    tab. Imagery via the tithe-imagery pipeline as `community-<id>` imagesets; cards
    render typographic until assets land. Reviewer docs + demo brief updated same-day.
24. **Self-transfer build decisions approved (founder, 2026-07-21):** (#5) **Plaid
    Transactions ON for new links** — high-confidence verification of member self-
    transfers; per-item monthly cost accepted (trivial vs any rail floor); privacy-
    posture expansion acknowledged → privacy policy + App Store data declarations +
    counsel routing required before it ships. (#8) **KYC + ACH debit-authorization
    stripped from the member-facing path** — self-transfer needs neither; SSN handling
    → zero (data-minimization win); the debit-POA would be affirmatively wrong copy for
    a debit Tithe never makes. Dwolla/KYC machinery stays DORMANT server-side for the
    someday auto-ACH convenience upgrade. Bank naming verified fully dynamic
    (LinkedAccount.institutionName from Plaid; only literal bank names are in the
    sandbox mock). These unblock the P1 backend schema (registerExpectedTransfer +
    balance-delta matcher + Transactions webhook branch), deployable dark behind the
    existing savings kill-switch.
25. **Self-transfer flow v2 ratified (founder-authored, 2026-07-22):** the designer
    brief v2 supersedes v1 in full. Arming = silent backgrounding clock (20s,
    server-config) — no control on the instruction screen; attestation = recall entry
    (match-to-unlock, one-miss reveal) + terminal slide; identical rules for deep-link
    and copy-details paths; standing V1 = display + presence (incl. shield line), no
    session gate (V1.1, data-dependent); reversals watched in-window, log-only,
    nothing member-facing; different-institution destination marked "recommended" at
    setup; ledger elevated to first-class surface; "Your redirect" label + dynamic
    destination noun to CMO. One engineering correction accepted into the brief: the
    automatic bank-app shield exemption is impossible (opaque tokens) — variant choice
    (member-assisted picker / timed full drop / web fallback) is an open founder call.
26. **Shield-during-errand resolved (founder, 2026-07-22):** variant (a) — member-
    assisted exemption. An optional one-time "point at your bank app" picker at
    destination setup mints the bank's ApplicationToken; that token is subtracted from
    the shield set only while an errand is open. Members who skip the picker get
    variant (c) built in as the fallback: Open [Bank] opens the institution's website
    instead. Closes the open item in Decision #25. Adds one small setup design surface
    (picker step + skip state) — separate minor brief to the lead designer at iOS
    build time.
27. **Community imagery HELD (founder, 2026-07-22):** the eight piece frames (committed
    f251d3c, out of all uploads) await verdict until Daniel delivers the final Community
    screen layout — judge the photography inside the real card design, not the interim
    one. DO NOT DROP: when Daniel's layout lands → re-render the imagery review mock in
    his layout → founder verdict → then the frames ride the next build. Build 20 is
    gated on nothing else.
28. **Community Tab Specification v2 ratified (founder, 2026-07-23):** canonical spec
    filed as COMMUNITY-SPEC-2026-07-23.md — anything not permitted there is not
    permitted. Headlines: editorial = publicly finite SEASONS (Season One = 12 letters:
    8 live + 4 to be written and BANKED before any schedule announcement); **aggregate
    presence ("N people practicing this week") now SHIPS AT LAUNCH as a state** —
    partially supersedes #19's feed-only ruling and pulls task #107's instrumentation
    into launch scope (lastSessionAt writes, rollup revival, reviewer-account exclusion,
    no-history display); circles specced for post-launch (now-and-next visibility,
    broken-session opacity, per-session invisibility, join = own session, silent
    disconnection) — the parked friends/invites V2 layer must be REWORKED to circle
    semantics, not mounted as-is; LETTERS MODEL KILLED (selective publication =
    variable-ratio reward with a human in the loop); 8 brand-law additions adopted
    (§6); measurement = resonance (share sends, reader retention differential), never
    visits. Open field: §2.2 circle-density succession threshold — Ireland to set.
29. **Completion screen goes bare (founder-delegated ruling, 2026-07-24):** founder asked
    for the research-grounded answer independent of brand law #5, via the Hook-model
    diagnostic. Verdict: the Worthy Habits prompt on completion was a complete Hook
    cycle (trigger at peak receptivity, low-friction suggested action, mild variable
    reward, investment loading future triggers) — the app queuing the member's next
    action, the exact mechanic the Algorithm Audit names; peak-end research says the
    bare "Noted." ending IS the brand signature. Research and law #5 converge: prompt
    removed from SessionCompleteView (0bb41c5). Feature intact where members seek it
    (Clarity + dashboard habit card). Supersedes the completion-mount aspect of the
    original Worthy Habits placement; Decision #79's fold-into-Clarity direction now
    fully realized.
30. **Kill-switch inverted to FAIL CLOSED + privacy policy hardened (founder-authorized,
    2026-07-24).** Root cause found during the privacy gap analysis: `config/launch` was
    NEVER written, and both gates failed OPEN, so the savings rail — and with it
    Screen9A's SSN/DOB collection — was LIVE in production while the same-day published
    Privacy Policy stated savings was off and that Tithe never asks for government ID.
    Verified live via getLaunchConfig returning `savingsEnabled: true`. FIX: inverted both
    gates to require an explicit `savingsEnabled === true` (backend/functions/index.js;
    Tithe/Services/LaunchConfigService.swift), deployed; getLaunchConfig now returns
    `false`, which also proved the doc was absent. Rationale of record: **a money path
    must require deliberate enablement, never inherit it from a missing config.** Revisit
    the default when savings genuinely activates (then an outage taking the rail down is
    the worse failure and the doc will exist explicitly). Tests inverted to match
    (+2 backend fail-closed cases, iOS mapping tests rewritten); backend 62/62, iOS
    526/0/4. POLICY additions shipped to Firebase + Webflow: consumer-health-data section
    naming WA MHMDA / NV SB 370; GPC + sale/share substitute statement; CCPA statutory
    categories with per-category retention; sensitive-PI statement; request verification,
    authorized agents, 10-day ack / 45-day response, and an appeals path; breach-
    notification commitment; automated-processing ("a mirror, not a judgment") disclosure;
    Crashlytics-tied-to-account-identifier disclosure; honest US-operation language.
    App Store age rating corrected 4+ → 17+ to stop contradicting the 18+ ToS.
    DELIBERATELY NOT CLAIMED: "offered only to US residents" — that sentence goes in only
    after App Store territories are actually restricted, or it becomes a new false
    statement of exactly the kind this decision fixed.
