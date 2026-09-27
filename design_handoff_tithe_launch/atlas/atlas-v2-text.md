

==================== cover-how-to-read-this.html ====================
Tithe Screen Atlas
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tithe Screen Atlas
The UI/UX flowchart of the whole app, every screen and every variant, on the arm that ships.
 Written 2026-09-26 against
redesign-2026-09
 at
96c175c6
 (code last changed at
fa6aa4a
, 2026-09-20). Read-only: no code, string, or pixel was changed to make this document.
How to read this
Source of truth is the redesign route
 (
REDESIGN_ENABLED
 on, which is the Release configuration:
Tithe.xcodeproj/project.pbxproj:3238,3294
). Screens live in
Tithe/Screens/Redesign/
, routing in
Tithe/Screens/Redesign/Integration/
. The legacy flag-off screens are not charted. Where the redesign route still presents a legacy view (a Plaid sheet, a legal page, a schedule editor), the node says so.
Every node cites the code
 (
file:line
) that draws it and the code that routes to it, per the sourcing rule in
/TITHE.md
. A claim marked
not verified
 was not confirmed in code this session and should be treated as a question, not a fact.
Staged, not landed
 marks a branch that exists but is not on the lane. It is drawn dashed. Nothing dashed ships on 2026-09-28 unless the founder converts it.
Each node carries four things:
 what the screen does, what is on it (headline and primary action quoted verbatim from code, the rest described), the variants the code can produce, and what the member should understand on leaving it. The last is judged against the three-question test (where am I, what is my state, what could I not infer) and the design law (
.planning/design/design-law.md
), with onboarding and brand language exempt from critique but not from truth.
Trees.
 The master map shows how the trees connect. Each tree then gets its own diagram and its own node list. Solid arrows are member actions. Dotted arrows are automatic (a timer ends, a gate fails, the OS revokes a permission).
Copy register.
 Strings are quoted as they sit in code. Their register status (
final
,
proposed
,
derived
) is in
.planning/audits/2026-09-14-copy-and-docs-audit/copy-register.csv
; this atlas does not restate it per line.
Legend
Mark
Meaning
Rounded box
A screen the member sees, or a distinct state of one
Hexagon
A gate the code decides without asking (permission, subscription, flag, saved position)
Cylinder
A system surface outside the app window (shield, Live Activity, widget, Watch, notification)
Dashed border
Staged or proposed, not on the lane
Solid arrow
The member acts
Dotted arrow
The system moves them (time runs out, a return link fires, a permission is revoked)
The principles each node is judged against
Home is a current-state surface.
 It answers, in order: what is happening now, what has accumulated, what is relevant next. Empty modules disappear.
Once a decision is active, the interface settles.
 An active session has no prominent action.
Acknowledge the act, never judge the person.
 No celebration, no scolding, no red for failure or green for success. Silence after an act is a defect.
Truth before reassurance.
 The interface never implies more certainty than the system has. Absence and unreadability are different screens.
Value stays in its native unit.
 Dollars for Future and Philanthropy, steps and minutes for Fitness. Paths are always Future, Fitness, Philanthropy, as peers.
Ask for a permission only when its value is clear, and say what Tithe does not do.
 Denial gets an explanation of the limit, not pressure.
Vocabulary.
 Member, Tithe (the value, never the time), Reclaimed, Carried, Settled. "Window" is retired.


==================== findings-for-the-founder.html ====================
What this atlas surfaced
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
What this atlas surfaced
What this atlas surfaced
Every item below was read from code this session and is a
finding, not a fix
. The founder converts findings; the money path, the session engine, and every member-facing string are gated. Items already carried in
FOUNDER-OPEN-DECISIONS.md
 are named by their FD number. Grouped by what they cost the member.
Copy that states something the code does not do
E4 "Tithe is watching for it." before any claim exists; nothing is watched until "I've made the transfer" (Tree 8).
O16 "That is all Tithe will ever send you" / "No reminders. No encouragement. No streaks." against twelve scheduled local notifications (Tree 14, X7), and its own denial line that promises reminders.
H6 "Your bank confirms within two business days"; the window is seven days, checked once per foreground (Tree 9).
B8 "Settled now, to a cause of your choosing." where both cards only dismiss (Tree 9).
H2, H7 "to Future", "Complete transfer", "reached Future" fixed for Philanthropy records too (Tree 6).
G5 "was turned off" for a member who never granted; "Not now" is a no-op (Tree 1). G6 "Your membership was suspended" (task #110).
E8 "Carried. The movement is open." shown when nothing is carried (discharged, no goal, Health unverified, shield restore failed) (Tree 8).
E8c "The two days passed." shown at the original session end, with "2 days remaining" under it (Tree 8).
P4 consent "30 day look back" against the 7-day-plus-grace witness rule; P4 CTA diverges from the counsel-locked string (Tree 3). T12 "authorization for Tithe to debit your account" (Tree 13).
O7, O8 "$25" literals; P5 "Chase Checking, ending 4289" literal; C1 "$6.67 a month" literal; O9 "Four questions" (Trees 2 to 4).
D1 source label "Calendar" for a grid of focus schedules; D4 "calendar" for the schedule store (Tree 10). L1 "redirected this week" is total time (Tree 11). O18 "Shield only"; "later in your profile" where Settings has no Screen Time or Health row.
M1 "Share" row is not a control (Tree 12). K10 offers a switch that cannot be turned on (Tree 11). A1 listing promises a shield button and quote that do not exist (Tree 0).
Paths with no way forward or back
B4 not-linked: "Link the account you put it into." with no route to Plaid from the obligation; the only link surfaces are in Settings (Tree 9).
M3 piece reader: navigation bar and tab bar hidden, no drawn back, Share hidden with the bar; swipe-back not verified (Tree 12).
D2: nothing scheduled and no pointer to where a schedule is made (Tree 10).
X6 Watch: a refused start gives no feedback (Tree 14).
Behaviour to decide, some already staged
E6 the redesign Fitness exit screen is unreachable on a real exit; the shipped view shows every time and reads "Second early exit this week." on the first break. Staged: FD-139(b) or FD-140(b), mutually exclusive (Tree 8).
R3 kill on the Fitness decision resumes the session with shields down. Staged: FD-140(a) (Tree 15).
A gift killed within five minutes leaves no record; a gift whose return never fires stays outstanding forever. FD-130(b) (Tree 8).
S3 an engine refusal after the slide leaves the phase at setup, not idle; the paywall gate keys on idle (Tree 7). X6 no subscription check on a Watch start (Tree 14).
X2 early-exit hours count as reclaimed in the widget; deletion does not reload it (Tree 14).
S1 the app selection is deleted after every session, so every setup reopens the picker (Tree 7). Three different "shielded" counts across S1, S3, and H3.
T13, T14 a second habits list and quiz with different rules (no unmark, 2 to 4, FD-79 not applied) coexist with Tree 11 (Tree 13). S7 presets are saved and nothing on the route reads them (Tree 7).
Two members on one device: sign-out purges nothing. FD-130(a), parked.
Verify on hardware on the 2026-09-24 walk
 (all read from code, none run): the exit cover and shield cover stacking during unlock (S5); the shield cover when Home is not the selected tab; the Live Activity at the scheduled end with the app closed; the piece reader swipe-back; the paywall's first-render headline; universal links on a fresh install.


==================== the-master-map-flow.html ====================
The master map — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
The master map
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tree 0 · Before install
Tree 1 · Cold start gates
Tree 2 · Onboarding spine
Tree 3 · Path branches
Tree 4 · Paywall, schedule, enter
Tree 6 · Tab shell and Home
Tree 7 · Start reclaiming, active, complete
Tree 8 · End early
Tree 9 · Obligations and ledger
Tree 10 · Schedule tab
Tree 11 · Clarity and habits
Tree 12 · Community
Tree 13 · Settings
Tree 14 · Shield, Live Activity, widget, Watch, notifications
Tree 15 · Interruptions and returns
Tree 5 · Leaving onboarding early
returning member


==================== the-master-map-notes.html ====================
The master map — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
The master map
Sixteen trees. Read left to right: a person who has never heard of Tithe becomes a member, sets terms, reclaims time, and either keeps the whole block or ends early and settles what they said they would. System surfaces sit outside the phone's app window and are drawn as cylinders.


==================== tree-0-before-install-flow.html ====================
Tree 0. Before install — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 0. Before install
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
A1 App Store listing
A2 Install and first open
A3 Invite link app.takeyourtithe.com/invite/token
A4 takeyourtithe.com (Canva site, tithe-website agent)
Tree 1 · Splash


==================== tree-0-before-install-notes.html ====================
Tree 0. Before install — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 0. Before install
There is no in-app surface here, but the member's first premise is built here, so it is on the map.
A1
 App Store listing
Does.
 States the premise before the member has the app: attention has a price, the member sets it, the value goes where they decided. This is where "You set the Tithe. You reclaim the time." first lands.
State today.
 The tracked listing file carries its own banner "STALE, DO NOT SUBMIT (marked 2026-09-19)" (
AppStoreMetadata.md:1
). It still describes a rotating quote and a "Take My Tithe" button on the shield (
:153,162,301
), a friends list and invites (
:123-124,139
), and Dwolla (
:117-119
); none of those exist in the code (Tree 14, X3; Tree 12). The listing decision sheets in
.planning/brand/app-store/
 are DRAFT and are not quoted here. There is no complete description, no What's New, and no Support URL as of the 2026-09-21 status.
Member understands.
 Should leave with: what a Tithe is, the three destinations as equal peers, that Tithe never holds the money, and that revenue is the subscription. Anything the listing promises that the app does not do is a Review risk and a trust defect.
A2
 Install and first open
Does.
 Launch. Nothing is shown before the splash.
Deep links that can bring a member in.
 Universal links on
app.takeyourtithe.com
 for
/invite/*
 and
/oauth
 (
Tithe/Tithe.entitlements:11-14
;
backend/public/.well-known/apple-app-site-association:6-7
). An invite token is stored and then never read (
Tithe/TitheApp.swift:448-456
; parked,
:721-726
), so an invited person sees the same cold start as anyone else.


==================== tree-1-cold-start-gates-flow.html ====================
Tree 1. Cold start gates — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 1. Cold start gates
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Launch
G0 Splash overlay
G1 Tithe can't store anything on this phone
Tree 2 · Manifesto
Tree 2 · Fork, path preselected
G2 Sign in, shipped view
G3 Paywall, shipped view
Tree 6 · Tab shell
G5 Screen Time access was turned off
G6 Focus requires Screen Time access, shipped modal
store cannot be opened
onboarding incomplete, no path stored
onboarding incomplete, path stored
onboarding complete, signed out
onboarding complete, not entitled, idle
all gates pass
Screen Time not authorised
three revocations in one session


==================== tree-1-cold-start-gates-notes.html ====================
Tree 1. Cold start gates — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 1. Cold start gates
Every launch runs the same gate chain in
Tithe/TitheApp.swift:586-720
. The first gate that fails owns the screen. The splash sits over it as an overlay.
G0
 Splash
Does.
 Covers the root while auth restores and the subscription service sets up.
Shows.
 Monogram and wordmark (accessibility "Tithe"), espresso ground, a skye bloom. A thin progress track appears only after 0.8 s and is labelled "Loading". No copy.
Variants.
 A new member sees at most a 0.3 s fade: readiness is immediate when onboarding is incomplete. A returning member waits for auth restore or a 3.4 s watchdog.
Code.
Tithe/Screens/SplashView.swift:226
, readiness
:115-127
; overlay
TitheApp.swift:1343-1376
.
G1
 Tithe can't store anything on this phone
Does.
 Blocks the app entirely when the local store cannot be opened. Checked before onboarding.
Shows.
 Eyebrow "Local storage". Headline "Tithe can't store anything on this phone." Body only. No button, no exit.
Member understands.
 The app is not broken by their action and nothing they do here will change it. Truthful and terminal.
Code.
Tithe/Views/StoreUnavailableView.swift:31
; strings
Tithe/Utilities/CopyBank.swift:1768-1772
; gate
TitheApp.swift:587-594
.
G2
 Sign in again (shipped
SignInView
)
Does.
 Re-gate for a member who completed onboarding and is now signed out (after Sign Out in Settings, or a lost session).
Shows.
 The shipped sign-in, not the redesign threshold. Sign in with Apple. Auth errors show since the 2026-09-20 fixes.
Code.
Tithe/Screens/Auth/SignInView.swift:3
; gate
TitheApp.swift:614-617
.
G3
 Paywall again (shipped
PaywallView
)
Does.
 Re-gate for a member whose entitlement lapsed, when no session is running. This is the only paywall a lapsed member ever sees; the redesign paywall is onboarding-only.
Shows.
 The shipped paywall. Its "Fourteen days free" line shows to members who are not eligible, and it carries no Terms or Privacy link (FD-130(c), a decision that is the founder's).
Notes.
 The gate keys on the phase being idle, so a running session is never interrupted by a lapse. A watch start bypasses this gate entirely (Tree 14, X6).
Code.
Tithe/Screens/Paywall/PaywallView.swift:16
; gate
TitheApp.swift:618-638
.
G5
 Screen Time access was turned off
Does.
 An undismissable cover over every tab whenever Screen Time authorisation is missing. A member who tapped "Not now" in onboarding lands here at once.
Shows.
 Headline "Screen Time access was turned off." Sub "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on." CTA "Open Settings". Secondary "Not now".
Truth flags.
 "was turned off" is wrong for a member who never granted it. "Not now" does nothing (
TitheApp.swift:850
); it offers a way out the code does not provide.
Member understands.
 Nothing is shielded and the one repair is in iOS Settings. The Fork's promise still holds: nothing was charged.
Code.
Tithe/Screens/Redesign/GateScreenTimeScreen.swift:36
, copy
:113-116
; mount
TitheApp.swift:824-860
.
G6
 Focus requires Screen Time access (revoked, shipped modal)
Does.
 Replaces G5 when the member turned Screen Time off three times during one running session. Recoverable. No StoreKit call, nothing cancelled (see
/TITHE.md
, "does not terminate subscriptions").
Shows.
 "Focus requires Screen Time access." Body "Tithe needs Screen Time permission to block apps during your focus sessions." Notice "Your membership was suspended. Re-enable access and complete your tithe to continue." CTA "Enable Access"; on failure a line and "Open Settings".
Truth flag.
 "Your membership was suspended" overstates what happens (access is gated until the permission is re-granted; the subscription is untouched). Known, in the counsel packet as task #110.
Code.
Tithe/Views/ReAuthorizationModalView.swift:8
, strings
CopyBank.swift:140-143
; mount
TitheApp.swift:839-842
.


==================== tree-10-schedule-tab-flow.html ====================
Tree 10. Schedule tab — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 10. Schedule tab
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tab shell · Schedule
resolver
D4 We can't read your calendar right now.
D3 Calendar access is off.
D2 Schedule · Nothing scheduled.
D1 Schedule · week board
Calendar prompt
iOS Settings
Tree 13 · My Schedules, +
store unreadable, blocked by G1 in practice
calendar sync on and access not full
no enabled schedule
otherwise
Allow access, not yet asked
Allow access, denied


==================== tree-10-schedule-tab-notes.html ====================
Tree 10. Schedule tab — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 10. Schedule tab
One view, four states, chosen in order: unreadable, permission, empty, normal (
Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:83-90
). The tab is read-only; a schedule is created only from Settings (Tree 13, T2) or from onboarding (Tree 4, C3).
D1
 Schedule (week board)
Shows.
 Headline "Schedule". Month label. Source label "Calendar" when calendar sync is on. A Monday-first day strip with today marked. A seven-column hour grid, 6 a to 22 p, one blue block per enabled schedule. Agenda "Tuesday 23 · 2 of 3 shielded" with rows "Tuesday morning · 7:00 – 8:30 AM · Shielded". Rules row: "Mornings, Evenings and Weekends are shielded automatically, every week." No button anywhere.
Truth flags.
 The "Calendar" label implies calendar events are drawn; the grid shows focus schedules only. There is no add, edit, or day tap. The Day / Week / Month control was removed.
Member understands.
 Where they are in the week and which blocks will shield on their own. Not where to change them.
Code.
Tithe/Screens/Redesign/ScheduleScreen.swift:26,84-85,117-332
, copy
:392,402
; mapping
RedesignScheduleMapping.swift:130-242
; rules line
CopyBank.swift:1211-1217
.
D2
 Schedule, nothing scheduled
Shows.
 Same header and strip, an empty grid, agenda line "Nothing scheduled." No CTA. The count and rules rows disappear.
Member understands.
 Nothing is scheduled. They are not told where to schedule something (design law §6: how to reach the primary state).
Code.
ScheduleScreen.swift:298-317
, copy
:401
.
D3
 Calendar access is off.
Shows.
 Headline "Calendar access
is off." Sub "Tithe needs calendar access to shield your events." CTA "Allow access" (system prompt if never asked, otherwise iOS Settings). This state takes over even when schedules exist.
Code.
ScheduleScreen.swift:86-92
, copy
:416-418
; exits
RedesignScheduleTab.swift:135-150
.
D4
 We can't read your calendar right now.
Shows.
 Headline. Sub "Your events aren't shown. Nothing is changed." Outline pill "Try again", a no-op.
Truth flags.
 The store in question is the schedule store, not the calendar. Unreachable in practice because G1 blocks the shell first.
Code.
ScheduleScreen.swift:93-100
, copy
:420-422
; no-op
RedesignScheduleTab.swift:78-80
.


==================== tree-11-clarity-tab-and-habits-flow.html ====================
Tree 11. Clarity tab and habits — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 11. Clarity tab and habits
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tab shell · Clarity
L0 blank frame
reload
L3 We can't read your Tithe history right now.
L2 Your first session starts the record.
L1 The record
Tree 7 · S1 Terms, via Home
L4 Algorithm Audit retake · shipped, full screen
K0 loading
reload
K4 What matters to you. · 1 of 3
K1 Your habits live here.
K2 Nothing chosen yet.
K3 We can't read your habits right now.
K7 The library · 22 habits
K10 Put your habits in the terms. · Leave it off
K9 When?
K5 What weighs on you. · 2 of 3
K6 Your pace. · 3 of 3
K6p Five habits, proposed.
K8 Write your own.
any read fails
no session yet
sessions exist
Start reclaiming
Try again
Retake, audit card
All habits
Take the values quiz, no habits
habits exist
none
read or write fails
Add a habit
Retake the values quiz
Put them in the terms
long-press a row
Take the values quiz
Choose from the library instead
Keep these
When?
Add
Write your own
Add to your habits
When?
Continue
Leave it off


==================== tree-11-clarity-tab-and-habits-notes.html ====================
Tree 11. Clarity tab and habits — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 11. Clarity tab and habits
Resolver order: unreadable, empty, normal (
RedesignClarityMapping.swift:88-94
). A failure in the habits register takes the whole tab to unreadable.
L1
 The record
Does.
 Clarity's normal state. All-time proof first, this week second, then habits, one insight, and the audit.
Shows.
 Headline "The record". Scope "All time", lens chip "Time". Figure "42h 15m", caption "reclaimed all time". Seven bars "SMTWTFS" for this calendar week. Tiles "redirected this week" and "reclaimed all time". Worthy Habits card. Insight "Tuesdays are your most focused day." The Audit card with rows "Where it goes" and "What matters" and stamp "Taken 14 September".
Modules that disappear.
 "Where it went" splits (always empty live), the standard track (never drawn), the insight with no completed session, each audit row when its list is empty.
Habits card variants.
 Chosen: "Worthy Habits", "3 of 5 today", rows, footnote "Marked on your word. Never verified.", link "All habits". Unset: "Three questions, and Tithe proposes a few. You keep what fits." with "Take the values quiz". Bound: unreachable (
HabitsService.isBindingSchemaLive
 is false,
Tithe/Services/HabitsService.swift:125
).
Truth flags.
 "redirected this week" is the sum of all session durations this week, not redirected time (
RedesignClarityTab.swift:174-179
). The card's count ignores the rest day that the habits view honours. The "Retake" comment says push; the code presents a full-screen cover.
Member understands.
 What has accumulated (proof before performance), what this week looked like, and that habits are on their word.
Code.
Tithe/Screens/Redesign/ClarityScreen.swift:34,160-461
, copy
:685-734
; mapping
RedesignClarityMapping.swift:102-185
; insight
CopyBank.swift:1499-1501
.
L2
 Your first session starts the record.
Shows.
 Headline. Sub "What you reclaim, and where it goes, will show here." CTA "Start reclaiming" (writes a setup intent and switches to Home, which opens S1 if idle).
Note.
 Habits and the audit are not shown here; a member with habits but no sessions reaches them only from Settings.
Code.
ClarityScreen.swift:162-168
, copy
:710-712
; exit
RedesignClarityTab.swift:285-290
.
L3
 We can't read your Tithe history right now.
Shows.
 Headline. Sub "Nothing is lost. It just can't be shown yet." Outline pill "Try again". Distinct from L2 by rule.
Code.
ClarityScreen.swift:169-176
, copy
:714-716
.
L4
 Algorithm Audit retake (shipped, full screen)
Shows.
 "Which platforms compete for your attention?" / "Select the ones you use most." / "Continue (3)"; per platform "Instagram, 1 of 3" with "How it works: …" and "Next"; "Your commitments" / "Concrete changes you can make. Select the ones that fit." / "Continue"; "Noted." auto-dismisses after 1.5 s. Error alert "Couldn't save your audit" / "Your answers are still here. Retry now, or discard this audit." / "Try again" / "Discard". Close X labelled "Close audit".
Note.
 Shipped styling, unchanged. The same view is reached from Settings.
Code.
Tithe/Screens/AuditRetakeView.swift:12
; strings
CopyBank.swift:785-806
.
K1
 Your habits live here.
Shows.
 Headline. Count "3 of 5" + "marked today", or hero "12 days practised" with caption "3 of 5 today"; rest day "Today is not counted." Rows: mark circle, label, cue, tenure "12 days". Footnote "Marked on your word. Never verified." CTA "Add a habit" (outline). "Retake the values quiz". "Rest day" toggle. Invite row "Put them in the terms / Optional. The shield holds until they're marked." Back to Clarity.
Truth flag.
 The invite row leads to K10, which cannot turn anything on. The bound status cell is unreachable.
Code.
Tithe/Screens/Redesign/HabitsScreens.swift:197-198,525-636
, copy
:1539-1561
; flow
RedesignHabitsFlow.swift:23,103-125
.
K2
 Nothing chosen yet.
Shows.
 Headline. Sub "The values quiz proposes a few. You keep what fits." CTA "Take the values quiz". Secondary "Choose from the library instead".
Code.
HabitsScreens.swift:1070-1097
, copy
:1698-1701
.
K3
 We can't read your habits right now.
Shows.
 Headline. Sub "Nothing is lost. It just can't be shown yet." "Try again". Reached by a thrown fetch or any failed write; typed text in K8 is preserved.
Code.
HabitsScreens.swift:1101-1118
, copy
:1705-1707
.
K4, K5, K6
 The values quiz
K4.
 Eyebrow "The values quiz" / "1 of 3". "What matters to you." Sub "Choose any. Your habits are drawn from these." Seven chips. "Continue" inert with none; footnote "Choose at least one to continue."
K5.
 "What weighs on you." Sub "Name it plainly. It shapes what's proposed." Seven chips, not gated.
K6.
 "Your pace." Rows "Gentle / A few small things. / 4 habits", "Moderate / A steady rhythm. / 5 habits", "Ambitious / A full practice. / 6 habits".
Code.
HabitsScreens.swift:173-192,342-400
, copy
:1507-1525
; chips
Tithe/Components/Redesign/HabitsContentBlocks.swift:26-58
.
K6p
 Five habits, proposed.
Shows.
 Eyebrow "From your answers". Headline "Four/Five/Six habits, proposed." Rows with "When?" and "Swap". CTA "Keep these". Footnote "Yours to change any time." Keeping reactivates previously active curated habits (FD-79) and applies cues.
Code.
HabitsScreens.swift:435-456
, copy
:1529-1534
; save
RedesignHabitsFlow.swift:305-322
.
K7
 The library
Shows.
 Headline "The library". Sub "22 habits." Row "Write your own / Nothing here says it the way you would." Grouped rows with "Add" / "Added". Tapping Add opens K9 for that habit, then returns. "Done".
Code.
HabitsScreens.swift:1122-1209
, copy
:1564-1581
.
K8
 Write your own.
Shows.
 Sub "Small enough to do today." Placeholder "Take a 10-minute walk". Note "Tithe can hold this, but never check it." Counter "42 left" (60 cap). Eyebrow "Where it belongs" with categories. Cue row "When?". CTA "Add to your habits", inert until text.
Code.
HabitsScreens.swift:1288-1411
, copy
:1585-1597
.
K9
 When?
Shows.
 "After coffee", "After lunch", "After the session ends", "Before bed", "In my own words" (60-character field). "Continue". Returns to wherever it was opened. No reference design exists for this screen (
HabitsScreens.swift:1417-1424
).
K10
 Put your habits in the terms.
Shows.
 Eyebrow "Optional". Headline. Sub "The shield holds past the time until you've marked them. Your Tithe stays exactly as you set it." A drawn switch "Habits in the terms / Off. Your Tithe holds the terms alone." that cannot be tapped. "How it reads" facts. CTA "Leave it off".
Truth flag.
 The copy offers a choice the code does not allow. Dead by design (
RedesignHabitsFlow.swift:334-335
). The hold and lifted screens ("Lift the shield", "The shield lifts.") exist only behind the debug router.
Code.
HabitsScreens.swift:813-844
, copy
:1618-1632
.


==================== tree-12-community-tab-flow.html ====================
Tree 12. Community tab — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 12. Community tab
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tab shell · Community
feed loaded with zero posts?
M1 Members, this week.
M2 Quiet, so far.
M3 Piece reader · shipped view
no, including loading and failed
yes, unreachable in Release
tap a piece
no drawn way back


==================== tree-12-community-tab-notes.html ====================
Tree 12. Community tab — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 12. Community tab
M1
 Members, this week.
Shows.
 Headline. Presence cell "1,204" + "reclaiming right now" (absent when the count is unknown). Feed cells with a photo and an excerpt; no bylines. Share row "Show where yours went. / Share".
Truth flags.
 The "Share" row is a micro label with no action (
CommunityScreen.swift:244-261
). A failed fetch falls back to the bundled seed with no error state drawn. The quiet state is unreachable because an empty remote feed also falls back to the seed.
Member understands.
 Others are choosing similarly (design law §10). No rank, no score, no follower count.
Code.
Tithe/Screens/Redesign/CommunityScreen.swift:36,81-97
, copy
:270-275
; feed
Tithe/Services/CommunityFeedService.swift:93-196
.
M3
 Piece reader (shipped view)
Shows.
 Title, optional hero image, optional date, body. A toolbar Share link.
Truth flag.
 The redesign push hides the navigation bar and the tab bar; the reader draws no back control of its own and its Share lives in the hidden bar. No drawn way out. Whether an edge swipe pops it is not verified. Raise before the hardware walk.
Code.
Tithe/Screens/Community/CommunityPieceReaderView.swift:20,91-104
; push
RedesignCommunityTab.swift:24-29
; chrome
Tithe/Components/Redesign/RedesignPushChrome.swift:20-22
.
Compiled, unreachable in Release
CommunityView
,
AggregateStatsView
,
FriendsListView
,
InviteLinkView
, and the ambient presence modifier are instantiated only in previews or behind the flag-off arm. Invite tokens are parked (
TitheApp.swift:721-726
). The App Store answer sheet's user-generated-content question turns on this fact.


==================== tree-13-settings-the-fifth-tab-flow.html ====================
Tree 13. Settings (the fifth tab) — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 13. Settings (the fifth tab)
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tab shell · Settings
T1 Settings · twelve sections
T2 My Schedules
T2e New Schedule / Edit Schedule
T3 Build a starting schedule · shipped intake and reveal
T4 Calendar access is off.
EKCalendarChooser
Google OAuth in browser session
Sign out of Tithe?
Tree 1 · G2
Delete your account?
Tree 2 · Manifesto
Your account was not deleted. · Try again
T9 Your method. · shipped switcher
T9c Choose your cause.
T9f Your fitness goal.
T10 Your monthly standard.
Plaid Link
Remove your linked accounts?
Tree 9 · B9
T13 Worthy Habits · shipped list
Add Habit sheet
T14 shipped values quiz · 2 to 4
T15 Audit History
Audit Detail
Tree 11 · L4
T16 Presets
T17 Session History
T18 web view · takeyourtithe.com/privacy, /terms
apps.apple.com subscriptions
Sync with Calendar, denied
Choose Calendars
Connect Google Calendar
Sign Out
Delete Account
fails
Method
Cause
Fitness goal
Monthly standard
Change or Link account
Remove linked accounts
Tithe History
Manage habits
Retake values quiz
Algorithm Audit
Take the audit again
Presets
Session History
Privacy Policy or Terms of Service
Manage Subscription


==================== tree-13-settings-the-fifth-tab-notes.html ====================
Tree 13. Settings (the fifth tab) — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 13. Settings (the fifth tab)
The fifth tab is titled "Settings" and hosts the shipped
SettingsView
 in both builds (
Tithe/TitheApp.swift:717-719
). The redesign Profile, record, and delete screens exist only behind the debug router and are not in a Release build.
T1
 Settings
Shows.
 Title "Settings". Header with initials, name, "Member since Sep 2026". Sections in order: FOCUS SCHEDULES, CALENDAR, ACCOUNT, SUBSCRIPTION ("Status: Trial (9 days left)" / "Active"; "Manage Subscription"), YOUR TITHE ("Method", "Cause", the Fitness goal row, "Tithe amount $40", "Monthly standard", "Checking account · Change", the destination row, "Remove linked accounts"), WORTHY HABITS, ALGORITHM AUDIT, SESSION (notification toggles "Reminders", "Absence Notifications", "Summaries", "Subscription", disabled with "Enable notifications in Settings to use these options." when the OS has not authorised; "Session Sounds"; "Presets"; "Session History"), APPEARANCE (System / Light / Dark), SHIELD GROUND (Espresso / Photograph), LEGAL, ABOUT (Version).
Not present.
 Screen Time or Health re-authorisation, an in-app paywall or upsell, data export, any debug entry. O18's "You can change any of this later in your profile" is only partly true.
Truth flags.
 "Remove linked accounts" fails silently (
SettingsView.swift:816
). The revoke dialog says "revokes your authorization for Tithe to debit your account", and Tithe has never debited an account (Dwolla is gone; read-only Plaid). A counsel item.
Code.
Tithe/Screens/SettingsView.swift:3,78-1335
.
T2, T2e
 My Schedules and the editor
Shows.
 "My Schedules", toolbar "+" ("Add schedule"), rows with an enable toggle and a context-menu "Delete" with no confirmation. Empty: "No schedules yet." / "Tap + to create your first focus schedule." Editor: "New Schedule" / "Edit Schedule", DAY, TIME Start and End, APPS "Choose Apps" with "N selected", error "End time must be after start time.", CTA "Create Schedule" / "Save Changes", "Cancel". Registers the block with DeviceActivity.
Member understands.
 This is the only place a weekly block is made or changed. The Schedule tab does not say so.
Code.
Tithe/Screens/Schedules/ScheduleListView.swift:4,24-137
;
ScheduleEditorView.swift:4,35-181
.
T9, T9c, T9f, T10
 Method, cause, fitness goal, monthly standard (shipped sheets)
T9.
 "Your method." Sub "Where your tithe goes when focus breaks." or, mid-session, "Finish your session first. Your method can't change mid-commitment." Three cards; Future dimmed with "Opens when savings activates." when the launch flag is off. "Save". This is what makes O6's "You can change it later" true.
T9c.
 "Choose your cause." Sub "When focus breaks, this is who your tithe goes to. You can change it anytime in Settings."
T9f.
 "Your fitness goal." Sub "What unlocks your apps when a session breaks. Yours to set." Metric cards, a dial with "steps per day, 8,000–30,000", optional "Add active minutes". No Health permission path here.
T10.
 "Your monthly standard." Body "Hours you mean to reclaim in a month. Yours to set." "Remove standard" opens "Remove your monthly standard?" / "Your reclaimed hours keep counting. There will just be no bar beside them."
Code.
Tithe/Screens/Screen6_Redirect.swift:154-656
; strings
CopyBank.swift:315-354
.
T11, T12
 Bank link and revoke
T11.
 "Checking account · Change" or "Link checking account"; the destination row on Future. Opens Plaid Link after a link token is fetched; on success exchanges and verifies ownership; on failure reverts and shows a red line. This is the only route to the fix that B4's "Link the account you put it into." asks for.
T12.
 "Remove your linked accounts?" / "This revokes your authorization for Tithe to debit your account and removes both linked accounts. Any tithe you already owe still stands. You can re-link anytime." / "Remove" / "Cancel".
Code.
SettingsView.swift:688-897
,
:745-825
;
Tithe/Views/PlaidLinkView.swift:10
.
T13, T14
 Shipped habits and quiz
Truth flags.
 A second habits interface coexists with Tree 11. In the shipped list a row cannot be unmarked. The shipped quiz asks for "2 to 4" where the redesign says one is enough, and its save deactivates every curated habit not in the new proposal (the FD-79 fix is not applied on this path:
Tithe/Screens/Quiz/QuizViewModel.swift:57-60
).
Code.
Tithe/Screens/Habits/HabitsView.swift:9,64-118,296,313
;
Tithe/Screens/Quiz/ValuesQuizContainerView.swift:14
.
T18
 Privacy Policy and Terms of Service
Web views of
https://takeyourtithe.com/privacy
 and
/terms
. No loading, error, or offline state. Those two slugs must survive any site migration (CLAUDE.md, apex-only constraint).
Code.
Tithe/Views/PrivacyPolicyView.swift:7
,
TermsOfServiceView.swift:7
,
LegalWebView.swift:7-21
.


==================== tree-14-outside-the-app-window-flow.html ====================
Tree 14. Outside the app window — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 14. Outside the app window
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
On the wrist
On the phone
Outside
X8 Plaid Link, Every.org, StoreKit, Sign in with Apple, Google OAuth, iOS Settings
X1 Live Activity · Lock Screen and Dynamic Island
X2 Hours reclaimed widget
X3 The shield on a blocked app
X7 Local notifications
X6 Watch · Ready, In session, Kept.
Tree 7 · S5 Shield active
Weekly block or calendar start, no session
App root
phase active
phase change
open a shielded app
open a shielded app
tap
tap
tap
Begin


==================== tree-14-outside-the-app-window-notes.html ====================
Tree 14. Outside the app window — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 14. Outside the app window
The surfaces a member meets without opening Tithe. None of them carries a deep link: every tap opens the app at whatever the gate chain resolves to. There are no push notifications, no notification actions or categories, and no Siri or Shortcuts intents (grep found none).
X1
 Live Activity
Shows.
 Lock Screen: "In session", a countdown from the persisted start to the scheduled end, and the consequence line: "$40 to savings if you break early" (Future, with the member's destination name when set), "8,000 steps if you break early" (Fitness with a goal), "$40 to charity if you break early" (Philanthropy). Dynamic Island expanded: "TITHE", the countdown, the line. Compact and minimal: a dot and the countdown.
Behaviour.
 Raised on active. Kept through the three exit gates (the countdown keeps running against the original end). Ended on every other phase, including the Fitness earn-back lock while shields are still up. No buttons by design.
Truth flags.
 The line says "if you break early"; "break" is not the retired vocabulary but it is not "end early" either. What the activity shows if the app is not running at the scheduled end is not verified.
Code.
TitheWidgets/TitheWidgetsBundle.swift:33-113
; line
Tithe/Services/SessionLiveActivityController.swift:83-118
; lifecycle
Tithe/Models/SessionPhase.swift:174-183
,
Tithe/Services/SessionService.swift:1931-1969
.
X2
 Hours reclaimed (widget)
Shows.
 "12.5 hours reclaimed" (inline), the number over "hours reclaimed" (rectangular), "TITHE" / number / "hours reclaimed" (small). Gallery name "Hours reclaimed", description "The running total of the life you got back."
Truth flags.
 The total is the sum of every recorded session's duration, and early exits record their elapsed time, so hours from an ended-early session count as reclaimed (
SessionService.swift:510-513
). Account deletion wipes the source keys but nothing reloads the widget; it may show the old total until its 24-hour refresh.
Code.
TitheWidgetsBundle.swift:120-222
; snapshot
SessionLiveActivityController.swift:126-141
.
X3
 The shield on a blocked app
Shows, in session.
 Title "In session". Subtitle "Shielded until it is back on." Button "Stay focused" (dismisses the overlay; the shield stays). Fitness adds the figure: "3,200 / 8,000 steps. Shielded until it is back on." No countdown, no session name, no path.
Shows, weekly block or calendar start with no session.
 Title "Reclaiming". Subtitle "Until 2:00 PM." for a block, none for a calendar start. Same button.
Shows, earn-back lock.
 "In session" / "Shielded until it is back on." with no figures, although no session is running and progress is being written each poll.
Truth flags.
 "Shielded until it is back on." reads as though something must be switched on and names no end. The Fitness figure is a start-of-session snapshot, not live. The App Store metadata's "Take My Tithe" button and rotating quote were removed on 2026-04-22 and do not exist.
Member understands (as coded).
 They are reclaiming and this app is shielded. Not for how long, and not where the value goes.
Code.
ShieldConfigExtension/ShieldConfigurationProvider.swift:106-187
; strings
ShieldCopy.swift:36,42,108,118-163,215
; action
ShieldActionExtension/ShieldActionExtension.swift:72-94
; monitor
DeviceActivityMonitorExtension/DeviceActivityMonitorExtension.swift:47-110
.
X6
 Apple Watch
Ready.
 "TITHE", duration pills 15 / 25 / 45, "Begin". When the phone has no persisted app selection: "Your apps aren't set up yet. That happens on the phone." and Begin is dimmed.
In session.
 "In session", the countdown, the same consequence line as the Live Activity. No pause, no exit.
Kept.
 "Kept." for six seconds when a mirrored session ends at or after its scheduled end.
Truth flags.
 A refused start (no selection, obligation outstanding, lifecycle in progress, onboarding incomplete) gives the watch no feedback; Begin appears to do nothing. The selection flag is pushed only on phase changes, so a fresh install shows the disabled line until the first phase change. There is no subscription check on the watch start path, so a lapsed member may be able to start a session from the wrist (not verified at runtime).
Code.
TitheWatch/TitheWatchApp.swift:95-268
; bridge
Tithe/Services/WatchSessionBridge.swift:25-110
; phone handler
TitheApp.swift:309-331
.
X7
 Local notifications
All are local, title "Tithe" unless stated, and open the app root on tap.
Notification
Body
When
Gate
Session complete
"Session complete. Your attention stayed where you placed it." or "Logged." (random)
1 s after a natural completion
none
Schedule reminder
"Your 7:00 AM focus session starts in 10 minutes."
weekly, 10 min before a registered block
Reminders toggle
Calendar alert
same body
10 min before a synced event
Reminders toggle
Weekly summary, title "Your Week in Focus"
"Another week is on the record. Your session history has the details."
Sundays 19:00
Summaries toggle
Trial, days 11 to 14
"Eleven days. The pattern is on the record." / "Twelve days. This is no longer a trial." / "Three days left. Your data is here when you decide." / "Last day. You already know."
10:00 on expiry minus 3, 2, 1, 0 days
Subscription toggle
After the trial, weeks 1 to 4
"Your sessions are still on record." / "The hours you directed are still logged." / "Your history is here." / "Your data is still here."
10:00 on expiry plus 7, 14, 21, 28 days
none
Audit check-in, title "Algorithm Audit"
"It has been 30 days. Worth checking in."
never: only cancelled, never scheduled
Truth flags.
 O16 tells the member "That is all Tithe will ever send you" and "No reminders." The schedule reminder says "focus session", retired vocabulary. "Three days left" fires when one day is left. The weekly summary points to session history and the tap lands on Home. Sign-out cancels all.
Code.
Tithe/Services/NotificationService.swift:133-634
; strings
CopyBank.swift:180-183,766,839,1030-1036,1229-1253
.
X8
 External handoffs and returns
Handoff
From
Return
Sign in with Apple
O14, G2
success advances; cancel silent; errors on the panel
Screen Time authorisation
O15, S1 alert, H1, G6
granted or a denial line; revoked → G5 / G6
Notifications authorisation
O16
granted or the denial line
HealthKit
O17, S1h
granted or the denial line; never re-asked from Settings
FamilyActivityPicker
O19, S1, S3, T2e
selection persisted, including empty
Plaid Link
P3, P4, T11
success, exit, failure; OAuth banks via
https://app.takeyourtithe.com/oauth
Every.org page
E3, B4
tithe://donation-complete
,
tithe://donation-exit
, Close, 300 s timeout
StoreKit purchase and restore
C1, G3
subscribed, pending, failed, cancelled
Google Calendar OAuth
T1
connected, or "Google sign-in didn't complete." and siblings
Calendar (EventKit)
T1, D3
full access or the denied sheet
iOS Settings app
G5, G6, S1 alert, T4, D3
the member returns by hand
apps.apple.com subscriptions
T1
none
Universal links.
/oauth
 resumes an active Plaid handler and is ignored otherwise.
/invite/{token}
 stores the token and does nothing.
tithe://plaid-oauth
 has no known producer. The Google reversed client ID scheme is consumed by the auth session, not by the app's URL handler.
Code.
TitheApp.swift:442-488,1167-1173
;
Tithe/Models/DeepLinkRoute.swift:10-29
;
Tithe/Services/BankConnectionService.swift:162-168
;
Tithe/Services/GoogleCalendarService.swift:88-179
.


==================== tree-15-interruptions-and-returns-flow.html ====================
Tree 15. Interruptions and returns — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 15. Interruptions and returns
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
R1 Screen Time revoked while idle
G5 Screen Time access was turned off
R2 Screen Time revoked three times during a session
G6 Focus requires Screen Time access
R3 App killed
S5 resumes from persisted start and end
S5 resumes active, shields up, no charge
S5 resumes active with shields DOWN
S6 Reclaimed. auto-complete
no record at all
H6 On its way
R4 Subscription lapses
G3 shipped paywall
R5 Ledger or habits store unreadable
H9 / L3 / K3 unreadable states
R6 Scheduled block starts while idle
H2 with the notice: Your Tithe is due.
R7 Bank reverses a matched transfer
H2 with the notice: Your bank reversed the transfer.
during the shield
on an exit gate
on the Fitness decision
end already passed
during a fresh Every.org gift, under 5 min
during a Future settle
phase idle
session running
no confirmation
obligation outstanding


==================== tree-15-interruptions-and-returns-notes.html ====================
Tree 15. Interruptions and returns — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 15. Interruptions and returns
What the member sees when the system, not the member, moves them.
R1, R2.
 The cover cannot be dismissed. It is chained on the tab shell only, so it never appears during onboarding (
TitheApp.swift:824-860
). Strikes reset every session; nothing is cancelled.
R3, read from code and not run.
 The phase lives in memory and restarts idle;
reconcile()
 resumes active from the persisted end, or auto-completes with a completed record when the end has passed (
SessionService.swift:702-739,1695-1765
). Killed on E1 to E3: the deferred exit is lost and nothing is charged. Killed on E6: shields were already cleared and the resume path does not re-apply them, so the session comes back with apps unblocked (FD-140(a), staged and reviewed, waits on the founder). Killed after "Move it and step away" on Future: the owed record is already written; the confirmation cover is lost. Killed during a fresh gift within 300 s: markers cleared, no record (Tree 8). Killed during earn-back: resumes or auto-completes; the poller does not restore itself.
R4.
 The gate keys on the idle phase, so a lapse never interrupts a running session. The eight subscription notifications (X7) all land on G3 when lapsed.
R5.
 Empty and unreadable are different screens on Home, Clarity, and habits; the schedule tab's unreadable state is blocked by G1 in practice.
R6.
 A block adopts without confirmation. If an obligation gates the start, a breadcrumb is written and Home shows "Your Tithe is due. Reclaiming starts again once you move it." on the next foreground within 24 hours (
ScheduleService.swift:258-300
;
HomeView.swift:975-984
).
R7.
 A posted transaction that contradicts a pending match reverts the record to owed and unclaimed, and Home shows the notice once (
SettlementService.swift:231-233
;
CopyBank.swift:1868
).


==================== tree-2-the-onboarding-spine-flow.html ====================
Tree 2. The onboarding spine — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 2. The onboarding spine
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
O1 Manifesto · five beats
O2 Your attention has a price.
O3 Every app was designed by someone who profits when you stay.
O4 With Tithe, you get to set the price.
O5 How it works.
O6 What do you value? · Future, Fitness, Philanthropy
O7 Nothing is lost.
O8 Your Tithe.
O9 Before you set your Tithe, an audit.
O10 Which of these takes the most?
O14 The threshold · Create an account or Sign in
O11 What did it give back?
O12 What do you want back?
O13 Noted.
O15 Tithe shields through Screen Time.
O16 The shield arrives when you reach for the feed.
O17 Earn the unlock through movement.
O18 That's all · checklist
O19 What gets shielded.
Tree 3 · Set your Tithe
Tree 3 · How do you want it measured?
Set the terms
sets the path
Begin
Skip the audit
Later
Apple sheet succeeds
already signed in
granted, or Not now after a denial
Fitness path
Future or Philanthropy
Set The Terms
Continue, Future or Philanthropy
Continue, Fitness


==================== tree-2-the-onboarding-spine-notes.html ====================
Tree 2. The onboarding spine — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 2. The onboarding spine
Linear except where a branch is named. The forward order is
nextScreen(after:)
 in
Tithe/OnboardingState.swift:736-804
; the container is
Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift
. Progress is shown as a bar out of 16 on the screens that carry one.
O1
 Manifesto
Does.
 The cold open. Five beats that build the premise a new member does not yet hold. Exempt from the three-question test (founder ruling, 2026-09-16), not from truth.
Shows.
 Beat 1 "For those who know
what their attention
is worth." Beat 2 "The apps on your phone were not built for you." / "They were built on you." Beat 3 "Your attention was never free." / "It has always created value." / "Just rarely for you." Beat 4 "Tithe changes that." / "You name the price." / "You decide where the value goes." Beat 5 "Your future." / "Your fitness." / "A cause you believe in." One full-bleed photo per beat, crossfaded. CTA "Continue" on beats 1 to 4, "Set the terms" on beat 5. "Skip" jumps to beat 5. Five dots, tappable. A Previous chevron, hidden on beat 1.
Variants.
 Forced dark. A one-way gate: nothing re-enters it.
Member understands.
 The thesis and the three destinations in their fixed order. "Set the terms" does not set anything yet; it advances.
Code.
Tithe/Screens/Redesign/ManifestoScreen.swift:23
, copy
:352-354,382-405
; route
RedesignOnboardingContainerView.swift:55-56
; one-way
OnboardingState.swift:809-810,894-898
.
O2
 Your attention has a price.
Shows.
 Headline over the thesis photo. CTA "Continue". Progress 2/16. A Back arrow is drawn but does nothing (the manifesto cannot be revisited).
Code.
Tithe/Screens/Redesign/ThesisScreen.swift:15
, copy
:41-42
; dead back
Tithe/Components/Redesign/OnboardingContentBlocks.swift:77,103-120
.
O3
 Every app was designed by someone who profits when you stay.
Shows.
 Headline. Sub "They set the price. You have been
paying it." CTA "Continue". Progress 3/16.
Code.
Tithe/Screens/Redesign/ProblemScreen.swift:12
, copy
:57-70
.
O4
 With Tithe, you get to set the price.
Shows.
 Headline, photo, CTA "Continue". Progress 4/16.
Code.
Tithe/Screens/Redesign/TaglineScreen.swift:11
, copy
:36-37
.
O5
 How it works.
Does.
 The mechanism in three numbered lines, before any choice is asked.
Shows.
 "01 You choose the time you want back, and which apps it shields." "02 Step away early and your Tithe moves." "03 It goes where you decided, not back to the feed." CTA "Continue". Progress 5/16.
Member understands.
 The whole loop in three sentences. Everything after this screen is a parameter of it.
Code.
Tithe/Screens/Redesign/HowItWorksScreen.swift:12
, copy
:38-44
.
O6
 What do you value? (the fork)
Does.
 The one decision onboarding turns on. Sets the standing path. This is also where a relaunch mid-onboarding resumes, with the stored path preselected.
Shows.
 Headline "What do you value?" Sub "This sets where your Tithe goes. You can change it later." Three cells in fixed order: "Future / Your Tithe invests into your own financial future." "Fitness / Your Tithe is repaid in movement." "Philanthropy / Your Tithe goes to a worthy cause." CTA "Continue", disabled until a cell is chosen. Selection haptic. Progress 6/16.
Variants.
 Release, cold start, no cached launch config: the Future cell is hidden until the fetch returns true (
Tithe/Services/LaunchConfigService.swift:40,57-60
). A stored Future preselection is then invisible and Continue stays disabled.
Member understands.
 Three equal peers, and that the choice is not permanent (Settings has a method switcher, Tree 13, T9).
Code.
Tithe/Screens/Redesign/ForkScreen.swift:51
, copy
:163-165
; cells
OnboardingContentBlocks.swift:30-44
; mapping
RedesignPathMapping.swift:14-20,39-41
; resume
OnboardingState.swift:330-340
.
O7
 Nothing is lost.
Does.
 Makes the chosen path concrete in one sentence.
Shows.
 Headline "Nothing is lost." Sub by path: Future "Twenty-five dollars leaves the feed and lands in your savings." Fitness "Step away early and the time is repaid in movement." Philanthropy "Twenty-five dollars goes to the cause you name." CTA "Continue". Progress 7/16.
Truth flag.
 "Twenty-five dollars" is a literal; the default Tithe on a fresh install is $10 (
Tithe/Services/OnboardingStore.swift:26
). Onboarding is exempt from critique, not from accuracy; this is a number the member has not yet set, so it reads as an example, but it should be the founder's call.
Code.
Tithe/Screens/Redesign/PathConcreteScreen.swift:15
, copy
:53-62
.
O8
 Your Tithe. (the deal)
Does.
 The three facts of the deal as key and value cells.
Shows.
 Future: "You set the value / $25", "You move it / Only if you end early", "Tithe verifies / And never touches your money". Philanthropy: same with "You give it yourself". Fitness: "You name the movement / Before you start reclaiming", "It is carried / If you step away early", "You deliver it / On your own word". CTA "Continue". Progress 8/16.
Member understands.
 Who moves the money (the member), when (only on an early end), and Tithe's role (verifies, never touches). This is the load-bearing promise from
/TITHE.md
.
Truth flag.
 "$25" is a literal, same as O7.
Code.
Tithe/Screens/Redesign/TheDealScreen.swift:22
, copy
:58-59,70-91
.
O9
 Before you set your Tithe, an audit.
Shows.
 Headline. Sub "Four questions about where your attention
already goes." CTA "Begin". Secondary "Skip the audit" (goes straight to sign in). Flat ground. Progress 9/16.
Truth flag.
 "Four questions": the flow has three question screens plus "Noted.".
Code.
Tithe/Screens/Redesign/AuditIntroScreen.swift:20
, copy
:68-71
; skip
OnboardingState.swift:605-614
.
O10
 Which of these takes the most?
Shows.
 Sub "All that apply." Multi-select Instagram, TikTok, X, YouTube, Reddit. CTA "Continue" (enabled even with nothing picked). Chrome "Later" skips to sign in. Progress 10/16.
Code.
Tithe/Screens/Redesign/AuditPlatformsScreen.swift:39
, copy
:107-110
; list
Tithe/Components/Redesign/AuditContentBlocks.swift:469-477
.
O11
 What did it give back?
Shows.
 One row per picked platform with pills "Worth it" / "Not sure" / "Not worth it". CTA "Continue". Progress 11/16. With nothing picked on O10 the rows fall back to Instagram, TikTok, X.
Note.
 Ratings are local state and are not restored on a return visit.
Code.
Tithe/Screens/Redesign/AuditRatingsScreen.swift:23
, copy
:68-69
; pills
AuditContentBlocks.swift:317-321
.
O12
 What do you want back?
Shows.
 Sub "All that apply." Multi-select "My mornings", "Evenings at home", "Focus at work", "Time with people". CTA "Continue". Progress 12/16.
Code.
Tithe/Screens/Redesign/AuditCommitmentsScreen.swift:18
, copy
:83-85
; list
AuditContentBlocks.swift:487-494
.
O13
 Noted.
Does.
 Echoes the member's answer and states that nothing is set yet.
Shows.
 Headline "Noted." Sub "You want your mornings and your focus at work back. Nothing is set yet. You set your own Tithe." (echo phrases joined; with nothing chosen: "Nothing is set yet. You set your own Tithe."). CTA "Continue". Progress 13/16. Saves one audit result.
Member understands.
 They were heard, and no commitment has been made on their behalf.
Code.
Tithe/Screens/Redesign/AuditNotedScreen.swift:23
, copy
:57-58
; sub
AuditContentBlocks.swift:504-549
; save
RedesignAuditFlowModel.swift:96-100
.
O14
 The threshold (sign in)
Does.
 Creates or restores the account with Sign in with Apple. Two views: the threshold and the panel.
Shows.
 Threshold: wordmark over photo, outline pill "Create an account", text button "Sign in". Panel: kicker "Create an account" or "Sign in", Apple button "Create with Apple" or "Continue with Apple", "Back". No progress bar.
Variants.
 Working: spinner, "Signing in", Back stays live. Errors under the button: "Signing in needs an Apple Account on this device. Add one in Settings, then try again." / "Sign in did not complete. Try again." / "Apple didn't send back what sign-in needs. Try again." Cancel shows nothing. An already-signed-in member arriving forward skips this screen.
Member understands.
 The account is the member's Apple identity; nothing else is asked.
Code.
Tithe/Screens/Redesign/SignInScreen.swift:67
, copy
:404-412
; wiring
RedesignOnboardingContainerView.swift:94-128
; errors
CopyBank.swift:85-94
.
O15
 Tithe shields through Screen Time.
Does.
 The first permission, asked with its value stated. The product does not work without it.
Shows.
 Headline. Sub "It closes only the apps you choose, for the time you set." Footnote "Your information is confidential and protected by Apple. All of your information will stay on your iPhone." CTA "Connect Screen Time". A device mock of blurred apps under the Tithe mark. No Back, no Later, no progress bar.
Variants.
 Denied: a red line replaces the footnote and "Not now" appears. Lines by cause: "Access did not complete. You can also turn it on in Settings." / "A restriction on this device is blocking Screen Time access. If you manage this device, it can be lifted in Content & Privacy Restrictions." / "Screen Time needs an Apple Account and a connection. Sign in, check your connection, then try again." / "Screen Time couldn't grant access. You can try again, or turn it on in Settings."
Member understands.
 What is asked, why, and the boundary (only the apps they choose, only for the time they set). Design law §8.
Note.
 The denial line names Settings but no Open Settings button exists on this screen. A member who taps "Not now" reaches the tab shell and meets G5 at once.
Code.
Tithe/Screens/Redesign/PermissionsScreen.swift:135
, copy
:845-848
; model
RedesignPermissionsFlowModel.swift:50-95
; denial lines
CopyBank.swift:148,232-243
.
O16
 The shield arrives when you reach for the feed.
Shows.
 Headline. Sub "That is all Tithe will ever send you." Footnote "No reminders. No encouragement. No streaks." CTA "Turn on notifications". Secondary "Not now" and chrome "Later". Device mock of a lock screen (static "Wednesday, 14 August", "2:41", a notification "Evening Wind Down Routine Starting Soon" / "This is the hour it profits you."). Back to O15.
Truth flags.
 The app can send a schedule reminder, a calendar alert, a weekly summary, and eight subscription notifications (Tree 14, X7). "That is all Tithe will ever send you" and "No reminders" are not true of the code. The denial line, "Notifications are off, so Tithe can't remind you before a session or tell you when your time has paid off. You can turn them on anytime in iPhone Settings.", contradicts the footnote on the same screen. The mock notification text is not a string the app sends.
Code.
PermissionsScreen.swift
 copy
:852-856,876
; denial
CopyBank.swift:950
.
O17
 Earn the unlock through movement. (Fitness only)
Shows.
 Same screen as S1h in Tree 7, plus the footnote "Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else." Mock: "930 steps recorded.
The feed opens at 1,500." CTA "Connect Apple Health". "Not now" / "Later". Back to O16.
Note.
 After a Health denial the member is still taken into Fitness setup. Nothing switches the path; the first session start will ask again (Tree 7, S1h).
Code.
PermissionsScreen.swift:864-868
; mock
:666
; bridge
RedesignPermissionsBridge.swift:59-62
.
O18
 That's all (permissions checklist)
Shows.
 Headline "That's all". Sub "Set the terms. Start reclaiming." Footnote "You can change any of this later in your profile." CTA "Set The Terms". Rows "Screen Time", "Notifications", and "Apple Health" on Fitness, each "On" or "Off"; a granted Notifications row reads "Shield only".
Truth flags.
 "Shield only" is a state the copy bank itself says belongs to a retired register (
CopyBank.swift:984-987
). "later in your profile": Settings has no Screen Time or Health re-authorisation row (Tree 13). "Set The Terms" is title case against the sentence-case CTA rule.
Code.
PermissionsScreen.swift:871-881
; checklist
RedesignPermissionsFlowModel.swift:114-123
.
O19
 What gets shielded.
Does.
 Opens Apple's picker and reports the result as counts. Tithe never sees the app names.
Shows.
 Choose state: headline "What gets shielded.", sub "These apps close while you reclaim. You choose them from your own phone, in the next step.", footnote "Apple shows the list. Tithe only ever sees a count.", CTA "Choose apps". Set state: sub "These apps close while you reclaim.", rows "Apps / Chosen one by one in the picker. / N" and "Categories / Every app in the category, including ones you install later. / N", footnote "N selected", CTA "Continue", secondary "Edit selection". Progress 16/16.
Variants.
 Web-only picks stay in the choose state. On the simulator an empty dismiss advances.
Member understands.
 The privacy boundary (a count, never the list) and the difference between an app and a category. Every change is persisted, including an empty one.
Note.
 "N selected" counts apps only, not categories.
Code.
Tithe/Screens/Redesign/AppSelectionScreen.swift:72
, copy
:180-190
; flow
RedesignAppSelectionFlow.swift:9,36-103
.


==================== tree-3-the-three-path-branches-flow.html ====================
Tree 3. The three path branches — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 3. The three path branches
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
O19 What gets shielded
P1 Set your Tithe. · $10 to $200
P1 Set your Tithe. · same screen
P6 How do you want it measured?
P2 Where does your Tithe go? · Savings
P3 Which account does it leave from?
Tree 4 · Paywall
Plaid Link · source account
P4 Link Your Financial Account · consent
Plaid Link · destination account
P5 Linked · I will move the money myself
P7 How much?
P8 Which cause?
Future
Philanthropy
Fitness
Continue
I'll do this later
Continue
linked
exit or failure
I'll do this later
Link financial account
linked
exit or failure
I'll do this later
Continue


==================== tree-3-the-three-path-branches-notes.html ====================
Tree 3. The three path branches — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 3. The three path branches
After app selection the spine splits by the path chosen at the fork. The branches rejoin at the paywall. Future is the only branch with an external handoff (Plaid Link) and the only one with an "I'll do this later" exit.
P1
 Set your Tithe. (Future and Philanthropy)
Does.
 The only screen in onboarding where the value is chosen, so the only place "Set your Tithe" belongs (design law §1).
Shows.
 Headline "Set your Tithe." Sub "What is this time worth to you? Choose
the amount that moves if you end early." Large figure "$10" with caption "each time you reclaim". Track "$10" to "$200", steppers Less / More in $5 steps. CTA "Continue". No progress bar.
Variants.
 Identical copy and controls on both paths; the Philanthropy instance continues to P8 instead of P2.
Member understands.
 The Tithe is a value attached to attention, not a fee. It moves only if they end early.
Code.
Tithe/Screens/Redesign/AmountFutureScreen.swift:18,54
, copy
:30-50
; range
Tithe/Services/OnboardingStore.swift:26-27
; routing
OnboardingState.swift:778-781
.
P2
 Where does your Tithe go?
Shows.
 Headline. One weighted card on the live route: "Savings / An account you already hold." (Investments is behind
brokerageEnabled = false
.) CTA "Continue". Secondary "I'll do this later".
Variants.
 The link flow restores its step from what is already linked: nothing → P2, source linked → P4, both → P5.
Member understands.
 The destination is their own account. Skipping is allowed and leaves them unlinked, which matters at the first early exit (Tree 9, B4).
Code.
Tithe/Screens/Redesign/LinkChooseScreen.swift:17
, copy
:110-112
; policy
LinkAccountsPolicy.swift:16-23
; restore
RedesignLinkFlowModel.swift:190-194
.
P3
 Which account does it leave from?
Shows.
 Headline. Sub "You will sign in with your bank. Tithe never sees
your credentials." Static rows "Chase", "Bank of America", "Wells Fargo", "Capital One", "Search all institutions". CTA "Continue" (opens Plaid Link). Secondary "I'll do this later".
Variants.
 Failure lines above the CTA: "The connection to your checking account didn't go through. Try again in a moment." / "The connection couldn't be completed. Try again, or choose a different bank." Plaid exit returns silently. An OAuth bank returns through
app.takeyourtithe.com/oauth
 (Tree 14, X8).
Truth flag.
 The institution rows look like choices and do nothing; the bank is chosen inside Plaid.
Code.
Tithe/Screens/Redesign/LinkCheckingScreen.swift:18
, copy
:112-120
; sheet
RedesignLinkFlow.swift:134-160
; lines
CopyBank.swift:1921,1930
.
P4
 Link Your Financial Account (consent)
Does.
 The consent moment for read access to the destination account. Counsel-reviewed content.
Shows.
 Headline "Link Your
Financial Account". Sub "This is where your tithe lands when you break focus early." Rows: "Tithe looks. It never touches. / Tithe gets read-only access to the financial account you link." "A 30 day look back / We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history." "The match is all we keep / Once the transfer is matched, we keep that match and discard the rest." CTA "Link financial account". Secondary "I'll do this later" (hidden while verifying). Own chevron back and a two-segment bar.
Truth flags.
 The CTA diverges from the counsel-locked string "Link savings or brokerage account" (
LinkConsentScreen.swift:27-51
 records this). "30 day look back" vs the witness rule's 7-day window with one day of grace (
backend/functions/witnessRule.js:29,48
): the consent describes a wider read than the match uses. Founder and counsel item, not an engineering fix.
Code.
Tithe/Screens/Redesign/LinkConsentScreen.swift:52
, copy
:369-379
; failure
CopyBank.swift:1924
.
P5
 Linked, and the commitment
Shows.
 Headline "Chase Checking, ending 4289." Sub "Tithe looks. It never touches." Row "I will move the money myself when
a Tithe is due. / Agreed". Footnote "Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf." CTA "Continue". Records the commitment text and a consent call.
Truth flag.
 The headline is a literal and ignores the member's real bank, account and mask.
Member understands.
 The first-person commitment: they move the money, Tithe watches.
Code.
Tithe/Screens/Redesign/LinkCompleteScreen.swift:23
, copy
:79-92
; commitment
RedesignLinkFlowModel.swift:154-162
,
CopyBank.swift:1842-1845
.
P6
 How do you want it measured? (Fitness)
Shows.
 Single-select Steps, Calories, Minutes, Workouts; Steps preselected. CTA "Continue". Back to O19.
Note.
 A previously saved unit is not restored; it always opens on Steps.
Code.
Tithe/Screens/Redesign/FitGoalScreen.swift:16
, copy
:68-69
; flow
RedesignFitnessFlow.swift:29-50
.
P7
 How much? (Fitness)
Shows.
 Headline "How much?" Sub "This is what is carried if you step
away early." Grouped figure with the unit as caption, min and max, steppers. CTA "Continue".
Unit
Range
Step
steps
8,000 to 30,000
500
calories
100 to 1,500
50
minutes
30 to 180
5
workouts
1 to 5
1
Member understands.
 Native units, never dollars (do-not rule 12). This number is what is carried on an early end.
Code.
Tithe/Screens/Redesign/FitTargetScreen.swift:25
, copy
:111-115
; bands
OnboardingStore.swift:51-107
; save
RedesignFitnessFlowModel.swift:150-154
.
P8
 Which cause? (Philanthropy)
Shows.
 Headline. Single-select from the curated list: Doctors Without Borders, Khan Academy, The Nature Conservancy, Feeding America, St. Jude Children's. CTA "Continue", disabled until one is picked. Back to P1.
Member understands.
 The gift goes to an organisation they named, through Every.org, given by them (Tree 8, E5).
Code.
Tithe/Screens/Redesign/CharityPickerScreen.swift:43
, copy
:101-102
; list
Tithe/Models/Charity.swift:13-19
.


==================== tree-4-convergence-paywall-starting-schedule-enter-flow.html ====================
Tree 4. Convergence: paywall, starting schedule, enter — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 4. Convergence: paywall, starting schedule, enter
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tree 3 · any branch
C1 Fourteen days, then you decide.
StoreKit purchase sheet
C2 A few questions. · shipped intake, suede
alert: something interrupted
web sheet
C1c The App Store can't be reached · Try again
C3 Your schedule. · draft
C4 Your time is your own again.
Tree 6 · Tab shell
Tree 1 · G3 shipped paywall
Start the trial or Subscribe
subscribed
pending or failed
cancelled
Restore purchases, entitled
Terms of Service or Privacy Policy
store unreachable
already entitled, forward arrival
Build it
Not now
Looks right, writes schedules
Start from nothing
back
Enter Tithe
not entitled


==================== tree-4-convergence-paywall-starting-schedule-enter-notes.html ====================
Tree 4. Convergence: paywall, starting schedule, enter — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 4. Convergence: paywall, starting schedule, enter
C1
 Fourteen days, then you decide. (paywall)
Does.
 The subscription, stated once, with the trial length and the renewal price in one sentence.
Shows.
 Headline "Fourteen days, then you decide." (not eligible: "Choose your plan."). Plan cards from loaded products only: "Annual / $6.67 a month, billed yearly / $79.99" and "Monthly / Billed every month / $9.99", Annual preselected. Footnote "Fourteen days free. Then $79.99 a year, renewing until you cancel. Cancel any time in Settings." (not eligible: without the first clause). CTA "Start the trial" or "Subscribe". Secondary "Restore purchases", "Terms of Service", "Privacy Policy". Back arrow, no progress bar.
Variants.
 Preparing: CTA disabled. Store unreachable: cards and footnote removed, "The App Store can't be reached, so the plans can't load." with "Try again" / "Trying…"; Restore stays live. Purchase in progress: both disabled. Pending: alert "something interrupted" / "Your purchase needs approval before it can finish. You'll continue automatically once it's confirmed. No need to buy again." / "OK". Failed: same alert with the store's message. Cancelled: nothing. One product loaded: one card. Already entitled on a forward arrival: skipped. DEBUG: always skipped.
Truth flags.
 "$6.67 a month" is a literal that does not follow the live price. A possible first-render flash of the ineligible headline before eligibility resolves is noted in code but not verified. The shipped paywall at G3 is a different screen with different gaps (FD-130(c)).
Member understands.
 Exactly what they will pay and when, that cancelling is in iOS Settings, and that revenue is the subscription only.
Code.
Tithe/Screens/Redesign/PaywallScreen.swift:24
, copy
:362-384
, footnote
:234-238
; cards
Tithe/Components/Redesign/ConvergenceContentBlocks.swift:26-81
; model
RedesignPaywallFlowModel.swift:34-168
; bridge
PaywallLiveBridge.swift:24-91
.
C2
 A few questions. (starting schedule intake, shipped view)
Does.
 Three answers become a draft weekly schedule. The only screen between two redesign screens that renders in the shipped light "suede" register.
Shows.
 Headline "A few questions." Sub "Your answers become a starting schedule you can change." Groups: "When does your attention slip most?" (Mornings / During the workday / Evenings / Late at night), "How much focused time feels right to start?" (One short block / A couple of blocks / A more structured day), "Which days?" (Every day / Weekdays / Weekends). CTA "Build it" (all three answered). Secondary "Not now". No back.
Code.
Tithe/Screens/Schedules/StartingScheduleFlowView.swift:25
 rendered by
RedesignStartingScheduleFlow.swift:41-51
; strings
CopyBank.swift:1048-1080
.
C3
 Your schedule.
Shows.
 Headline "Your schedule." Sub "A draft, based on what you told us. Change anything now or later." One row per slot: label "Mornings", value "Mon–Fri", note "7:00–8:30 AM". CTA "Looks right" (writes the schedules and registers each block with DeviceActivity). Secondary "Start from nothing". Back keeps the answers.
Member understands.
 A draft, theirs to change. Nothing about it is a goal.
Code.
Tithe/Screens/Redesign/StartingScheduleScreen.swift:20
, copy
:96-99
; rows
RedesignScheduleRowMapping.swift:27-103
; writes
RedesignOnboardingContainerView.swift:213-226
.
C4
 Your time is your own again.
Does.
 The last onboarding screen. A statement, not a celebration.
Shows.
 Headline. Sub "You start reclaiming tomorrow at 7." (omitted with no schedule). CTA "Enter Tithe". Photo, mark, no back. One success haptic.
Truth flags.
 "tomorrow" is not checked against the draft's days (a Weekends draft on a Thursday). The hour has no AM/PM ("at 9").
Exit.
 Marks onboarding complete, then the gate chain runs again: G2 if signed out, G3 if not entitled, otherwise Home in its empty state (Tree 6, H10).
Code.
Tithe/Screens/Redesign/CelebrationScreen.swift:42
, copy
:76-78
; hour
RedesignCelebrationMapping.swift:11-15
; completion
OnboardingState.swift:577-599
.


==================== tree-5-leaving-onboarding-early-and-coming-back-notes.html ====================
Tree 5. Leaving onboarding early, and coming back — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 5. Leaving onboarding early, and coming back
Not a screen tree. The rules that decide where a member lands after quitting mid-onboarding, and what Back does.
Resume.
 The current screen is not persisted. On relaunch, a stored path puts the member at the fork (O6) with the path preselected; no stored path puts them at the manifesto. From the fork they walk forward again: O7, O8, the audit intro with hydrated answers, sign-in skipped if signed in, permissions from step 1, app selection with the persisted picks, amount prefilled, the link flow restored from what is linked, the paywall skipped only if entitled. (
OnboardingState.swift:178,330-340
;
RedesignAuditFlowModel.swift:38-43
;
RedesignLinkFlowModel.swift:190-194
.)
Staged, not landed.
 An onboarding-resume proposal (FD-134(c)) waits on the founder. It is not drawn here.
No working Back.
 Manifesto (beats only), thesis (arrow drawn, no-op), sign-in (panel Back returns to the threshold), permissions step 1 (none drawn), schedule intake, celebration.
Orphaned enum cases.
.intent
 (renders the shipped intent screen),
.kycCollection
,
.healthKitPriming
,
.notifications
 auto-advance; none is reached by a forward edge. DEBUG only (
OnboardingState.swift:363-370
).
Edge case, not verified.
 If protected data is unavailable at init, the stored path loads as nil and the member restarts at the manifesto even though a path exists (
OnboardingState.swift:506-524
).


==================== tree-6-the-tab-shell-and-home-flow.html ====================
Tree 6. The tab shell and Home — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 6. The tab shell and Home
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
Tab shell: Home · Schedule · Clarity · Community · Settings
Home resolver, top rank wins
H1 Screen Time access is off
H2 Complete transfer
H2b The 7 days passed
H3 Protected until · never visible, shield cover sits on top
H4 You start reclaiming in N minutes
H5 Came back to you · never visible, completion cover on top
H6 On its way to Future
H7 Reached Future · Settled
H8 Your time is still yours
H9 We can't read your Tithe history
H10 Start with what your attention is worth
H11 Decide where your attention goes
H12 Your time is still yours + carried card
Screen Time authorization prompt
Tree 9 · Fulfil transfer
Tree 9 · Ledger
Schedule month view, shipped
Tree 7 · Start reclaiming
Tree 9 · Settle carried Fitness
Screen Time off
obligation outstanding, 7 days not passed
obligation lapsed, 7 days passed
session active
schedule starts within 60 min
phase completed
transfer claimed, bank not yet confirmed
transfer verified, not yet dismissed
schedule within 24 h
ledger unreadable
no history yet
default
default + Fitness debt past day 10
Restore access
Complete transfer
I've made the transfer
View details
Done
Done
Try again
View terms
tap schedule cell
Start reclaiming
Start reclaiming
Start reclaiming
Start reclaiming
tap carried card


==================== tree-6-the-tab-shell-and-home-notes.html ====================
Tree 6. The tab shell and Home — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 6. The tab shell and Home
Home is one screen with twelve states. The resolver picks the highest-ranked state that applies (
Tithe/Screens/Home/HomeStateResolver.swift:50-70
), then the redesign maps it (
Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:19-33
) and draws it through
RedesignHomeFlow
 (
Tithe/Screens/Home/HomeView.swift:1076-1077
). Precedence, top wins:
Screen Time off > action outstanding (skipped while a session runs) > active > starting soon > just reclaimed > transfer pending > transfer settled > upcoming > unreadable > empty > idle
What the whole tab shell should tell the member.
 Five fixed tabs, titles from
Tithe/Utilities/CopyBank.swift:1284-1288
: Home, Schedule, Clarity, Community, Settings. Only the selected tab shows its title (
Tithe/Design/TitheTabsTheme.swift:493-495
). No tab carries a badge (no
.badge(
 under
Tithe/
). Home forces a dark tab bar (
RedesignHomeFlow.swift:225
). Six covers sit over every tab at app level and are drawn in their own trees: the Screen Time gate, the exit chain, the Fitness exit, the donation handoff, the consequence confirmation, and the audit check-in sheet (
Tithe/TitheApp.swift:824-1008
).
Note:
 the fifth tab is labelled "Settings" and hosts the shipped
SettingsView
; the redesign's
ProfileScreen.swift
 is not mounted (
TitheApp.swift:717-719
).
The shared notice line.
 Any Home state may carry one caption under its block. Four values exist (
CopyBank.swift:1868-1873
): "Your bank reversed the transfer. It stays open until you move it." · "Link the account you put it into, so Tithe can see it arrive." · "Couldn't check just now." · "Your Tithe is due. Reclaiming starts again once you move it." It is retired only after it has been drawn once (
HomeView.swift:1633-1636
).
H1
 Screen Time access is off
Does.
 States that nothing is shielded because the OS permission was withdrawn, and offers the one repair.
Shows.
 Eyebrow "Nothing is shielded". Headline "Screen Time
access is off." CTA "Restore access". No photo, no record card. Header row: date, Tithe mark, monogram.
Variants.
 On the live route this state is always hidden under the app-level Screen Time gate (Tree 1, G5), which presents on the same condition. A member whose access was revoked three times mid-session gets the shipped re-authorization modal instead.
Member understands.
 Where they are (Home), what their state is (unprotected), and the single action that changes it. Nothing else competes.
Code.
Tithe/Screens/Redesign/HomeScreen.swift:476-505
, copy
:1037,1053,1058
; action
HomeView.swift:360
; cover precedence
TitheApp.swift:824-860
.
H2
 Complete transfer (action outstanding)
Does.
 Holds Home until a Future transfer the member owes to themselves is made. Reclaiming cannot restart until it is.
Shows.
 Hero figure: the reclaimed duration, caption "reclaimed" (drops out when no session ended within 120 s of the record). Card: the dollar amount, "to Future", and "Reclaiming starts again once you move it." CTA "Complete transfer". Record card if history exists.
Variants.
 Skipped while a session runs (rank rule). The lapsed variant is H2b.
Member understands.
 What is due, to whom (themselves), and that the product is paused, not punishing. The three-question test passes on state.
Truth flag.
 "to Future" is fixed text even when the record's path is Philanthropy (
HomeScreen.swift:1061
; the shipped hero branched by method at
HomeView.swift:1165-1167
). Raise, do not fix here.
Code.
HomeScreen.swift:507-556
, copy
:1060-1077
; routing
RedesignHomeFlow.swift:126-141
; exit
HomeView.swift:361-372
.
H2b
 The 7 days passed
Does.
 Same hold as H2 after the witness window has closed; adds the on-your-word door.
Shows.
 Headline "The 7 days passed.
The transfer
hasn't moved." Sub "It stays open until you move it or confirm on your word. Reclaiming cannot start again until it does." CTA "I've made the transfer". Secondary "View details".
Member understands.
 The window is over, the obligation is still theirs, and there are exactly two ways forward.
Code.
Tithe/Screens/Redesign/ObligationScreens.swift:41
, copy
:155-161
; routing
RedesignHomeFlow.swift:117-138
; exits
HomeView.swift:377,1018-1034
.
H3
 Protected until (active, under the cover)
Does.
 Home's own active-session face. Never seen on the live route: the shield cover (Tree 7, S5) presents whenever the phase is active and cannot be dismissed (
HomeView.swift:1826-1833,1893-1896
).
Shows (if it were visible).
 "Protected until 5:30 PM." Hero clock, caption "remaining". Tile "N apps · shielded" (drops when the selection has no app tokens). Tile with the stake and "Future if ended early" (Future only, amount above 0). Bound-habits line when habits are bound. Quiet links "View terms" and "End early". No pill.
Note.
 "End early" here would skip the unlock gate and go straight to the pending exit; the shield's "Unlock options" does not. Dead code on the live route, flagged so nobody wires it without noticing.
Code.
HomeScreen.swift:558-647
, copy
CopyBank.swift:473
,
HomeScreen.swift:1079-1083
; exits
HomeView.swift:373-374
.
H4
 You start reclaiming in N minutes
Does.
 Tells the member a scheduled block is about to begin and what it will shield. No start button: the schedule will start it.
Shows.
 "You start reclaiming in 12 minutes." (refreshes each minute). Sub "3 apps will be shielded until 5:30 PM." (absent when the block has no apps). Link "View terms". Record sheet "Reclaimed this month" with comparison line, both disappear when empty.
Member understands.
 What is about to happen and when, without being asked to do anything. Passes the settles-once-decided rule.
Note.
 "View terms" pushes the shipped
ScheduleMonthView
, not the redesign Schedule tab (
HomeView.swift:1045-1049
). An ad-hoc start is not offered here, but Clarity's cross-tab start still would open setup.
Code.
Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:24
, strings
RedesignHomeMapping.swift:242-252,354-355
; link
HomeCommitFlowScreens.swift:250-265
.
H5
 Came back to you (just reclaimed, under the cover)
Does.
 Home's face for the moment after a natural completion. Effectively never seen: the completion cover (Tree 7, S6) sits on top and its "Done" moves the phase to idle.
Shows (if visible).
 "1 hour 30 minutes came back to you." Sub "Finished at 5:30 PM." No CTA. A "moved to Future — pending" widget is coded but always absent (
HomeView.swift:325
 passes nil).
Code.
HomeCommitFlowScreens.swift:70
, strings
RedesignHomeMapping.swift:256-295,356-363
.
H6
 On its way to Future (transfer pending)
Does.
 Acknowledges the member's claim that they moved the money, and says plainly that it is not yet verified.
Shows.
 Eyebrow "Transfer pending". Headline "On its way to Future." Dollar figure. Note "Attested from your side now. Your bank confirms within two business days, and only then does it read as verified." Cells: "Attested · Today 4:12 PM" and "Verified · Not yet". CTA "Done".
Member understands.
 The level of certainty (design law §3: name the level of certainty). Their word is on record; the bank's is not yet.
Code.
Tithe/Screens/Redesign/ObPendingScreen.swift:26
, copy
:147-152
; mapping
RedesignHomeMapping.swift:310-328
; exit
HomeView.swift:377
.
H7
 Reached Future · Settled
Does.
 Recedes a settled transfer. Shown once, dismissed by the member, then gone.
Shows.
 The settled dollar figure, "reached Future", micro label "Settled". Outline pill "Done". Photo and record card.
Member understands.
 It is closed. Acknowledged, not celebrated (no colour change, no animation).
Truth flag.
 "reached Future" is fixed text whatever the record's path (
HomeScreen.swift:1088
).
Code.
HomeScreen.swift:733-756
, copy
:1088-1090
; dismiss writes
tithe.witness.recedeDismissed.<id>
 (
HomeView.swift:1594-1597
).
H8
 Your time is still yours (upcoming within 24 h)
Does.
 Idle Home with a pointer to the next scheduled block.
Shows.
 Headline "Your time is still yours." CTA "Start reclaiming". Tappable cell "Tuesday 9:00 AM to 11:00 AM" with chevron. A consequence note under the cell is coded but always empty on the live route (
HomeView.swift:302-304
 passes nil amount and path).
Member understands.
 Nothing is running, something is scheduled, and they can start now anyway.
Code.
HomeScreen.swift:845-862
, copy
:1085-1086
; cell string
RedesignHomeMapping.swift:224-237
.
H9
 We can't read your Tithe history
Does.
 The unreadable state, distinct from empty. The store failed, a schedule fetch failed, or a session fetch failed.
Shows.
 Headline "We can't read your Tithe history right now." Outline pill "Try again". Photo, no record card.
Member understands.
 Their history exists and cannot be shown, which is not the same as having none (design law §9).
Note.
 It ranks below upcoming and settled, so an unreadable store goes unstated whenever those apply (
HomeStateResolver.swift:65-67
).
Code.
HomeScreen.swift:797-813
, copy
:1095-1096
; inputs
HomeView.swift:1643-1711
.
H10
 Start with what your attention is worth (empty, first run)
Does.
 The first Home a new member sees after onboarding. No modules, no zeros.
Shows.
 Headline "Start with what your attention is worth." CTA "Start reclaiming". One line 64 pt below: "Your first session starts the count."
Member understands.
 There is nothing to review yet and exactly one thing to do. Do-not rule 8 (no placeholder zeros) is honoured.
Code.
HomeScreen.swift:772-795
, copy
:1086,1092-1093
.
H11
 Decide where your attention goes (idle)
Does.
 The default Home for a member with history and nothing pending.
Shows.
 Headline "Decide
where your
attention goes." Sub "And what it's worth." CTA "Start reclaiming" (no haptic on this pill). Date only in the header. Record sheet: reclaimed figure, "Reclaimed this month", comparison line; both vanish when empty.
Variant, carried Fitness.
 A
HomeCarriedStandingCard
 appears: "7,000 of 10,000" in native units, caption "delivered", a 5 pt track, "2 days remaining", micro label "Carried". Carrying is a state, not a rank (design law §7).
Member understands.
 What has accumulated this month (proof before performance) and what to do next. Home is short when there is little to show.
Code.
Tithe/Screens/Redesign/HomeIdleScreen.swift:30
, copy
:324-328
; carried card
HomeScreen.swift:1205-1281
, strings
CopyBank.swift:452-453,480-488
; start
HomeView.swift:1599-1603
.
H12
 Your time is still yours + carried alert card (idle, debt past alert threshold)
Does.
 Idle Home once a carried Fitness obligation has aged past its alert day. Adds a card that opens the settle-another-way flow.
Shows.
 Headline "Your time is still yours." CTA "Start reclaiming". Card: remaining amount in native units, "carried 10 days", row "Keep it open, or settle it another way".
Member understands.
 The obligation is old, still theirs, and there is a second way to close it. No scolding language.
Code.
HomeScreen.swift:716-731,904-946
, copy
:1085,1098
,
CopyBank.swift:500-501
; routing
RedesignHomeFlow.swift:158-159
; card exit
HomeView.swift:379,1039-1042
.


==================== tree-7-start-reclaiming-from-home-to-an-active-session-and-o.html ====================
Tree 7. Start reclaiming: from Home to an active session and out the far end — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 7. Start reclaiming: from Home to an active session and out the far end
One full-screen cover hosts the three-step setup (
HomeView.swift:999,1847-1886
;
Tithe/Screens/Redesign/Integration/RedesignSetupFlow.swift:13
), stepping through terms, path, review (
Tithe/Screens/SetupFlowView.swift:13-52
). The redesign files
SessionSetupScreen.swift
 and
ShieldPhaseScreens.swift
 are reachable only from the debug router and are not drawn here.
S1
 Terms: what's your attention worth?
Does.
 Sets the Tithe and the time in one screen. This is the only screen where the value is chosen, so it is the only place "Set your Tithe" language belongs.
Shows.
 Hero: "$40" on money paths, or "8,000" plus a unit noun on Fitness. Under it "What's your attention worth?". Path pill "FUTURE ›". Slider "$10" to "$200", or floor-to-cap in native units with the row Steps / Calories / Minutes / Workouts. Rows under "Time to reclaim": Date Today · Starts Now · Ends 5:30 PM · Length 25m. Row "Shielded: 3 apps" or "Select apps". Toggle "Shield during calendar events". Inert row "Repeats: Does not repeat". Consequence line: "End early and $40 redirects to your Future." or "End early and the remaining steps carry forward." CTA "Start reclaiming" (disabled only at zero length). Close X.
Variants.
 Future names the linked account, else the account label. Philanthropy names the charity, else "your chosen cause". Fitness names "Apple Health" and shows native units. A calendar card "From your calendar · Standup is on your calendar, 9:00 AM to 9:30 AM." with "Use this time" appears only while a pending calendar event is running.
CTA resolution, in order.
 Screen Time not authorised → alert "Screen Time Access Required" (Enable Access / Open Settings / Cancel). No apps on a device → the Apple picker. Fitness with Health unverified → S1h. Otherwise commit haptic, strikes reset, duration and stake persisted, advance to S2.
Member understands.
 The price they are putting on their attention, how long, what is shielded, and exactly what happens if they end early. Clarity rises with consequence.
Notes.
 The persisted app selection is deleted after every session (
Tithe/Services/SessionService.swift:1883
), so each new setup opens with "Select apps" and the first tap opens the picker. This is read from code, not verified on device.
Code.
Tithe/Screens/SessionSetupView.swift:36
, mounted
RedesignSetupFlow.swift:55-58
; strings
CopyBank.swift:1953-2012
; CTA order
SessionSetupView.swift:163-172,998-1028
; peripherals
Tithe/Screens/SessionSetupPeripherals.swift:41-283
.
S1h
 Earn the unlock through movement (Health, Fitness only)
Does.
 Asks for Apple Health only at the moment Fitness needs it, and says what is lost if it is refused.
Shows.
 Headline "Earn the unlock through movement." Sub "Only needed if you send your time to Fitness." CTA "Connect Apple Health". Secondary "Not now". Footnote.
Variants.
 Denied: the line "Fitness stays unavailable as a redirect. Future and Philanthropy still work." and the CTA stays live. Granted: the start is re-attempted from wherever it was interrupted (S1 or S3).
Member understands.
 Why the permission is asked now, what it enables, and that the other two paths do not need it (design law §8).
Code.
Tithe/Screens/Redesign/PermissionsScreen.swift:864-868
, denied line
CopyBank.swift:968
; presentation
SessionSetupView.swift:406-421
,
RedesignSetupFlow.swift:94-100,176-180
.
S2
 Where it redirects
Does.
 The path choice for this session, as three photographed panels.
Shows.
 Eyebrow "Where it redirects". Panels Future, Fitness, Philanthropy in that order, each with the member's own destination as its second line (account name, goal in native units or "Apple Health", charity or "your chosen cause"). Selected panel is marked. Back chevron.
Variants.
 Future is omitted when
launchConfig.savingsEnabled
 is false (
CommitFlowSessionScreens.swift:120
). This is the only redesign chooser that reads the flag; the onboarding fork does not (Tree 3).
Member understands.
 Which of their three standing destinations this particular time will feed.
Code.
Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:45
, eyebrow
:146
; destinations
RedesignSessionLoopMapping.swift:133-144
; pick writes
selectedMethod
 (
RedesignSetupFlow.swift:64-69
).
S3
 Two hours. Reclaim them. (review and commit)
Does.
 The last look before the shield drops. Commit is a slide, not a tap.
Shows.
 Headline "TWO HOURS. RECLAIM THEM." (spelled-out whole hours, otherwise "2h 30m"; drawn uppercased). Cells: Time "09:00 to 11:00" · Shielded "3 apps" · Tithe "$40" or "8,000 steps" · Redirects to "Future". Note "Nothing moves unless you end early." Control "Slide to commit" / "Release to commit". Back.
Variants.
 Fitness with Health unverified → S1h. No apps → picker seeded from the persisted selection. Screen Time missing → logged only, nothing shown to the member.
Member understands.
 The full terms in four facts and the one truth that makes the commitment safe to make: nothing moves unless they end early.
Notes, all read from code.
 There is no hold-to-confirm here; commit is a slide (
CommitFlowSessionScreens.swift:256
) and plays no haptic. If the engine refuses the start (obligation outstanding, empty selection, onboarding incomplete, encode failure:
SessionService.swift:307-361
) the cover still dismisses and the phase stays at setup rather than idle, which the paywall gate keys on (
TitheApp.swift:618
). The shielded count differs by screen: terms counts apps and categories, review adds web domains, the Home tile counts apps only. Time is 24-hour here and 12-hour on the terms screen.
Code.
CommitFlowSessionScreens.swift:207
, note
:324
; headline
RedesignSessionLoopMapping.swift:25,67-76
; cells
:105-113
; gate order
RedesignSetupFlow.swift:128-151
; control
Tithe/Components/Redesign/SessionLoopControls.swift:330-331
.
S5
 The shield (active session)
Does.
 The calm screen. It cannot be dismissed, the tabs are unreachable, and nothing on it asks for a decision.
Shows.
 Session name uppercased: always the time-of-day bucket MORNING / AFTERNOON / EVENING / NIGHT, because the schedule label is passed as nil (
RedesignShieldFlow.swift:28
). Line "Redirecting to Future". A dial with "1:27" and the caption "left to reclaim". CTA "Stay focused" (haptic only, changes nothing). Quiet link "Unlock options". Redraws every 60 s; remaining time is the persisted scheduled end minus now, progress is elapsed since the persisted start.
Variants.
 All three paths look the same except the redirect line. A scheduled, Watch, or calendar start lands here without passing S1 to S3, using the member's standing method and amount. The Fitness consequence-active phase after an early exit keeps the shipped
ActiveSessionView
 with its secondary hidden (Tree 8).
Side effects of arriving.
 Shields applied, selection written to the App Group, scheduled end and start persisted, DeviceActivity monitoring started, Community presence written, Live Activity and Watch raised ("$40 to Future if you break early", or "8,000 steps if you break early").
Member understands.
 Where they are (reclaiming), how much is left, and where the value goes if they leave. Once the decision is active, the interface settles (design law §7). Do-not rule 6 holds: no prominent CTA.
Notes.
 During the unlock phase this cover and the app-level exit cover both present; which is on top was not verified. When Home is not the selected tab, whether the cover still presents was not verified.
Code.
ShieldScreen
CommitFlowSessionScreens.swift:369
, copy
:455-457
; flow
Tithe/Screens/Redesign/Integration/RedesignShieldFlow.swift:16-84
; start side effects
SessionService.swift:335-405,1769-1777,1931-1969
; Live Activity line
Tithe/Services/SessionLiveActivityController.swift:83-118
; relaunch
SessionService.swift:704-739
.
Other starts that land on S5
Source
Duration
Apps
Tag
If the engine refuses
Code
Scheduled block
minutes to the block's end
the block's own selection
scheduled
breadcrumb written; Home shows the refusal notice on next foreground if within 24 h
Tithe/Services/ScheduleService.swift:258-300
;
HomeView.swift:975-984
Watch
the minutes chosen on the watch
the persisted selection, which is nil after every session
ad hoc
logged only
Tithe/Services/WatchSessionBridge.swift:25,70,108
Calendar event
now to the event's end
the persisted selection
calendar
dropped silently, retried on the next rescan
Tithe/Services/CalendarService.swift:459-494
Clarity tab
opens S1, not S5
RedesignClarityTab.swift:285-290
S6
 Reclaimed. Finished on its own. Nothing is due.
Does.
 States completion when time runs out. Identical for all three paths.
Shows.
 Headline "2h reclaimed." Sub "Finished on its own. Nothing is due." CTA "Done". Photo. No back.
Arrival cue.
 One tap haptic and the acknowledgement sound (
RedesignTerminalFlow.swift:76-79
). Before it draws: shields cleared, a session recorded, the completion notification fired, the Live Activity ended, the widget snapshot refreshed.
Member understands.
 It is over, they kept the whole time, and nothing is owed. Completion is a state, not a victory.
Code.
Tithe/Screens/Redesign/SessionExitScreens.swift:206
, copy
:242-244
; flow
Tithe/Screens/Redesign/Integration/RedesignTerminalFlow.swift:22-27,84-86
; engine
SessionService.swift:1574-1637
.
S7
 Save as Preset (shipped sheet)
Does.
 Offers to keep this session's shape under a name. Appears on the phase change from completed to idle.
Shows.
 Title "Save as Preset". Field "Preset name" prefilled "25 min session". Buttons "Save" and "Skip". Also triggers the App Store review prompt gate.
Notes.
 Nothing on the redesign route reads presets back; only the shipped
PresetsManagementView
 does. A candidate for a founder decision, not a fix here.
Code.
HomeView.swift:1966-2039
.


==================== tree-8-end-early-flow.html ====================
Tree 8. End early — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 8. End early
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
S5 Shield
E1 This is what keeping it up looks like.
E2 What will you spend it on? · hold 900 ms
S6 Reclaimed.
alert: The shield didn't come back.
E3 Into your savings, moved by you. / To cause, given by you.
E6 Your session ended early. · shipped decision view
E4 $40 to Chase Savings. · Transfer pending
Every.org page in Safari
E4 $40 to Feeding America. · Settled. Nothing is carried.
E5 not completed. · shipped confirmation
Tree 9 · Home: Complete transfer
Tree 9 · Home: Settled
E8 Carried · The movement is open.
E7 Earn-back lock · shipped active view
E8b 8,000 steps delivered. · Settled.
E8c The two days passed.
Tree 6 · Home idle with carried card
E6x How do you want to settle it? · redesign Fitness exit
Unlock options
Keep reclaiming or back
End now
Keep going
Keep going, time already up
shield cannot be restored twice
hold complete, Future or Philanthropy
hold complete, Fitness
Go back
Move it, time already up
Move it and step away, Future
Move it and step away, Philanthropy
donation-complete
Close, exit, or 5 min timeout
Done
Done
Continue
Continue session
Carry it forward or Unlock my apps
Return to yourself
goal met
time runs out
Done
Done
Done


==================== tree-8-end-early-notes.html ====================
Tree 8. End early — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 8. End early
Three gates stand between the shield and any consequence. Each one offers the way back. The third gate differs by path: Future and Philanthropy meet the money gate; Fitness meets the movement decision. All of it runs in one app-level cover (
Tithe/TitheApp.swift:886-917
); the chain is
Tithe/Screens/Redesign/Integration/RedesignExitChain.swift
.
E1
 This is what keeping it up looks like. (gate 1)
Does.
 Shows the member what the time is worth before offering the exit. No amount, no threat.
Shows.
 Hero: time reclaimed so far, label "Reclaimed so far". Tiles "A month of this" and "A year of this" (duration ×4 and ×52). Line "52 hours a year is a language begun, an instrument learnt, a body retrained. One evening a week does that." CTA "Keep reclaiming". Secondary "End now". Back chevron. Shields stay up, the timer keeps running. "End now" plays the gate-cross haptic.
Member understands.
 The value of continuing, stated as what it compounds to. Recognition before persuasion.
Code.
Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:488
, copy
:596-617
; tiles
RedesignSessionLoopMapping.swift:182-187
; chain
RedesignExitChain.swift:21-38
.
E2
 What will you spend it on? (gate 2, hold to step away)
Does.
 The physical commitment gate. A 900 ms hold, so an exit is never a slip.
Shows.
 Remaining time with the label "still yours". Headline "What will you spend it on?" CTA "Keep going". Secondary "Hold to step away" with a progress fill. Hold completion plays the consequence haptic.
What the hold does by path.
 Future and Philanthropy: the timer stops and the session is held; shields stay up; go to E3. Fitness: shields drop at once, monitoring stops, the weekly break count increments, a Health refresh starts; go to E6.
Member understands.
 They still hold the time, and stepping away is a deliberate act.
Note.
 "Keep going" past the scheduled end completes the session naturally and shows S6, nothing charged. Two failed shield restores end the session with nothing charged and show E9.
Code.
Tithe/Screens/Redesign/SessionExitScreens.swift:35
, copy
:97-100
; hold
Tithe/Components/Redesign/TitheHoldButton.swift:294
; engine
Tithe/Services/SessionService.swift:517-558,909-956
.
E3
 The money gate (gate 3, Future and Philanthropy)
Does.
 The last look at the amount and the destination, stated in the member's own agency.
Shows.
 Amount with the label "Your Tithe is due". Headline by path: Future "Into your savings, moved by you." Philanthropy "To Feeding America, given by you." CTA "Move it and step away" (money-confirm haptic). Secondary "Go back".
What the CTA does.
 If the scheduled end has already passed: completes naturally, nothing charged, S6. Otherwise: the early-exit session is recorded, shields and session keys cleared, the consequence trigger started (not awaited), the phase set to early exit, and Home returns to idle underneath. Future → E4. Philanthropy → the Every.org handoff.
Member understands.
 Who moves the money (they do) and where. Clarity rises with consequence.
Notes.
 A "Carried until you deliver it." headline exists for Fitness but is unreachable (Fitness never enters this phase). Killing the app on E1, E2 or E3 resumes the session as active with shields up and no charge (Tree 15, R3).
Code.
SessionExitScreens.swift:131
, copy
:184-186
; headlines
RedesignSessionLoopMapping.swift:36-38,199-207
; engine
SessionService.swift:577-635
.
E4
 Consequence confirmed (redesign)
Does.
 States what just happened. One screen, two paths.
Shows.
 Future: eyebrow "Transfer pending", headline "$40 to Chase Savings." (linked account name, else the path name), sub "Tithe is watching for it.", CTA "Done". Philanthropy after a completed gift: headline "$40 to Feeding America.", sub "Settled. Nothing is carried.", CTA "Done". Arrival cue: one tap haptic and the acknowledgement sound. A back chevron is drawn and does nothing.
Truth flag.
 "Tithe is watching for it." is not true at this moment: the record is owed with no claim, and upkeep checks only claimed records. Nothing is watched until the member taps "I've made the transfer" (Tree 9, B4). Raise for the founder; a copy or a behaviour decision.
Member understands (as coded).
 Future: a transfer is theirs to make, and Home will hold until it is. Philanthropy: closed.
Code.
Tithe/Screens/Redesign/ConsequenceScreens.swift:237
, copy
:292-303,209
; chain
RedesignExitChain.swift:99-123
; record
Tithe/Services/ConsequenceService.swift:191-207
; upkeep
Tithe/Services/SettlementService.swift:309-324
.
E5
 not completed. (shipped confirmation, fallback)
Does.
 The shipped confirmation view, reached for every pair the redesign screen does not cover: a Philanthropy gift that did not complete (Safari closed, exit link, five-minute timeout, no cause set, failure), and a no-method owed record.
Shows.
 Headline "not completed." Detail "the donation did not complete. it's in your ledger." CTA "Continue". Lowercase shipped register. Does not auto-dismiss on this route. Tap haptic, acknowledgement sound, VoiceOver announcement.
Member understands.
 The gift is still theirs to make; it is in the ledger and Home will hold (Tree 9, B1).
Code.
Tithe/Views/ConsequenceConfirmationView.swift:9
, copy
:131-176
; mount
TitheApp.swift:982-996
.
The Every.org handoff (Philanthropy)
Does.
 Opens the charity's page in an in-app Safari view with the amount prefilled. The member gives; Tithe never touches the gift.
URL.
https://www.every.org/{slug}?amount=N&frequency=ONCE&success_url=tithe://donation-complete&exit_url=tithe://donation-exit&no_exit=false
 (
Tithe/Services/DonationService.swift:80-97
).
Returns.
tithe://donation-complete
 → a completed record → E4. Safari Close or
tithe://donation-exit
 or no callback within 300 s → an owed record → E5. If the URL cannot be built: "Couldn't open the donation page." / "The obligation stays in your ledger." / "Close".
Truth flags.
 The amount recorded on success is the amount Tithe asked for, not a verified figure (
ConsequenceService.swift:501-507
). If the app is killed during the handoff and relaunched within five minutes, the pending markers are cleared and no record is written at all (
:448-458
), so a gift can vanish from the ledger. A gift whose return link never fires stays outstanding forever now that "Confirm on my word" is hidden for Philanthropy (FD-130(b), founder's).
Code.
Tithe/Views/SafariView.swift:12,53-65
; mount
TitheApp.swift:938-960
; handlers
ConsequenceService.swift:475-566
.
E6
 Your session ended early. (Fitness decision, shipped view)
Does.
 The Fitness third gate as it actually ships. Offers two ways to settle the movement, and the way back.
Shows.
 Headline "Your session ended early." Sub "You've hit 3,200 of 8,000 steps." (discharged: "You've already hit 8,000 steps today. Nothing owed."). Cards: "Move to unlock now / Apps stay blocked until you hit 8,000 steps." and "Carry the gap forward / 2,400 per day for the next 2 days." (or "Nothing carries forward."). Confirm label follows the selection: "Select an option" (disabled), "Return to yourself", "Carry it forward"; discharged: "Unlock my apps". Always: "Continue session". A line "Second early exit this week." with an ordinal.
Truth flags, all read from code.
 (1) The redesign Fitness exit screen (E6x, "How do you want to settle it?") can never appear on a real exit: the break count is incremented before the screen is built and anything above zero reads as a repeat, so the builder always returns nil and this shipped view shows every time (
SessionService.swift:529
;
RedesignExitChain.swift:75-79
;
FitnessExitDecisionView.swift:630-634
). (2) The ordinal uses count plus one, so the first break of the week reads "Second early exit this week." Two staged proposals address this (FD-139(b) and FD-140(b), mutually exclusive) and wait on the founder. (3) A charity give-back option exists in the enum and is wired to a handler, but no card sets it. (4) "Nothing owed" uses a banned word.
What each choice does.
 "Return to yourself": if the goal is met or Health is unreadable, ends with no debt → E8; otherwise re-applies shields, starts polling, appends a pending record → E7. "Carry it forward" / "Unlock my apps": with a gap, saves a debt starting at tomorrow's midnight and a pending record → E8; with no gap, ends with no debt → E8. "Continue session": shields back, break count reduced by one → S5.
Member understands.
 The gap in native units, the two honest ways to close it, and that continuing is still open.
Code.
Tithe/Views/FitnessExitDecisionView.swift:28
, copy
:245-250,304,357-368,519,560-566
,
CopyBank.swift:2236
; mount
TitheApp.swift:894-909
; engine
SessionService.swift:1288-1362,1447-1520
.
E7
 Earn-back lock (shipped active view)
Does.
 Apps stay shielded until the movement target is reached or the original session end passes. The Live Activity ends here even though shields are up.
Shows.
 The shipped active view with "Stay focused" and "left to reclaim"; "Unlock options" hidden. The shield screen a blocked app shows reads "In session" with no figures (Tree 14, X3).
Exits.
 Goal met → completed record → E8b. Window expires → carry-forward debt and an expired record → E8c.
Truth flag.
 The earn-back progress written each poll is never shown on the shield or the lock screen. Killing the app here resumes as active or auto-completes; the poller does not restore itself (Tree 15, R3).
Code.
Tithe/Screens/ActiveSessionView.swift:48
 via
RedesignShieldFlow.swift:22-23,51-66
;
Tithe/Services/FitnessConsequenceService.swift:202-299
; phase
Tithe/Models/SessionPhase.swift:142-183
.
E8
 Carried. The movement is open.
Shows.
 Eyebrow "Carried". Headline "The movement is open." Block: delivered count, "of 8,000", a fraction, and "2 days remaining" / "1 day remaining" / "Closed". Footnote "Tithe reads this from Apple Health. Nothing is settled until the target is reached." CTA "Done" (returns to idle; the carried card appears on Home). Dead back chevron. Arrival cue.
Truth flag.
 This screen also shows when nothing is carried: the discharged "Unlock my apps" path, no goal on record, Health unverified, and a failed shield restore all render "Carried / The movement is open." with "2 days remaining" (
RedesignTerminalFlow.swift:28-31,124-125
). A member who owes nothing is told the movement is open. Raise.
Member understands (as intended).
 Carrying is a state, not defeat. The target, the delivered count, and the days left.
Code.
Tithe/Screens/Redesign/ConsequenceScreens.swift:28
, copy
:104-131
; window line
RedesignSessionLoopMapping.swift:40-43,219-244
; flow
RedesignTerminalFlow.swift:28-54,112-136
.
E8b
 8,000 steps delivered. Settled.
Shows.
 Headline with the target in native units. Sub "Settled. Nothing is carried." CTA "Done". Acknowledged, not celebrated.
Code.
ConsequenceScreens.swift:155
, copy
:208-209
.
E8c
 The two days passed.
Shows.
 Headline "The two days passed." Footnote "4,800 steps was not delivered. It stays on the record." CTA "Done".
Truth flags.
 It is shown when the earn-back window (the original session end) runs out, not after two days (
SessionService.swift:1386
). The debt minted at expiry starts tomorrow, so the window line under this headline reads "2 days remaining". Both derived from code, not run.
Code.
ConsequenceScreens.swift:110,131
;
FitnessConsequenceService.swift:226-299
.
E9
 The shield didn't come back. (system alert)
Shows.
 "The shield didn't come back." / "Your session ended because the apps could not be locked again. Nothing was charged, and nothing is owed. You can start a new session whenever you're ready." / "Continue". On Fitness, E8 also shows (the flag above).
Code.
TitheApp.swift:1152-1166
; strings
CopyBank.swift:1754-1756
; trigger
SessionService.swift:909-923
.
Not mounted on this route
EarlyExitDecisionView
,
ExitConfirmView
,
SessionCompleteView
, and
ReceiptView
 are compiled but not presented (
TitheApp.swift:524-537
;
HomeView.swift:1912-1916
;
RedesignTerminalFlow.swift:33-44
). The receipt's
mailto:support@takeyourtithe.com
 is therefore unreachable.


==================== tree-9-obligations-and-the-ledger-flow.html ====================
Tree 9. Obligations and the ledger — flow
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 9. Obligations and the ledger
Solid arrows: the member acts. Dotted arrows: the system moves them. Dark capsules and cylinders: surfaces outside the app. Light chamfered boxes: gates the code decides. Dashed: never visible or staged. Node details are on the board to the right.
E4 Transfer pending · Done
H2 Complete transfer
E5 not completed · Continue
B4 Fulfil · Move it into your savings. / Link the account you put it into. / Give $40 to cause within 7 days.
H2b The 7 days passed
B7 Every Tithe. · ledger
H6 On its way to Future
H7 Settled
Home with one notice line
B4c Choose a cause · shipped picker
Every.org page
Home idle
H12 carried card, day 7 or later
B8 Choose how to settle it.
B9 Tithe History · shipped ledger
Complete transfer
7 days pass
I've made the transfer
View details
next foreground
I've made the transfer, claim saved, no match yet
I've made the transfer, match
I've made the transfer, reversed, unlinked, or check failed
Confirm on my word
Give now, no cause
Give now
complete
close
Done
window closes
Done or 24 h
tap
Continue, either card
store unreadable


==================== tree-9-obligations-and-the-ledger-notes.html ====================
Tree 9. Obligations and the ledger — notes
Tithe Screen Atlas · 2026-09-26 · redesign route at 96c175c6
Tree 9. Obligations and the ledger
An obligation is never stored as a state. It is derived from a consequence record each time it is read (
Tithe/Services/ObligationPolicy.swift:79-88
). Only records after the launch date, 2026-08-23, gate Home (
:47-59
).
Derived state
Condition
Gates Home
Where the member sees it
outstanding
owed, no claim, not settled
yes
H2 "Complete transfer"; ledger "Outstanding"
pending witness
claimed, within 7 days of the exit
no
H6 "On its way"; ledger "Pending"
lapsed
claimed, past the window
yes
H2b "The 7 days passed"; ledger "Lapsed"
verified
settled by a matched transaction
no
H7 "Settled" for 24 h; ledger "Verified"
attested
settled on the member's word
no
H7, identical; ledger "On your word"
not an obligation
Fitness, expired, or completed
no
ledger "Settled" or "Closed"
The witness rule.
 Exact amount, into the destination account, money coming in, dated from one day before the exit to seven days after (
backend/functions/witnessRule.js:29,48,88-89
;
Tithe/Services/WitnessRule.swift:19,36,55-78
). One transaction settles one obligation. A match wins over the member's word.
Attestation
 is allowed when the witness capability is not available or the window has passed (
ObligationPolicy.swift:104-109
); the screen hides it on Philanthropy.
Withdraw:
 a posted transaction that contradicts a pending match reverts the record to owed. Nothing here is deployed to the production backend as of 2026-09-21 (
.planning/STATUS.md
).
B4
 Fulfil (settle an obligation)
Does.
 The member reports the transfer, or gives, and Tithe checks.
Shows.
 Figure with label "outstanding". Future, linked: headline "Move it into your savings.", rows "From / Chase Checking" and "Into / Chase Savings", footnote "Tithe checks once each time you open it. It cannot move the money for you.", CTA "I've made the transfer". Future, not linked: headline "Link the account you put it into.", sub "Tithe cannot see it arrive until the account is linked.", rows "Amount" and "Into: Not linked", same footnote and CTA. Philanthropy: headline "Give $40 to Feeding America within 7 days.", row "Amount", CTA "Give now". Secondary "Confirm on my word" (Future only, when the window has passed or the last check was not available). Working: dimmed, "Checking for your transfer".
What the CTA does.
 Saves the claim first, then calls
witnessCheck
 once per record per foreground. Results: settled → H7; pending → H6; withdrawn → notice "Your bank reversed the transfer. It stays open until you move it."; needs relink → notice "Link the account you put it into, so Tithe can see it arrive."; failed → notice "Couldn't check just now."; awaiting donation → Every.org.
Truth flag.
 The not-linked screen's headline tells the member to link an account, and nothing on this route opens Plaid Link. The only link surfaces are in Settings (Tree 13, T11). A member who skipped linking in onboarding and ends early on Future has no path from here to the fix.
Member understands.
 What they owe themselves, where it goes, and that Tithe only looks. "Confirm on my word" names the level of certainty.
Code.
Tithe/Screens/Redesign/ObligationScreens.swift:336
, copy
:494-502,514-526
,
CopyBank.swift:1865-1876
; mapping
RedesignObligationMapping.swift:90-184
; flow
RedesignFulfillFlow.swift:19-173
; settle
SettlementService.swift:166-281
.
H6
 On its way (see Tree 6)
Truth flags.
 "Your bank confirms within two business days" is not in the code; the window is seven days, checked once per foreground. "Done" pushes the ledger rather than dismissing. "Attested" here labels the claim, a different state from the ledger's "On your word".
H7
 Settled (see Tree 6)
Truth flag.
 Verified and attested settlements look identical; "reached Future" is fixed text for Philanthropy too.
B8
 Choose how to settle it. (carried Fitness, day 7 or later)
Shows.
 Eyebrow "Carried 10 days". Headline "Choose how to settle it." Cards "Carry it forward / 4,800 steps / Stays open. No deadline changes." and "Give instead / $40 / Settled now, to a cause of your choosing." CTA "Continue". Back.
Truth flag.
 Both choices only dismiss. Nothing is written (
RedesignDebtSettleFlow.swift:27-28
). "Settled now" is promised and does not happen. The debt closes only by delivery on reconcile, or lapses at day 14 (
SessionService.swift:1803-1844
;
Tithe/Models/FitnessDebt.swift:296-305
). Raise.
Code.
ObligationScreens.swift:199
, copy
RedesignObligationMapping.swift:190-192,262-287
.
B7
 Every Tithe. (ledger)
Shows.
 Headline "Every Tithe." Rows: "$40 to Chase Savings" / "$40 to Feeding America" / native units for Fitness; note "Opened 3 hours ago" or "Sep 21"; status "Outstanding" / "Pending" / "Verified" / "On your word" / "Lapsed" / "Settled" / "Closed", Fitness "Settled" / "Completed" / "Carried". Empty: "Your tithes will appear here." CTA "Done". No row actions.
Member understands.
 The full record, each with its level of certainty named. Proof, not performance.
Code.
ObligationScreens.swift:567
, copy
:687-688
,
CopyBank.swift:366
; rows
RedesignObligationMapping.swift:30-86
; flow
RedesignLedgerFlow.swift:32-77
.
B9
 Tithe History (shipped ledger)
Reached from.
 Settings "Tithe History", the shipped paywall, and B7 when the store is unreadable. Rows carry "fulfill" on outstanding money records and open a sheet with "fulfill" / "try again" / "watching for your transfer", failure lines "your bank connection needs renewing in settings before this can move. it stays in your ledger." and "that didn't go through. it stays in your ledger.", toast "fulfilled.".
Note.
 A second, lowercase ledger coexists with B7 on the same route.
Code.
Tithe/Screens/LedgerView.swift:14
, copy
:497-561,664-666,749-752,849
.
Session History (from Settings)
Early exits read "Redirected" in the destructive colour. Error "Couldn't load your history." / "Your sessions are safe. Try again in a moment." Empty "No sessions yet. Start your first focus session from Home." (
Tithe/Screens/SessionHistoryView.swift:8,82-95,261-275,367
).