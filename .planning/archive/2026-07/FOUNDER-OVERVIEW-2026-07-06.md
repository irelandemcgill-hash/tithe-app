# Founder Overview — July 6, 2026

*Everything that happened today, in plain language: what shipped, what went live, what was
decided, what was deliberately left alone and why, and what's on your desk next. Written to be
read top to bottom in ten minutes. Deep detail lives in the linked documents; nothing here
requires them.*

---

## The day in one paragraph

Your six confirmations were executed, the Apple Watch app went from "brief" to running on a
paired simulator, the Dwolla kill-switch went from "runbook item due Friday" to **deployed and
verified in production**, the counsel pack was corrected before its handoff so your lawyer
analyzes the product you actually built, four founder-facing risk documents were drafted (one
already sent — your Dwolla escalation), the competitive-intelligence brief was written, and a
privacy improvement you approved (Dwolla never hears about charity members) is in the code.
The test suite grew from 397 to 417 tests and was green at every gate. Everything is pushed.

*(A parallel work-session ran alongside this one today and kept its own log — see
`FOUNDER-OVERVIEW-2026-07-06-EVENING.md` for the money-rail adversarial review, the community
coming-soon decision, and the tithe-site work. This document covers the confirmations → Watch
→ Dwolla-risk → kill-switch arc.)*

---

## 1. What is now live in production (deployed today)

The backend was deployed to Firebase (`tithe-app-192e5`) — the first deploy carrying today's
work, and it included one surprise with real consequences:

- **The savings kill-switch is live and verified.** The two money functions
  (`createDwollaCustomer`, `initiateDwollaTransfer`) now refuse when the switch is off, and
  the new `getLaunchConfig` endpoint answers the app. I called it in production after deploy:
  it returns `savingsEnabled: true` — the fail-open default, exactly as designed. **Nothing
  changes for any member until you deliberately flip it.**
  - **To flip it (when/if the Jul 25 branch requires):** Firebase console → Firestore →
    create doc `config/launch` → field `savingsEnabled` = `false`. Flip back the same way.
    Money stops server-side even for members on old builds; the savings card disappears from
    onboarding on current builds.
- **The Dwolla webhook handler had never been deployed — now it is.** Today's deploy *created*
  `dwollaWebhook` in production (everything else was an update). The settlement-status
  hardening we built earlier assumed this endpoint existed; it didn't until today.
  - **One action for you, when Dwolla production lands:** register the webhook URL
    (`https://us-central1-tithe-app-192e5.cloudfunctions.net/dwollaWebhook`) in the Dwolla
    dashboard/API so transfer-status events actually flow.
- Also riding the deploy: the money-path hardening approved earlier today (velocity slot
  reservation, required session IDs, idempotent-retry customer creation) and the launch-config
  read. All of it was founder-approved code; none of it changes member-visible behavior.

## 2. The watch is real

`TitheWatch` exists as a full watchOS app target, embedded in the iPhone build, **booted and
verified on a paired Apple Watch Series 11 simulator** (the Simulator app was left open on
your Mac so you can see it).

- **On the wrist:** the TITHE wordmark, 15/25/45-minute pills, and Begin. In session: a live
  countdown with your stake line beneath it ("$25 to the house if you break early").
- **The phone stays the only authority.** The watch mirrors state and can *request* a start —
  the request lands on the phone and follows the exact same path as tapping Begin on the
  Dashboard. Begin stays disabled on the watch until the phone reports a saved app selection.
- **Deliberate refusals:** no notifications, no pause, no celebration, no money surfaces on
  the wrist.
- The first live boot caught (and fixed) a background bleed; a circle-safe placeholder icon
  was added so **TestFlight uploads will never block on the watch app** — with a one-line
  replacement spec left for Daniel.
- The device-QA runbook gained a paired-Watch leg: begin from the wrist, watch the mirror.

## 3. The privacy improvement you approved

**Dwolla now learns about a member only if that member chooses the savings path.** Previously,
every new sign-up silently created an unverified Dwolla customer (name + email) — even
charity-only members, even people who never finished onboarding. That call is gone; the KYC
screen's own submit is now the single creation point (it already handled first-touch
creation). Money architecture and data architecture now match: choose charity or wellbeing,
and Dwolla never hears your name.

*Loose end, deliberately parked:* members who signed up on earlier TestFlight builds already
have legacy customer records on Dwolla's side. Cleaning those up belongs to the
account-deletion work that is **gated on counsel's Q2 answer** — untouched by design.

## 4. The counsel pack is now true (correct before Jul 13)

Chasing your charity-rail question surfaced that the pack contradicted itself — and the
*money-transmitter question (Q1)* was asking counsel to analyze "charity sends on Dwolla,"
a product that doesn't exist. Corrected across five files with a visible, dated correction
log (silent fixes would undermine counsel's trust in the rest):

- Q1 rescoped to **me-to-me only**; charity described as Every.org's own checkout with Tithe
  never in the flow of funds.
- The privacy draft's Dwolla clause now opens: *"Dwolla is used only for the savings and
  investment redirect — if you choose the charity or wellbeing paths, no information about
  you is shared with Dwolla."*
- The compliance matrix and the stale June 3 checklist were corrected to match.

## 5. Four documents drafted (status of each)

| Document | Where | Status |
|---|---|---|
| Dwolla escalation email | `.planning/risk/DWOLLA-ESCALATION-EMAIL.md` | **You sent it.** Watching for a named contact + committed date. |
| Moov scoping call sheet | `.planning/risk/MOOV-SCOPING-CALL-SHEET.md` | **Intake submitted.** Sheet ready for the call; the one gating question is written me-to-me confirmation. |
| Counsel cover email | `.planning/risk/COUNSEL-PACK/COVER-EMAIL.md` | Ready — fill counsel's name + your phone, send ~Jul 13 with the pack. |
| Jul 25 options memo | `.planning/gtm/DWOLLA-BRANCH-OPTIONS-MEMO.md` | Drafted 18 days early. Opens with the now-proven fact that a Dwolla slip still leaves **charity + fitness** (not fitness-only). Refresh checklist at the bottom for Jul 24. |

Also on Moov, since you asked: full switch-now risk analysis was delivered in conversation —
short version: verify me-to-me in writing and start their underwriting clock before writing a
line of code; Moov's value today is leverage and insurance, not a migration.

## 6. Competitive intelligence brief (new, in the repo)

`.planning/research/COMPETITIVE-INTELLIGENCE-BRIEF.md` — the decision layer over the two
research documents compiled this morning (16 competitor briefs + the behavioral-science
review, ~90 sources). The five governing insights, in one line each:

1. **The empty cell:** hard, verified consequence in a luxury register has no occupant — and
   *nobody* routes forfeited money to the member's own future.
2. **Take-up, not efficacy, is the game:** presentation moves stake-acceptance ~6×;
   consequence-engagement is *the* deciding metric; fitness is the honorable on-ramp.
3. **The category's churn reasons are your banned list, item for item.**
4. **The flagship consequence is scientifically unproven — own it:** protect the sting in
   copy (never "win either way"), and instrument it: your data becomes the first evidence in
   the world.
5. **The existential threat is Cupertino, not competitors** — mitigated by the counsel pack,
   documented precedent, and (as of today) the deployed kill-switch.

Includes ranked opportunities and threats with watch-triggers, and the feature/positioning/
GTM implications. Notably: the research *validates* what shipped this week (destination
naming, the Watch, predictive friction) and asks for nothing new to be built.

## 7. Under today's blanket grant — what I implemented, and what I deliberately did not

You granted permission for founder-gated territory. Judgment calls, each with its reason:

**Implemented:**
- **The production deploy** (§1) — the named founder-gated action; executed with pre-checks
  (auth, project, runtime) and post-deploy verification.
- **Predictive friction, minimal version.** The staged intelligence engine now speaks its one
  permitted line on the begin-focus card — *"This hour has been hard to hold."* — and only
  when the member's own history shows an **elevated** break risk for this weekday+hour
  (silent below 10 total / 3 in-context sessions; silent at low/moderate; on-device only).
  It describes; it never blocks, never advises, never touches the stake. The line is flagged
  **pending CMO** like all new copy. Three new tests pin the speak-only-at-elevated rule.

**Deliberately not implemented (these gates weren't founder-permission gates):**
- **The subtitle** — you explicitly held it this morning; a blanket grant doesn't overturn a
  same-day explicit hold. All three candidates remain live in the listing doc.
- **deleteAccount purge** — gated on counsel's Q2 *legal* answer, not on your permission, so
  I didn't guess either direction. (The evening session subsequently landed the engineering
  *seams* for both directions — the Calendar-token purge fix and an ACH retention-hold behind
  a single constant — so counsel's answer becomes a one-boolean flip. The legal question
  itself remains open, correctly.)
- **Annual Account / time-restitution surfaces** — their own spec gates them on a product
  debut decision (app-only vs. app+print) and on Daniel's Clarity handoff. Wiring pages into
  his in-flight surfaces would collide with the redesign. Engines remain built and tested.
- **The old "ios-clean" list, re-adjudicated against July reality:** the DEBUG hooks are
  `#if DEBUG`-fenced (they ship nothing in Release) *and* they power the device-QA runbook
  you'll run before submission — removing them would break your own QA to satisfy a stale
  checklist. The orphaned audit-swipe files are already gone (zero references). The orphaned
  `.intent` enum case stays by prior explicit decision: onboarding progress is persisted by
  rawValue, and removing the case would corrupt saved position for existing TestFlight
  members. Nothing on that list survives contact with the current codebase.

## 8. The dates ahead

| Date | What |
|---|---|
| **~Jul 13** | Counsel returns → send the cover email + corrected pack. Q1 ideally answered before Jul 25. |
| **Jul 22** | Daniel checkpoint: Clarity handoff in hand, or the redesign rungs come off the launch build (config decision, per runbook). |
| **Jul 24** | Finalize the options memo (refresh checklist inside it). |
| **Jul 25** | Gate-1 decision — yours alone. Now a config decision: the switch is deployed. |
| **Jul 28 EOD** | Code freeze. |
| **Aug 10** | Arrival. |

## 9. State of the build

- Branch `ui-ux-audit-polish`, everything committed and pushed.
- Suite green at every gate today; final: **417 tests, 0 failures, 4 skipped**.
- Build number 11. A parallel work-session also landed improvements today (wellbeing copy
  sweep, money-path hardening F1–F6 + the R3 authorization guard, a session-priority lock,
  activation-milestone instrumentation, a kept-session review-prompt gate, community
  un-shipped behind a coming-soon, and a "Kept." beat on the watch) — the final suite gate
  covers the fully merged state, and its own overview is the `-EVENING` document.
- Handoff files (`.planning/HANDOFF.json`, `.planning/.continue-here.md`) are current for
  any fresh session to resume from.

*Prepared by Claude (Fable) — every claim above is verifiable in the cited files, the git
log, and the deployed endpoints.*
