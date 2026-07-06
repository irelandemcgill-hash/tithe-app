# New Product Surfaces — Track C notes
*2026-07-06 · staged engines from the 12-hour run · maps each to the North Star Vision · commits `7d4ad79` + `021c971`*

All four surfaces are **staged**: pure, test-covered, compiled into the app target, consumed by no live screen. Nothing here changes what a member sees until a deliberate wiring decision. Suite state after both batches: **370 tests, 0 failures**.

---

## 1. Destination naming (C2) — `OnboardingStore.swift` › `DestinationNaming`
**Vision:** §3 Profile ("the stake gets defined… with total transparency and dignity") + the consequence rule; **Research:** CONSUMER-BEHAVIOR.md — labeled earmarking (Soman & Cheema) is the strongest evidence-backed sting-preserver for the me-to-me consequence within brand law.
**What exists:** App-Group storage (`saveDestinationName`/`loadDestinationName`, sanitized, 24-char cap) + pure composition `DestinationNaming.consequenceLine(amount:fallbackLabel:customName:)` that produces "$5 to the house if you break early" and falls back to the *exact shipped wording* when no name is set — wiring it in changes nothing for members who never name.
**NOT wired (deliberately):** no greenlight note exists in `.planning` (checked 2026-07-06; the only "greenlight" match is the open question in NORTH-STAR-SYNTHESIS §4). When greenlit: the capture field belongs to Daniel's Profile ("Your Redirect"), and the composed line replaces the generic one at the fork, the Live Activity (`SessionLiveActivityController.currentConsequenceLine`), the Dashboard preview, and settlement copy.
**Founder decision:** greenlight the design+copy exploration (synthesis §4 item 4).

## 2. Predictive friction v1 (C4) — `PatternsEngine.swift`
**Vision:** §6 intelligence layer ("Tithe learns when *you specifically* are likely to break… before the moment"), on-device-only law.
**What exists:** `breakRisk(for:)` — Laplace-smoothed P(early exit | weekday × time-of-day) banded low/moderate/elevated, silent below 10 total / 3 in-context sessions; `riskiestContext()` — the "you break most on Sunday nights" datum as raw components.
**Guardrails encoded:** describes, never acts; no stake escalation; honors the StartingSchedule CMO ruling (measured signal may inform reflection, never generate commitment). Consumers later: Clarity's earned intervention (Daniel-gated) and pre-session framing (copy-gated).
**Founder decision:** none needed until a surface wants it.

## 3. The Annual Account (C1) — `AnnualAccountEngine.swift`
**Vision:** §6 intention memory + §4 "the reveal… felt, never celebrated"; **Research:** NET-NEW #8 — the strongest renewal artifact; the private, printed inverse of Wrapped.
**What exists:** year-scoped aggregation (reclaimed hours from kept sessions, kept/total, consequences fired stated plainly, dollars that actually moved, strongest month, longest session, first session) + intention memory (case-insensitive ranked dedupe of the session "why"s) + a typeset prototype page (`AnnualAccountPageView`, tokens-only, unreferenced) + CopyBank draft strings (pending CMO — the consequence line reads "N times, the price you set was paid": factual, event-attributed, no self-judgment, per the shame-spiral findings).
**Path to product:** app surface (a January moment, not a push) → the claimable printed edition (print partner = founder/world track).
**Founder decision:** whether the Account debuts as app-only or app+print in year one.

## 4. Time restitution (C3) — `TimeRestitutionEngine.swift`
**Vision:** §3 new currencies ("time-restitution — the hour you'd have scrolled gets scheduled back") — proof the consequence layer is a platform beyond money/charity/fitness.
**What exists:** `proposal(for:)` (owed minutes from a broken session; completed sessions owe nothing; <5-minute shortfalls forgiven; rounds up) + `window(for:)` (next day, same hour, exactly the owed minutes — the restitution meets the member in the same shape of day). Carries the session intent so the returned hour is offered under the same "why."
**Deliberately absent:** persistence, scheduling integration, any UI — those come only if the founder adopts the currency (then: a SessionStore-pattern store + a Designed Days seam).
**Founder decision:** adopt time-restitution as consequence #4? (It is the zero-regulatory-surface currency: no ACH, no KYC, no counsel.)

---

## Explicitly not built (restraint filter)
Stake-escalation prompts from risk data (manipulative), any celebration/confetti on the Annual Account (vision §4), restitution "penalties" (restitution is the hour returned, never a punishment lap), cloud-side aggregation of any of this (privacy law — everything above runs on the member's device over her own data).
