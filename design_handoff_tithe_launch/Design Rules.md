# Tithe — binding design rules (from UI Flow & Product Design Specification, build 28, Aug 2026)

Full spec supplied by Ireland in chat, Aug 2026. These rules govern every Tithe surface in this project.

> **Superseded lines (28 Sept 2026).** Where this document and `Playbook.md` disagree, the Playbook wins. Four lines below are retained verbatim from the Aug spec but are no longer in force:
> 1. Home idle sub line "Set a window for what you want to keep." — "window" is banned; the board copy on H11 is authoritative.
> 2. Screen Time copy "Tithe needs Screen Time access to protect your window." — same; use the board copy on 23 / G5.
> 3. "Elevation via surface tone/hairlines/spacing" — no hairlines anywhere at launch; separation is tone and space only.
> 4. "Light and dark" under universal states — launch is dark-only; no light theme is designed.
> Every string in the app comes verbatim from the boards, never from this file.

## Vocabulary (canonical)
- User → **Member**. Committed money/movement → **Tithe**. Apps made inaccessible → **Shielded**. Time returned → **Reclaimed** (never "held").
- **"Window" is retired from all member-facing copy (Aug 2026 migration).** Do not replace it 1:1 with a new universal noun (session, block, period, commitment, terms). Rewrite around what the moment is about: **time / time to reclaim** (duration being chosen), bare time ranges (schedule), **start reclaiming / reclaiming** (beginning/active), **N left to reclaim** (remaining), **end early / end now** (early exit — the member acts; "the window" never ends itself), **reclaimed** (completion — the hero is what was gained), **Schedule / Upcoming / History** (headings). "Session" only as a rare grammatical fallback. Favor: attention, time, worth, reclaim(ing/ed), redirect, shield, keep, choose, decide. North star: "Decide where your attention goes. / And what it's worth." If a phrase sounds like calendar software or rule enforcement, rewrite it.
- Open Fitness obligation → **Carried**. Fulfilled → **Settled** (visually recedes, never celebratory).
- Paths: **Future** (finances) → **Fitness** (movement) → **Philanthropy** (charity). Equal peers, ALWAYS in that order when shown together. Never "Giving", "your body", "a greater purpose".
- Banned language: failure, winning/losing, punishment, fines, streaks, discipline, guilt, "owed".
- **Tithe = the value attached to attention, never the time period.** "You set the Tithe. You reclaim the time." "Set your Tithe" only at amount selection; "Your tithe" for the chosen value / review screens; "Take/Claim your Tithe" reserved for brand language, never core UX.

## Voice law
Acknowledge the act, never judge the person. "7,000 of 10,000 steps delivered." not "You only completed 7,000 steps." No cheering, no scolding. Completion is not celebrated over carrying.

## Honest numbers
No number the product can't truthfully compute. No zero-value destinations ($0 Philanthropy), no invented standards/averages/conclusions. Absence beats false completeness. Distinguish "nothing open" from "can't read history" (unreadable state ≠ empty state). Distinguish **attested** from **verified** (Plaid) — never imply verification early.

## UI composition laws
- Copy only to: communicate state, enable action, explain terms, show value. Remove any line the member wouldn't miss.
- Typography > spacing > widget boundaries > icons > copy for hierarchy. Numbers carry the display weight.
- **No middle-dot separators anywhere.** No punctuation-dense metadata strings — separate concepts with layout.
- Eyebrows only when the state can't be inferred (TRANSFER PENDING yes; SHIELD ACTIVE no).
- Empty modules disappear; no zero-filled dashboards; Home gets shorter with less to show.
- Cards only for true conceptual units. Icons only for recognition. Pill buttons standard. Elevation via surface tone/hairlines/spacing — no drop shadows (one sanctioned exception).
- Numbers digit-grouped; durations "2h 30m".

## Home (Tab 1)
- Hierarchy: NOW → RECORD → CONTEXT (priority, not visible labels).
- State precedence: shield failure > outstanding member action > active session > starting soon > newly reclaimed > transfer status > relevant upcoming session > default entry. Carried Fitness standing sits high but below critical failures.
- Default idle: "Your time is still yours." / "Set a window for what you want to keep." / [Set the terms]. No redundant View-schedule link.
- Active session: calmer, no prominent CTA. Headline + big time remaining + terms cells (14 apps / shielded; $25 / Future if ended early) + View terms.
- Reclaimed time is the dominant persistent metric: "42h 18m / reclaimed this month"; comparison only when both months have data; no red/negative treatment.
- Monthly standard only if real; visually subordinate to reclaimed time (not a heavy card).
- WHERE IT REDIRECTS heading kept; only used paths; native units for Fitness (steps/calories/minutes/workouts — never dollars or scores); pending vs verified separated.
- One Clarity insight max; module absent when no meaningful data.
- Visual rhythm: Act I editorial image (hero + reclaimed metric) → Act II solid surface (standing, redirects, utility) → Act III reflective (insight, contextual upcoming). Photography = the life attention returns to; no productivity clichés.

## Tabs
Home · Schedule · Clarity · Community · Settings. Sessions dark and immersive. Community = presence not performance (no leaderboards). Settings gains a "Your Data" transparency section (Oura-style).

## Screen Time copy
"Without it, nothing holds" is retired → "Tithe needs Screen Time access to protect your window."

## Universal screen states to design against
Empty · Unreadable · Permission denied · Carried · Settled · Light and dark.

## Type & palette
Neue Haas Display (Bold/Medium/Roman); Futura Cyrillic for genuinely useful tracked-cap micro labels only. Palette anchors: espresso, cream, bone, paper, baby blue, oxblood/rouge. No auto red-negative/green-success.
