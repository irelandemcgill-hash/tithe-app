# Merged intake: engineering trace, 2026-10-11

The founder's Consolidated UX Direction (DEC-129 to DEC-136) left four things to engineering:
what screen 19's answers feed, the default times behind a daypart, where Apple's picker can sit,
and what history the app can measure. This is that trace. It changes no code and approves
nothing (DEC-082).

Read at the lane head `ef5a3ae8`. "(checked)" means the session read that line itself on
2026-10-11. "(reader)" means one of four read-only readers reported it with the citation and the
session did not re-read it. "Inferred" means reasoned from code, not run.

## What changes the design

1. **Screen 19's answers feed nothing.** They are verdicts per named app, and the only code
   that reads them is screen 19 itself. There is no consumer to protect.
2. **Apple's picker cannot give the app a name.** The audit's one live consumer, Clarity's
   card, prints app names. With tokens that row goes blank.
3. **The picker must follow Screen Time permission and nothing else.** Today permission comes
   after sign-in, so an intake that opens with app selection moves permission ahead of the
   account, or the intake moves behind it.
4. **Today's schedule is a fixed table from three single-choice answers.** There is no stored
   draft, no state beyond on and off, and no editor that can work on a draft.
5. **There are three app selections, not one**, and the one made in onboarding is deleted at
   the end of every session.
6. **"Protected time" as the direction defines it is not measured today.** A completed session
   stores its planned length, including when the app was closed while it ran.

## 1. Screen 19 and the audit's data

| Screen | What it stores | Who reads it |
|---|---|---|
| 18 Which takes the most | A set of app names from a fixed list of five (`Tithe/Components/Redesign/AuditContentBlocks.swift:466-479`, checked) | Clarity's card, as "Where it goes" (`Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:134-143`, checked) |
| 19 What did it give back | One verdict per named app: `worthIt`, `notSure`, `notWorthIt` (`Tithe/Components/Redesign/AuditContentBlocks.swift:313-323`, checked), saved as `platformVerdicts` (`Tithe/Models/AuditResult.swift:46`, checked) | Only screen 19, to re-fill its own pills (`Tithe/Screens/Redesign/Integration/RedesignAuditFlowModel.swift:40`). A search for the field finds the model, the writer and that one reader (checked) |
| 20 What do you want back | A set from four "wants" (`Tithe/Components/Redesign/AuditContentBlocks.swift:484-496`, checked) | Clarity's card, as "What matters" (same mapping, checked) |

- Nothing else uses the audit. The schedule builder ignores it
  (`Tithe/Services/StartingScheduleBuilder.swift:95-96`, reader). The reader found no use in
  notifications, widgets, the watch, the extensions or the backend.
- The answers are saved once, on screen 21
  (`Tithe/Screens/Redesign/Integration/RedesignAuditFlowModel.swift:96-100`, checked). A kill
  before that loses all of them.
- "Not sure" is stored as a real answer, and Continue is never gated, so the record can be empty
  (reader).
- "Other apps" exists only in the older audit's list (`Tithe/Services/AuditQuestionBank.swift:35`,
  checked), which screens 18 to 20 do not use.
- A second audit exists. Clarity's "Retake" opens the older audit
  (`Tithe/Screens/Redesign/Integration/RedesignClarityTab.swift:68`, checked), which saves
  elsewhere. The card never reads that, so a retake leaves the card on the onboarding answers
  (reader).
- Records already saved must still decode, and tests pin the per-app shape (reader).

**For the designer.** The stored value is a verdict, not a motivation. No screen, card or
calculation depends on a per-app answer. Apps picked through Apple's picker cannot be named in
text, so any line that prints an app's name needs another source.

**For the founder.** DEC-131's condition is answered: no consumer needs a per-app answer.
"What keeps you coming back?" would be new data with no consumer yet. Keeping the question,
changing it or dropping it is a product call, not an engineering constraint.

## 2. The schedule: today's default times

The mapping, as code has it (`Tithe/Services/StartingScheduleBuilder.swift:33-65`, checked):

| When attention slips | First block starts | Second block starts |
|---|---|---|
| Mornings | 8:00 AM | 1:00 PM |
| During the workday | 10:00 AM | 3:00 PM |
| Evenings | 6:00 PM | 8:00 PM |
| Late at night | 8:00 PM | 10:00 PM |

| How much | Blocks a day | Length of each |
|---|---|---|
| One short block | 1 (the first only) | 30 minutes |
| A couple of blocks | 2 | 45 minutes |
| A more structured day | 2 | 60 minutes |

Days are three presets: every day, Monday to Friday, or Saturday and Sunday (reader). There is no
individual weekday choice.

- One daypart only: each question is a single choice
  (`Tithe/Screens/Schedules/StartingScheduleFlowView.swift:53-55`, checked).
- A second block can fall outside its own daypart: "Mornings" produces a block at 1:00 PM, and
  the reveal labels it "Mornings"
  (`Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:28`, checked; docket
  line LD-059).
- The draft lives in memory only. The session found no code that stores the answers or the
  draft (checked by search). A kill at this step loses both.
- "Looks right" writes live rows at once, one row per day per block, each enabled and registered
  for monitoring (`Tithe/Screens/Redesign/Integration/RedesignStartingScheduleFlowModel.swift:70-77`;
  `Tithe/Screens/Redesign/Integration/RedesignOnboardingContainerView.swift:238-251`, checked).
  Weekdays with two blocks is ten rows.
- Nothing checks for rows that already exist, so running the intake again adds a second set
  (reader, inferred).
- A row holds a day, a start, an end, its own copy of the apps, and still the per-schedule
  Tithe fields that DEC-114 retired (`Tithe/Models/SchemaV4.swift:170-192`, reader).
- The only state is enabled or paused. Nothing marks proposed, saved, pending permission or
  active, and a monitoring failure is only logged (reader).
- The existing editor edits one day of one saved row, sits behind Settings in the older theme,
  and writes straight to live rows. The redesigned Schedule tab has no editor and no add control
  (reader).
- The store opens at schema version 4 (`Tithe/Services/ModelContainerLoader.swift:115`,
  checked). Version 5 exists and is not switched on.

**What DEC-133 needs that does not exist:** several dayparts at once; individual weekdays; a
draft kept in storage; a state for each schedule; an editor that works on a draft; and one
"schedule" the member recognizes, where today there are ten separate rows.

## 3. Where Apple's picker can sit

Today's order (reader; the audit, sign-in and permission steps checked at
`Tithe/OnboardingState.swift:818-829`): opening, how it works, the path, the deal, **the
audit**, sign-in, permissions (Screen Time, notifications, Health on Fitness), **app selection**,
the path's setup, the paywall, **the starting schedule**, Enter.

- **Screen Time permission must come first.** Without it the picker has nothing to draw
  (the guard and its comment at `Tithe/Screens/SessionSetupView.swift:1067-1072`, checked).
- **Nothing else must.** App selection reads no account state, path or purchase (reader).
  Sign-in sits ahead of permissions by ruling D14 of 2026-08-13, not by technical need.
- **The picker must come before the schedule is built**, because the builder copies the
  selection into every row (reader).
- **A member who declines Screen Time needs a designed way on.** Onboarding's picker screen has
  no permission guard (`Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift:17-34`,
  checked), and its only way forward is picking apps (reader, inferred).
- **What the app can show about a selection:** a count, and Apple's own icon or title tiles.
  Never an app's name as the app's own text (reader).
- **What is enforced:** apps and categories. Web domains are stored and never shielded
  (`Tithe/Services/ShieldEnforcementService.swift:45-49`; `Tithe/Services/BlockedApps.swift:54-56`,
  checked), so they should not be offered.
- No essential-app exemption exists in code (reader; DEC-080).

**The choice this leaves:** if the intake opens with app selection before the account, Screen
Time priming and Apple's sheet move ahead of sign-in, which changes D14's order. Otherwise the
whole intake moves behind sign-in.

## 4. One selection, or several

| Store | Written by | Read by | How long it lasts |
|---|---|---|---|
| The session selection (`tithe.session.blockedAppsData`, `Tithe/AppGroup.swift:199`, checked) | Onboarding's picker, session setup, every session start | The shield, the monitor extension's fallback, calendar starts, Home, the watch, the schedule builder (reader) | Deleted at the end of every session (`Tithe/Services/SessionService.swift:2016`, checked) |
| Session setup's last selection (`tithe.setup.lastAppSelection`, `Tithe/AppGroup.swift:206`, checked) | Session setup only | Session setup, as its fallback | Kept |
| Each schedule row's own copy (`Tithe/Models/SchemaV4.swift:175`, reader) | Copied when a schedule is built or edited | The monitor extension, for that block | Kept. Later changes elsewhere never reach it |

- Onboarding's selection does not outlive the first session in the place Home, the watch and
  calendar starts read (the deletion is checked; the readers are from the reader).
- Presets hold names only, never the selection itself (reader).
- "Entire category" is switched on only in onboarding's picker; the other pickers use the
  default (reader).

**What DEC-130 and DEC-136 need:** one stored selection that the engine stops deleting, with
schedules pointing at it or told when it changes. That touches the session engine, which is
founder-gated (DEC-042), so it comes as a proposal.

## 5. What history can be shown truthfully

- A session record exists only after the session ends. It holds an identifier, start, end,
  seconds, planned seconds, how it ended (completed, ended early, interrupted) and how it was
  started (reader: `Tithe/Models/FocusSession.swift:6-82`).
- **A completed session stores its planned length as its time**
  (`Tithe/Services/SessionService.swift:1744`, checked). A session that ended while the app was
  closed is recorded later as completed for its full planned length
  (`Tithe/Services/SessionService.swift:1865-1875`, checked). Nothing records whether the shield
  held.
- A session ended early stores its measured elapsed time
  (`Tithe/Services/SessionService.swift:512-522`, checked).
- Home's "reclaimed this month" adds completed and ended-early sessions and leaves interrupted
  ones out entirely (`Tithe/Models/LedgerNarrative.swift:593-595`;
  `Tithe/Models/FocusSession.swift:88-94`, checked).
- "Interrupted" is written only by "End now" when Screen Time access is off. It does not mean a
  crash, a call or a restart (reader).
- Some endings write no record: a Fitness early exit killed on its decision screen, and a
  shield-restore failure (reader).
- A scheduled block is shielded by the extension with no record until the app next opens
  (reader).
- **A session and its outcome share no identifier.** The outcome record has no session field
  (checked), and the two are joined by a 120 second time match
  (`Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:464-470`, checked).
- Money outcomes derive five states: outstanding, pending, verified, lapsed, attested
  (`Tithe/Services/ObligationPolicy.swift:79-88`, checked). "Verified" is derived as settled and
  not attested. Whether every such record is a bank match was not traced; the reader flags it
  against DEC-112. This is the money path and is reported, not proposed.
- On Fitness the record keeps the target; the progress actually delivered is not stored
  (reader).
- Clarity today shows all-time time, this week's bars, two figures, a weekday insight, the
  audit card and the habits card. It has none of the three new sections (reader).

| Section | Can show today | Needs new data | Must not claim |
|---|---|---|---|
| Your Focus | Nothing of the new priority. The audit's "wants" exist | The chosen priority, stored | That any time served the priority |
| Your Attention | Sessions by how they ended; planned length; measured time for sessions ended early | Measured protected seconds, pause intervals, a record at start, a session identifier | That a completed session's stored time was measured; that "interrupted" means a crash; anything about blocks that never became sessions |
| Your Tithe | Each record's path, amount and derived state, with attested, pending and verified apart; Fitness in native units | A shared identifier between session and outcome; delivered Fitness progress | "Reached" beyond what bank verification supports (DEC-112); Fitness in dollars (DEC-030); a gift as received before confirmation |

## What needs the founder's word

**Ruled since, 2026-10-11.** Point 1: Screen Time permission and the intake come before the
account (DEC-138). Point 2: the question on screen 19 is removed from onboarding, and nothing is
asked in its place (DEC-139). Also ruled: "Focus" is permitted as a noun for a chosen priority
(DEC-140). Later the same day: point 3, the schema changes are approved with scope controls (DEC-141);
point 4, one persistent default app selection that ending a session must not erase (DEC-142);
point 5, scheduled, protected and reclaimed time are three separate terms, and unmeasured
figures come off (DEC-143). She also retired the older audit and its Retake (DEC-144). The list
below is as it was written.

1. **Order.** Screen Time permission ahead of the account, or the intake behind the account.
2. **Screen 19.** Keep a question there (new data, no consumer yet), or drop it. Nothing that
   exists depends on it.
3. **Schema changes, each by name** (DEC-090): schedule drafts and their state; the life
   priority; and, for Clarity, measured protected seconds and a shared session identifier. The
   last touches a money-path record.
4. **One app selection.** A proposal to the session engine.
5. **"Protected time" and "reclaimed time"** (DEC-137, point c), now with this fact: today's
   figure counts planned length for every completed session.

## What this means for 15 October

The merged flow has no frame. It needs a draw, at least two schema changes, a change to the
gated session engine, a reordered permission step, a new editor, then pictures, a ship check and
a walk. None of that has started, and neither have the lines already in the docket's P0.
Under DEC-135, quality is the release gate; on these facts the merged flow does not pass it by
15 October. The first dependency is the draw.

## How this was made

Four read-only readers on 2026-10-11, each given the decisions that bear on its question, with
the session re-reading each reader's main citations. Not read: the backend. Not run: anything.
Device behaviour of Apple's picker without permission is taken from the code's own comments.
