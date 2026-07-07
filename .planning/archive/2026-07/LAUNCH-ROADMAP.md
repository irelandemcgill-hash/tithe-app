# Launch Roadmap — Tithe "Arrival" (target July 1, SOFT)

> Working tracker. Strategy lives in `~/Desktop/Tithe/strategy/`. Approved 2026-06-03.
>
> **2026-07-01: superseded by `COMPREHENSIVE-ROADMAP-CHECKLIST.md`** — the July 1
> soft-arrival target below assumed the current design; Bright Studios (Daniel) kicked
> off a full redesign this same day, which resets the real timeline. The external
> gates, critical path, and week-by-week detail below are still accurate reference —
> read them alongside the new doc, not instead of it.

## Parked items (pick up end-of-day)

- **OnboardingState routing unit test** for the new `kycCollection` screen (Dwolla consent work): assert `.future` routes amount → kycCollection → linkAccounts (and back), and `.cause`/`.wellbeing` skip it. Drive via `OnboardingState.advance()`/`goBack()` + `currentScreen` (XCTest, like `OnboardingStoreTests`). Add the test file to the TitheTests target in pbxproj.
- **Consent copy → tithe-cmo:** Dwolla ToS line (Screen9A) + ACH authorization paragraph (Screen9B) + audit intro copy (`CopyBank.AlgorithmAudit.introTitle/introSubtext/beginLabel`) are clear-/warm-register DRAFTS pending tithe-cmo + legal review.

## Context / decisions (locked with Ireland)

- **Money scope:** all three consequence methods live at arrival (savings + charity + fitness).
- **Dwolla production:** NOT started → #1 critical-path dependency + schedule risk. Apply immediately.
- **Date:** SOFT — aim July 1, protect quality; Dwolla approval is the pacing item; slip rather than rush.
- **Creative:** design team = visuals (website, App Store screenshots, IG grid, film); Ireland + `tithe-cmo` = words (essay 1, founding notes, listing copy); I coordinate.
- **Beta:** TestFlight = internal/close QA only (sandbox). Founding-member outreach at arrival.
- **Launch build:** must-haves (branding-deck UI, voice v2 copy, KYC-for-savings, production payments) + full on-device QA of all 3 flows + Starting Schedule Phase 1 + Algorithm Audit fine-tuning (separate agent) + token stragglers + a11y pass.
- **Arrival bar:** app live + website + essay 1; notes + first newsletter fast-follow.
- **Real-money go-live:** founder runs a small real-money smoke test on production before users transact.

## Critical path

```
Dwolla PROD application (Jun 3, Ireland) → approval [EXTERNAL, days–weeks] ← GATE 1
  → production cutover (Plaid prod secret + Dwolla prod keys + env→prod + redeploy + re-verify $1)
  → founder real-money smoke test → real money live
Apple Family Controls (Distribution) approval [EXTERNAL] ← GATE 2 → TestFlight + release (#44)
Google OAuth verification [EXTERNAL, days–weeks] ← GATE 3 → Google Calendar at launch
  depends on: privacy policy w/ Calendar+Limited-Use clause PUBLISHED + website homepage live
  → console config + verification submission (Ireland) → verified consent screen
parallel: branding-deck UI + voice v2 copy + KYC screen + Google Calendar build + on-device QA
  → production build → App Store submit → Apple review [financial+FC scrutiny] → release
```

**Risks:** (1) Dwolla approval timing (gate 1). (2) Apple FC distribution approval (gate 2). (3) **Google OAuth verification timing (gate 3) — NEW; routes through website + counsel, not just eng; can't submit until the privacy clause is drafted and the site is live.** (4) Apple review scrutiny. (5) Scope vs 4-week runway. (6) production ≠ sandbox — smoke test before users.

## Tracks & owners
- **A · Payments + compliance (critical path)** — me + Ireland (accounts).
- **B · App build** — me.
- **C · Brand/creative** — design team (visuals) + Ireland/`tithe-cmo` (words); I coordinate.
- **D · App Store submission** — me + Ireland (App Store Connect).
- **E · Arrival** — Ireland-led.

## Week-by-week

**This afternoon (Jun 3, deck lands):** branding-deck audit (app + creative); start UI implementation + voice v2 copy on touched surfaces (copy via `tithe-cmo`). **Ireland: submit Dwolla production application today** (see `DWOLLA-PRODUCTION-CHECKLIST.md`).

**Week 1 (Jun 3–8):** Dwolla app in; I draft production-cutover plan. Build KYC-for-savings screen. Branding UI + voice copy underway. Design team starts website + screenshots; Ireland starts essay 1 + founding list. Internal sandbox TestFlight for QA.

**Week 2 (Jun 9–15):** Starting Schedule P1 (steps 2–5); merge audit fine-tuning; stragglers + a11y. On Dwolla approval → production cutover + founder smoke test. Website + screenshots progressing; essay 1 draft; notes draft; listing copy (v2) draft.

**Week 3 (Jun 16–22):** full on-device QA of all 3 flows + money path. Production payments verified. Finalize listing + upload production build; **submit when build stable AND production payments verified** (soft target ~Jun 22–24).

**Week 4 (Jun 23–29):** Apple review; address flags. Website live (quiet); essay 1 scheduled; notes staged.

**Arrival (Jun 30 / Jul 1, soft):** release app; website live; essay 1 published; no announcement. Fast-follow: notes (staggered) + first newsletter placement.

## Decision gates
- **Dwolla approval not in by ~Jun 20** → slip arrival (soft date). Do NOT rush real money.
- **Google OAuth verification not cleared by arrival** → Calendar is a launch must-have on the verified path, so this gates arrival too. Mitigation: start the console + verification track NOW; the website homepage + privacy-policy Calendar clause must publish early to unblock submission. If it can't clear in time, the founder's fallback options are: slip arrival, or (reversing the locked call) ship Calendar in Google "testing mode" for the ≤100 founding cohort and verify in parallel. See spec `.planning/specs/google-calendar-integration.md`.
- **Apple review flags** → fix/resubmit; arrival slips, scope doesn't.
- **Scope compresses** → drop in order: token stragglers → audit fine-tuning → Starting Schedule P1. Never drop: production-payments correctness, KYC, on-device QA of the money flows. Google Calendar is launch must-have (founder call) — if the gate slips, slip the date rather than cut, unless the founder reverses.

## Google Calendar track (new — launch must-have, GATE 3)
Full spec: `.planning/specs/google-calendar-integration.md`. Substrate: direct Google Calendar API v3, server-side (Cloud Functions). Two-way · dedicated "Tithe" calendar · per-block stakes (template + override, Settings toggle) · in-flight lock · feeds Starting Schedule (#50).
- **Phase 0 (external, START NOW):** Google Cloud console + scopes + verification submission (Ireland); Calendar privacy clause draft (copywriter) → counsel; website homepage + privacy live (design team).
- **Phases 1–7 (eng):** connect+tokens+Tithe calendar → Google→Tithe sync → Tithe→Google write-back → conflict + in-flight lock → stakes → Starting Schedule seam → polish/revoke/a11y.
- Tasks: #59 (eng epic), #60 (OAuth verification, Ireland), #61 (privacy clause + Limited Use, copywriter/counsel/design).

## Definition of "arrived"
- App live (production payments, all 3 methods). Founder real-money smoke test passed. Website live; essay 1 published. `e2e-money-path.js` green against production ($1 amounts); `firebase functions:log` shows no `mock` fallbacks.
