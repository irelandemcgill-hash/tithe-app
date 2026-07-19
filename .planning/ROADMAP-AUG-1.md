# Roadmap to August 1 — the RC line

*2026-07-11. The working plan: **everything submission-shaped is DONE by Fri Aug 1**, so
Aug 1–10 is purely App Review cycles + launch-day prep. Gut-check verdict: **achievable with
room** — V1 is feature-complete and deployed; what remains is one hardware QA pass, the
counsel chain, the App Store package, and one optional feature (community light V1). The
only hard external dependency before Aug 1 is counsel. Visual version: the Tithe Launch
Roadmap artifact. Owners: **You** (founder) · **Fable** (eng/agents) · **CMO** (brand agent)
· **Counsel** · **Ext** (external parties).*

## Week 0 — now through Sun Jul 13

- [x] **✅ ASC paid-agreement + subscription products — CLOSED Jul 13, verified on device.**
      The build-14 walk caught a dead paywall Jul 11; root cause was double (no Paid Apps
      agreement, no products). Agreement accepted Jul 11 + bank verified; group + both
      products created Jul 13 ($79.99/yr + $9.99/mo, Free 2-week intro offers, all
      territories); founder purchased through the sandbox payment sheet on hardware.
      Riders: app-side silent-failure fix (`f4a2add`) in build 15 · attach both
      subscriptions on the version page at RC (Week 3).
- [ ] **Build-14 QA walk** (~35 min, You, **by Jul 12**) — the biggest unknown left; one walk
      covers the merged build + real-data migration + AX legs + GCal disconnect/reconnect
      (mints your durable token). Runsheet: `QA-RUNSHEET-BUILD14.md`. Gate for everything.
      The non-paywall legs don't wait on the ASC fix; re-walk the paywall leg after it.
- [x] **Counsel pack SENT Jul 14** (one day past the hard date, refreshed same-day to the
      shipped/verified GCal state before send). 25 questions incl. Q22 = #99 Plaid
      security-note copy. Answer clock: **~Jul 21–23**; polite escalation Jul 21 if quiet.
- [ ] **Ratify: investments destination descoped to rail activation** (You, 1 line, this
      week) — under savings-dark it cannot ship at launch anyway (it rides the savings
      rail); ratifying closes #69/#70 for launch and drops the thorniest copy-compliance
      thread from the critical path.

## Week 1 — Jul 14–20

- [x] **Build 15: QA-findings fix batch — UPLOADED Jul 15** (`ef030ce`): paywall
      silent-failure fix (finding #1, `f4a2add`) + Google-source Settings hint (finding #2).
      Suite 477/0/4 (481 total, +6 new detection tests). Finding #3 parked by founder ruling.
      Community/counsel copy rides build 16 if/when green.
- [ ] **Community light V1 GO/NO-GO** (You, **Jul 18–20**) — decision criteria: eng feed
      ready (~2–3 days, Fable) + 6–10 content pieces drafted (CMO). GO → rides build 15/16.
      NO-GO → becomes the day-one post-launch update; launch unaffected either way.
- [ ] **CMO sprint** (CMO agent, thru Jul 25): App Store listing copy final (#49 — name
      locked, subtitle blessed, description/keywords to finish) · Starting Schedule intake
      copy (#75) · community launch pieces if GO.
- [ ] **Savings-dark launch checklist** (Fable, by Jul 20) — the doc that makes Aug 10 need
      zero rail: kill-switch state confirm, two-path onboarding verify, dashboard Connect
      nudge verify, listing copy variant. Feeds the Jul 25 gate.
- [ ] **CMO/GTM strategy demo (You, Tue Jul 21)** — interim CMO + GTM brand strategist;
      demo on TestFlight. Build 16 (community + $10 floor) is live-demoable now; build 17
      (full brand typography + zero-raw-value UI pass) lands ~Jul 17 with days of margin.
      Same day: counsel escalation check (politely nudge if the pack is still silent).
- [ ] *(Parallel, not gating)* NMI relay watch (You) · designer phase-2 skeletons in flight
      (Ext) · Daniel Jul 22 checkpoint prep (You).

## Week 2 — Jul 21–27

- [ ] **Counsel answers land** (~Jul 21–23, Counsel) → three unlocks, same week:
  - [ ] **Publish corrected privacy policy** (You deploy hosting; #58/#103 — the live
        policy's two false claims MUST be fixed before submission; App Review cross-checks
        policy vs privacy labels).
  - [ ] **ToS final + hosted** (You + counsel) — App Store metadata links to it.
  - [ ] **Q23 exit-moment authorization copy** (if counsel requires it): one reserved-slot
        copy edit on the exit confirm (Fable) → rides the RC build.
- [x] **Community build LANDED — build 16 UPLOADED Jul 16, 8 days early** (`3c402f1`): feed-only community (Decisions #17/#19), $10 floor (#16), 7-lens diligence sweep batch (`ed7bba7`). Suite 496/0/4 (500).
- [ ] **Screenshot set** (Fable stages sim captures, You/CMO pick; **Jul 24–28**) — 6.7" set
      incl. reworking caption 6 ("Invite-only." = App Review 2.3 exposure, options staged in
      LISTING.md). Shot on the final UI, after build 15/16 content settles.
- [ ] **Gate-1 formality** (You, **Jul 24 memo refresh → Jul 25 decision**) — base case is
      locked (savings-dark); this is a 15-min confirm, not a scramble.
- [ ] **ASC App Privacy questionnaire** (You, 15 min, anytime this week) — answers are fully
      derived in the privacy-audit doc; enter them in App Store Connect.

## Week 3 — Jul 28–Aug 1 (RC week)

- [ ] **RC build** (Fable, **Jul 28–29**) — final content build (15/16/17 depending on the
      community + counsel-copy outcomes), hash-stamped, full suite, uploaded.
- [ ] **Full device pass on the RC** (You, **Jul 29–30**) — DEVICE_TEST_CHECKLIST Phases 8
      (money, sandbox) + 9 + the runsheet legs, on the build you'll submit (#93).
- [ ] **ASC package complete** (You + Fable, **Jul 30–31**): review notes pasted (updated
      AppStoreMetadata — charity-via-Every.org fix already in) · demo-account posture for
      App Review confirmed (sandbox rails + reviewer account; keep the reviewer keep-alive
      out of prod community aggregates) · age rating, category, support/marketing URLs ·
      watch icon (Daniel's replacement if it lands; the current brand-mark placeholder is
      submission-safe if not) · **attach both subscriptions on the version page**
      (In-App Purchases and Subscriptions section) — first-time subscriptions only get
      reviewed if attached to the version; ASC warns but won't block a submission
      without them.
- [ ] **SUBMIT for App Store review** (You, **by Fri Aug 1**). 🎯

## Aug 1–10 — buffer (by design, not slack)

App Review typically 24–48h; one rejection cycle costs 2–5 days — that's what this window
absorbs. Meanwhile: launch-day marketing (CMO's separate 30-day grid), founding-member
sequence checks, and the rail-activation package gets written (kill-switch flip runbook,
KYC-retry fix, ACH-return posture — all post-launch by design under savings-dark). The
**community aggregate module (task #107)** rides the same post-launch backend window:
lastSessionAt instrumentation, stuck isInSession flags, stats-doc cleanup, threshold design.

## Explicitly NOT before Aug 1 (so nothing sneaks back in)

Savings/investments rail activation (vendor + counsel gated) · KYC-retry + ACH-return fixes
(rail-activation package) · **community aggregate module (Decision #19, task #107 — founder:
do not drop; returns with instrumentation + threshold design)** · dark mode (#98, Daniel's palette) · onboarding restructure /
designer V1.1 build (phase 2–3 track) · two-way Google Calendar (#59) · per-schedule
methods · method-change wizard · new features of any kind.

## The three risks to watch

1. **Counsel timing** — the only external dependency inside the plan. If answers slip past
   ~Jul 24, the policy publish compresses; escalate politely at Jul 21.
2. **App Review** — mitigated already (labels corrected, review notes fixed, deletion flow
   complete) but the demo-account walkthrough is the last unverified reviewer-path item.
3. **Scope creep** — community light V1 is the only feature allowed in, and it has an
   explicit NO-GO exit that costs nothing.
