# Heuristic evaluation of Tithe's interface — evaluator brief (2026-09-20)

You are ONE of four independent evaluators. Do not look for or read any other evaluator's
findings file. Read-only: do not edit app code, build, run, commit, or dispatch subagents. No
desktop automation. You write exactly one file (named in your dispatch).

## What Tithe is
An iPhone-only SwiftUI app (iOS 17+, portrait). A member picks apps, a length of time and a path
(Future, Fitness, Philanthropy); those apps are shielded; ending early sends an amount the member
set beforehand to the destination they chose (their own savings, a movement goal, or a gift).
Read `/Users/irelandmcgill/Tithe/TITHE.md` for what the app really does.

## What ships
The RELEASE build renders the redesign: every `#if REDESIGN_ENABLED` arm, the screens under
`Tithe/Screens/Redesign/`, primitives under `Tithe/Components/Redesign/`, tokens in
`Tithe/Design/TitheDesignSystem.swift`. Judge THAT, not the pre-redesign `#else` arms. Some
pre-redesign screens are still live in Release (for example `Tithe/Screens/SettingsView.swift`,
the cause picker `Screen9C_CharityPicker`, `Tithe/Screens/Paywall/PaywallView.swift` after
onboarding): when you judge one, say it is pre-redesign.

## Evidence
1. Pictures: `/Users/irelandmcgill/Tithe/scratchpad/ux-audit-2026-09-20/sweep/<node>.png` — one
   capture per fixture node (104), iPhone simulator, Debug build, text size 100%, FIXTURE data.
   Node names map to screens in `Tithe/Debug/DebugScreenRouter.swift`. LOOK at the pictures for
   your area (Read tool). A fixture shows a state, not a flow: read the code for what a tap does.
2. Code: cite `file:line` under `/Users/irelandmcgill/Tithe/Tithe/` for every finding about
   behaviour. Never cite a planning doc as evidence of behaviour.

## Do not re-report what is already known or ruled
Skim `/Users/irelandmcgill/Tithe/.planning/FOUNDER-OPEN-DECISIONS.md` rows FD-120 to FD-135 first.
Already known: text size is capped at 100% by founder ruling (Dynamic Type does nothing — record
it ONCE as a ruled trade-off with its cost, do not rank it as a new finding); stand-in
photography; the paywall's open decisions; Watch/calendar/scheduled Fitness starts skip the
Health ask; sign-out does not clear local data; the gift with no return link; the silent
"Commit" when Screen Time is revoked mid-flow. If you find a NEW angle on one of these, say how
it is new.

## House rules that are deliberate, not defects
No celebration (no confetti, no success green, no failure red); an active session screen has no
prominent CTA on purpose; empty modules disappear rather than show zeros; hold-to-confirm (900ms)
for stepping away and destructive acts; no drop shadows; capsule buttons; copy vocabulary
(Member, Shielded, Reclaimed, Carried, Settled). If a house rule itself costs usability, you MAY
say so — as a named trade-off with evidence, not as a violation.

## The framework to evaluate against
Nielsen's ten heuristics (1 visibility of system status, 2 match with the real world, 3 user
control and freedom, 4 consistency and standards — iOS HIG is the platform standard here, NOT
Material 3, 5 error prevention, 6 recognition rather than recall, 7 flexibility and efficiency,
8 aesthetic and minimalist design, 9 recognise/diagnose/recover from errors, 10 help and
documentation); the laws of UX (Hick, Miller/chunking, Jakob, Doherty < 400ms, Fitts, proximity,
aesthetic-usability, peak-end); perceived performance (feedback within 100ms/400ms, indicators
past 2-3s, progress past 10s, optimistic UI, skeletons vs spinners); mobile ergonomics (thumb
zone, 44x44pt targets, 8pt separation, edge margins, 8pt grid); component state contract
(default, pressed, focused, disabled, loading, empty, error); accessibility (colour independence,
VoiceOver labels and order, contrast, Reduce Motion); mobile anti-patterns (overcrowding, mystery
meat navigation, overridden system gestures, form bloat, non-recoverable errors).

## Severity (Nielsen)
0 not a problem · 1 cosmetic · 2 minor · 3 major (fix before release) · 4 catastrophe (must fix
before release). Be calibrated: a 4 strands a member, loses money or data, or blocks the core
loop. Most findings are 1-2.

## Output format (your one file)
A markdown table, one row per finding:
`| # | Heuristic / law | Screen (node or file) | What a member experiences | Evidence (file:line and/or picture) | Severity 0-4 | Smallest fix | Needs a new string? (y/n) | Effort (S/M/L) |`
Then: "What Tithe does well" (5-10 bullets with evidence — these matter; the founder needs to know
what NOT to change), and "What I could not evaluate" (motion, real latency, haptics, hardware).
Aim for 15-30 real findings. No filler. A finding without evidence is not a finding.
