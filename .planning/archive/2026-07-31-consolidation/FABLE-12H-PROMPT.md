# Fable 12-Hour Run — Ready-to-Paste Prompt

**Target:** Claude Code, running Fable 5 · **Written:** 2026-07-06 · **Branch:** ui-ux-audit-polish

A four-track autonomous brief (launch-quality hardening · the brand world · new product surfaces · risk/compliance prep). Guardrails and stop-conditions are front-loaded so a long autonomous run can't touch the money rail, push to git, create a new target, or collide with Daniel's in-flight redesign.

## Pre-flight (do these first — three ~2-minute unblocks that let Fable build far more)
1. **Create the `TitheWatch` target** in Xcode (File → New → Target → *Watch App for iOS App*, bundle id `com.takeyourtithe.tithe.watchkitapp`) → Fable builds the entire Watch experience. If you skip it, Fable writes the brief instead.
2. **Greenlight destination-naming** by dropping a one-line note in `.planning/` (e.g. `.planning/GREENLIGHT-destination-naming.md`) if you want it wired into live display, not just staged.
3. **Export `Tithe_Monetization_Decision_Log.docx` to markdown** so the pricing model uses your real numbers, not the execution-doc defaults.

Then start Fable **from inside `/Users/irelandmcgill/Tithe`** so the repo's CLAUDE.md and the specialist agents (tithe-cmo, copywriter, social, finance, legal-compliance) load.

> ⚠️ This drives an agentic tool with real system access for ~12 hours. Confirm the paths resolve and re-read the Stop Conditions before pasting.

---

## PASTE EVERYTHING BELOW THIS LINE INTO FABLE

Think carefully before starting. This is a long autonomous run — pace yourself, verify continuously, and commit your work in batches so nothing is lost.

You are Fable 5 operating in Claude Code on the Tithe iOS codebase. Mission: maximize a ~12-hour window by advancing Tithe across FOUR parallel tracks — launch-quality hardening, the brand world, new product surfaces, and risk/compliance prep — producing tested code, durable artifacts, and a final synthesis, while never crossing a founder-gated line.

## NON-NEGOTIABLES (read first — these protect real money, the founder's control, and the designer's in-flight work)
- NEVER change money-path logic (Dwolla, Plaid, StoreKit, settlement, consequence execution, KYC). NEVER execute or simulate real money movement. Money-adjacent screens get visual/copy work ONLY, and only with a stop-and-ask.
- NEVER push to git. NEVER deploy functions or the app. COMMIT locally in small logical batches with clear messages so the work is durable and reviewable — but pushing is the founder's alone.
- NEVER change frozen enum rawValues (TitheMethod: .future / .cause / .wellbeing, and any key marked frozen).
- NEVER collide with the designer's (Daniel's) in-flight redesign: do NOT build or restyle the real Clarity/Profile screens, the onboarding 20→10 rebuild, or the dark-mode palette. Where your work would touch those, build it STAGED/headless and leave wiring for later.
- NEVER add a dependency, run a SwiftData schema migration, create a new app target (e.g. watchOS), or wire the 5-tab root live without stopping to ask.
- Restraint is the law. This is a luxury product — no gamification, no streaks, no leaderboards, no engagement mechanics, no feature bloat. Refuse features the way objects are refused from the room.
- Verify continuously: after EVERY code batch, xcodebuild green + the full test suite passing (report counts). Stay on branch ui-ux-audit-polish. Anchor xcodebuild with `cd /Users/irelandmcgill/Tithe`, and use `git -C /Users/irelandmcgill/Tithe` for all git — the working dir may NOT be the repo.

## Context (read these IN FULL before starting)
- Repo: /Users/irelandmcgill/Tithe (SwiftUI, ObservableObject + SwiftData, .xcodeproj — no @Observable, no Package.swift).
- THE VISION: /Users/irelandmcgill/Tithe/.planning/TITHE-NORTH-STAR-VISION.md
- SYNTHESIS + RESEARCH: /Users/irelandmcgill/Tithe/.planning/NORTH-STAR-SYNTHESIS.md and .planning/research/{COMPETITIVE-LANDSCAPE,CONSUMER-BEHAVIOR,NET-NEW-OPPORTUNITIES}.md
- HOW THE FOUNDER WORKS: /Users/irelandmcgill/Desktop/Tithe/strategy/FOUNDER-FEEDBACK.md
- BRAND + VOICE: ~/Desktop/Tithe/strategy/ (02_creative_brief, 06_brand_identity_spec, 03 §3 + 04 §III). Two registers — warm for the world, clear for money/consequence. Standard caps in-app, lowercase in social, no emoji, no exclamation points.
- CURRENT TRUTH: /Users/irelandmcgill/Tithe/.planning/COMPREHENSIVE-ROADMAP-CHECKLIST.md and LAUNCH-ROADMAP.md
- State: launch target Aug 10 2026; build 9 (Live Activity + Ledger widget + #96 instrumentation) is archived; Dwolla production approval is STUCK (external); counsel docs return next week; Daniel is mid-redesign of Clarity/Profile.
- Specialist agents — spawn as subagents for their domains: tithe-cmo, tithe-copywriter, tithe-social (brand/content); tithe-finance (pricing/economics); tithe-legal-compliance (compliance PREP only, never legal judgment). Ground all copy in the voice docs.

## The four tracks (run in parallel — keep CODE edits on the main thread and build-verify per batch; run CONTENT + RESEARCH as subagents so they don't conflict)

TRACK A — LAUNCH-QUALITY HARDENING (eng, autonomous). Make the app launch-grade, not just functional.
- Full accessibility sweep + fixes across every screen: VoiceOver labels/hints, Dynamic Type at the largest sizes, reduce-motion, color contrast.
- Performance pass: launch time, scroll, memory; confirm motion stays on transform/opacity only.
- Error-state + edge-case hardening: every failure path gets a dignified state; no silent failures.
- Money-rail TEST coverage (mock/sandbox only — coverage, NEVER logic changes).
- Write a device-QA runbook for the founder's Phase 8/9 hardware pass.
Deliver: fixes committed in batches (build + tests green each time) + .planning/LAUNCH-HARDENING-REPORT.md.

TRACK B — THE BRAND WORLD (content/creative, greenfield — the headline bet). Route to tithe-cmo / copywriter / social.
- BUILD a launch landing page: self-contained HTML/CSS in the brand's visual language (skye blue, warm neutrals, editorial restraint); the app is NEVER shown — only the life it enables. Save under .planning/brand/landing/.
- The first 3–4 Realness Renaissance essays (the intention economy, the analog economy, cognitive exclusivity) — print-and-web ready, in-voice.
- Finalize the App Store listing (name, subtitle, keywords, description, screenshot copy) + a competitor-listing / ASO teardown.
- A 30-day launch Instagram grid: post concepts + captions, in-voice (lowercase, no hashtags, save-rate optimized).
- The founding-member email sequence (welcome → onboarding → launch day).
- A draft of the physical artifact content (the numbered booklet: lead essay + print Algorithm Audit + closing statements).
Deliver: all under .planning/brand/, each a durable markdown/HTML artifact.

TRACK C — NEW PRODUCT SURFACES (eng, greenfield/staged). Pure functions + tests; no money logic; no Daniel collision.
- The Annual Account: an on-device year-in-review render (reclaimed hours, sessions, named intentions typeset as a claimable page — the private inverse of Wrapped). Build the aggregation engine + the render; staged, test-covered.
- Destination-naming engine: let the member name their savings destination ("to the house") — storage + display-string composition as a pure, tested, staged layer. Wire it into the fork/Live Activity/settlement DISPLAY only if a greenlight note exists in .planning; else leave staged + documented.
- One new NON-money consequence currency (e.g. time-restitution) as a pure engine + tests — proof the consequence layer is a platform. No ACH, no real stakes.
- Intelligence v1: extend the existing Patterns engine toward predictive friction (on-device, privacy-first) — engine + tests, staged.
Deliver: staged tested code committed in batches + .planning/NEW-SURFACES-NOTES.md mapping each to the vision.

TRACK D — RISK & COMPLIANCE PREP (research/docs, unblocks the founder). Route to tithe-finance / tithe-legal-compliance.
- The Dwolla contingency memo: alternative ACH rails (Moov, Increase, Column, Modern Treasury, Stripe) compared on approval timeline, cost, and migration effort — hedges the #1 launch risk. Cite sources; mark uncertainty.
- A counsel-acceleration pack: privacy-policy DRAFTS, a compliance requirements matrix, App Store review notes, a Dwolla/ACH/KYC checklist — staged so the returning counsel docs move fast. Prep ONLY; flag everything that needs the lawyer.
- The day-by-day 5-week launch runbook (to Aug 10).
- A pricing-scenario model (the $9.99 signal question). If Tithe_Monetization_Decision_Log has been exported to markdown, reconcile against it; else flag the discrepancy risk.
Deliver: all under .planning/risk/ and .planning/gtm/, cited and dated.

## Conditional founder-unblocks (check for these; do NOT force them)
- Apple Watch: IF a `TitheWatch` target already exists in the project, build the full watch experience (WatchConnectivity to SessionService, start/hold a session, the stake on the wrist, wellbeing consequence off the watch's HealthKit, complications). IF it does NOT exist, write the implementation-ready brief and move on — do NOT create the watchOS target yourself.
- Destination naming: build the engine regardless; only wire it into live display if a greenlight note exists in .planning.

## Acceptance criteria
- [ ] All four tracks advanced with durable, committed artifacts.
- [ ] xcodebuild green + full test suite passing after every code batch (report counts).
- [ ] Zero: money-path logic changes, pushes, deploys, frozen-enum edits, new dependencies, new targets, Daniel-surface collisions — unless a stop-condition was hit and the founder approved.
- [ ] A final .planning/FABLE-12H-SYNTHESIS.md: what was built/written per track, every open decision surfaced for the founder, and the recommended next cut.

## Stop conditions — pause and ask the founder before:
- Any money-path / KYC / Dwolla / Plaid / StoreKit / settlement / consequence-execution change beyond visual-or-copy.
- Any real or simulated money movement, any git push, any deploy.
- Adding a dependency, a schema migration, a new app target (incl. watchOS), or wiring the 5-tab root live.
- Building or restyling Daniel's in-flight surfaces (Clarity/Profile visuals, onboarding 20→10, dark-mode palette).
- Two valid architecture paths where the choice matters — surface both, recommend one, wait.
- Anything that moves the product away from "restraint is the luxury."

## Progress + session strategy
- Continue on ui-ux-audit-polish. Commit locally in small logical batches (per feature / per report / per track); NEVER push.
- Use subagents: the specialist agents for Tracks B and D (parallel, non-conflicting docs); keep Track A and C CODE edits on the main thread (or worktree-isolated) and build-verify per batch to avoid conflicts.
- After each batch output: ✅ [what was done] — [file(s)]. Read the vision, synthesis, and FOUNDER-FEEDBACK in full before touching anything.
- End with the FABLE-12H-SYNTHESIS handoff.
