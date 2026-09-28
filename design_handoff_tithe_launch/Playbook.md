# Tithe Playbook

Decisions taken with Ireland across the workbenches (Sept 2026). Binding for every screen in this project, alongside CLAUDE.md. When a rule here and a code string disagree, the screen follows the rule and a red note records the change.

## Files
- Tithe Index: the front door; links every workbench, the Playbook and Findings.
- Onboarding Workbench: Trees 2 to 5, 39 screens tagged to atlas IDs.
- Home Workbench: tab shell, 14 Home states in resolver order (H1–H12 including H2b and H11 Carried), surface grammar legend.
- Session Loop Workbench: Trees 7 to 9 (setup, shield, completion, exit gates, consequences, record).
- Schedule Clarity Workbench: Trees 10 to 11 (Schedule, Clarity, habits).
- Community Settings Workbench: Trees 12 to 13 (Community, Settings, Your data).
- System Surfaces Workbench: Trees 0, 1, 14, 15 (splash, gates, Live Activity, widget, shield, watch, notifications, Home notices).
- Findings.md: behaviour items for engineering and the founder. Copy items live as red notes on the boards.
- atlas/: the unpacked Screen Atlas (source of truth for what the code does).

## Ground and surfaces
- Dark ground #22160C. Surface #2E1F13. Ink #F5F1EA (cream).
- Sessions, Home and all tabs are dark. Board canvas #F1F1EB with #1E1515 text.
- Launch is dark-only (decided 27 Sept). The app does not follow the system appearance setting; no light theme is designed or expected.
- Cells on the surface, no hairline dividers anywhere. Rows are separate cells with 6px air.
- Only glass blue carries a stroke. Everything else separates by tone and space.
- No drop shadows. No middle dots.

## Surface grammar (five treatments, one meaning each)
1. Glass blue (rgba(168,200,230,.2) fill, 1.5px rgba(168,200,230,.7) stroke): the member acts. Primary pills, selections, the reclaimed record cell, the carried track, marked habits, week bars, today marker, Schedule board blocks (time the member chose).
2. Solid surface (#2E1F13): Tithe reports. Context cells, rows, terms, the notice module. Never a call to act.
3. Quiet tone (cream 8%, no stroke): step away. Secondary and dismiss pills: Done, Later, Go back, Try again, Not now.
4. Type only: reflection. Insights, sub lines, dates. No number and no action means no box.
5. Red (#D32929): the shield and its schedule, and nothing else. Accent only: a 3px edge mark on the left of a cell, an icon fill (app tiles in five reds), a toggle fill, a track fill (earn-back). Never a filled widget, never an outline, never money, pending, failure, or a warning. On the Schedule board the blocks are blue; red appears only on the agenda rows that name each rule.

## State is told by label, weight and opacity, never colour
- Verified, open, carried: 100% cream.
- Settled: 85%. Recedes, never celebrated. Quiet-tone Done.
- Pending, attested, not yet, lapsed: 70%.
- Captions and inactive tab labels: 55%. Nothing below 55% on the dark ground.
- Notices: own module, solid surface, medium weight. The sentence is the signal.

## Type scale
- Neue Haas Grotesk Display Pro. Futura tracked caps for eyebrows and tab labels only.
- One number per screen at display scale (64 to 112px). Every other figure 30px or under.
- A headline beside a hero number is 28px medium. Headlines alone are 44 to 52px bold.
- Tab page titles (Schedule, The record, The library) 40px bold; the hero figure beneath is the display number.
- Eyebrows only when the state can't be inferred. "Set your Tithe" only on Terms.

## Chrome
- Tab bar: five Lucide line icons, every label shown. Selected in full cream, others 55%.
- Home header: date only. No mark, no monogram on Home.
- The Tithe icon appears where identity is the point: splash (as the stacked blue lockup, icon over wordmark; the only place the wordmark appears in the app), the completion cover S6, Settings, the Community coming-soon tab (blue), and every surface outside the app (Live Activity, widget, shield card, watch, notification).
- The threshold (O14) is the only sign-in screen: full photo, wordmark centred, no other copy, two actions. Onboarding leads with Create an account; the signed-out re-gate (G2) leads with "Sign in with Apple" carrying the Apple mark, as a glass pill (our grammar, not Apple's black button), with "Sign in with email" as a quiet-tone pill beneath.
- Covers (setup, shield, exits) have no tab bar. Close X top right for flows entered from Home; back chevron top left within a flow.

## Photography
- Full-bleed with an espresso gradient on two kinds of screen: states where nothing is being decided (idle Home, the shield, completion, earn-back) and brand thresholds (manifesto, the threshold, the paywall, Community coming soon).
- In-flow decisions about terms, money or state (outstanding action, pending, settled, unreadable, exit gates, Terms, review, fulfil) get a framed photo or none. Never full-bleed behind a question about money.
- Photos are the life attention returns to. No productivity imagery.

## Navigation and empty states
- Every empty state carries a prominent primary action to the primary state (D2 "Add a schedule", L2 "Start reclaiming", K2 "Take the values quiz"). No dead-end tabs.
- Unreadable is never drawn as empty. "Nothing is lost. It just can't be shown yet." plus a quiet Try again.
- Controls the member can change get a chevron; derived values don't (Length).
- Schedule board: blue blocks for schedules that shield, grey (cream 10%) for calendar events that don't; today's column tinted; named agenda rows with the red mark on schedules and "Shield this" on unshielded events. No Day/Week/Month control.
- Terms (S1): value and slider pinned as a header, rows scroll beneath, CTA pinned at the foot with a fade. Destination as a quiet tappable line above the value. Date and Repeats rows dropped. Calendar card only while a matching event is running.

## Community at launch
- Coming-soon tab: full photo, icon on the photo, "Reclaiming, together.", one glass CTA "Invite a friend" (iOS share sheet), quiet "Copy link", four type-only feature cards.
- Offer is one-way, 14 days free for the friend. Invite count shown only once one exists, count only, never names. A friend joining never interrupts.

## Destructive actions
- Sheets on the dark ground, surface #2E1F13, 28px radius. The reversible choice is the glass pill; the destructive one is quiet tone, rouge (#E8706A) text only for delete. No red fills.
- Settings groups: Your Tithe, Shield, Practice, Notifications, Your data, Account. Rows are cells; values right-aligned at 85%; chevrons only on rows that open something.

## Copy
- Vocabulary per CLAUDE.md: reclaim, shield, redirect, keep, choose, decide. No window, session, owed, unlock, streak, discipline.
- Destinations are named from the record (Chase Savings, Feeding America, 8,000 steps), never the fixed literal "Future".
- Money moves by the member; Tithe checks. "Moved by you", "given by you", "I've made the transfer".
- Durations "2h 30m". Numbers digit-grouped. Comparison only when both months have data, no arrow, no colour.
- Copy verbatim from Ireland where supplied; changed only where it breaks a rule or a fact, and every change flagged in a red note.

## Process
- Draw all states including those hidden under covers on the live route, and say so.
- Founder and engineering items go to Findings.md, not into the screens.
- New trees get their own workbench file. Turns stack newest first in canvas mode.
