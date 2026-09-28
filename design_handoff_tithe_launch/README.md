# Handoff: Tithe iOS app, launch scope

## Overview
Tithe is an iOS app that lets a member shield chosen apps for a chosen time and attach a value (the Tithe) to that time. If they end early, the Tithe redirects to a destination they set: Future (savings), Fitness (movement) or Philanthropy (a cause). This package specifies every member-facing surface for launch: onboarding, Home, the session loop, Schedule, Clarity, Community, Settings, system surfaces (splash, gates, Live Activity, widgets, shield card, watch, notifications) and cross-cutting universal states.

The design was built screen by screen against the Screen Atlas of the existing codebase (build 28). Every screen carries the atlas ID of the code path it replaces or adds.

## About the design files
The `.dc.html` files in `boards/` are design references built in HTML. They are not production code. Recreate them in the existing Swift/SwiftUI codebase using its established patterns. Where the codebase already has a component (tab bar, pill button, cell), extend it to match the spec rather than adding a parallel one.

Open `boards/Tithe Index.dc.html` in a browser for the front door. Each board is a canvas: pan and zoom. Every screen is a 402×874 frame (iPhone 15/16 Pro logical points) with its atlas ID beside it and red-dot notes beneath explaining any change from current code.

## Fidelity
High fidelity. Colours, type sizes, opacities, radii, copy and spacing are final. Photography is the member's own placed imagery and is final for launch except where noted in Assets.

## Reading order
1. `Playbook.md`: the rules. Read first; every screen follows it.
2. `Findings.md`: behaviour decisions and open items for engineering, grouped by tree. Items marked as launch blockers need an owner.
3. Boards in this order: Home, Session Loop, Onboarding, Schedule Clarity, Community Settings, System Surfaces, Universal States.
4. `atlas/`: the unpacked Screen Atlas, what the code does today. Reference only.

## Screen inventory (140 screens)

**Onboarding (Trees 2 to 5, 39 screens)**: 01–05 manifesto beats; 06 Thesis; 07 Problem; 08 Tagline; 09 How it works; 10 What do you value; 11–13 Nothing is lost (per path); 14–16 Your Tithe (per path); 17–21 Audit; 22 The threshold (sign-in); 23 Screen Time; 24 Notifications; 25 Apple Health; 26 Permissions checklist; 27 What gets shielded; 28 Set your Tithe; 29 Where does your Tithe go; 30 Which account; 31 Link consent; 32 Linked; 33–34 Fitness measure and amount; 35 Which cause; 36 Paywall; 37 A few questions; 38 Your schedule; 39 Enter.

**Home (Tree 6, 14 states, resolver order)**: H1 Screen Time off; H2 Complete transfer; H2b The 7 days passed; H3 Active; H4 Starting soon; H5 Came back to you; H6 On its way; H7 Settled; H8 Upcoming; H9 Unreadable; H10 Empty; H11 Idle; H11 Carried; H12 Carried alert. Precedence is fixed in the Playbook: shield failure > outstanding member action > active > starting soon > newly reclaimed > transfer status > relevant upcoming > default. Only one state renders; the resolver picks the highest that applies.

**Session loop (Trees 7 to 9, 28 screens)**: S1 Terms (+S1h Health variant); S2 Where it redirects; S3 Review; S5 Shield; S6 Reclaimed; S7 Keep this shape; E1–E3 exit gates; E4 Future / Philanthropy; E5 Gift not completed; E6 Fitness decision; E7 Earn back; E8 Carried / Settled / Passed; E9 Shield alert; B4 Fulfil (linked, not linked, Philanthropy, checking); B7 Ledger (full, empty, unreadable); B8 Settle another way.

**Schedule and Clarity (Trees 10 to 11, 18 screens)**: D1 Week board; D2 Nothing scheduled; D3 Calendar access off; D4 Unreadable; L1 The record; L2 Empty; L3 Unreadable; L4 Audit; K1 Habits; K2 Nothing chosen; K3 Unreadable; K4–K6 Quiz; K6p Proposed; K7 Library; K8 Write your own; K9 When.

**Community and Settings (Trees 12 to 13, 24 screens)**: M0 Coming soon; M0b After invites; M1 Members this week; M2 Quiet; M2u Unreadable; M3 Piece; T1 Settings; T2 Schedules (+empty, new); T9 Where it goes (+cause, Fitness goal); T10 Monthly standard (+remove); T11 Checking account; T12 Remove linked; Sign out; Delete account; Delete failed; Your data; T15 Audit history; T17 Time reclaimed; T18 Legal. M1, M2, M3 are post-launch (feed); launch ships M0/M0b only.

**System surfaces (Trees 0, 1, 14, 15, 27 screens)**: G0 Splash; G1 Storage; G2 Sign in again; G2e Email sheet (create, sign in, refused, reset sent; added 28 Sept, opened from 22 and G2); G3 Paywall again; G5 Screen Time gate; G6 Revoked mid-session; X1 Live Activity (Lock Screen, Dynamic Island, compact); X2 widgets (rectangular, small, inline); X3 shield card (in session, scheduled, Fitness); X6 watch (ready, reclaiming, reclaimed, not set up); X7 notifications (complete, reminder, summary, trial, lapsed); R6 Refused start; R7 Reversed.

**Universal states (cross-tree, 7 screens)**: U1 Home, Screen Time revoked; U2 Active, Screen Time revoked; U3 Active, offline; U4 Clarity, Health revoked; U5 Community first day; U6 Your Data unreadable; U7 Transfer pending, offline. Note: U2 and G6 cover the same event; U2 is the in-app screen, G6 the gate that fires on return. Implement U2 as the resolved state and G6 only if the app was backgrounded when access was revoked.

## Design tokens

Colours
- Ground `#22160C` (every app screen)
- Surface `#2E1F13` (cells, rows, notice module, sheets)
- Ink cream `#F5F1EA`
- Glass blue fill `rgba(168,200,230,0.20)`, stroke `rgba(168,200,230,0.70)` 1.5px
- Quiet tone `rgba(245,241,234,0.08)`, no stroke
- Red `#D32929` accent only: 3px left edge mark on a cell, app tile fills, toggle fill, earn-back track. Never a filled container, outline, or money/warning colour.
- Rouge `#E8706A` text only, on destructive confirms
- Brand blue `#A8C8E6` for the icon on dark
- Board canvas (not in app) `#F1F1EB` / `#1E1515`

Opacity (state is told by opacity, never colour)
- 100% verified, open, carried, selected tab
- 85% settled, right-aligned Settings values
- 75% sub lines under a hero
- 70% pending, attested, not yet, lapsed
- 55% captions, inactive tab labels. Floor: nothing below 55% on the ground.

Type: Neue Haas Grotesk Display Pro (Bold 700, Medium 500, Roman 400). Futura PT / Futura Cyrillic Medium for tracked-cap micro labels only.
- Display number: 112px Bold, letter-spacing −0.045em, line-height 0.92 (shield clock); 80px Bold, −0.04em, 0.95 (reclaimed figure, tithe amount); 64px on watch/widgets.
- Headline alone: 44px Bold, −0.03em, line-height 0.98
- Headline beside a hero number: 28px Medium, −0.02em
- Tab page title: 40px Bold, −0.03em; Settings/Clarity subpage title 34px Bold
- Cell figure: 30px Bold, −0.02em, line-height 1; cell row value 26px Bold
- Body / sub line: 20px or 19px Roman, line-height 1.35
- Row label: 17px Medium; row value 15px
- Pill label: 17px Medium; secondary text link 16px Medium at 70%
- Notice line: 15px Roman, line-height 1.4, 70%
- Caption / cell label: 14px at 60%
- Eyebrow: Futura 12px, letter-spacing 0.16em, uppercase, 85%
- Tab label: Futura 11px, 0.12em, uppercase
- Status bar: SF Pro Text 16px Semibold (system)
- One number per screen at display scale. Everything else 30px or under.

Spacing and shape
- Screen padding 28px horizontal; 24–28px bottom above the tab bar
- Content top: 150px on text-led states; 96–110px under a page title; photo states start the photo at 0
- Vertical gap between stacked modules 22px; between cells in a grid 12px; between rows 6px; sub line under a hero 4px
- Pill height 56px (primary and quiet), 44px for text links, radius 999px
- Cell radius 18px, padding 18px; framed photo radius 22px; sheet radius 28px; phone frame 40px
- Tab bar 92px tall, 12px top padding, five columns, 24px Lucide icons at 1.5px stroke, 6px icon-to-label gap
- Red edge mark: 3px wide, radius 3px, inset 14px top and bottom
- No hairlines, no drop shadows, no middle-dot separators

Photography
- Full-bleed hero heights: 430px on session states, 470px on Community, full-screen on thresholds
- Scrim over full-bleed: `linear-gradient(180deg, rgba(34,22,12,0.6) 0%, rgba(34,22,12,0) 28%, rgba(34,22,12,0) 55%, #22160C 100%)`; hero text block overlaps the photo bottom by 56–70px
- Threshold scrim (G2/G3): flat `rgba(34,22,12,0.38)` plus top 140px and bottom 320px gradients
- Framed photo (decision states): 150px tall, radius 22px, `object-fit: cover`

## Interaction and behaviour
- Motion: calm. 140–420ms, ease-out. Fades and short translateY. No bounces or springs. Respect Reduce Motion.
- Pills: press deepens fill slightly, no scale. Glass pill is the only stroked element on any screen.
- Home resolver: see Findings "Tree 6" for the dead-state and duplicate-trigger fixes required before the drawn states match the live route.
- Covers (S1–S7, E-gates, B-flows) hide the tab bar. Close X top right when entered from Home; back chevron top left inside a flow.
- Reframe/crop of photos is not a member feature; hero images are fixed assets.
- Every empty state has one primary action to the primary state. Unreadable is never drawn as empty: "Nothing is lost. It just can't be shown yet." + quiet Try again.
- Offline during an active shield is not an error (U3). Offline transfers queue (U7).
- Copy is verbatim from the boards. Do not paraphrase; the vocabulary is governed (reclaim, shield, redirect; never window, session, owed, streak, discipline).

## State model (minimum)
- Member: subscription status (trial, active, lapsed), permissions (screenTime, health, notifications, calendar), linked account (none, attested, verified), paths in use (future, fitness, philanthropy), monthly standard (optional).
- Session: none | scheduled(start) | active(start, end, shieldedApps, tithe, destination) | endedEarly(tithe, destination, transfer: pending|attested|verified|settled) | reclaimed(duration).
- Fitness obligation: open(carried, target, unit) | settled.
- Record: reclaimed this month, prior month (comparison only when both exist), ledger entries, audit history.
- Reachability per source: history, community, bank, health. Each drives its own unreadable state independently (U4, U6).

## Assets
All assets live under `boards/assets/` (one level down, beside the boards that reference them).
- `boards/assets/photos/user-*.webp`: member-supplied photography, final (47 files). Slot-to-file map in `boards/assets/photos/user-map.json`.
- `boards/assets/photos/*.png`: brand campaign stills used on G2 and as fallbacks; replace M1a–c/M3 stand-ins post-launch.
- `boards/assets/tithe-icon-blue.svg`, `tithe-icon-cream.svg`, `tithe-wordmark-cream.svg`: brand marks. Wordmark appears only on the splash lockup and the threshold/re-gate.
- Icons: Lucide, 24px, 1.5px stroke, line only.
- Fonts are licensed and self-hosted by the brand; not included here.

## Known duplicates and stand-ins
- S5 and E7 currently reuse Home photos H4 and H6. Acceptable for launch; different frames preferred.
- G2 uses a campaign still by choice.
- H3 and H5 never render on the live route today (covers sit on top); drawn for completeness, see Findings.

## Screenshots
`screenshots/` holds one PNG per screen at 2x (804×1748 for phone frames; native size for Live Activity, widgets, watch and notifications), grouped by board and named by atlas ID. Tall images (H11 Idle full, L1, M0, M1, T1) are intentional full-scroll captures.

## Files
- `boards/Tithe Index.dc.html` and seven `*Workbench.dc.html` boards, plus `support.js`, `image-slot.js`, `.image-slots.state.json` (crop offsets) which the boards need to open.
- `Playbook.md`, `Findings.md`, `Design Rules.md` (vocabulary and composition law).
- `atlas/` reference dump of current code behaviour.
- `boards/assets/` as above.
