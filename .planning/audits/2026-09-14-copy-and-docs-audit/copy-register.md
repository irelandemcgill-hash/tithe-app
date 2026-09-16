# Copy register — redesign member-facing strings

Generated 2026-09-14 by `extract_copy.py` + `build_register.py` (method.md §1) over `Tithe/Screens/Redesign/**` and `Tithe/Components/Redesign/**` at HEAD `6d39ab9`, branch `redesign-2026-09`. Read-only. The CSV beside this file is the same data.

## Counts

> **DATED NOTE, 2026-09-16.** This table is as GENERATED on 2026-09-14 and is not regenerated
> when a row is edited in place. It therefore does not reflect the `cut 2026-09-16` rows (the
> copy test's cuts, FD-85) nor the Health footnote's `superseded 2026-09-16` row and its
> `proposed (P-37)` replacement (D8, `plans/2026-09-16-health-disclosure-correction.md`), which
> makes the true row count **904**. The rows themselves are current; only this summary is stale.

Rows: **903**

| status | rows |
|---|---|
| final | 793 |
| derived | 64 |
| derived (VoiceOver) | 16 |
| proposed (P-1) | 11 |
| proposed (P-11) | 2 |
| proposed (P-2) | 2 |
| proposed (P-7) | 2 |
| divergent (node range label; contradicts the shipped $200 cap, FD-34) | 1 |
| divergent (shipped alert button; no node) | 1 |
| divergent (shipped alert title carried; no node) | 1 |
| proposed (FD-28) | 1 |
| proposed (P-10) | 1 |
| proposed (P-12) | 1 |
| proposed (P-13) | 1 |
| proposed (P-3) | 1 |
| proposed (P-5) | 1 |
| proposed (P-6) | 1 |
| proposed (P-8) | 1 |
| proposed (plan 6 fallback 1) | 1 |
| proposed (plan 6 fallback 2) | 1 |

Law-check failures: **6** (listed in §Law first, then in the table).

Dropped before the table (not member-facing): excluded: empty 2; preview (#Preview / PreviewProvider only) 117; excluded: identifier 26; excluded: asset 8; excluded: symbol-only 1. See method.md for the rules.

### Status key

- `final` = byte-identical to a line of the prototype markup (the cited `file:line`).
- `proposed (P-n / FD-n)` = a string the lane introduced and routed (or should have routed) to the founder; not in the markup.
- `derived` = built from a rule (a count, a format string, a template the markup also composes at runtime, or a VoiceOver label with no visual node).
- `divergent` = differs from the markup, or has no markup source and no P-item; how, in the notes.

## Law check failures

| string | file:line | rule | notes |
|---|---|---|---|
| Nothing is lost. It just can't be shown yet. | `Tithe/Screens/Redesign/ClarityScreen.swift:633` | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| Nothing is lost. It just can't be shown yet. | `Tithe/Screens/Redesign/HabitsScreens.swift:1144` | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| moved to Future — pending | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:235` | em dash (ruled exception FD-32) | markup 'moved to ' + path + ' — pending'; the em dash is the frame's own and FD-32 ruled the homeReclaimed variant stands as drawn |
| Nothing is lost. | `Tithe/Screens/Redesign/PathConcreteScreen.swift:53` | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| No reminders. No encouragement. No streaks. | `Tithe/Screens/Redesign/PermissionsScreen.swift:781` | 'streaks' named to negate it (banned word in prototype-final copy, decision D-item) |  |
| (allButLast) and (phrases.last!) | `Tithe/Components/Redesign/AuditContentBlocks.swift:426` | exclamation |  |

## The register

| string | redesign file:line | Copy constant | prototype source | shipped counterpart | status | law check | notes |
|---|---|---|---|---|---|---|---|
| Worth it | `Tithe/Components/Redesign/AuditContentBlocks.swift:226` | AuditRatingValue | Tithe Prototype.dc.html:592 | none | final | pass |  |
| Not sure | `Tithe/Components/Redesign/AuditContentBlocks.swift:227` | AuditRatingValue | Tithe Prototype.dc.html:592 | none | final | pass |  |
| Not worth it | `Tithe/Components/Redesign/AuditContentBlocks.swift:228` | AuditRatingValue | Tithe Prototype.dc.html:592 | none | final | pass |  |
| Instagram | `Tithe/Components/Redesign/AuditContentBlocks.swift:362` | RedesignAuditPlatform | Tithe Prototype.dc.html:589 | Tithe/Screens/AuditFlowView.swift:335 | final | pass |  |
| TikTok | `Tithe/Components/Redesign/AuditContentBlocks.swift:363` | RedesignAuditPlatform | Tithe Prototype.dc.html:589 | Tithe/Screens/AuditFlowView.swift:336 | final | pass |  |
| YouTube | `Tithe/Components/Redesign/AuditContentBlocks.swift:365` | RedesignAuditPlatform | Tithe Prototype.dc.html:589 | Tithe/Screens/AuditFlowView.swift:337 | final | pass |  |
| Reddit | `Tithe/Components/Redesign/AuditContentBlocks.swift:366` | RedesignAuditPlatform | Tithe Prototype.dc.html:589 | Tithe/Screens/AuditFlowView.swift:339 | final | pass |  |
| My mornings | `Tithe/Components/Redesign/AuditContentBlocks.swift:380` | AuditCommitmentOption | Tithe Prototype.dc.html:590 | none | final | pass |  |
| Evenings at home | `Tithe/Components/Redesign/AuditContentBlocks.swift:381` | AuditCommitmentOption | Tithe Prototype.dc.html:590 | none | final | pass |  |
| Focus at work | `Tithe/Components/Redesign/AuditContentBlocks.swift:382` | AuditCommitmentOption | Tithe Prototype.dc.html:590 | none | final | pass |  |
| Time with people | `Tithe/Components/Redesign/AuditContentBlocks.swift:383` | AuditCommitmentOption | Tithe Prototype.dc.html:590 | none | final | pass |  |
| your mornings | `Tithe/Components/Redesign/AuditContentBlocks.swift:395` | AuditCommitmentOption | Tithe Prototype.dc.html:1143 | none | final | pass |  |
| your evenings at home | `Tithe/Components/Redesign/AuditContentBlocks.swift:396` | AuditCommitmentOption | Tithe Prototype.dc.html:1143 | none | final | pass |  |
| your focus at work | `Tithe/Components/Redesign/AuditContentBlocks.swift:397` | AuditCommitmentOption | Tithe Prototype.dc.html:1143 | none | final | pass |  |
| time with people | `Tithe/Components/Redesign/AuditContentBlocks.swift:398` | AuditCommitmentOption | Tithe Prototype.dc.html:1143 | none | final | pass |  |
| (allButLast) and (phrases.last!) | `Tithe/Components/Redesign/AuditContentBlocks.swift:426` | AuditEcho.join | none | none | derived | exclamation |  |
| Nothing is set yet. You set your own Tithe. | `Tithe/Components/Redesign/AuditContentBlocks.swift:435` | AuditEcho.sub | Tithe Prototype.dc.html:1151 | none | final | pass |  |
| You want (clause) back. Nothing is set yet. You set your own Tithe. | `Tithe/Components/Redesign/AuditContentBlocks.swift:437` | AuditEcho.sub | none | none | derived | pass |  |
| Less | `Tithe/Components/Redesign/BranchContentBlocks.swift:94` | TitheAmountBlock | Tithe Prototype.dc.html:291 | Tithe/Models/LedgerNarrative.swift:506 | final | pass |  |
| More | `Tithe/Components/Redesign/BranchContentBlocks.swift:97` | TitheAmountBlock | Tithe Prototype.dc.html:292 | Tithe/Models/LedgerNarrative.swift:494 | final | pass |  |
| Steps | `Tithe/Components/Redesign/BranchContentBlocks.swift:332` | RedesignFitnessUnit | Tithe Prototype.dc.html:1234 | Tithe/OnboardingState.swift:447 | final | pass |  |
| Calories | `Tithe/Components/Redesign/BranchContentBlocks.swift:333` | RedesignFitnessUnit | Tithe Prototype.dc.html:1234 | Tithe/ShieldCopy.swift:61 | final | pass |  |
| Minutes | `Tithe/Components/Redesign/BranchContentBlocks.swift:334` | RedesignFitnessUnit | Tithe Prototype.dc.html:1234 | Tithe/ShieldCopy.swift:62 | final | pass |  |
| Workouts | `Tithe/Components/Redesign/BranchContentBlocks.swift:335` | RedesignFitnessUnit | Tithe Prototype.dc.html:1234 | Tithe/Screens/SettingsView.swift:516 | final | pass |  |
| American Red Cross | `Tithe/Components/Redesign/BranchContentBlocks.swift:357` | RedesignCause | Tithe Prototype.dc.html:591 | none | final | pass |  |
| Doctors Without Borders | `Tithe/Components/Redesign/BranchContentBlocks.swift:358` | RedesignCause | Tithe Prototype.dc.html:591 | Tithe/Models/Charity.swift:14 | final | pass |  |
| World Central Kitchen | `Tithe/Components/Redesign/BranchContentBlocks.swift:359` | RedesignCause | Tithe Prototype.dc.html:591 | none | final | pass |  |
| charity: water | `Tithe/Components/Redesign/BranchContentBlocks.swift:360` | RedesignCause | Tithe Prototype.dc.html:591 | none | final | pass |  |
| Feeding America | `Tithe/Components/Redesign/BranchContentBlocks.swift:361` | RedesignCause | Tithe Prototype.dc.html:591 | Tithe/Models/Charity.swift:17 | final | pass |  |
| Annual | `Tithe/Components/Redesign/ConvergenceContentBlocks.swift:28` | RedesignPlan | Tithe Prototype.dc.html:1266 | Tithe/Screens/Screen13_Paywall.swift:320 | final | pass |  |
| Monthly | `Tithe/Components/Redesign/ConvergenceContentBlocks.swift:29` | RedesignPlan | Tithe Prototype.dc.html:1267 | Tithe/Screens/Screen6_Redirect.swift:667 | final | pass |  |
| $6.67 a month, billed yearly | `Tithe/Components/Redesign/ConvergenceContentBlocks.swift:44` | RedesignPlan | Tithe Prototype.dc.html:1266 | none | final | pass |  |
| Billed every month | `Tithe/Components/Redesign/ConvergenceContentBlocks.swift:45` | RedesignPlan | Tithe Prototype.dc.html:1267 | none | final | pass |  |
| Health & Movement | `Tithe/Components/Redesign/HabitsContentBlocks.swift:27` | HabitsFixture.categories | Tithe Habits.dc.html:346 | Tithe/Models/HabitCategory.swift:16 | final | pass | doc cites :341-349 |
| Social & Connection | `Tithe/Components/Redesign/HabitsContentBlocks.swift:28` | HabitsFixture.categories | Tithe Habits.dc.html:347 | Tithe/Models/HabitCategory.swift:17 | final | pass | doc cites :341-349 |
| Learning & Growth | `Tithe/Components/Redesign/HabitsContentBlocks.swift:29` | HabitsFixture.categories | Tithe Habits.dc.html:348 | Tithe/Models/HabitCategory.swift:18 | final | pass | doc cites :341-349 |
| Life Admin | `Tithe/Components/Redesign/HabitsContentBlocks.swift:30` | HabitsFixture.categories | Tithe Habits.dc.html:349 | Tithe/Models/HabitCategory.swift:19 | final | pass | doc cites :341-349 |
| Creative Expression | `Tithe/Components/Redesign/HabitsContentBlocks.swift:31` | HabitsFixture.categories | Tithe Habits.dc.html:350 | Tithe/Models/HabitCategory.swift:20 | final | pass | doc cites :341-349 |
| Finances | `Tithe/Components/Redesign/HabitsContentBlocks.swift:32` | HabitsFixture.categories | Tithe Habits.dc.html:351 | Tithe/Models/HabitCategory.swift:21 | final | pass | doc cites :341-349 |
| Spiritual & Reflective | `Tithe/Components/Redesign/HabitsContentBlocks.swift:33` | HabitsFixture.categories | Tithe Habits.dc.html:352 | Tithe/Models/HabitCategory.swift:22 | final | pass | doc cites :341-349 |
| Work | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:356 | Tithe/ShieldCopy.swift:63 | final | pass | doc cites :351-354 |
| Relationships | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:356 | Tithe/Models/HabitCategory.swift:125 | final | pass | doc cites :351-354 |
| Health | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:356 | Tithe/Models/Charity.swift:14 | final | pass | doc cites :351-354 |
| Money | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:357 | Tithe/Models/HabitCategory.swift:127 | final | pass | doc cites :351-354 |
| Time | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:357 | Tithe/Design/TitheDesignSystem.swift:1372 | final | pass | doc cites :351-354 |
| Sleep | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:357 | Tithe/Models/HabitCategory.swift:129 | final | pass | doc cites :351-354 |
| Purpose | `Tithe/Components/Redesign/HabitsContentBlocks.swift:38` | HabitsFixture.weighs | Tithe Habits.dc.html:357 | Tithe/Models/HabitCategory.swift:130 | final | pass | doc cites :351-354 |
| Gentle | `Tithe/Components/Redesign/HabitsContentBlocks.swift:55` | HabitsFixture.paces | Tithe Habits.dc.html:361 | Tithe/Models/HabitCategory.swift:146 | final | pass | doc cites :356-360, :412 |
| A few small things. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:55` | HabitsFixture.paces | Tithe Habits.dc.html:361 | Tithe/Models/HabitCategory.swift:154 | final | pass | doc cites :356-360, :412 |
| 4 habits | `Tithe/Components/Redesign/HabitsContentBlocks.swift:55` | HabitsFixture.paces | Tithe Habits.dc.html:361 | none | final | pass | doc cites :356-360, :412 |
| Moderate | `Tithe/Components/Redesign/HabitsContentBlocks.swift:56` | HabitsFixture.paces | Tithe Habits.dc.html:362 | Tithe/Models/HabitCategory.swift:147 | final | pass | doc cites :356-360, :412 |
| A steady rhythm. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:56` | HabitsFixture.paces | Tithe Habits.dc.html:362 | Tithe/Models/HabitCategory.swift:155 | final | pass | doc cites :356-360, :412 |
| 5 habits | `Tithe/Components/Redesign/HabitsContentBlocks.swift:56` | HabitsFixture.paces | Tithe Habits.dc.html:362 | none | final | pass | doc cites :356-360, :412 |
| Ambitious | `Tithe/Components/Redesign/HabitsContentBlocks.swift:57` | HabitsFixture.paces | Tithe Habits.dc.html:363 | Tithe/Models/HabitCategory.swift:148 | final | pass | doc cites :356-360, :412 |
| A full practice. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:57` | HabitsFixture.paces | Tithe Habits.dc.html:363 | Tithe/Models/HabitCategory.swift:156 | final | pass | doc cites :356-360, :412 |
| 6 habits | `Tithe/Components/Redesign/HabitsContentBlocks.swift:57` | HabitsFixture.paces | Tithe Habits.dc.html:363 | none | final | pass | doc cites :356-360, :412 |
| Health & Movement | `Tithe/Components/Redesign/HabitsContentBlocks.swift:70` | HabitsFixture.proposals | Tithe Habits.dc.html:346 | Tithe/Models/HabitCategory.swift:16 | final | pass | doc cites :362-368 |
| Take a 10-minute walk | `Tithe/Components/Redesign/HabitsContentBlocks.swift:70` | HabitsFixture.proposals | Tithe Habits.dc.html:256 | Tithe/Models/HabitCategory.swift:67 | final | pass | doc cites :362-368 |
| Creative Expression | `Tithe/Components/Redesign/HabitsContentBlocks.swift:71` | HabitsFixture.proposals | Tithe Habits.dc.html:350 | Tithe/Models/HabitCategory.swift:20 | final | pass | doc cites :362-368 |
| Write something. Anything. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:71` | HabitsFixture.proposals | Tithe Habits.dc.html:368 | Tithe/Models/HabitCategory.swift:88 | final | pass | doc cites :362-368 |
| Finances | `Tithe/Components/Redesign/HabitsContentBlocks.swift:72` | HabitsFixture.proposals | Tithe Habits.dc.html:351 | Tithe/Models/HabitCategory.swift:21 | final | pass | doc cites :362-368 |
| Review one recurring expense | `Tithe/Components/Redesign/HabitsContentBlocks.swift:72` | HabitsFixture.proposals | Tithe Habits.dc.html:369 | Tithe/Models/HabitCategory.swift:93 | final | pass | doc cites :362-368 |
| Social & Connection | `Tithe/Components/Redesign/HabitsContentBlocks.swift:73` | HabitsFixture.proposals | Tithe Habits.dc.html:347 | Tithe/Models/HabitCategory.swift:17 | final | pass | doc cites :362-368 |
| Text a friend you haven't talked to | `Tithe/Components/Redesign/HabitsContentBlocks.swift:73` | HabitsFixture.proposals | Tithe Habits.dc.html:370 | Tithe/Models/HabitCategory.swift:73 | final | pass | doc cites :362-368 |
| Spiritual & Reflective | `Tithe/Components/Redesign/HabitsContentBlocks.swift:74` | HabitsFixture.proposals | Tithe Habits.dc.html:352 | Tithe/Models/HabitCategory.swift:22 | final | pass | doc cites :362-368 |
| Sit in silence for 5 minutes | `Tithe/Components/Redesign/HabitsContentBlocks.swift:74` | HabitsFixture.proposals | Tithe Habits.dc.html:371 | Tithe/Models/HabitCategory.swift:98 | final | pass | doc cites :362-368 |
| Take a 10-minute walk | `Tithe/Components/Redesign/HabitsContentBlocks.swift:85` | HabitsFixture.habits | Tithe Habits.dc.html:256 | Tithe/Models/HabitCategory.swift:67 | final | pass | doc cites :370-376 |
| 12 days | `Tithe/Components/Redesign/HabitsContentBlocks.swift:85` | HabitsFixture.habits | Tithe Habits.dc.html:375 | none | final | pass | doc cites :370-376 |
| Write something. Anything. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:86` | HabitsFixture.habits | Tithe Habits.dc.html:368 | Tithe/Models/HabitCategory.swift:88 | final | pass | doc cites :370-376 |
| 26 days | `Tithe/Components/Redesign/HabitsContentBlocks.swift:86` | HabitsFixture.habits | Tithe Habits.dc.html:376 | none | final | pass | doc cites :370-376 |
| Review one recurring expense | `Tithe/Components/Redesign/HabitsContentBlocks.swift:87` | HabitsFixture.habits | Tithe Habits.dc.html:369 | Tithe/Models/HabitCategory.swift:93 | final | pass | doc cites :370-376 |
| 3 days | `Tithe/Components/Redesign/HabitsContentBlocks.swift:87` | HabitsFixture.habits | Tithe Habits.dc.html:377 | Tithe/Views/ReceiptView.swift:79 | final | pass | doc cites :370-376 |
| Text a friend you haven't talked to | `Tithe/Components/Redesign/HabitsContentBlocks.swift:88` | HabitsFixture.habits | Tithe Habits.dc.html:370 | Tithe/Models/HabitCategory.swift:73 | final | pass | doc cites :370-376 |
| 5 days | `Tithe/Components/Redesign/HabitsContentBlocks.swift:88` | HabitsFixture.habits | Tithe Habits.dc.html:378 | none | final | pass | doc cites :370-376 |
| Sit in silence for 5 minutes | `Tithe/Components/Redesign/HabitsContentBlocks.swift:89` | HabitsFixture.habits | Tithe Habits.dc.html:371 | Tithe/Models/HabitCategory.swift:98 | final | pass | doc cites :370-376 |
| 8 days | `Tithe/Components/Redesign/HabitsContentBlocks.swift:89` | HabitsFixture.habits | Tithe Habits.dc.html:379 | none | final | pass | doc cites :370-376 |
| Health & Movement | `Tithe/Components/Redesign/HabitsContentBlocks.swift:104` | HabitsFixture.library | Tithe Habits.dc.html:346 | Tithe/Models/HabitCategory.swift:16 | final | pass | doc cites :378-386, §5 |
| Take a 10-minute walk | `Tithe/Components/Redesign/HabitsContentBlocks.swift:105` | HabitsFixture.library | Tithe Habits.dc.html:256 | Tithe/Models/HabitCategory.swift:67 | final | pass | doc cites :378-386, §5 |
| Stretch for five minutes | `Tithe/Components/Redesign/HabitsContentBlocks.swift:105` | HabitsFixture.library | Tithe Habits.dc.html:367 | Tithe/Models/HabitCategory.swift:68 | final | pass | doc cites :378-386, §5 |
| Take the stairs today | `Tithe/Components/Redesign/HabitsContentBlocks.swift:106` | HabitsFixture.library | Tithe Habits.dc.html:367 | Tithe/Models/HabitCategory.swift:69 | final | pass | doc cites :378-386, §5 |
| Drink water before coffee | `Tithe/Components/Redesign/HabitsContentBlocks.swift:106` | HabitsFixture.library | Tithe Habits.dc.html:383 | Tithe/Models/HabitCategory.swift:70 | final | pass | doc cites :378-386, §5 |
| Social & Connection | `Tithe/Components/Redesign/HabitsContentBlocks.swift:108` | HabitsFixture.library | Tithe Habits.dc.html:347 | Tithe/Models/HabitCategory.swift:17 | final | pass | doc cites :378-386, §5 |
| Text a friend you haven't talked to | `Tithe/Components/Redesign/HabitsContentBlocks.swift:109` | HabitsFixture.library | Tithe Habits.dc.html:370 | Tithe/Models/HabitCategory.swift:73 | final | pass | doc cites :378-386, §5 |
| Call someone older than you | `Tithe/Components/Redesign/HabitsContentBlocks.swift:109` | HabitsFixture.library | Tithe Habits.dc.html:370 | Tithe/Models/HabitCategory.swift:74 | final | pass | doc cites :378-386, §5 |
| Eat one meal with someone | `Tithe/Components/Redesign/HabitsContentBlocks.swift:110` | HabitsFixture.library | Tithe Habits.dc.html:370 | Tithe/Models/HabitCategory.swift:75 | final | pass | doc cites :378-386, §5 |
| Learning & Growth | `Tithe/Components/Redesign/HabitsContentBlocks.swift:112` | HabitsFixture.library | Tithe Habits.dc.html:348 | Tithe/Models/HabitCategory.swift:18 | final | pass | doc cites :378-386, §5 |
| Read ten pages | `Tithe/Components/Redesign/HabitsContentBlocks.swift:113` | HabitsFixture.library | Tithe Habits.dc.html:385 | Tithe/Models/HabitCategory.swift:78 | final | pass | doc cites :378-386, §5 |
| Learn one word in another language | `Tithe/Components/Redesign/HabitsContentBlocks.swift:113` | HabitsFixture.library | Tithe Habits.dc.html:385 | Tithe/Models/HabitCategory.swift:79 | final | pass | doc cites :378-386, §5 |
| Watch nothing. Read instead. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:114` | HabitsFixture.library | Tithe Habits.dc.html:385 | Tithe/Models/HabitCategory.swift:80 | final | pass | doc cites :378-386, §5 |
| Life Admin | `Tithe/Components/Redesign/HabitsContentBlocks.swift:116` | HabitsFixture.library | Tithe Habits.dc.html:349 | Tithe/Models/HabitCategory.swift:19 | final | pass | doc cites :378-386, §5 |
| Clear one surface | `Tithe/Components/Redesign/HabitsContentBlocks.swift:117` | HabitsFixture.library | Tithe Habits.dc.html:386 | Tithe/Models/HabitCategory.swift:83 | final | pass | doc cites :378-386, §5 |
| Answer the email you've been avoiding | `Tithe/Components/Redesign/HabitsContentBlocks.swift:117` | HabitsFixture.library | Tithe Habits.dc.html:386 | Tithe/Models/HabitCategory.swift:84 | final | pass | doc cites :378-386, §5 |
| Make tomorrow's list | `Tithe/Components/Redesign/HabitsContentBlocks.swift:118` | HabitsFixture.library | Tithe Habits.dc.html:386 | Tithe/Models/HabitCategory.swift:85 | final | pass | doc cites :378-386, §5 |
| Creative Expression | `Tithe/Components/Redesign/HabitsContentBlocks.swift:120` | HabitsFixture.library | Tithe Habits.dc.html:350 | Tithe/Models/HabitCategory.swift:20 | final | pass | doc cites :378-386, §5 |
| Write something. Anything. | `Tithe/Components/Redesign/HabitsContentBlocks.swift:121` | HabitsFixture.library | Tithe Habits.dc.html:368 | Tithe/Models/HabitCategory.swift:88 | final | pass | doc cites :378-386, §5 |
| Take one photograph, on purpose | `Tithe/Components/Redesign/HabitsContentBlocks.swift:121` | HabitsFixture.library | Tithe Habits.dc.html:368 | Tithe/Models/HabitCategory.swift:89 | final | pass | doc cites :378-386, §5 |
| Hum, play, or sing something | `Tithe/Components/Redesign/HabitsContentBlocks.swift:122` | HabitsFixture.library | Tithe Habits.dc.html:368 | Tithe/Models/HabitCategory.swift:90 | final | pass | doc cites :378-386, §5 |
| Finances | `Tithe/Components/Redesign/HabitsContentBlocks.swift:124` | HabitsFixture.library | Tithe Habits.dc.html:351 | Tithe/Models/HabitCategory.swift:21 | final | pass | doc cites :378-386, §5 |
| Review one recurring expense | `Tithe/Components/Redesign/HabitsContentBlocks.swift:125` | HabitsFixture.library | Tithe Habits.dc.html:369 | Tithe/Models/HabitCategory.swift:93 | final | pass | doc cites :378-386, §5 |
| Check your balance without flinching | `Tithe/Components/Redesign/HabitsContentBlocks.swift:125` | HabitsFixture.library | Tithe Habits.dc.html:369 | Tithe/Models/HabitCategory.swift:94 | final | pass | doc cites :378-386, §5 |
| Move a little to savings | `Tithe/Components/Redesign/HabitsContentBlocks.swift:126` | HabitsFixture.library | Tithe Habits.dc.html:369 | Tithe/Models/HabitCategory.swift:95 | final | pass | doc cites :378-386, §5 |
| Spiritual & Reflective | `Tithe/Components/Redesign/HabitsContentBlocks.swift:128` | HabitsFixture.library | Tithe Habits.dc.html:352 | Tithe/Models/HabitCategory.swift:22 | final | pass | doc cites :378-386, §5 |
| Sit in silence for 5 minutes | `Tithe/Components/Redesign/HabitsContentBlocks.swift:129` | HabitsFixture.library | Tithe Habits.dc.html:371 | Tithe/Models/HabitCategory.swift:98 | final | pass | doc cites :378-386, §5 |
| Write down one thing you're grateful for | `Tithe/Components/Redesign/HabitsContentBlocks.swift:129` | HabitsFixture.library | Tithe Habits.dc.html:371 | Tithe/Models/HabitCategory.swift:99 | final | pass | doc cites :378-386, §5 |
| Step outside before your phone | `Tithe/Components/Redesign/HabitsContentBlocks.swift:130` | HabitsFixture.library | Tithe Habits.dc.html:371 | Tithe/Models/HabitCategory.swift:100 | final | pass | doc cites :378-386, §5 |
| Back | `Tithe/Components/Redesign/HabitsContentBlocks.swift:455` | TitheHabitsChrome | Tithe Habits.dc.html:40 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Future | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:32` | RedesignOnboardingPath | Tithe Prototype.dc.html:588 | Tithe/OnboardingState.swift:53 | final | pass |  |
| Fitness | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:33` | RedesignOnboardingPath | Tithe Prototype.dc.html:588 | Tithe/AppGroup.swift:311 | final | pass |  |
| Philanthropy | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:34` | RedesignOnboardingPath | Tithe Prototype.dc.html:588 | Tithe/Models/SharedMoment.swift:29 | final | pass |  |
| Your Tithe invests into your own financial future. | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:40` | RedesignOnboardingPath | Tithe Prototype.dc.html:1043 | none | final | pass |  |
| Your Tithe is repaid in movement. | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:41` | RedesignOnboardingPath | Tithe Prototype.dc.html:1044 | none | final | pass |  |
| Your Tithe goes to a worthy cause. | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:42` | RedesignOnboardingPath | Tithe Prototype.dc.html:1045 | none | final | pass |  |
| Back | `Tithe/Components/Redesign/OnboardingContentBlocks.swift:119` | TitheOnboardingSpineChrome | Tithe Prototype.dc.html:96 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| (name), (destination) | `Tithe/Components/Redesign/SessionLoopContentBlocks.swift:438` | TithePathPanel | none | none | derived (VoiceOver) | pass |  |
| Back | `Tithe/Components/Redesign/SessionLoopControls.swift:130` | TitheSessionChrome | Tithe Commit Flow.dc.html:145 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Slide to commit | `Tithe/Components/Redesign/SessionLoopControls.swift:330` | TitheSlideToCommit.Copy.idle | Tithe Commit Flow.dc.html:576 | Tithe/Utilities/CopyBank.swift:2060 | final | pass |  |
| Release to commit | `Tithe/Components/Redesign/SessionLoopControls.swift:331` | TitheSlideToCommit.Copy.armed | Tithe Commit Flow.dc.html:576 | Tithe/Utilities/CopyBank.swift:2061 | final | pass |  |
| Double tap to confirm. | `Tithe/Components/Redesign/TitheHoldButton.swift:47` | TitheConfirmAccessibility.holdHint | none | none | derived (VoiceOver) | pass | accessibility hint; FD-18 immediate confirm on the assistive path |
| Double tap to commit. | `Tithe/Components/Redesign/TitheHoldButton.swift:49` | TitheConfirmAccessibility.slideHint | none | none | derived (VoiceOver) | pass | accessibility hint for slide-to-commit |
| Confirm | `Tithe/Components/Redesign/TitheHoldButton.swift:52` | TitheConfirmAccessibility.confirmActionName | Tithe Prototype.dc.html:1484 | Tithe/AppGroup.swift:213 | final | pass |  |
| Commit | `Tithe/Components/Redesign/TitheHoldButton.swift:53` | TitheConfirmAccessibility.commitActionName | Tithe Prototype.dc.html:516 | Tithe/Design/TitheDesignSystem.swift:1383 | final | pass |  |
| (percent) percent | `Tithe/Components/Redesign/TitheHoldButton.swift:64` | TitheConfirmAccessibility.progressValue | none | none | derived | pass |  |
| Tithe | `Tithe/Components/Redesign/TitheMarkAccessibility.swift:49` | TitheMarkAccessibility.label | Tithe Commit Flow.dc.html:210 | Tithe/TitheApp.swift:247 | final | pass |  |
| Home | `Tithe/Components/Redesign/TitheTabBar.swift:126` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:469 | Tithe/Screens/AuditFlowView.swift:339 | final | pass |  |
| Schedule | `Tithe/Components/Redesign/TitheTabBar.swift:127` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:470 | Tithe/TitheApp.swift:1052 | final | pass |  |
| Clarity | `Tithe/Components/Redesign/TitheTabBar.swift:128` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:471 | Tithe/Design/TitheDesignSystem.swift:524 | final | pass |  |
| Community | `Tithe/Components/Redesign/TitheTabBar.swift:129` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:472 | Tithe/Screens/Community/CommunityFeedView.swift:161 | final | pass |  |
| Settings | `Tithe/Components/Redesign/TitheTabBar.swift:130` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:473 | Tithe/Screens/SettingsView.swift:97 | final | pass |  |
| Home | `Tithe/Components/Redesign/TitheTabBar.swift:147` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:469 | Tithe/Screens/AuditFlowView.swift:339 | final | pass |  |
| Calendar | `Tithe/Components/Redesign/TitheTabBar.swift:148` | TitheTabBar.Tab | Tithe Tabs.dc.html:788 | Tithe/AppGroup.swift:362 | final | pass |  |
| Clarity | `Tithe/Components/Redesign/TitheTabBar.swift:149` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:471 | Tithe/Design/TitheDesignSystem.swift:524 | final | pass |  |
| Community | `Tithe/Components/Redesign/TitheTabBar.swift:150` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:472 | Tithe/Screens/Community/CommunityFeedView.swift:161 | final | pass |  |
| Settings | `Tithe/Components/Redesign/TitheTabBar.swift:151` | TitheTabBar.Tab | Tithe Commit Flow.dc.html:473 | Tithe/Screens/SettingsView.swift:97 | final | pass |  |
| Done | `Tithe/Components/Redesign/TitheTermsSheet.swift:35` | TitheTermsSheet | SetTermsA.dc.html:311 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| $(Int($0)) | `Tithe/Screens/Redesign/AmountFutureScreen.swift:30` | AmountFutureScreen | none | none | derived | pass |  |
| Set your Tithe. | `Tithe/Screens/Redesign/AmountFutureScreen.swift:39` | AmountFutureScreen.Copy.headline | Tithe Prototype.dc.html:1181 | none | final | pass |  |
| What is this time worth to you? Choose\nthe amount that moves if you end early. | `Tithe/Screens/Redesign/AmountFutureScreen.swift:48` | AmountFutureScreen.Copy.sub | Tithe Prototype.dc.html:1182 | none | final | pass |  |
| each time you reclaim | `Tithe/Screens/Redesign/AmountFutureScreen.swift:49` | AmountFutureScreen.Copy.caption | Tithe Prototype.dc.html:1185 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AmountFutureScreen.swift:50` | AmountFutureScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Set your Tithe. | `Tithe/Screens/Redesign/AmountFutureScreen.swift:66` | AmountCauseScreen | Tithe Prototype.dc.html:1181 | none | final | pass |  |
| What is this time worth to you? Choose\nthe amount that moves if you end early. | `Tithe/Screens/Redesign/AmountFutureScreen.swift:67` | AmountCauseScreen | Tithe Prototype.dc.html:1182 | none | final | pass |  |
| each time you reclaim | `Tithe/Screens/Redesign/AmountFutureScreen.swift:68` | AmountCauseScreen | Tithe Prototype.dc.html:1185 | none | final | pass |  |
| $(Int($0)) | `Tithe/Screens/Redesign/AmountFutureScreen.swift:71` | AmountCauseScreen | none | none | derived | pass |  |
| Continue | `Tithe/Screens/Redesign/AmountFutureScreen.swift:73` | AmountCauseScreen | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| (apps) selected | `Tithe/Screens/Redesign/AppSelectionScreen.swift:81` | AppSelectionScreen.footnote.apps | none | none | derived | pass |  |
| (apps) | `Tithe/Screens/Redesign/AppSelectionScreen.swift:92` | AppSelectionScreen | none | none | derived | pass |  |
| (categories) | `Tithe/Screens/Redesign/AppSelectionScreen.swift:93` | AppSelectionScreen | none | none | derived | pass |  |
| What gets shielded. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:180` | AppSelectionScreen.Copy.headline | Tithe Prototype.dc.html:1158 | none | final | pass |  |
| These apps close while you reclaim. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:181` | AppSelectionScreen.Copy.sub | Tithe Prototype.dc.html:1168 | none | final | pass |  |
| You choose them from your own phone, in the next step. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:182` | AppSelectionScreen.Copy.chooseSub | Tithe Prototype.dc.html:1159 | none | final | pass |  |
| Apple shows the list. Tithe only ever sees a count. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:183` | AppSelectionScreen.Copy.chooseFootnote | Tithe Prototype.dc.html:1160 | none | final | pass |  |
| Choose apps | `Tithe/Screens/Redesign/AppSelectionScreen.swift:184` | AppSelectionScreen.Copy.chooseCTA | Tithe Prototype.dc.html:1161 | Tithe/Screens/Screen8_AppSelection.swift:108 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AppSelectionScreen.swift:185` | AppSelectionScreen.Copy.continueCTA | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Edit selection | `Tithe/Screens/Redesign/AppSelectionScreen.swift:186` | AppSelectionScreen.Copy.editCTA | Tithe Prototype.dc.html:1174 | Tithe/Screens/Screen8_AppSelection.swift:137 | final | pass |  |
| Apps | `Tithe/Screens/Redesign/AppSelectionScreen.swift:187` | AppSelectionScreen.Copy.appsLabel | Tithe Prototype.dc.html:1170 | Tithe/AppGroup.swift:199 | final | pass |  |
| Chosen one by one in the picker. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:188` | AppSelectionScreen.Copy.appsNote | Tithe Prototype.dc.html:1170 | none | final | pass |  |
| Categories | `Tithe/Screens/Redesign/AppSelectionScreen.swift:189` | AppSelectionScreen.Copy.categoriesLabel | Tithe Prototype.dc.html:1171 | none | final | pass |  |
| Every app in the category, including ones you install later. | `Tithe/Screens/Redesign/AppSelectionScreen.swift:190` | AppSelectionScreen.Copy.categoriesNote | Tithe Prototype.dc.html:1171 | none | final | pass |  |
| What do you\nwant back? | `Tithe/Screens/Redesign/AuditCommitmentsScreen.swift:83` | AuditCommitmentsScreen.Copy.headline | Tithe Prototype.dc.html:1136 | none | final | pass |  |
| All that apply. | `Tithe/Screens/Redesign/AuditCommitmentsScreen.swift:84` | AuditCommitmentsScreen.Copy.sub | Tithe Prototype.dc.html:1105 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AuditCommitmentsScreen.swift:85` | AuditCommitmentsScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Before you set your\nTithe, an audit. | `Tithe/Screens/Redesign/AuditIntroScreen.swift:68` | AuditIntroScreen.Copy.headline | Tithe Prototype.dc.html:1097 | none | final | pass |  |
| Four questions about where your attention\nalready goes. | `Tithe/Screens/Redesign/AuditIntroScreen.swift:69` | AuditIntroScreen.Copy.sub | Tithe Prototype.dc.html:1098 | none | final | pass |  |
| Begin | `Tithe/Screens/Redesign/AuditIntroScreen.swift:70` | AuditIntroScreen.Copy.primaryCTA | Tithe Prototype.dc.html:1099 | Tithe/Screens/AuditFlowView.swift:98 | final | pass |  |
| Skip the audit | `Tithe/Screens/Redesign/AuditIntroScreen.swift:71` | AuditIntroScreen.Copy.secondaryCTA | Tithe Prototype.dc.html:1099 | none | final | pass |  |
| Noted. | `Tithe/Screens/Redesign/AuditNotedScreen.swift:57` | AuditNotedScreen.Copy.headline | Tithe Prototype.dc.html:1150 | Tithe/Screens/AuditFlowView.swift:222 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AuditNotedScreen.swift:58` | AuditNotedScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Which of these takes\nthe most? | `Tithe/Screens/Redesign/AuditPlatformsScreen.swift:107` | AuditPlatformsScreen.Copy.headline | Tithe Prototype.dc.html:1104 | none | final | pass |  |
| All that apply. | `Tithe/Screens/Redesign/AuditPlatformsScreen.swift:108` | AuditPlatformsScreen.Copy.sub | Tithe Prototype.dc.html:1105 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AuditPlatformsScreen.swift:109` | AuditPlatformsScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Later | `Tithe/Screens/Redesign/AuditPlatformsScreen.swift:110` | AuditPlatformsScreen.Copy.skip | Tithe Prototype.dc.html:1103 | Tithe/Utilities/CopyBank.swift:906 | final | pass |  |
| What did it give back? | `Tithe/Screens/Redesign/AuditRatingsScreen.swift:68` | AuditRatingsScreen.Copy.headline | Tithe Prototype.dc.html:1114 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/AuditRatingsScreen.swift:69` | AuditRatingsScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Your time is your own again. | `Tithe/Screens/Redesign/CelebrationScreen.swift:76` | CelebrationScreen.Copy.headline | Tithe Prototype.dc.html:1298 | none | final | pass |  |
| You start reclaiming tomorrow at (hour). | `Tithe/Screens/Redesign/CelebrationScreen.swift:77` | CelebrationScreen.Copy.sub | none | none | derived | pass |  |
| Enter Tithe | `Tithe/Screens/Redesign/CelebrationScreen.swift:78` | CelebrationScreen.Copy.cta | Tithe Prototype.dc.html:1300 | none | final | pass |  |
| Which cause? | `Tithe/Screens/Redesign/CharityPickerScreen.swift:101` | CharityPickerScreen.Copy.headline | Tithe Prototype.dc.html:1256 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/CharityPickerScreen.swift:102` | CharityPickerScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Time | `Tithe/Screens/Redesign/ClarityScreen.swift:134` | RedesignClarityScreen.showsStandardTrack | Tithe Tabs.dc.html:1442 | Tithe/Design/TitheDesignSystem.swift:1372 | final | pass |  |
| August | `Tithe/Screens/Redesign/ClarityScreen.swift:134` | RedesignClarityScreen.showsStandardTrack | Tithe Tabs.dc.html:361 | Tithe/Models/LedgerNarrative.swift:100 | final | pass |  |
| (Int((fraction * 100).rounded()))% | `Tithe/Screens/Redesign/ClarityScreen.swift:539` | RedesignClarityScreen.standardPercentText | none | none | derived | pass |  |
| The record | `Tithe/Screens/Redesign/ClarityScreen.swift:612` | RedesignClarityScreen.Copy.subTabs | Tithe Tabs.dc.html:1433 | none | final | pass | doc cites :1105, :1433 |
| Days | `Tithe/Screens/Redesign/ClarityScreen.swift:612` | RedesignClarityScreen.Copy.subTabs | Tithe Tabs.dc.html:1433 | Tithe/Screens/SessionCompleteView.swift:312 | final | pass | doc cites :1105, :1433 |
| The record | `Tithe/Screens/Redesign/ClarityScreen.swift:613` | RedesignClarityScreen.Copy.activeSubTab | Tithe Tabs.dc.html:1433 | none | final | pass |  |
| August | `Tithe/Screens/Redesign/ClarityScreen.swift:615` | RedesignClarityScreen.Copy.scopes | Tithe Tabs.dc.html:361 | Tithe/Models/LedgerNarrative.swift:100 | final | pass | doc cites :1103, :1483 |
| All time | `Tithe/Screens/Redesign/ClarityScreen.swift:615` | RedesignClarityScreen.Copy.scopes | Tithe Tabs.dc.html:1482 | none | final | pass | doc cites :1103, :1483 |
| All time | `Tithe/Screens/Redesign/ClarityScreen.swift:616` | RedesignClarityScreen.Copy.activeScope | Tithe Tabs.dc.html:1482 | none | final | pass |  |
| Time | `Tithe/Screens/Redesign/ClarityScreen.swift:618` | RedesignClarityScreen.Copy.lenses | Tithe Tabs.dc.html:1442 | Tithe/Design/TitheDesignSystem.swift:1372 | final | pass | doc cites :1104, :1442 |
| Sessions | `Tithe/Screens/Redesign/ClarityScreen.swift:618` | RedesignClarityScreen.Copy.lenses | Tithe Tabs.dc.html:1442 | Tithe/AppGroup.swift:72 | final | pass | doc cites :1104, :1442 |
| Time | `Tithe/Screens/Redesign/ClarityScreen.swift:619` | RedesignClarityScreen.Copy.activeLens | Tithe Tabs.dc.html:1442 | Tithe/Design/TitheDesignSystem.swift:1372 | final | pass |  |
| 186h 40m | `Tithe/Screens/Redesign/ClarityScreen.swift:621` | RedesignClarityScreen.Copy.figure | Tithe Tabs.dc.html:1449 | none | final | pass | doc cites :1447-1453 |
| reclaimed all time | `Tithe/Screens/Redesign/ClarityScreen.swift:622` | RedesignClarityScreen.Copy.figureCaption | Tithe Tabs.dc.html:1452 | none | final | pass |  |
| Where it went | `Tithe/Screens/Redesign/ClarityScreen.swift:623` | RedesignClarityScreen.Copy.whereItWent | Tithe Tabs.dc.html:526 | none | final | pass |  |
| of your 50h standard | `Tithe/Screens/Redesign/ClarityScreen.swift:625` | RedesignClarityScreen.Copy.standardLabel | Tithe Tabs.dc.html:1461 | none | final | pass | doc cites :1463-1464 |
| 84% | `Tithe/Screens/Redesign/ClarityScreen.swift:626` | RedesignClarityScreen.Copy.standardPct | Tithe Tabs.dc.html:1460 | none | final | pass |  |
| Your first session starts the record. | `Tithe/Screens/Redesign/ClarityScreen.swift:628` | RedesignClarityScreen.Copy.emptyHeadline | Tithe Tabs.dc.html:437 | none | final | pass |  |
| What you reclaim, and where it goes, will show here. | `Tithe/Screens/Redesign/ClarityScreen.swift:629` | RedesignClarityScreen.Copy.emptySub | Tithe Tabs.dc.html:439 | none | final | pass |  |
| Start reclaiming | `Tithe/Screens/Redesign/ClarityScreen.swift:630` | RedesignClarityScreen.Copy.emptyCta | Tithe Tabs.dc.html:210 | Tithe/Utilities/CopyBank.swift:1988 | final | pass |  |
| We can't read your Tithe history right now. | `Tithe/Screens/Redesign/ClarityScreen.swift:632` | RedesignClarityScreen.Copy.unreadableHeadline | Tithe Tabs.dc.html:216 | none | final | pass |  |
| Nothing is lost. It just can't be shown yet. | `Tithe/Screens/Redesign/ClarityScreen.swift:633` | RedesignClarityScreen.Copy.unreadableSub | Tithe Tabs.dc.html:448 | none | final | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| Try again | `Tithe/Screens/Redesign/ClarityScreen.swift:634` | RedesignClarityScreen.Copy.unreadableCta | Tithe Tabs.dc.html:218 | Tithe/Screens/SettingsView.swift:400 | final | pass |  |
| Worthy Habits | `Tithe/Screens/Redesign/ClarityScreen.swift:638` | RedesignClarityScreen.Copy.habitsTitle | Tithe Prototype.dc.html:549 | Tithe/Screens/Habits/HabitsView.swift:47 | final | pass | doc cites :1503, :1508, :562, :586 |
| 2 of 5 today | `Tithe/Screens/Redesign/ClarityScreen.swift:639` | RedesignClarityScreen.Copy.habitsCount | none | none | proposed (P-11) | pass | P-11: the habits card count grammar, fixture literal; RedesignClarityMapping.habitsCount generalises it |
| Marked on your word. Never verified. | `Tithe/Screens/Redesign/ClarityScreen.swift:640` | RedesignClarityScreen.Copy.habitsFootnote | Tithe Tabs.dc.html:1504 | none | final | pass |  |
| In the terms. The shield holds past the time until all five are marked. | `Tithe/Screens/Redesign/ClarityScreen.swift:645` | RedesignClarityScreen.Copy.habitsBoundFootnote | Tithe Tabs.dc.html:1503 | none | final | pass | doc cites Tithe Tabs.dc.html:1503 |
| All habits | `Tithe/Screens/Redesign/ClarityScreen.swift:646` | RedesignClarityScreen.Copy.habitsLink | Tithe Tabs.dc.html:586 | none | final | pass |  |
| Three questions, and Tithe proposes a few. You keep what fits. | `Tithe/Screens/Redesign/ClarityScreen.swift:648` | RedesignClarityScreen.Copy.habitsUnsetLine | Tithe Tabs.dc.html:567 | none | final | pass | doc cites :567, :568 |
| Take the values quiz | `Tithe/Screens/Redesign/ClarityScreen.swift:649` | RedesignClarityScreen.Copy.habitsUnsetLink | Tithe Habits.dc.html:281 | none | final | pass |  |
| The Audit | `Tithe/Screens/Redesign/ClarityScreen.swift:651` | RedesignClarityScreen.Copy.auditTitle | Tithe Tabs.dc.html:604 | none | final | pass | doc cites :604, :605, :615 |
| Retake | `Tithe/Screens/Redesign/ClarityScreen.swift:652` | RedesignClarityScreen.Copy.auditRetake | Tithe Tabs.dc.html:605 | Tithe/Screens/SettingsView.swift:972 | final | pass |  |
| Taken 12 July | `Tithe/Screens/Redesign/ClarityScreen.swift:653` | RedesignClarityScreen.Copy.auditTaken | Tithe Tabs.dc.html:617 | none | final | pass |  |
| SMTWTFS | `Tithe/Screens/Redesign/ClarityScreen.swift:665` | RedesignClarityScreen.Fixture.bars | Tithe Tabs.dc.html:1457 | none | final | pass | doc cites :1455-1460 |
| Future | `Tithe/Screens/Redesign/ClarityScreen.swift:680` | RedesignClarityScreen.Fixture.splits | Tithe Prototype.dc.html:588 | Tithe/OnboardingState.swift:53 | final | pass | doc cites :1489-1493 |
| 54h | `Tithe/Screens/Redesign/ClarityScreen.swift:680` | RedesignClarityScreen.Fixture.splits | Tithe Tabs.dc.html:1490 | none | final | pass | doc cites :1489-1493 |
| Fitness | `Tithe/Screens/Redesign/ClarityScreen.swift:681` | RedesignClarityScreen.Fixture.splits | Tithe Prototype.dc.html:588 | Tithe/AppGroup.swift:311 | final | pass | doc cites :1489-1493 |
| 41h | `Tithe/Screens/Redesign/ClarityScreen.swift:681` | RedesignClarityScreen.Fixture.splits | Tithe Tabs.dc.html:1491 | none | final | pass | doc cites :1489-1493 |
| Philanthropy | `Tithe/Screens/Redesign/ClarityScreen.swift:682` | RedesignClarityScreen.Fixture.splits | Tithe Prototype.dc.html:588 | Tithe/Models/SharedMoment.swift:29 | final | pass | doc cites :1489-1493 |
| 31h | `Tithe/Screens/Redesign/ClarityScreen.swift:682` | RedesignClarityScreen.Fixture.splits | Tithe Tabs.dc.html:1492 | none | final | pass | doc cites :1489-1493 |
| Your attention is clearest before noon. | `Tithe/Screens/Redesign/ClarityScreen.swift:700` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1402 | Tithe/Utilities/CopyBank.swift:545 | final | pass | doc cites :1520-1524 |
| 18h 34m reclaimed before noon this month. | `Tithe/Screens/Redesign/ClarityScreen.swift:701` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1403 | none | final | pass | doc cites :1520-1524 |
| Instagram takes the most from your evenings. | `Tithe/Screens/Redesign/ClarityScreen.swift:702` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1522 | none | final | pass | doc cites :1520-1524 |
| 11 of 14 evening sessions shield it. | `Tithe/Screens/Redesign/ClarityScreen.swift:703` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1522 | none | final | pass | doc cites :1520-1524 |
| Your mornings stay yours more often than your evenings. | `Tithe/Screens/Redesign/ClarityScreen.swift:704` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1523 | none | final | pass | doc cites :1520-1524 |
| 9 of 10 mornings ran to the end. | `Tithe/Screens/Redesign/ClarityScreen.swift:705` | RedesignClarityScreen.Fixture.insights | Tithe Tabs.dc.html:1523 | none | final | pass | doc cites :1520-1524 |
| Most vulnerable | `Tithe/Screens/Redesign/ClarityScreen.swift:715` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1526 | none | final | pass | doc cites :1525-1529 |
| Evenings, after 9 | `Tithe/Screens/Redesign/ClarityScreen.swift:715` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1526 | none | final | pass | doc cites :1525-1529 |
| Where it goes | `Tithe/Screens/Redesign/ClarityScreen.swift:716` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1527 | none | final | pass | doc cites :1525-1529 |
| Instagram, TikTok | `Tithe/Screens/Redesign/ClarityScreen.swift:716` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1527 | none | final | pass | doc cites :1525-1529 |
| What matters | `Tithe/Screens/Redesign/ClarityScreen.swift:717` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1528 | Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift:19 | final | pass | doc cites :1525-1529 |
| Writing, the early hours | `Tithe/Screens/Redesign/ClarityScreen.swift:717` | RedesignClarityScreen.Fixture.auditRows | Tithe Tabs.dc.html:1528 | none | final | pass | doc cites :1525-1529 |
| 6h 10m | `Tithe/Screens/Redesign/ClarityScreen.swift:722` | RedesignClarityScreen.Fixture.stats | Tithe Tabs.dc.html:1545 | none | final | pass | doc cites :1544-1547 |
| redirected this week | `Tithe/Screens/Redesign/ClarityScreen.swift:722` | RedesignClarityScreen.Fixture.stats | Tithe Tabs.dc.html:1545 | none | final | pass | doc cites :1544-1547 |
| 112h 40m | `Tithe/Screens/Redesign/ClarityScreen.swift:723` | RedesignClarityScreen.Fixture.stats | Tithe Tabs.dc.html:1546 | none | final | pass | doc cites :1544-1547 |
| reclaimed all time | `Tithe/Screens/Redesign/ClarityScreen.swift:723` | RedesignClarityScreen.Fixture.stats | Tithe Tabs.dc.html:1452 | none | final | pass | doc cites :1544-1547 |
| Back | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:74` | CommitPathsScreen | SetTermsADark.dc.html:48 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Where it redirects | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:113` | CommitPathsScreen.Copy.eyebrow | SetTermsADark.dc.html:51 | Tithe/Utilities/CopyBank.swift:456 | final | pass |  |
| Vanguard brokerage | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:117` | CommitPathsScreen.Copy.destination | Tithe Commit Flow.dc.html:393 | none | final | pass |  |
| 10,000 steps | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:118` | CommitPathsScreen.Copy.destination | Tithe Commit Flow.dc.html:394 | none | final | pass |  |
| Direct Relief | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:119` | CommitPathsScreen.Copy.destination | Tithe Commit Flow.dc.html:395 | none | final | pass |  |
| Back | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:280` | CommitReviewScreen | SetTermsADark.dc.html:48 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Two hours. Reclaim them. | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:284` | CommitReviewScreen.Copy.headline | Tithe Commit Flow.dc.html:176 | none | final | pass |  |
| Nothing moves unless you end early. | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:285` | CommitReviewScreen.Copy.note | Tithe Commit Flow.dc.html:573 | Tithe/Utilities/CopyBank.swift:2057 | final | pass |  |
| left to reclaim | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:409` | ShieldScreen.Copy.clockCaption | Tithe Commit Flow.dc.html:223 | Tithe/Utilities/CopyBank.swift:2090 | final | pass | doc cites 06-session-loop.md, :222 |
| Stay focused | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:410` | ShieldScreen.Copy.primaryCTA | Tithe Commit Flow.dc.html:228 | Tithe/ShieldCopy.swift:74 | final | pass |  |
| Unlock options | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:411` | ShieldScreen.Copy.secondaryCTA | Tithe Commit Flow.dc.html:229 | Tithe/Utilities/CopyBank.swift:2097 | final | pass |  |
| Back | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:532` | CommitUnlockScreen | SetTermsADark.dc.html:48 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Reclaimed so far | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:538` | CommitUnlockScreen.Copy.figureLabel | Tithe Commit Flow.dc.html:245 | Tithe/Utilities/CopyBank.swift:2116 | final | pass |  |
| This is what keeping\nit up looks like. | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:550` | CommitUnlockScreen.Copy.headline | Tithe Commit Flow.dc.html:248 | Tithe/Utilities/CopyBank.swift:2119 | final | pass | doc cites Tithe Commit Flow.dc.html:247 |
| A month of this | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:551` | CommitUnlockScreen.Copy.monthLabel | Tithe Commit Flow.dc.html:253 | Tithe/Utilities/CopyBank.swift:2126 | final | pass |  |
| A year of this | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:552` | CommitUnlockScreen.Copy.yearLabel | Tithe Commit Flow.dc.html:257 | Tithe/Utilities/CopyBank.swift:2127 | final | pass |  |
| Keep reclaiming | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:553` | CommitUnlockScreen.Copy.primaryCTA | Tithe Commit Flow.dc.html:263 | Tithe/Utilities/CopyBank.swift:2138 | final | pass |  |
| End now | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:554` | CommitUnlockScreen.Copy.secondaryCTA | Tithe Commit Flow.dc.html:265 | Tithe/Utilities/CopyBank.swift:2142 | final | pass |  |
| (year) a year is a language begun, an instrument learnt, a body retrained. One evening a week does that. | `Tithe/Screens/Redesign/CommitFlowSessionScreens.swift:559` | CommitUnlockScreen.Copy.consistencyLine | Tithe Commit Flow.dc.html:584 | none | derived | pass | markup composes fmtDur(dur*60*52) + ' a year is a language begun…'; words byte-identical after the figure |
| This week | `Tithe/Screens/Redesign/CommunityScreen.swift:256` | RedesignCommunityScreen.Copy.eyebrow | Tithe Tabs.dc.html:673 | Tithe/Models/LedgerNarrative.swift:38 | final | pass |  |
| Members, this week. | `Tithe/Screens/Redesign/CommunityScreen.swift:258` | RedesignCommunityScreen.Copy.headline | Tithe Tabs.dc.html:1549 | none | final | pass | doc cites :1549 |
| Quiet, so far. | `Tithe/Screens/Redesign/CommunityScreen.swift:259` | RedesignCommunityScreen.Copy.quietHeadline | Tithe Tabs.dc.html:1549 | none | final | pass |  |
| What members share lands here. | `Tithe/Screens/Redesign/CommunityScreen.swift:260` | RedesignCommunityScreen.Copy.quietSub | Tithe Tabs.dc.html:678 | none | final | pass |  |
| reclaiming right now | `Tithe/Screens/Redesign/CommunityScreen.swift:261` | RedesignCommunityScreen.Copy.presenceCaption | Tithe Tabs.dc.html:685 | none | final | pass |  |
| Show where yours went. | `Tithe/Screens/Redesign/CommunityScreen.swift:262` | RedesignCommunityScreen.Copy.shareLine | Tithe Tabs.dc.html:700 | none | final | pass |  |
| Share | `Tithe/Screens/Redesign/CommunityScreen.swift:263` | RedesignCommunityScreen.Copy.shareTag | Tithe Tabs.dc.html:701 | Tithe/Screens/Community/InviteLinkView.swift:48 | final | pass |  |
| 3 | `Tithe/Screens/Redesign/CommunityScreen.swift:270` | RedesignCommunityScreen.Fixture.presenceCount | Tithe Prototype.dc.html:86 | none | final | pass | doc cites :1551 |
| A player walking off a clay court | `Tithe/Screens/Redesign/CommunityScreen.swift:284` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1553 | none | final | pass | doc cites :1552-1556 |
| Six mornings off the feed, and the court by seven. | `Tithe/Screens/Redesign/CommunityScreen.swift:285` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1553 | none | final | pass | doc cites :1552-1556 |
| Nadia | `Tithe/Screens/Redesign/CommunityScreen.swift:285` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1553 | none | final | pass | doc cites :1552-1556 |
| Someone writing on a blue sofa | `Tithe/Screens/Redesign/CommunityScreen.swift:287` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1554 | none | final | pass | doc cites :1552-1556 |
| The hour before anyone else is awake goes to the page now. | `Tithe/Screens/Redesign/CommunityScreen.swift:288` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1554 | none | final | pass | doc cites :1552-1556 |
| Theo | `Tithe/Screens/Redesign/CommunityScreen.swift:288` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1554 | none | final | pass | doc cites :1552-1556 |
| A lamb resting on velvet | `Tithe/Screens/Redesign/CommunityScreen.swift:290` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1555 | none | final | pass | doc cites :1552-1556 |
| Kept every session this week. Not one of them was easy. | `Tithe/Screens/Redesign/CommunityScreen.swift:291` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1555 | none | final | pass | doc cites :1552-1556 |
| Ines | `Tithe/Screens/Redesign/CommunityScreen.swift:291` | RedesignCommunityScreen.Fixture.items | Tithe Tabs.dc.html:1555 | none | final | pass | doc cites :1552-1556 |
| A member | `Tithe/Screens/Redesign/CommunityScreen.swift:302` | RedesignCommunityScreen.Fixture.nameFallback | Flow - All Flows.dc.html:1194 | Tithe/Screens/Community/InviteLinkView.swift:27 | final | pass | doc cites §6 |
| Carried | `Tithe/Screens/Redesign/ConsequenceScreens.swift:104` | ConsequenceCarriedScreen.Copy.eyebrow | Tithe Prototype.dc.html:1414 | Tithe/Screens/LedgerView.swift:412 | final | pass |  |
| Done | `Tithe/Screens/Redesign/ConsequenceScreens.swift:105` | ConsequenceCarriedScreen.Copy.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| The movement is open. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:109` | ConsequenceCarriedScreen.Copy.headline | Tithe Prototype.dc.html:1415 | none | final | pass |  |
| The two days passed. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:110` | ConsequenceCarriedScreen.Copy.headline | Tithe Prototype.dc.html:1431 | none | final | pass |  |
| of (target) | `Tithe/Screens/Redesign/ConsequenceScreens.swift:114` | ConsequenceCarriedScreen.Copy.ofLine | none | none | derived | pass |  |
| 2 days remaining | `Tithe/Screens/Redesign/ConsequenceScreens.swift:118` | ConsequenceCarriedScreen.Copy.windowLine | Tithe Prototype.dc.html:1416 | Tithe/Screens/Home/HomeComponents.swift:1011 | final | pass |  |
| Closed | `Tithe/Screens/Redesign/ConsequenceScreens.swift:119` | ConsequenceCarriedScreen.Copy.windowLine | Tithe Prototype.dc.html:1432 | none | final | pass |  |
| Tithe reads this from Apple Health. Nothing is settled until the target is reached. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:126` | ConsequenceCarriedScreen.Copy.footnote | Tithe Prototype.dc.html:1417 | none | final | pass |  |
| (shortfall) was not delivered. It stays on the record. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:131` | ConsequenceCarriedScreen.Copy.footnote | Tithe Prototype.dc.html:1433 | none | derived | pass | markup group(target-1100) + ' ' + unit + ' was not delivered. It stays on the record.' |
| (target) delivered. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:208` | ConsequenceCompletedScreen.Copy.headline | none | none | derived | pass |  |
| Settled. Nothing is carried. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:209` | ConsequenceCompletedScreen.Copy.sub | Tithe Prototype.dc.html:1424 | none | final | pass |  |
| Done | `Tithe/Screens/Redesign/ConsequenceScreens.swift:210` | ConsequenceCompletedScreen.Copy.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| Transfer pending | `Tithe/Screens/Redesign/ConsequenceScreens.swift:281` | ConsequenceConfirmScreen.Copy.eyebrow | Tithe Prototype.dc.html:1440 | Tithe/Utilities/CopyBank.swift:423 | final | pass |  |
| Tithe is watching for it. | `Tithe/Screens/Redesign/ConsequenceScreens.swift:282` | ConsequenceConfirmScreen.Copy.sub | Tithe Prototype.dc.html:1442 | Tithe/Utilities/CopyBank.swift:1872 | final | pass |  |
| Done | `Tithe/Screens/Redesign/ConsequenceScreens.swift:283` | ConsequenceConfirmScreen.Copy.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| How do you want it measured? | `Tithe/Screens/Redesign/FitGoalScreen.swift:68` | FitGoalScreen.Copy.headline | Tithe Prototype.dc.html:1233 | Tithe/Utilities/CopyBank.swift:2295 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/FitGoalScreen.swift:69` | FitGoalScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| How much? | `Tithe/Screens/Redesign/FitTargetScreen.swift:111` | FitTargetScreen.Copy.headline | Tithe Prototype.dc.html:1240 | Tithe/Utilities/CopyBank.swift:2297 | final | pass |  |
| This is what is carried if you step\naway early. | `Tithe/Screens/Redesign/FitTargetScreen.swift:114` | FitTargetScreen.Copy.sub | Tithe Prototype.dc.html:1241 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/FitTargetScreen.swift:115` | FitTargetScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| What do you value? | `Tithe/Screens/Redesign/ForkScreen.swift:127` | ForkScreen.Copy.headline | Tithe Prototype.dc.html:1040 | Tithe/Screens/Screen6_Redirect.swift:69 | final | pass |  |
| This sets where your Tithe goes. You can change it later. | `Tithe/Screens/Redesign/ForkScreen.swift:128` | ForkScreen.Copy.sub | Tithe Prototype.dc.html:1041 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/ForkScreen.swift:129` | ForkScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Screen Time access was turned off. | `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:113` | GateScreenTimeScreen.Copy.headline | Tithe Prototype.dc.html:997 | none | final | pass |  |
| Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on. | `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:114` | GateScreenTimeScreen.Copy.sub | Tithe Prototype.dc.html:998 | none | final | pass |  |
| Open Settings | `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:115` | GateScreenTimeScreen.Copy.primaryCTA | Tithe Prototype.dc.html:999 | Tithe/Screens/Screen7_FamilyControlsPriming.swift:167 | final | pass |  |
| Not now | `Tithe/Screens/Redesign/GateScreenTimeScreen.swift:116` | GateScreenTimeScreen.Copy.secondaryCTA | Tithe Prototype.dc.html:999 | Tithe/Screens/Screen7_FamilyControlsPriming.swift:112 | final | pass |  |
| (done.count) of (HabitsFixture.habits.count) | `Tithe/Screens/Redesign/HabitsScreens.swift:406` | RedesignHabitsScreen.countRow | none | none | derived | pass |  |
| (Self.holdOutstanding(marked)) | `Tithe/Screens/Redesign/HabitsScreens.swift:618` | RedesignHabitsScreen.holdColumn | none | none | derived | pass |  |
| The values quiz | `Tithe/Screens/Redesign/HabitsScreens.swift:982` | RedesignHabitsScreen.Copy.quizEyebrow | Tithe Habits.dc.html:54 | none | final | pass | doc cites :54 |
| 1 of 3 | `Tithe/Screens/Redesign/HabitsScreens.swift:984` | RedesignHabitsScreen.Copy.stepOne | Tithe Habits.dc.html:507 | none | final | pass | doc cites :502 |
| 2 of 3 | `Tithe/Screens/Redesign/HabitsScreens.swift:985` | RedesignHabitsScreen.Copy.stepTwo | Tithe Habits.dc.html:507 | none | final | pass |  |
| 3 of 3 | `Tithe/Screens/Redesign/HabitsScreens.swift:986` | RedesignHabitsScreen.Copy.stepThree | Tithe Habits.dc.html:507 | none | final | pass |  |
| What matters to you. | `Tithe/Screens/Redesign/HabitsScreens.swift:989` | RedesignHabitsScreen.Copy.valuesHeadline | Tithe Habits.dc.html:61 | none | final | pass | doc cites :61, :63 |
| Choose any. Your habits are drawn from these. | `Tithe/Screens/Redesign/HabitsScreens.swift:990` | RedesignHabitsScreen.Copy.valuesSub | Tithe Habits.dc.html:63 | none | final | pass |  |
| What weighs on you. | `Tithe/Screens/Redesign/HabitsScreens.swift:992` | RedesignHabitsScreen.Copy.weighsHeadline | Tithe Habits.dc.html:73 | none | final | pass | doc cites :73, :75 |
| Name it plainly. It shapes what's proposed. | `Tithe/Screens/Redesign/HabitsScreens.swift:993` | RedesignHabitsScreen.Copy.weighsSub | Tithe Habits.dc.html:75 | none | final | pass |  |
| Your pace. | `Tithe/Screens/Redesign/HabitsScreens.swift:995` | RedesignHabitsScreen.Copy.paceHeadline | Tithe Habits.dc.html:85 | none | final | pass | doc cites :85, :87 |
| How much practice you want to hold. | `Tithe/Screens/Redesign/HabitsScreens.swift:996` | RedesignHabitsScreen.Copy.paceSub | Tithe Habits.dc.html:87 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/HabitsScreens.swift:999` | RedesignHabitsScreen.Copy.continueCta | Tithe Habits.dc.html:515 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass | doc cites :510 |
| Choose at least one to continue. | `Tithe/Screens/Redesign/HabitsScreens.swift:1001` | RedesignHabitsScreen.Copy.gatedFootnote | Tithe Habits.dc.html:517 | none | final | pass | doc cites :512 |
| From your answers | `Tithe/Screens/Redesign/HabitsScreens.swift:1004` | RedesignHabitsScreen.Copy.proposalEyebrow | Tithe Habits.dc.html:103 | none | final | pass | doc cites :103, :105, :107, :510, :512 |
| Five habits, proposed. | `Tithe/Screens/Redesign/HabitsScreens.swift:1005` | RedesignHabitsScreen.Copy.proposalHeadline | Tithe Habits.dc.html:105 | none | final | pass |  |
| Keep what fits. Swap what doesn't. | `Tithe/Screens/Redesign/HabitsScreens.swift:1006` | RedesignHabitsScreen.Copy.proposalSub | Tithe Habits.dc.html:107 | none | final | pass |  |
| Keep these | `Tithe/Screens/Redesign/HabitsScreens.swift:1007` | RedesignHabitsScreen.Copy.proposalCta | Tithe Habits.dc.html:515 | none | final | pass |  |
| Yours to change any time. | `Tithe/Screens/Redesign/HabitsScreens.swift:1008` | RedesignHabitsScreen.Copy.proposalFootnote | Tithe Habits.dc.html:517 | none | final | pass |  |
| Swap | `Tithe/Screens/Redesign/HabitsScreens.swift:1010` | RedesignHabitsScreen.Copy.swap | Tithe Habits.dc.html:116 | none | final | pass | doc cites :116 |
| Your habits live here. | `Tithe/Screens/Redesign/HabitsScreens.swift:1013` | RedesignHabitsScreen.Copy.habitsTitle | Tithe Habits.dc.html:123 | Tithe/Screens/Habits/HabitsView.swift:64 | final | pass | doc cites :123, :125, :129, :164, :166, :167 |
| Small, repeatable actions that compound. | `Tithe/Screens/Redesign/HabitsScreens.swift:1014` | RedesignHabitsScreen.Copy.habitsSub | Tithe Habits.dc.html:125 | Tithe/Screens/Habits/HabitsView.swift:68 | final | pass |  |
| marked today | `Tithe/Screens/Redesign/HabitsScreens.swift:1015` | RedesignHabitsScreen.Copy.markedToday | Tithe Habits.dc.html:129 | none | final | pass |  |
| Marked on your word. Never verified. | `Tithe/Screens/Redesign/HabitsScreens.swift:1016` | RedesignHabitsScreen.Copy.habitsFootnote | Tithe Habits.dc.html:164 | none | final | pass |  |
| Add a habit | `Tithe/Screens/Redesign/HabitsScreens.swift:1017` | RedesignHabitsScreen.Copy.addHabit | Tithe Habits.dc.html:166 | none | final | pass |  |
| Retake the values quiz | `Tithe/Screens/Redesign/HabitsScreens.swift:1018` | RedesignHabitsScreen.Copy.retake | Tithe Habits.dc.html:167 | none | final | pass |  |
| Put them in the terms | `Tithe/Screens/Redesign/HabitsScreens.swift:1020` | RedesignHabitsScreen.Copy.inviteTitle | Tithe Habits.dc.html:157 | none | final | pass | doc cites :157-158 |
| Optional. The shield holds until they're marked. | `Tithe/Screens/Redesign/HabitsScreens.swift:1021` | RedesignHabitsScreen.Copy.inviteLine | Tithe Habits.dc.html:158 | none | final | pass |  |
| The library | `Tithe/Screens/Redesign/HabitsScreens.swift:1024` | RedesignHabitsScreen.Copy.libraryTitle | Tithe Habits.dc.html:312 | none | final | pass | doc cites :308, :310, :315, :316, :326, :333 |
| 22 habits, written small on purpose. | `Tithe/Screens/Redesign/HabitsScreens.swift:1025` | RedesignHabitsScreen.Copy.librarySub | Tithe Habits.dc.html:314 | none | final | pass |  |
| Write your own | `Tithe/Screens/Redesign/HabitsScreens.swift:1026` | RedesignHabitsScreen.Copy.writeYourOwn | Tithe Habits.dc.html:319 | none | final | pass |  |
| Nothing here says it the way you would. | `Tithe/Screens/Redesign/HabitsScreens.swift:1027` | RedesignHabitsScreen.Copy.writeYourOwnLine | Tithe Habits.dc.html:320 | none | final | pass |  |
| Done | `Tithe/Screens/Redesign/HabitsScreens.swift:1028` | RedesignHabitsScreen.Copy.done | Tithe Habits.dc.html:245 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| Add | `Tithe/Screens/Redesign/HabitsScreens.swift:1029` | RedesignHabitsScreen.Copy.add | Tithe Habits.dc.html:554 | none | final | pass |  |
| Added | `Tithe/Screens/Redesign/HabitsScreens.swift:1030` | RedesignHabitsScreen.Copy.added | Tithe Habits.dc.html:554 | Tithe/Screens/Habits/AddHabitSheet.swift:150 | final | pass |  |
| Your own words | `Tithe/Screens/Redesign/HabitsScreens.swift:1033` | RedesignHabitsScreen.Copy.customEyebrow | Tithe Habits.dc.html:250 | none | final | pass | doc cites :246, :248, :250, :252, :255, :259, :267, :488 |
| Write your own. | `Tithe/Screens/Redesign/HabitsScreens.swift:1034` | RedesignHabitsScreen.Copy.customHeadline | Tithe Habits.dc.html:252 | none | final | pass |  |
| Small enough to do today. Worded however you'd say it. | `Tithe/Screens/Redesign/HabitsScreens.swift:1035` | RedesignHabitsScreen.Copy.customSub | Tithe Habits.dc.html:254 | none | final | pass |  |
| Take a 10-minute walk | `Tithe/Screens/Redesign/HabitsScreens.swift:1036` | RedesignHabitsScreen.Copy.customPlaceholder | Tithe Habits.dc.html:256 | Tithe/Models/HabitCategory.swift:67 | final | pass |  |
| Tithe can hold this, but never check it. | `Tithe/Screens/Redesign/HabitsScreens.swift:1037` | RedesignHabitsScreen.Copy.customNote | Tithe Habits.dc.html:259 | none | final | pass |  |
| 60 left | `Tithe/Screens/Redesign/HabitsScreens.swift:1039` | RedesignHabitsScreen.Copy.customRemaining | Tithe Habits.dc.html:493 | none | derived | pass | markup (60 - text.length) + ' left' with an empty field; doc cites :488 |
| Where it belongs | `Tithe/Screens/Redesign/HabitsScreens.swift:1040` | RedesignHabitsScreen.Copy.whereItBelongs | Tithe Habits.dc.html:263 | none | final | pass |  |
| Add to your habits | `Tithe/Screens/Redesign/HabitsScreens.swift:1041` | RedesignHabitsScreen.Copy.customCta | Tithe Habits.dc.html:271 | none | final | pass |  |
| In the terms | `Tithe/Screens/Redesign/HabitsScreens.swift:1057` | RedesignHabitsScreen.Copy.statusTitle | Tithe Habits.dc.html:135 | none | final | pass | doc cites :135, :136, :138 |
| The shield holds past the time until all five are marked. | `Tithe/Screens/Redesign/HabitsScreens.swift:1058` | RedesignHabitsScreen.Copy.statusLine | Tithe Habits.dc.html:136 | none | final | pass |  |
| Change | `Tithe/Screens/Redesign/HabitsScreens.swift:1059` | RedesignHabitsScreen.Copy.statusChange | Tithe Habits.dc.html:138 | Tithe/Screens/SettingsView.swift:823 | final | pass |  |
| Optional | `Tithe/Screens/Redesign/HabitsScreens.swift:1062` | RedesignHabitsScreen.Copy.bindEyebrow | Tithe Habits.dc.html:172 | Tithe/Screens/Screen6_Redirect.swift:510 | final | pass | doc cites :172-176 |
| Put your habits in the terms. | `Tithe/Screens/Redesign/HabitsScreens.swift:1063` | RedesignHabitsScreen.Copy.bindHeadline | Tithe Habits.dc.html:174 | none | final | pass |  |
| The shield holds past the time until you've marked them. Your Tithe stays exactly as you set it. | `Tithe/Screens/Redesign/HabitsScreens.swift:1065` | RedesignHabitsScreen.Copy.bindSub | Tithe Habits.dc.html:176 | none | final | pass |  |
| Habits in the terms | `Tithe/Screens/Redesign/HabitsScreens.swift:1067` | RedesignHabitsScreen.Copy.bindToggleTitle | Tithe Habits.dc.html:180 | none | final | pass | doc cites :179, :180, :468 |
| On. Five habits, every session. | `Tithe/Screens/Redesign/HabitsScreens.swift:1068` | RedesignHabitsScreen.Copy.bindStateOn | Tithe Habits.dc.html:473 | none | final | pass |  |
| Off. Your Tithe holds the terms alone. | `Tithe/Screens/Redesign/HabitsScreens.swift:1069` | RedesignHabitsScreen.Copy.bindStateOff | Tithe Habits.dc.html:473 | none | final | pass |  |
| How it reads | `Tithe/Screens/Redesign/HabitsScreens.swift:1072` | RedesignHabitsScreen.Copy.bindHowItReads | Tithe Habits.dc.html:188 | none | final | pass | doc cites :187 |
| Keep it on | `Tithe/Screens/Redesign/HabitsScreens.swift:1074` | RedesignHabitsScreen.Copy.bindCtaOn | Tithe Habits.dc.html:477 | none | final | pass | doc cites :473 |
| Leave it off | `Tithe/Screens/Redesign/HabitsScreens.swift:1075` | RedesignHabitsScreen.Copy.bindCtaOff | Tithe Habits.dc.html:477 | none | final | pass |  |
| You can end a session early at any time. The terms you\nset still apply. | `Tithe/Screens/Redesign/HabitsScreens.swift:1080` | RedesignHabitsScreen.Copy.bindFootnote | Tithe Habits.dc.html:200 | none | final | pass | doc cites :200 |
| During a session | `Tithe/Screens/Redesign/HabitsScreens.swift:1099` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:479 | none | final | pass | doc cites :192, :194, :474-479 |
| Nothing changes. The apps\nyou chose stay shielded. | `Tithe/Screens/Redesign/HabitsScreens.swift:1099` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:479 | none | final | pass | doc cites :192, :194, :474-479 |
| When the time\nends | `Tithe/Screens/Redesign/HabitsScreens.swift:1100` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:480 | none | final | pass | doc cites :192, :194, :474-479 |
| The shield holds until you've marked all five. | `Tithe/Screens/Redesign/HabitsScreens.swift:1100` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:480 | none | final | pass | doc cites :192, :194, :474-479 |
| If you end now | `Tithe/Screens/Redesign/HabitsScreens.swift:1101` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:481 | none | final | pass | doc cites :192, :194, :474-479 |
| The terms you set apply, the same as any early exit. | `Tithe/Screens/Redesign/HabitsScreens.swift:1101` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:481 | none | final | pass | doc cites :192, :194, :474-479 |
| What Tithe sees | `Tithe/Screens/Redesign/HabitsScreens.swift:1102` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:482 | none | final | pass | doc cites :192, :194, :474-479 |
| Only that you marked them. It never checks the act. | `Tithe/Screens/Redesign/HabitsScreens.swift:1102` | RedesignHabitsScreen.Copy.bindFacts | Tithe Habits.dc.html:482 | none | final | pass | doc cites :192, :194, :474-479 |
| Shield holding | `Tithe/Screens/Redesign/HabitsScreens.swift:1107` | RedesignHabitsScreen.Copy.holdEyebrow | Tithe Habits.dc.html:205 | none | final | pass | doc cites :205, §5 |
| habits left to mark | `Tithe/Screens/Redesign/HabitsScreens.swift:1109` | RedesignHabitsScreen.Copy.holdCaptionMany | Tithe Habits.dc.html:486 | none | final | pass | doc cites :487 |
| habit left to mark | `Tithe/Screens/Redesign/HabitsScreens.swift:1110` | RedesignHabitsScreen.Copy.holdCaptionOne | Tithe Habits.dc.html:486 | none | final | pass |  |
| The time is done. Your habits are still in the terms. | `Tithe/Screens/Redesign/HabitsScreens.swift:1112` | RedesignHabitsScreen.Copy.holdLineOutstanding | Tithe Habits.dc.html:487 | none | final | pass | doc cites :488 |
| All five marked. The shield can lift. | `Tithe/Screens/Redesign/HabitsScreens.swift:1113` | RedesignHabitsScreen.Copy.holdLineClear | Tithe Habits.dc.html:487 | none | final | pass |  |
| The shield lifts in 10 minutes either way. | `Tithe/Screens/Redesign/HabitsScreens.swift:1121` | RedesignHabitsScreen.Copy.holdCeilingLine | Tithe Habits.dc.html:212 | none | final | pass | FD-5 line (07-DECISIONS.md §5). Seed §5 C4 said it is NOT in the markup: no longer true, the prototype source was edited for FD-5 (backup Tithe Habits.dc.html.pre-fd5.bak lacks it). The code comment at HabitsScreens.swift:1115-1120 is stale, and reference/habHold.png now shows the line (viewed 2026-09-14), so phase9b-report.md:37 and plan 8 G17's 'stale reference' are history too |
| Marked on your word. Tithe never checks. | `Tithe/Screens/Redesign/HabitsScreens.swift:1123` | RedesignHabitsScreen.Copy.holdFootnote | Tithe Habits.dc.html:228 | none | final | pass | doc cites :224 |
| Lift the shield | `Tithe/Screens/Redesign/HabitsScreens.swift:1125` | RedesignHabitsScreen.Copy.holdCta | Tithe Habits.dc.html:230 | none | final | pass | doc cites :226, :227 |
| End now instead | `Tithe/Screens/Redesign/HabitsScreens.swift:1126` | RedesignHabitsScreen.Copy.endNow | Tithe Habits.dc.html:231 | none | final | pass |  |
| 2h 30m | `Tithe/Screens/Redesign/HabitsScreens.swift:1129` | RedesignHabitsScreen.Copy.liftedFigure | Tithe Habits.dc.html:237 | none | final | pass | doc cites :233-239 |
| reclaimed | `Tithe/Screens/Redesign/HabitsScreens.swift:1130` | RedesignHabitsScreen.Copy.liftedCaption | Tithe Habits.dc.html:239 | Tithe/Models/LedgerNarrative.swift:281 | final | pass |  |
| The shield lifts. | `Tithe/Screens/Redesign/HabitsScreens.swift:1131` | RedesignHabitsScreen.Copy.liftedHeadline | Tithe Habits.dc.html:241 | none | final | pass |  |
| Five habits marked, on your word. Nothing redirected. | `Tithe/Screens/Redesign/HabitsScreens.swift:1132` | RedesignHabitsScreen.Copy.liftedSub | Tithe Habits.dc.html:243 | none | final | pass |  |
| Done | `Tithe/Screens/Redesign/HabitsScreens.swift:1133` | RedesignHabitsScreen.Copy.liftedCta | Tithe Habits.dc.html:245 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| Nothing chosen yet. | `Tithe/Screens/Redesign/HabitsScreens.swift:1136` | RedesignHabitsScreen.Copy.emptyHeadline | Tithe Habits.dc.html:277 | none | final | pass | doc cites :273-278 |
| The values quiz proposes a few. You keep what fits. | `Tithe/Screens/Redesign/HabitsScreens.swift:1137` | RedesignHabitsScreen.Copy.emptySub | Tithe Habits.dc.html:279 | none | final | pass |  |
| Take the values quiz | `Tithe/Screens/Redesign/HabitsScreens.swift:1138` | RedesignHabitsScreen.Copy.emptyCta | Tithe Habits.dc.html:281 | none | final | pass |  |
| Choose from the library instead | `Tithe/Screens/Redesign/HabitsScreens.swift:1139` | RedesignHabitsScreen.Copy.emptyQuiet | Tithe Habits.dc.html:282 | none | final | pass |  |
| We can't read your habits right now. | `Tithe/Screens/Redesign/HabitsScreens.swift:1143` | RedesignHabitsScreen.Copy.unreadableHeadline | Tithe Habits.dc.html:288 | none | final | pass | doc cites :284-288 |
| Nothing is lost. It just can't be shown yet. | `Tithe/Screens/Redesign/HabitsScreens.swift:1144` | RedesignHabitsScreen.Copy.unreadableSub | Tithe Habits.dc.html:290 | none | final | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| Try again | `Tithe/Screens/Redesign/HabitsScreens.swift:1145` | RedesignHabitsScreen.Copy.unreadableCta | Tithe Habits.dc.html:292 | Tithe/Screens/SettingsView.swift:400 | final | pass |  |
| Finished at 21:22. | `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:62` | HomeReclaimedScreen.subLine | Tithe Commit Flow.dc.html:526 | none | final | pass | doc cites Tithe Commit Flow.dc.html:524 |
| View terms | `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:195` | HomeCommitFlowLayout | Tithe Commit Flow.dc.html:74 | Tithe/Utilities/CopyBank.swift:407 | final | pass |  |
| Reclaimed this month | `Tithe/Screens/Redesign/HomeCommitFlowScreens.swift:227` | HomeCommitFlowLayout | Tithe Commit Flow.dc.html:83 | none | final | pass |  |
| Thursday, Aug 28 | `Tithe/Screens/Redesign/HomeIdleScreen.swift:42` | HomeIdleScreen.dateLabel | Tithe Commit Flow.dc.html:65 | none | final | pass |  |
| 42h 18m | `Tithe/Screens/Redesign/HomeIdleScreen.swift:43` | HomeIdleScreen.reclaimedValueLabel | Tithe Commit Flow.dc.html:520 | Tithe/Screens/Home/HomeComponents.swift:121 | final | pass |  |
| +8h 12m from July | `Tithe/Screens/Redesign/HomeIdleScreen.swift:44` | HomeIdleScreen.comparisonLabel | Tithe Commit Flow.dc.html:84 | Tithe/Screens/Home/HomeComponents.swift:1017 | final | pass |  |
| Decide\nwhere your\nattention goes. | `Tithe/Screens/Redesign/HomeIdleScreen.swift:224` | HomeIdleScreen.Copy.heroLine | Tithe Commit Flow.dc.html:521 | none | final | pass | doc cites Tithe Commit Flow.dc.html:68 |
| And what it’s worth. | `Tithe/Screens/Redesign/HomeIdleScreen.swift:226` | HomeIdleScreen.Copy.subLine | Tithe Commit Flow.dc.html:524 | none | final | pass | markup 'And what it\u2019s worth.' (JS escape); curly apostrophe verbatim |
| Start reclaiming | `Tithe/Screens/Redesign/HomeIdleScreen.swift:227` | HomeIdleScreen.Copy.startCTA | Tithe Commit Flow.dc.html:71 | Tithe/Utilities/CopyBank.swift:1988 | final | pass |  |
| Reclaimed this month | `Tithe/Screens/Redesign/HomeIdleScreen.swift:228` | HomeIdleScreen.Copy.reclaimedLabel | Tithe Commit Flow.dc.html:83 | none | final | pass |  |
| habits to mark before the shield lifts | `Tithe/Screens/Redesign/HomeScreen.swift:784` | RedesignHomeScreen.Copy.boundHabitsLine | Tithe Tabs.dc.html:102 | none | final | pass | doc cites Tithe Tabs.dc.html:102 |
| Nothing is shielded | `Tithe/Screens/Redesign/HomeScreen.swift:785` | RedesignHomeScreen.Copy.failureEyebrow | Tithe Tabs.dc.html:196 | none | final | pass |  |
| Screen Time\naccess is off. | `Tithe/Screens/Redesign/HomeScreen.swift:801` | RedesignHomeScreen.Copy.failureHeadline | Tithe Tabs.dc.html:198 | none | final | pass | doc cites Tithe Tabs.dc.html:198 |
| Tithe can't shield anything without it. | `Tithe/Screens/Redesign/HomeScreen.swift:802` | RedesignHomeScreen.Copy.failureSub | Tithe Tabs.dc.html:200 | none | final | pass |  |
| Restore access | `Tithe/Screens/Redesign/HomeScreen.swift:803` | RedesignHomeScreen.Copy.failureCTA | Tithe Tabs.dc.html:202 | Tithe/Utilities/CopyBank.swift:432 | final | pass |  |
| reclaimed | `Tithe/Screens/Redesign/HomeScreen.swift:805` | RedesignHomeScreen.Copy.reclaimedLabel | Tithe Prototype.dc.html:1308 | Tithe/Models/LedgerNarrative.swift:281 | final | pass |  |
| to Future | `Tithe/Screens/Redesign/HomeScreen.swift:806` | RedesignHomeScreen.Copy.toFuture | Tithe Tabs.dc.html:136 | none | final | pass |  |
| Complete the transfer you set. | `Tithe/Screens/Redesign/HomeScreen.swift:807` | RedesignHomeScreen.Copy.completeTransferNote | Tithe Tabs.dc.html:138 | Tithe/Utilities/CopyBank.swift:419 | final | pass |  |
| Complete transfer | `Tithe/Screens/Redesign/HomeScreen.swift:808` | RedesignHomeScreen.Copy.completeTransferCTA | Tithe Tabs.dc.html:140 | none | final | pass |  |
| remaining | `Tithe/Screens/Redesign/HomeScreen.swift:810` | RedesignHomeScreen.Copy.remainingLabel | Tithe Prototype.dc.html:1345 | Tithe/Models/LedgerNarrative.swift:268 | final | pass |  |
| shielded | `Tithe/Screens/Redesign/HomeScreen.swift:811` | RedesignHomeScreen.Copy.shieldedLabel | Tithe Prototype.dc.html:1347 | Tithe/Screens/PermissionsVignettes.swift:77 | final | pass |  |
| Future if ended early | `Tithe/Screens/Redesign/HomeScreen.swift:812` | RedesignHomeScreen.Copy.futureIfEndedLabel | Tithe Tabs.dc.html:95 | Tithe/Utilities/CopyBank.swift:442 | final | pass |  |
| View terms | `Tithe/Screens/Redesign/HomeScreen.swift:813` | RedesignHomeScreen.Copy.viewTerms | Tithe Commit Flow.dc.html:74 | Tithe/Utilities/CopyBank.swift:407 | final | pass |  |
| End early | `Tithe/Screens/Redesign/HomeScreen.swift:814` | RedesignHomeScreen.Copy.endEarly | Tithe Tabs.dc.html:108 | Tithe/Screens/Home/HomeComponents.swift:80 | final | pass |  |
| Your time is still yours. | `Tithe/Screens/Redesign/HomeScreen.swift:816` | RedesignHomeScreen.Copy.idleHeadline | Tithe Tabs.dc.html:1365 | Tithe/Utilities/CopyBank.swift:398 | final | pass |  |
| Start reclaiming | `Tithe/Screens/Redesign/HomeScreen.swift:817` | RedesignHomeScreen.Copy.startReclaimingCTA | Tithe Commit Flow.dc.html:71 | Tithe/Utilities/CopyBank.swift:1988 | final | pass |  |
| reached Future | `Tithe/Screens/Redesign/HomeScreen.swift:819` | RedesignHomeScreen.Copy.reachedFuture | Tithe Tabs.dc.html:186 | none | final | pass |  |
| Settled | `Tithe/Screens/Redesign/HomeScreen.swift:820` | RedesignHomeScreen.Copy.settled | Tithe Commit Flow.dc.html:344 | Tithe/Screens/LedgerView.swift:408 | final | pass |  |
| Done | `Tithe/Screens/Redesign/HomeScreen.swift:821` | RedesignHomeScreen.Copy.doneCTA | Tithe Commit Flow.dc.html:293 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| Start with what your attention is worth. | `Tithe/Screens/Redesign/HomeScreen.swift:823` | RedesignHomeScreen.Copy.emptyHeadline | Tithe Tabs.dc.html:208 | Tithe/Utilities/CopyBank.swift:403 | final | pass |  |
| Your first session starts the count. | `Tithe/Screens/Redesign/HomeScreen.swift:824` | RedesignHomeScreen.Copy.emptySub | Tithe Tabs.dc.html:225 | Tithe/Screens/Home/HomeComponents.swift:148 | final | pass |  |
| We can't read your Tithe history right now. | `Tithe/Screens/Redesign/HomeScreen.swift:826` | RedesignHomeScreen.Copy.unreadableHeadline | Tithe Tabs.dc.html:216 | none | final | pass |  |
| Try again | `Tithe/Screens/Redesign/HomeScreen.swift:827` | RedesignHomeScreen.Copy.tryAgainCTA | Tithe Tabs.dc.html:218 | Tithe/Screens/SettingsView.swift:400 | final | pass |  |
| Keep it open, or settle it another way | `Tithe/Screens/Redesign/HomeScreen.swift:829` | RedesignHomeScreen.Copy.settleAnotherWay | Tithe Tabs.dc.html:236 | Tithe/Utilities/CopyBank.swift:508 | final | pass |  |
| reclaimed this month | `Tithe/Screens/Redesign/HomeScreen.swift:831` | RedesignHomeScreen.Copy.reclaimedThisMonthLabel | Tithe Tabs.dc.html:270 | none | final | pass |  |
| How it works. | `Tithe/Screens/Redesign/HowItWorksScreen.swift:38` | HowItWorksScreen.Copy.headline | Tithe Prototype.dc.html:1028 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/HowItWorksScreen.swift:39` | HowItWorksScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| 01 | `Tithe/Screens/Redesign/HowItWorksScreen.swift:41` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1030 | none | final | pass |  |
| You choose the time you want back, and which apps it shields. | `Tithe/Screens/Redesign/HowItWorksScreen.swift:41` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1030 | none | final | pass |  |
| 02 | `Tithe/Screens/Redesign/HowItWorksScreen.swift:42` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1031 | none | final | pass |  |
| Step away early and your Tithe moves. | `Tithe/Screens/Redesign/HowItWorksScreen.swift:42` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1031 | none | final | pass |  |
| 03 | `Tithe/Screens/Redesign/HowItWorksScreen.swift:43` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1032 | none | final | pass |  |
| It goes where you decided, not back to the feed. | `Tithe/Screens/Redesign/HowItWorksScreen.swift:43` | HowItWorksScreen.Copy.steps | Tithe Prototype.dc.html:1032 | none | final | pass |  |
| What gets shielded. | `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift:110` | RedesignAppSelectionFlow.Copy.pickerHeader | Tithe Prototype.dc.html:1158 | none | final | pass |  |
| Apple shows the list. Tithe only ever sees a count. | `Tithe/Screens/Redesign/Integration/RedesignAppSelectionFlow.swift:111` | RedesignAppSelectionFlow.Copy.pickerFooter | Tithe Prototype.dc.html:1160 | none | final | pass |  |
| SMTWTFS | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:98` | RedesignClarityMapping.bars.letters | Tithe Tabs.dc.html:1457 | none | final | pass |  |
| redirected this week | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:113` | RedesignClarityMapping.stats | Tithe Tabs.dc.html:1545 | none | final | pass |  |
| reclaimed all time | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:114` | RedesignClarityMapping.stats | Tithe Tabs.dc.html:1452 | none | final | pass |  |
| Where it goes | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:132` | RedesignClarityMapping.auditRows | Tithe Tabs.dc.html:1527 | none | final | pass |  |
| What matters | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:135` | RedesignClarityMapping.auditRows | Tithe Tabs.dc.html:1528 | Tithe/Screens/Quiz/QuizScreen1_WhatMatters.swift:19 | final | pass |  |
| Taken (formatter.string(from: completedAt)) | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:146` | RedesignClarityMapping.auditTaken | none | none | proposed (P-12) | pass | P-12 'Taken 12 July' from the audit's completedAt |
| (total - unmarkedToday) of (total) today | `Tithe/Screens/Redesign/Integration/RedesignClarityMapping.swift:152` | RedesignClarityMapping.habitsCount | none | none | proposed (P-11) | pass | P-11 generalised count grammar |
| community-(post.slug) | `Tithe/Screens/Redesign/Integration/RedesignCommunityMapping.swift:60` | RedesignCommunityMapping.items.candidate | none | none | derived | pass |  |
| (count) | `Tithe/Screens/Redesign/Integration/RedesignCommunityMapping.swift:70` | RedesignCommunityMapping.presence | none | none | derived | pass |  |
| Checking for your transfer | `Tithe/Screens/Redesign/Integration/RedesignFulfillFlow.swift:66` | RedesignFulfillFlow | none | Tithe/Screens/LedgerView.swift:740 | derived (VoiceOver) | pass | shipped LedgerView.swift:740 accessibility label carried onto the redesign fulfill CTA (plan 6 final review) |
| (m) | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:146` | RedesignHomeMapping.soonHeroLine | none | none | derived | pass |  |
| (appCount) | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:153` | RedesignHomeMapping.soonSubLine | none | none | derived | pass |  |
| (hours)  | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:170` | RedesignHomeMapping.proseDuration | none | none | derived | pass |  |
| (minutes)  | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:171` | RedesignHomeMapping.proseDuration | none | none | derived | pass |  |
| (day.string(from: claimedAt)) (clock) | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:205` | RedesignHomeMapping.attestedValue | none | none | derived | pass |  |
| T | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:230` | RedesignHomeMapping.Copy.monogramFallback | SetTermsA.dc.html:336 | none | final | pass |  |
| %d apps | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:231` | RedesignHomeMapping.Copy.appsFormat | Tithe Commit Flow.dc.html:525 | none | derived | pass | count + ' apps' in the markup's soon line |
| You start reclaiming in %@ %@. | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:232` | RedesignHomeMapping.Copy.soonHeroFormat | Tithe Commit Flow.dc.html:522 | none | derived | pass | markup literal 'You start reclaiming in 20 minutes.'; the mapping generalises the number and noun |
| %@ %@ will be shielded until %@. | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:233` | RedesignHomeMapping.Copy.soonSubFormat | Tithe Commit Flow.dc.html:525 | none | derived | pass | markup '14 apps will be shielded until ' + end + ':00.' |
| %@ came back to you. | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:234` | RedesignHomeMapping.Copy.reclaimedHeroFormat | Tithe Commit Flow.dc.html:523 | none | derived | pass | markup '38 minutes came back to you.' |
| moved to Future — pending | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:235` | RedesignHomeMapping.Copy.reclaimedWidgetLabel | Tithe Commit Flow.dc.html:531 | none | final | em dash (ruled exception FD-32) | markup 'moved to ' + path + ' — pending'; the em dash is the frame's own and FD-32 ruled the homeReclaimed variant stands as drawn |
| On its way to %@. | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:236` | RedesignHomeMapping.Copy.pendingHeadlineFormat | Tithe Commit Flow.dc.html:585 | none | derived | pass | markup 'On its way to ' + pd.dest + '.' |
| Today %@ | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:237` | RedesignHomeMapping.Copy.attestedTodayFormat | Tithe Commit Flow.dc.html:285 | none | derived | pass | attested-on row: 'Today ' + time in the markup |
| minute | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:238` | RedesignHomeMapping.Copy.minuteNoun | Tithe Commit Flow.dc.html:522-525 | Tithe/ShieldCopy.swift:62 | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| minutes | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:239` | RedesignHomeMapping.Copy.minutesNoun | Tithe Commit Flow.dc.html:522-525 | Tithe/ShieldCopy.swift:62 | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| hour | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:240` | RedesignHomeMapping.Copy.hourNoun | Tithe Commit Flow.dc.html:522-525 | Tithe/AppGroup.swift:69 | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| hours | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:241` | RedesignHomeMapping.Copy.hoursNoun | Tithe Commit Flow.dc.html:522-525 | Tithe/AppGroup.swift:69 | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| app | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:242` | RedesignHomeMapping.Copy.appNoun | Tithe Commit Flow.dc.html:522-525 | none | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| apps | `Tithe/Screens/Redesign/Integration/RedesignHomeMapping.swift:243` | RedesignHomeMapping.Copy.appsNoun | Tithe Commit Flow.dc.html:522-525 | Tithe/Screens/SettingsView.swift:496 | derived | pass | hand-corrected: count nouns the mapping pluralises; the markup composes the same words |
| Settled | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:60` | RedesignObligationMapping.ledgerStatus | Tithe Commit Flow.dc.html:344 | Tithe/Screens/LedgerView.swift:408 | final | pass |  |
| Completed | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:61` | RedesignObligationMapping.ledgerStatus | none | Tithe/Screens/AuditDetailView.swift:233 | proposed (P-7) | pass | P-7 (plan 6 report :283): Fitness ledger words Settled / Completed / Carried from the shipped outcomeLabel; the ledger node draws Pending / Verified / Settled / On your word / Lapsed only (Tithe Prototype.dc.html:1491-1495) |
| Carried | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:62` | RedesignObligationMapping.ledgerStatus | Tithe Tabs.dc.html | Tithe/Screens/LedgerView.swift:412 | proposed (P-7) | pass | P-7; the word itself is the design vocabulary (design-law.md:8) |
| Outstanding | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:65` | RedesignObligationMapping.ledgerStatus | none | Tithe/Screens/LedgerView.swift:924 | proposed (P-6) | pass | P-6 (plan 6 report :282): ledger status for a money record inside its window, unclaimed; the node's outstanding rows read 'Pending' |
| Pending | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:66` | RedesignObligationMapping.ledgerStatus | Tithe Prototype.dc.html:1491 | Tithe/AppGroup.swift:359 | final | pass |  |
| Verified | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:67` | RedesignObligationMapping.ledgerStatus | Tithe Commit Flow.dc.html:288 | Tithe/AppGroup.swift:259 | final | pass |  |
| On your word | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:68` | RedesignObligationMapping.ledgerStatus | Tithe Prototype.dc.html:1494 | none | final | pass |  |
| Lapsed | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:69` | RedesignObligationMapping.ledgerStatus | Tithe Prototype.dc.html:1495 | Tithe/Screens/Home/HomeView.swift:202 | final | pass | hand-corrected: the mechanical hit was the screen-index sheet (:533); the ledger row literal is :1495. FD-1 ruled 'Lapsed' member-facing |
| Settled | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:71` | RedesignObligationMapping.ledgerStatus | Tithe Commit Flow.dc.html:344 | Tithe/Screens/LedgerView.swift:408 | final | pass |  |
| Closed | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:71` | RedesignObligationMapping.ledgerStatus | Tithe Prototype.dc.html:1432 | none | proposed (plan 6 fallback 1) | pass | plan 6 report :285: ledgerStatus for .notAnObligation; the word exists in the markup as the carry window's 'Closed' |
| Opened  | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:83` | RedesignObligationMapping.ledgerNote | Tithe Prototype.dc.html:1491 | none | proposed (P-8) | pass | P-8 (plan 6 report :284): 'Opened N hours ago' under 24h, else 'MMM d'; the node's literal is 'Opened 2 hours ago' |
| From | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:99` | RedesignObligationMapping.fulfillRows | Tithe Prototype.dc.html:1479 | Tithe/Screens/Screen9B_LinkAccounts.swift:343 | final | pass |  |
| Into | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:99` | RedesignObligationMapping.fulfillRows | Tithe Prototype.dc.html:1479 | Tithe/Utilities/CopyBank.swift:1900 | final | pass |  |
| Amount | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:101` | RedesignObligationMapping.fulfillRows | Tithe Prototype.dc.html:481 | Tithe/OnboardingState.swift:446 | final | pass |  |
| Into | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:101` | RedesignObligationMapping.fulfillRows | Tithe Prototype.dc.html:1479 | Tithe/Utilities/CopyBank.swift:1900 | final | pass |  |
| Not linked | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:101` | RedesignObligationMapping.fulfillRows | Tithe Prototype.dc.html:1480 | none | final | pass |  |
| Checking | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:115` | RedesignObligationMapping.fulfillRowValues | Tithe Link Account.dc.html:109 | Tithe/Utilities/CopyBank.swift | proposed (plan 6 fallback 2) | pass | hand-corrected: the mechanical hit was 'Chase Checking' in the link node; this is the fulfill From-row fallback taken from the shipped CopyBank.Obligation.putInstruction naming |
| Carried (days) (days == 1 ? "day" : "days") | `Tithe/Screens/Redesign/Integration/RedesignObligationMapping.swift:139` | RedesignObligationMapping.carriedEyebrow | Tithe Prototype.dc.html | none | proposed (P-5) | pass | P-5 (plan 6 report :281): 'Carried N days' eyebrow with the singular '1 day'; the node's literal is 'Carried 10 days' (ObligationScreens.swift:226) |
| something interrupted | `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift:52` | RedesignPaywallFlow.Copy.alertTitle | none | Tithe/Screens/Screen13_Paywall.swift:126 | divergent (shipped alert title carried; no node) | pass | shipped Screen13_Paywall.swift:126 alert title reused; FD-30 says an inline draw is a screen change |
| OK | `Tithe/Screens/Redesign/Integration/RedesignPaywallFlow.swift:53` | RedesignPaywallFlow.Copy.alertDismiss | none | none | divergent (shipped alert button; no node) | pass | system alert dismiss; FD-30 |
| (schedule.dayOfWeek)-(schedule.startHour)-(schedule.startMinute)-(schedule.endHour)-(schedule.endMinute) | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:137` | RedesignScheduleMapping | none | none | derived | pass |  |
| Shielded | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:161` | RedesignScheduleMapping | SetTermsA.dc.html:180 | Tithe/ShieldCopy.swift:40 | final | pass |  |
| Calendar | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:175` | RedesignScheduleMapping | Tithe Tabs.dc.html:788 | Tithe/AppGroup.swift:362 | proposed (P-13) | pass | P-13: the live board renders 'Calendar' where the node reads 'Google Calendar' (ScheduleScreen.swift:394); ruling T3, never routed |
| (name) (cal.component(.day, from: date)) | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:210` | RedesignScheduleMapping.agendaLabel | none | none | proposed (P-10) | pass | P-10 'Wednesday 12': full weekday name and day number |
| (rows.filter(.isShielded).count) of (rows.count) shielded | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:215` | RedesignScheduleMapping.agendaCount | none | none | derived | pass |  |
| (clock(hour: startHour, minute: startMinute)) – (clock(hour: endHour, minute: endMinute)) | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:224` | RedesignScheduleMapping.agendaTime | none | none | derived | pass |  |
| (twelve)(mm) (meridiem) | `Tithe/Screens/Redesign/Integration/RedesignScheduleMapping.swift:231` | RedesignScheduleMapping.clock | none | none | derived | pass |  |
| (start.time)(Copy.dash)(end.time) (end.meridiem) | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:82` | RedesignScheduleRowMapping.timeRange | none | none | derived | pass |  |
| (start.time) (start.meridiem)(Copy.dash)(end.time) (end.meridiem) | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:84` | RedesignScheduleRowMapping.timeRange | none | none | derived | pass |  |
| (hour12): | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:91` | RedesignScheduleRowMapping.clock | none | none | derived | pass |  |
| Daily | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:97` | RedesignScheduleRowMapping.Copy.daily | Tithe Prototype.dc.html:1290 | Tithe/Screens/SettingsView.swift:503 | final | pass |  |
| Mon–Fri | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:98` | RedesignScheduleRowMapping.Copy.monFri | Tithe Prototype.dc.html:1288 | none | final | pass |  |
| Sat–Sun | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:99` | RedesignScheduleRowMapping.Copy.satSun | none | none | proposed (FD-28) | pass | FD-28 sub-item: the weekends coverage label; the frame draws only 'Mon–Fri' and 'Daily' |
| – | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:100` | RedesignScheduleRowMapping.Copy.dash | Tithe Tabs.dc.html:1233 | none | derived | pass | en dash joining a time range |
| AM | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:101` | RedesignScheduleRowMapping.Copy.am | Tithe Tabs.dc.html:1070 | none | final | pass |  |
| PM | `Tithe/Screens/Redesign/Integration/RedesignScheduleRowMapping.swift:102` | RedesignScheduleRowMapping.Copy.pm | Tithe Tabs.dc.html:1070 | none | final | pass |  |
| %@. Reclaim them. | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:25` | RedesignSessionLoopMapping.Copy.reviewHeadlineFormat | Tithe Commit Flow.dc.html | none | derived | pass | node draws 'Two hours. Reclaim them.'; hour words beyond two are P-1; doc cites 06-session-loop.md, §commitReview |
| %@ to %@ | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:26` | RedesignSessionLoopMapping.Copy.timeRangeFormat | none | Tithe/Models/LedgerNarrative.swift:407 | derived | pass | time-range join; the markup draws a literal range |
| %d apps | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:27` | RedesignSessionLoopMapping.Copy.appsFormat | none | none | derived | pass | count noun, plural |
| %d app | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:28` | RedesignSessionLoopMapping.Copy.appFormat | none | none | derived | pass | count noun, singular; the node never draws one app |
| Time | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:29` | RedesignSessionLoopMapping.Copy.reviewKeyTime | Tithe Commit Flow.dc.html:568 | Tithe/Design/TitheDesignSystem.swift:1372 | final | pass |  |
| Shielded | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:30` | RedesignSessionLoopMapping.Copy.reviewKeyShielded | SetTermsA.dc.html:180 | Tithe/ShieldCopy.swift:40 | final | pass |  |
| Tithe | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:31` | RedesignSessionLoopMapping.Copy.reviewKeyTithe | Tithe Commit Flow.dc.html:210 | Tithe/TitheApp.swift:247 | final | pass |  |
| Redirects to | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:32` | RedesignSessionLoopMapping.Copy.reviewKeyRedirects | Tithe Commit Flow.dc.html:571 | none | final | pass |  |
| Redirecting to %@ | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:34` | RedesignSessionLoopMapping.Copy.pathLineFormat | Tithe Commit Flow.dc.html | none | derived | pass | node 'Redirecting to Future'; doc cites §shield |
| Into your savings, moved by you. | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:36` | RedesignSessionLoopMapping.Copy.exitConfirmFuture | Tithe Prototype.dc.html:1375 | none | final | pass | doc cites §exitConfirm |
| To %@, given by you. | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:37` | RedesignSessionLoopMapping.Copy.exitConfirmPhilanthropyFormat | Tithe Prototype.dc.html:1375 | none | derived | pass | philanthropy exit line names the charity; node draws a literal charity |
| Carried until you deliver it. | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:38` | RedesignSessionLoopMapping.Copy.exitConfirmFitness | Tithe Prototype.dc.html:1375 | Tithe/Utilities/CopyBank.swift:1900 | final | pass |  |
| Closed | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:40` | RedesignSessionLoopMapping.Copy.windowClosed | Tithe Prototype.dc.html:1432 | none | final | pass | doc cites §conseqActive, §conseqExpired |
| %d days remaining | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:41` | RedesignSessionLoopMapping.Copy.windowDaysFormat | Tithe Tabs.dc.html | none | derived | pass | node '2 days remaining' |
| %d day remaining | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:43` | RedesignSessionLoopMapping.Copy.windowDayFormat | none | none | proposed (P-3) | pass | P-3: the one-day form the node never draws (Session-loop packet) |
| %@ to %@. | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:45` | RedesignSessionLoopMapping.Copy.confirmHeadlineFormat | none | none | derived | pass | conseqConfirm headline; node '$25 to American Red Cross.'; the Future form is P-4; doc cites §conseqConfirm |
| Morning | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:48` | RedesignSessionLoopMapping.Copy.morning | Tithe Prototype.dc.html:1288 | Tithe/Utilities/CopyBank.swift:1059 | proposed (P-2) | pass | doc cites ScreenFixtures.swift:324 |
| Afternoon | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:49` | RedesignSessionLoopMapping.Copy.afternoon | none | none | proposed (P-2) | pass | P-2: session name from the clock; the markup's only literal is 'Evening' |
| Evening | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:50` | RedesignSessionLoopMapping.Copy.evening | Tithe Commit Flow.dc.html:212 | Tithe/Utilities/CopyBank.swift:997 | final | pass |  |
| Night | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:51` | RedesignSessionLoopMapping.Copy.night | Tithe Tabs.dc.html:1053 | Tithe/Utilities/CopyBank.swift:1062 | final | pass |  |
| One hour | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:55` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Two hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:55` | RedesignSessionLoopMapping.Copy.hourWords | Tithe Commit Flow.dc.html | none | final | pass | the node's own 'Two hours. Reclaim them.'; the other eleven hour words are P-1 |
| Three hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:55` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Four hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:55` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Five hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:55` | RedesignSessionLoopMapping.Copy.hourWords | none | Tithe/Utilities/CopyBank.swift:1423 | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Six hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:56` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Seven hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:56` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Eight hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:56` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Nine hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:56` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Ten hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:56` | RedesignSessionLoopMapping.Copy.hourWords | none | Tithe/Utilities/CopyBank.swift:1424 | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Eleven hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:57` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| Twelve hours | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:57` | RedesignSessionLoopMapping.Copy.hourWords | none | none | proposed (P-1) | pass | P-1: spelled-out hours beyond the node's 'Two hours.' (Session-loop packet item 8) |
| (minutes / 60): | `Tithe/Screens/Redesign/Integration/RedesignSessionLoopMapping.swift:131` | RedesignSessionLoopMapping.clockLabel | none | none | derived | pass |  |
| Which account does it leave from? | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:82` | LinkCheckingScreen.Copy.headline | Tithe Prototype.dc.html:1206 | none | final | pass |  |
| You will sign in with your bank. Tithe never sees\nyour credentials. | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:85` | LinkCheckingScreen.Copy.sub | Tithe Prototype.dc.html:1207 | none | final | pass |  |
| Chase | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:88` | LinkCheckingScreen.Copy.institutions | Tithe Prototype.dc.html:1209 | Tithe/Services/BankConnectionService.swift:234 | final | pass | doc cites 03-branches.md |
| Bank of America | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:88` | LinkCheckingScreen.Copy.institutions | Tithe Prototype.dc.html:1210 | none | final | pass | doc cites 03-branches.md |
| Wells Fargo | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:88` | LinkCheckingScreen.Copy.institutions | Tithe Prototype.dc.html:1211 | none | final | pass | doc cites 03-branches.md |
| Capital One | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:88` | LinkCheckingScreen.Copy.institutions | Tithe Prototype.dc.html:1212 | none | final | pass | doc cites 03-branches.md |
| Search all institutions | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:88` | LinkCheckingScreen.Copy.institutions | Tithe Prototype.dc.html:1213 | none | final | pass | doc cites 03-branches.md |
| Continue | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:89` | LinkCheckingScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| I'll do this later | `Tithe/Screens/Redesign/LinkCheckingScreen.swift:90` | LinkCheckingScreen.Copy.secondary | Tithe Prototype.dc.html:1201 | Tithe/Screens/Screen9B_LinkAccounts.swift:493 | final | pass |  |
| Where does your Tithe go? | `Tithe/Screens/Redesign/LinkChooseScreen.swift:99` | LinkChooseScreen.Copy.headline | Tithe Prototype.dc.html:1196 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/LinkChooseScreen.swift:100` | LinkChooseScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| I'll do this later | `Tithe/Screens/Redesign/LinkChooseScreen.swift:101` | LinkChooseScreen.Copy.secondary | Tithe Prototype.dc.html:1201 | Tithe/Screens/Screen9B_LinkAccounts.swift:493 | final | pass |  |
| Chase Checking, ending 4289. | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:79` | LinkCompleteScreen.Copy.headline | Tithe Prototype.dc.html:1220 | none | final | pass |  |
| Tithe looks. It never touches. | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:80` | LinkCompleteScreen.Copy.sub | Tithe Prototype.dc.html:1221 | Tithe/Utilities/CopyBank.swift:1812 | final | pass |  |
| I will move the money myself when\na Tithe is due. | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:83` | LinkCompleteScreen.Copy.rowLabel | Tithe Prototype.dc.html:1224 | Tithe/Utilities/CopyBank.swift:1844 | final | pass |  |
| Agreed | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:90` | LinkCompleteScreen.Copy.rowValue | Tithe Prototype.dc.html:1224 | none | final | pass |  |
| Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf. | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:91` | LinkCompleteScreen.Copy.footnote | Tithe Prototype.dc.html:1226 | Tithe/Utilities/CopyBank.swift:1848 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/LinkCompleteScreen.swift:92` | LinkCompleteScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Back | `Tithe/Screens/Redesign/LinkConsentScreen.swift:166` | LinkConsentScreen | Tithe Link Account.dc.html:40 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Link Your\nFinancial Account | `Tithe/Screens/Redesign/LinkConsentScreen.swift:340` | LinkConsentScreen.Copy.title | Tithe Link Account.dc.html:50 | none | final | pass |  |
| This is where your tithe lands when you break focus early. | `Tithe/Screens/Redesign/LinkConsentScreen.swift:341` | LinkConsentScreen.Copy.subtitle | Tithe Link Account.dc.html:52 | Tithe/Screens/Screen9B_LinkAccounts.swift:236 | final | pass |  |
| Tithe looks. It never touches. | `Tithe/Screens/Redesign/LinkConsentScreen.swift:342` | LinkConsentScreen.Copy.eyeTitle | Tithe Link Account.dc.html:61 | Tithe/Utilities/CopyBank.swift:1812 | final | pass |  |
| Tithe gets read-only access to the financial account you link. | `Tithe/Screens/Redesign/LinkConsentScreen.swift:343` | LinkConsentScreen.Copy.eyeBody | Tithe Link Account.dc.html:62 | Tithe/Utilities/CopyBank.swift:1815 | final | pass |  |
| A 30 day look back | `Tithe/Screens/Redesign/LinkConsentScreen.swift:344` | LinkConsentScreen.Copy.rewindTitle | Tithe Link Account.dc.html:71 | none | final | pass |  |
| We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history. | `Tithe/Screens/Redesign/LinkConsentScreen.swift:345` | LinkConsentScreen.Copy.rewindBody | Tithe Link Account.dc.html:72 | Tithe/Utilities/CopyBank.swift:1818 | final | pass |  |
| The match is all we keep | `Tithe/Screens/Redesign/LinkConsentScreen.swift:346` | LinkConsentScreen.Copy.checkTitle | Tithe Link Account.dc.html:81 | none | final | pass |  |
| Once the transfer is matched, we keep that match and discard the rest. | `Tithe/Screens/Redesign/LinkConsentScreen.swift:347` | LinkConsentScreen.Copy.checkBody | Tithe Link Account.dc.html:82 | Tithe/Utilities/CopyBank.swift:1821 | final | pass |  |
| Link financial account | `Tithe/Screens/Redesign/LinkConsentScreen.swift:349` | LinkConsentScreen.Copy.cta | Tithe Link Account.dc.html:140 | none | final | pass |  |
| I'll do this later | `Tithe/Screens/Redesign/LinkConsentScreen.swift:350` | LinkConsentScreen.Copy.secondary | Tithe Link Account.dc.html:101 | Tithe/Screens/Screen9B_LinkAccounts.swift:493 | final | pass |  |
| Progress | `Tithe/Screens/Redesign/ManifestoScreen.swift:309` | ManifestoScreen.A11y.progressLabel | Tithe Manifesto.dc.html:67 | Tithe/ShieldCopy.swift:52 | final | pass | doc cites Tithe Manifesto.dc.html:67 |
| Previous | `Tithe/Screens/Redesign/ManifestoScreen.swift:313` | ManifestoScreen.A11y.previousLabel | Tithe Manifesto.dc.html:48 | Tithe/Screens/ManifestoView.swift:516 | final | pass | doc cites Tithe Manifesto.dc.html:48 |
| Beat (index + 1) of (count) | `Tithe/Screens/Redesign/ManifestoScreen.swift:317` | ManifestoScreen.A11y.beatLabel | none | none | derived | pass |  |
| Skip | `Tithe/Screens/Redesign/ManifestoScreen.swift:339` | ManifestoScreen.Copy.skip | Tithe Manifesto.dc.html:52 | Tithe/Design/TitheDesignSystem.swift:1437 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/ManifestoScreen.swift:340` | ManifestoScreen.Copy.continueCTA | Tithe Manifesto.dc.html:125 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Set the terms | `Tithe/Screens/Redesign/ManifestoScreen.swift:341` | ManifestoScreen.Copy.finalCTA | Tithe Manifesto.dc.html:125 | Tithe/Utilities/CopyBank.swift:978 | final | pass |  |
| For those who know\nwhat their attention\nis worth. | `Tithe/Screens/Redesign/ManifestoScreen.swift:369` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:81 | Tithe/Utilities/CopyBank.swift:42 | final | pass |  |
| The apps on your phone were not built for you. | `Tithe/Screens/Redesign/ManifestoScreen.swift:373` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:45 | final | pass |  |
| They were built on you. | `Tithe/Screens/Redesign/ManifestoScreen.swift:374` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:46 | final | pass |  |
| Your attention was never free. | `Tithe/Screens/Redesign/ManifestoScreen.swift:378` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:49 | final | pass |  |
| It has always created value. | `Tithe/Screens/Redesign/ManifestoScreen.swift:379` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:50 | final | pass |  |
| Just rarely for you. | `Tithe/Screens/Redesign/ManifestoScreen.swift:380` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:51 | final | pass |  |
| Tithe changes that. | `Tithe/Screens/Redesign/ManifestoScreen.swift:384` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:54 | final | pass |  |
| You name the price. | `Tithe/Screens/Redesign/ManifestoScreen.swift:385` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:55 | final | pass |  |
| You decide where the value goes. | `Tithe/Screens/Redesign/ManifestoScreen.swift:386` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:56 | final | pass |  |
| Your future. | `Tithe/Screens/Redesign/ManifestoScreen.swift:390` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:62 | final | pass |  |
| Your fitness. | `Tithe/Screens/Redesign/ManifestoScreen.swift:391` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:63 | final | pass |  |
| A cause you believe in. | `Tithe/Screens/Redesign/ManifestoScreen.swift:392` | ManifestoScreen.Copy | Tithe Manifesto.dc.html:78 | Tithe/Utilities/CopyBank.swift:64 | final | pass |  |
| Transfer pending | `Tithe/Screens/Redesign/ObPendingScreen.swift:116` | ObPendingScreen.Copy.eyebrow | Tithe Commit Flow.dc.html:274 | Tithe/Utilities/CopyBank.swift:423 | final | pass |  |
| Attested from your side now. Your bank confirms within two business days, and only then does it read as verified. | `Tithe/Screens/Redesign/ObPendingScreen.swift:117` | ObPendingScreen.Copy.note | Tithe Commit Flow.dc.html:586 | none | final | pass |  |
| Attested | `Tithe/Screens/Redesign/ObPendingScreen.swift:118` | ObPendingScreen.Copy.attested | Tithe Commit Flow.dc.html:284 | Tithe/Screens/Home/HomeView.swift:277 | final | pass |  |
| Verified | `Tithe/Screens/Redesign/ObPendingScreen.swift:119` | ObPendingScreen.Copy.verified | Tithe Commit Flow.dc.html:288 | Tithe/AppGroup.swift:259 | final | pass |  |
| Not yet | `Tithe/Screens/Redesign/ObPendingScreen.swift:120` | ObPendingScreen.Copy.notYet | Tithe Commit Flow.dc.html:289 | Tithe/Screens/Screen6_Redirect.swift:334 | final | pass |  |
| Done | `Tithe/Screens/Redesign/ObPendingScreen.swift:121` | ObPendingScreen.Copy.doneCTA | Tithe Commit Flow.dc.html:293 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| The 7 days passed.\nThe transfer\nhasn’t moved. | `Tithe/Screens/Redesign/ObligationScreens.swift:123` | ObLapsedScreen.Copy.headline | Tithe Prototype.dc.html:1465 | none | final | pass | markup 'The 7 days passed. The transfer hasn\u2019t moved.' on one line; the code embeds two breaks at the reference's wrap points, words byte-identical; doc cites :127 |
| It stays open until you move it. Reclaiming cannot start again until it does. | `Tithe/Screens/Redesign/ObligationScreens.swift:124` | ObLapsedScreen.Copy.sub | Tithe Prototype.dc.html:1466 | none | final | pass |  |
| I've made the transfer | `Tithe/Screens/Redesign/ObligationScreens.swift:125` | ObLapsedScreen.Copy.cta | Tithe Prototype.dc.html:1467 | none | final | pass |  |
| View details | `Tithe/Screens/Redesign/ObligationScreens.swift:126` | ObLapsedScreen.Copy.secondary | Tithe Prototype.dc.html:1470 | Tithe/Utilities/CopyBank.swift:424 | final | pass |  |
| Carried 10 days | `Tithe/Screens/Redesign/ObligationScreens.swift:226` | ObDebtSettleScreen.Copy.eyebrow | Tithe Prototype.dc.html:1453 | none | final | pass |  |
| Choose how to settle it. | `Tithe/Screens/Redesign/ObligationScreens.swift:227` | ObDebtSettleScreen.Copy.headline | Tithe Prototype.dc.html:1454 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/ObligationScreens.swift:228` | ObDebtSettleScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Carry it forward | `Tithe/Screens/Redesign/ObligationScreens.swift:240` | ObDebtSettleScreen.Copy.cards | Tithe Prototype.dc.html:1397 | Tithe/Views/FitnessExitDecisionView.swift:565 | final | pass |  |
| Stays open. No deadline changes. | `Tithe/Screens/Redesign/ObligationScreens.swift:242` | ObDebtSettleScreen.Copy.cards | Tithe Prototype.dc.html:1448 | none | final | pass |  |
| Give instead | `Tithe/Screens/Redesign/ObligationScreens.swift:246` | ObDebtSettleScreen.Copy.cards | Tithe Prototype.dc.html:1449 | none | final | pass |  |
| Settled now, to a cause of your choosing. | `Tithe/Screens/Redesign/ObligationScreens.swift:248` | ObDebtSettleScreen.Copy.cards | Tithe Prototype.dc.html:1449 | none | final | pass |  |
| outstanding | `Tithe/Screens/Redesign/ObligationScreens.swift:427` | FulfillScreen.Copy.figureLabel | Tithe Prototype.dc.html:1475 | Tithe/OnboardingState.swift:394 | final | pass |  |
| Tithe checks once each time you open it. It cannot move the money for you. | `Tithe/Screens/Redesign/ObligationScreens.swift:428` | FulfillScreen.Copy.footnote | Tithe Prototype.dc.html:1481 | none | final | pass |  |
| I've made the transfer | `Tithe/Screens/Redesign/ObligationScreens.swift:429` | FulfillScreen.Copy.cta | Tithe Prototype.dc.html:1467 | none | final | pass |  |
| Confirm on my word | `Tithe/Screens/Redesign/ObligationScreens.swift:430` | FulfillScreen.Copy.secondary | Tithe Prototype.dc.html:1484 | Tithe/Utilities/CopyBank.swift:1877 | final | pass |  |
| Move it into your savings. | `Tithe/Screens/Redesign/ObligationScreens.swift:434` | FulfillScreen.Copy.headline | Tithe Prototype.dc.html:1476 | none | final | pass |  |
| Link the account you put it into. | `Tithe/Screens/Redesign/ObligationScreens.swift:435` | FulfillScreen.Copy.headline | Tithe Prototype.dc.html:1476 | none | final | pass |  |
| Tithe watches for it to arrive. | `Tithe/Screens/Redesign/ObligationScreens.swift:441` | FulfillScreen.Copy.sub | Tithe Prototype.dc.html:1477 | none | final | pass |  |
| Tithe cannot see it arrive until the account is linked. | `Tithe/Screens/Redesign/ObligationScreens.swift:442` | FulfillScreen.Copy.sub | Tithe Prototype.dc.html:1477 | none | final | pass |  |
| From | `Tithe/Screens/Redesign/ObligationScreens.swift:449` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1479 | Tithe/Screens/Screen9B_LinkAccounts.swift:343 | final | pass |  |
| Chase Checking | `Tithe/Screens/Redesign/ObligationScreens.swift:449` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1479 | none | final | pass |  |
| Into | `Tithe/Screens/Redesign/ObligationScreens.swift:449` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1479 | Tithe/Utilities/CopyBank.swift:1900 | final | pass |  |
| Chase Savings | `Tithe/Screens/Redesign/ObligationScreens.swift:449` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1479 | none | final | pass |  |
| Amount | `Tithe/Screens/Redesign/ObligationScreens.swift:451` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1480 | Tithe/OnboardingState.swift:446 | final | pass | hand-corrected: the mechanical hit was the screen-index sheet (:481); the node literal is the fulfill not-linked row |
| Into | `Tithe/Screens/Redesign/ObligationScreens.swift:451` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1479 | Tithe/Utilities/CopyBank.swift:1900 | final | pass |  |
| Not linked | `Tithe/Screens/Redesign/ObligationScreens.swift:451` | FulfillScreen.Copy.rows | Tithe Prototype.dc.html:1480 | none | final | pass |  |
| Every Tithe. | `Tithe/Screens/Redesign/ObligationScreens.swift:546` | LedgerScreen.Copy.headline | Tithe Prototype.dc.html:1489 | none | final | pass |  |
| Done | `Tithe/Screens/Redesign/ObligationScreens.swift:547` | LedgerScreen.Copy.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| $25 to savings | `Tithe/Screens/Redesign/ObligationScreens.swift:588` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1491 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Pending | `Tithe/Screens/Redesign/ObligationScreens.swift:588` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1491 | Tithe/AppGroup.swift:359 | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Opened 2 hours ago | `Tithe/Screens/Redesign/ObligationScreens.swift:588` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1491 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| $25 to savings | `Tithe/Screens/Redesign/ObligationScreens.swift:589` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1491 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Verified | `Tithe/Screens/Redesign/ObligationScreens.swift:589` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1492 | Tithe/AppGroup.swift:259 | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Aug 18 | `Tithe/Screens/Redesign/ObligationScreens.swift:589` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1492 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| 1,500 steps | `Tithe/Screens/Redesign/ObligationScreens.swift:590` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1493 | Tithe/Screens/Home/HomeComponents.swift:1011 | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Settled | `Tithe/Screens/Redesign/ObligationScreens.swift:590` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1493 | Tithe/Screens/LedgerView.swift:408 | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Aug 14 | `Tithe/Screens/Redesign/ObligationScreens.swift:590` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1493 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| $10 to American Red Cross | `Tithe/Screens/Redesign/ObligationScreens.swift:591` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1494 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| On your word | `Tithe/Screens/Redesign/ObligationScreens.swift:591` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1494 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Aug 9 | `Tithe/Screens/Redesign/ObligationScreens.swift:591` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1494 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| $25 to savings | `Tithe/Screens/Redesign/ObligationScreens.swift:592` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1491 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Lapsed | `Tithe/Screens/Redesign/ObligationScreens.swift:592` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1495 | Tithe/Screens/Home/HomeView.swift:202 | final | pass | hand-corrected as above; doc cites Tithe Prototype.dc.html:1474-1478 |
| Aug 2 | `Tithe/Screens/Redesign/ObligationScreens.swift:592` | RedesignLedgerRow.fixture | Tithe Prototype.dc.html:1495 | none | final | pass | doc cites Tithe Prototype.dc.html:1474-1478 |
| Nothing is lost. | `Tithe/Screens/Redesign/PathConcreteScreen.swift:53` | PathConcreteScreen.Copy.headline | Tithe Prototype.dc.html:1060 | none | final | 'lost' (winning/losing family; prototype-final, decision D-item) |  |
| Continue | `Tithe/Screens/Redesign/PathConcreteScreen.swift:54` | PathConcreteScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Twenty-five dollars leaves the feed and lands in your savings. | `Tithe/Screens/Redesign/PathConcreteScreen.swift:59` | PathConcreteScreen.Copy.sub | Tithe Prototype.dc.html:1053 | none | final | pass |  |
| Step away early and the time is repaid in movement. | `Tithe/Screens/Redesign/PathConcreteScreen.swift:60` | PathConcreteScreen.Copy.sub | Tithe Prototype.dc.html:1054 | none | final | pass |  |
| Twenty-five dollars goes to the cause you name. | `Tithe/Screens/Redesign/PathConcreteScreen.swift:61` | PathConcreteScreen.Copy.sub | Tithe Prototype.dc.html:1055 | none | final | pass |  |
| a year | `Tithe/Screens/Redesign/PaywallScreen.swift:102` | PaywallScreen.period | Tithe Commit Flow.dc.html:584 | Tithe/Utilities/CopyBank.swift:129 | final | pass |  |
| a month | `Tithe/Screens/Redesign/PaywallScreen.swift:102` | PaywallScreen.period | Tithe Prototype.dc.html:1266 | Tithe/Utilities/CopyBank.swift:129 | final | pass |  |
| Fourteen days free. Then (price) (period), renewing until you cancel. Cancel any time in Settings. | `Tithe/Screens/Redesign/PaywallScreen.swift:103` | PaywallScreen | none | none | derived | pass |  |
| Fourteen days, then you decide. | `Tithe/Screens/Redesign/PaywallScreen.swift:115` | PaywallScreen.Copy.headline | Tithe Prototype.dc.html:1264 | none | final | pass |  |
| Start the trial | `Tithe/Screens/Redesign/PaywallScreen.swift:116` | PaywallScreen.Copy.cta | Tithe Prototype.dc.html:1280 | none | final | pass |  |
| Back | `Tithe/Screens/Redesign/PermissionsScreen.swift:315` | PermissionsScreen | Tithe Permissions.dc.html:37 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Wednesday, 14 August | `Tithe/Screens/Redesign/PermissionsScreen.swift:504` | PermissionsScreen | Tithe Permissions.dc.html:79 | Tithe/Screens/PermissionsVignettes.swift:165 | final | pass |  |
| Evening Wind Down Routine Starting Soon | `Tithe/Screens/Redesign/PermissionsScreen.swift:536` | PermissionsScreen | Tithe Permissions.dc.html:87 | Tithe/Utilities/CopyBank.swift:997 | final | pass |  |
| This is the hour it profits you. | `Tithe/Screens/Redesign/PermissionsScreen.swift:545` | PermissionsScreen | Tithe Permissions.dc.html:90 | Tithe/Utilities/CopyBank.swift:998 | final | pass |  |
| 930 steps recorded.\nThe feed opens at 1,500. | `Tithe/Screens/Redesign/PermissionsScreen.swift:608` | PermissionsScreen | Tithe Permissions.dc.html:100 | none | final | pass | two markup lines joined with an embedded break; both halves byte-identical; partial: 'The feed opens at 1,500.' |
| Tithe shields through Screen Time. | `Tithe/Screens/Redesign/PermissionsScreen.swift:770` | PermissionsScreen.Copy.step1Headline | Tithe Permissions.dc.html:145 | none | final | pass |  |
| It closes only the apps you choose, for the time you set. | `Tithe/Screens/Redesign/PermissionsScreen.swift:771` | PermissionsScreen.Copy.step1Sub | Tithe Permissions.dc.html:146 | none | final | pass |  |
| Connect Screen Time | `Tithe/Screens/Redesign/PermissionsScreen.swift:772` | PermissionsScreen.Copy.step1CTA | Tithe Permissions.dc.html:147 | none | final | pass |  |
| Your information is confidential and protected by Apple. All of your information will stay on your iPhone. | `Tithe/Screens/Redesign/PermissionsScreen.swift:773` | PermissionsScreen.Copy.step1Footnote | Tithe Permissions.dc.html:149 | Tithe/Utilities/CopyBank.swift:915 | final | pass |  |
| The shield arrives when you reach for the feed. | `Tithe/Screens/Redesign/PermissionsScreen.swift:777` | PermissionsScreen.Copy.step2Headline | Tithe Permissions.dc.html:155 | none | final | pass |  |
| That is all Tithe will ever send you. | `Tithe/Screens/Redesign/PermissionsScreen.swift:778` | PermissionsScreen.Copy.step2Sub | Tithe Permissions.dc.html:156 | none | final | pass |  |
| Turn on notifications | `Tithe/Screens/Redesign/PermissionsScreen.swift:779` | PermissionsScreen.Copy.step2CTA | Tithe Permissions.dc.html:157 | none | final | pass |  |
| Not now | `Tithe/Screens/Redesign/PermissionsScreen.swift:780` | PermissionsScreen.Copy.step2Secondary | Tithe Permissions.dc.html:158 | Tithe/Screens/Screen7_FamilyControlsPriming.swift:112 | final | pass |  |
| No reminders. No encouragement. No streaks. | `Tithe/Screens/Redesign/PermissionsScreen.swift:781` | PermissionsScreen.Copy.step2Footnote | Tithe Permissions.dc.html:159 | none | final | 'streaks' named to negate it (banned word in prototype-final copy, decision D-item) |  |
| Earn the unlock through movement. | `Tithe/Screens/Redesign/PermissionsScreen.swift:786` | PermissionsScreen.Copy.step3Headline | Tithe Permissions.dc.html:165 | none | final | pass |  |
| Only needed if you send your time to Fitness. | `Tithe/Screens/Redesign/PermissionsScreen.swift:787` | PermissionsScreen.Copy.step3Sub | Tithe Permissions.dc.html:166 | none | final | pass |  |
| Connect Apple Health | `Tithe/Screens/Redesign/PermissionsScreen.swift:788` | PermissionsScreen.Copy.step3CTA | Tithe Permissions.dc.html:167 | Tithe/Screens/Screen10_HealthKitPriming.swift:62 | final | pass |  |
| Not now | `Tithe/Screens/Redesign/PermissionsScreen.swift:789` | PermissionsScreen.Copy.step3Secondary | Tithe Permissions.dc.html:158 | Tithe/Screens/Screen7_FamilyControlsPriming.swift:112 | final | pass |  |
| Tithe reads step count and active minutes. Nothing else. | `Tithe/Screens/Redesign/PermissionsScreen.swift:790` | PermissionsScreen.Copy.step3Footnote | Tithe Permissions.dc.html:169 | none | superseded 2026-09-16 | pass | SUPERSEDED 2026-09-16 by P-37 under founder ruling D8 (defect D-5; plan `.planning/plans/2026-09-16-health-disclosure-correction.md`). A FALSE DISCLOSURE, not a wording preference: `HealthKitService.readTypes` (`HealthKitService.swift:169-174`) requests four types and this sentence names two. No longer in the app; the prototype node still renders it. Divergence: `.planning/redesign/copy-divergence-from-prototype.md` §2a. |
| Tithe reads steps, active minutes, calories, and workouts. Only what verifies your goal. Nothing else. | `Tithe/Screens/Redesign/PermissionsScreen.swift:841` | PermissionsScreen.Copy.step3Footnote | founder ruling D8, em dash resolved (prototype still stale at Tithe Permissions.dc.html:169) | none | proposed (P-37) | pass | P-37, 2026-09-16. D8's own words with its em dash replaced by a full stop (`CLAUDE.md:104`); filed `proposed` because the founder ruled the words and not the punctuation. Landed in Swift under the founder instruction, verbatim: "correct the copy on the health screens directly." Held to the service by `OnboardingFinalScreensPinTests.testHealthFootnoteNamesEveryTypeTheServiceRequests`. |
| That's all | `Tithe/Screens/Redesign/PermissionsScreen.swift:793` | PermissionsScreen.Copy.doneHeadline | Tithe Permissions.dc.html:235 | none | final | pass |  |
| Set the terms. Start reclaiming. | `Tithe/Screens/Redesign/PermissionsScreen.swift:794` | PermissionsScreen.Copy.doneSub | Tithe Permissions.dc.html:236 | none | final | pass |  |
| Set The Terms | `Tithe/Screens/Redesign/PermissionsScreen.swift:795` | PermissionsScreen.Copy.doneCTA | Tithe Permissions.dc.html:246 | none | final | pass |  |
| You can change any of this later in your profile. | `Tithe/Screens/Redesign/PermissionsScreen.swift:796` | PermissionsScreen.Copy.doneFootnote | Tithe Permissions.dc.html:249 | none | final | pass |  |
| Later | `Tithe/Screens/Redesign/PermissionsScreen.swift:798` | PermissionsScreen.Copy.later | Tithe Permissions.dc.html:267 | Tithe/Utilities/CopyBank.swift:906 | final | pass |  |
| On | `Tithe/Screens/Redesign/PermissionsScreen.swift:802` | PermissionsScreen.Copy.stateOn | Tithe Permissions.dc.html:240 | none | final | pass |  |
| Shield only | `Tithe/Screens/Redesign/PermissionsScreen.swift:803` | PermissionsScreen.Copy.stateShieldOnly | Tithe Permissions.dc.html:241 | none | final | pass |  |
| Every app was\ndesigned by\nsomeone who\nprofits when\nyou stay. | `Tithe/Screens/Redesign/ProblemScreen.swift:57` | ProblemScreen.Copy.headline | Tithe Prototype.dc.html:1013 | none | final | pass |  |
| They set the price. You have been\npaying it. | `Tithe/Screens/Redesign/ProblemScreen.swift:69` | ProblemScreen.Copy.sub | Tithe Prototype.dc.html:1014 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/ProblemScreen.swift:70` | ProblemScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Connected | `Tithe/Screens/Redesign/ProfileScreen.swift:341` | RedesignProfileScreen.Copy.connectedLabel | Tithe Tabs.dc.html:724 | Tithe/Screens/SettingsView.swift:56 | final | pass | doc cites :724, :736, :747, :762 |
| Open | `Tithe/Screens/Redesign/ProfileScreen.swift:342` | RedesignProfileScreen.Copy.openLabel | Tithe Tabs.dc.html:736 | Tithe/Screens/Screen3_SignIn.swift:362 | final | pass |  |
| Settings | `Tithe/Screens/Redesign/ProfileScreen.swift:343` | RedesignProfileScreen.Copy.settingsLabel | Flow - Settings.dc.html:46 | Tithe/Screens/SettingsView.swift:97 | final | pass |  |
| Your data | `Tithe/Screens/Redesign/ProfileScreen.swift:344` | RedesignProfileScreen.Copy.yourDataLabel | Tithe Tabs.dc.html:762 | Tithe/Screens/Auth/SignInView.swift:25 | final | pass |  |
| Your Future | `Tithe/Screens/Redesign/ProfileScreen.swift:346` | RedesignProfileScreen.Copy.futureKicker | Tithe Tabs.dc.html:720 | Tithe/OnboardingState.swift:53 | final | pass | doc cites :720 |
| Fitness balance | `Tithe/Screens/Redesign/ProfileScreen.swift:348` | RedesignProfileScreen.Copy.balanceName | Tithe Tabs.dc.html:740 | none | final | pass | doc cites :740, :742 |
| Settle | `Tithe/Screens/Redesign/ProfileScreen.swift:349` | RedesignProfileScreen.Copy.settle | Tithe Tabs.dc.html:743 | Tithe/Screens/LedgerView.swift:408 | final | pass |  |
| 1,500 steps carried | `Tithe/Screens/Redesign/ProfileScreen.swift:353` | RedesignProfileScreen.Copy.balanceCarried | Tithe Tabs.dc.html:1533 | none | final | pass | doc cites :1392, :741 |
| Sign out | `Tithe/Screens/Redesign/ProfileScreen.swift:357` | RedesignProfileScreen.Copy.signOut | Tithe Tabs.dc.html:777 | Tithe/Screens/SettingsView.swift:375 | final | pass | doc cites :777 |
| Export or delete your record | `Tithe/Screens/Redesign/ProfileScreen.swift:359` | RedesignProfileScreen.Copy.exportOrDelete | Tithe Tabs.dc.html:772 | none | final | pass | doc cites :770 |
| Ireland | `Tithe/Screens/Redesign/ProfileScreen.swift:382` | RedesignProfileScreen.Fixture.name | Tithe Tabs.dc.html:1281 | none | final | pass | doc cites :1558, :1559 |
| Reclaiming since March 2026 | `Tithe/Screens/Redesign/ProfileScreen.swift:388` | RedesignProfileScreen.Fixture.meta | Tithe Tabs.dc.html:1559 | none | final | pass | doc cites :1006, :1559 |
| A quiet place to write, and the hours to fill it. | `Tithe/Screens/Redesign/ProfileScreen.swift:390` | RedesignProfileScreen.Fixture.futureLine | Tithe Tabs.dc.html:1560 | none | final | pass | doc cites :1560 |
| Screen Time | `Tithe/Screens/Redesign/ProfileScreen.swift:394` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:1562 | Tithe/Screens/PermissionsVignettes.swift:298 | final | pass | doc cites :1561-1565 |
| On | `Tithe/Screens/Redesign/ProfileScreen.swift:394` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:1562 | none | final | pass | doc cites :1561-1565 |
| Google Calendar | `Tithe/Screens/Redesign/ProfileScreen.swift:395` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:363 | Tithe/Screens/SettingsView.swift:56 | final | pass | doc cites :1561-1565 |
| On | `Tithe/Screens/Redesign/ProfileScreen.swift:395` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:1562 | none | final | pass | doc cites :1561-1565 |
| Apple Health | `Tithe/Screens/Redesign/ProfileScreen.swift:396` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:1564 | Tithe/Screens/SessionSetupView.swift:146 | final | pass | doc cites :1561-1565 |
| Connect | `Tithe/Screens/Redesign/ProfileScreen.swift:396` | RedesignProfileScreen.Fixture.connections | Tithe Tabs.dc.html:1564 | Tithe/Models/HabitCategory.swift:7 | final | pass | doc cites :1561-1565 |
| Redirect destinations | `Tithe/Screens/Redesign/ProfileScreen.swift:401` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1573 | none | final | pass | doc cites :1572-1578 |
| Future, Fitness, Philanthropy | `Tithe/Screens/Redesign/ProfileScreen.swift:401` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1573 | none | final | pass | doc cites :1572-1578 |
| Defaults | `Tithe/Screens/Redesign/ProfileScreen.swift:402` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1574 | Tithe/TitheApp.swift:350 | final | pass | doc cites :1572-1578 |
| 60 min, 6 apps | `Tithe/Screens/Redesign/ProfileScreen.swift:402` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1574 | none | final | pass | doc cites :1572-1578 |
| Shield rules | `Tithe/Screens/Redesign/ProfileScreen.swift:403` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1575 | none | final | pass | doc cites :1572-1578 |
| 3 recurring events | `Tithe/Screens/Redesign/ProfileScreen.swift:403` | RedesignProfileScreen.Fixture.settingsRows | Tithe Tabs.dc.html:1575 | none | final | pass | doc cites :1572-1578 |
| Worthy habits | `Tithe/Screens/Redesign/ProfileScreen.swift:406` | RedesignProfileScreen.Fixture | Flow - Settings.dc.html:45 | none | final | pass |  |
| 5 chosen, in the terms | `Tithe/Screens/Redesign/ProfileScreen.swift:406` | RedesignProfileScreen.Fixture | Tithe Tabs.dc.html:1576 | none | final | pass |  |
| Notifications | `Tithe/Screens/Redesign/ProfileScreen.swift:407` | RedesignProfileScreen.Fixture | Tithe Tabs.dc.html:1577 | Tithe/AppGroup.swift:341 | final | pass |  |
| Shield only | `Tithe/Screens/Redesign/ProfileScreen.swift:407` | RedesignProfileScreen.Fixture | Tithe Tabs.dc.html:1577 | none | final | pass |  |
| Screen Time | `Tithe/Screens/Redesign/ProfileScreen.swift:413` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1562 | Tithe/Screens/PermissionsVignettes.swift:298 | final | pass | doc cites :1566-1571 |
| Read on this device. It never leaves it. | `Tithe/Screens/Redesign/ProfileScreen.swift:413` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1567 | none | final | pass | doc cites :1566-1571 |
| Calendar | `Tithe/Screens/Redesign/ProfileScreen.swift:414` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:788 | Tithe/AppGroup.swift:362 | final | pass | doc cites :1566-1571 |
| Event names and times. Read only. | `Tithe/Screens/Redesign/ProfileScreen.swift:414` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1568 | none | final | pass | doc cites :1566-1571 |
| Health | `Tithe/Screens/Redesign/ProfileScreen.swift:415` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1569 | Tithe/Models/Charity.swift:14 | final | pass | doc cites :1566-1571 |
| Steps, calories, minutes and workouts, read from Apple Health. | `Tithe/Screens/Redesign/ProfileScreen.swift:415` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1569 | none | final | pass | doc cites :1566-1571 |
| Transfers | `Tithe/Screens/Redesign/ProfileScreen.swift:416` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1570 | none | final | pass | doc cites :1566-1571 |
| Attested by you. Verified through Plaid. | `Tithe/Screens/Redesign/ProfileScreen.swift:416` | RedesignProfileScreen.Fixture.dataRows | Tithe Tabs.dc.html:1570 | none | final | pass | doc cites :1566-1571 |
| Schedule | `Tithe/Screens/Redesign/ScheduleScreen.swift:392` | RedesignScheduleScreen.Copy.title | Flow - Other Tabs.dc.html:54 | Tithe/TitheApp.swift:1052 | final | pass |  |
| August | `Tithe/Screens/Redesign/ScheduleScreen.swift:393` | RedesignScheduleScreen.Copy.month | Tithe Tabs.dc.html:361 | Tithe/Models/LedgerNarrative.swift:100 | final | pass |  |
| Google Calendar | `Tithe/Screens/Redesign/ScheduleScreen.swift:394` | RedesignScheduleScreen.Copy.source | Tithe Tabs.dc.html:363 | Tithe/Screens/SettingsView.swift:56 | final | pass | node literal; the live mapping substitutes 'Calendar' (P-13) |
| Day | `Tithe/Screens/Redesign/ScheduleScreen.swift:395` | RedesignScheduleScreen.Copy.views | Tithe Tabs.dc.html:1410 | none | final | pass |  |
| Week | `Tithe/Screens/Redesign/ScheduleScreen.swift:395` | RedesignScheduleScreen.Copy.views | Tithe Tabs.dc.html:1078 | Tithe/Models/CommunityModels.swift:27 | final | pass |  |
| Month | `Tithe/Screens/Redesign/ScheduleScreen.swift:395` | RedesignScheduleScreen.Copy.views | Tithe Tabs.dc.html:1410 | Tithe/Screens/Screen6_Redirect.swift:667 | final | pass |  |
| Week | `Tithe/Screens/Redesign/ScheduleScreen.swift:397` | RedesignScheduleScreen.Copy.selectedView | Tithe Tabs.dc.html:1078 | Tithe/Models/CommunityModels.swift:27 | final | pass | doc cites :1104 |
| Nothing scheduled. | `Tithe/Screens/Redesign/ScheduleScreen.swift:398` | RedesignScheduleScreen.Copy.nothingScheduled | Tithe Tabs.dc.html:418 | none | final | pass |  |
| Rules | `Tithe/Screens/Redesign/ScheduleScreen.swift:399` | RedesignScheduleScreen.Copy.rulesTag | Tithe Tabs.dc.html:424 | Tithe/Utilities/CopyBank.swift:1203 | final | pass |  |
| Morning routine, Deep work and Gym are shielded automatically, every week. | `Tithe/Screens/Redesign/ScheduleScreen.swift:401` | RedesignScheduleScreen.Copy.ruleLine | Tithe Tabs.dc.html:1428 | none | final | pass | doc cites :1428 |
| Calendar access\nis off. | `Tithe/Screens/Redesign/ScheduleScreen.swift:413` | RedesignScheduleScreen.Copy.permissionHeadline | Tithe Tabs.dc.html:340 | Tithe/Utilities/CopyBank.swift:1123 | final | pass |  |
| Tithe needs calendar access to shield your events. | `Tithe/Screens/Redesign/ScheduleScreen.swift:414` | RedesignScheduleScreen.Copy.permissionSub | Tithe Tabs.dc.html:342 | none | final | pass |  |
| Allow access | `Tithe/Screens/Redesign/ScheduleScreen.swift:415` | RedesignScheduleScreen.Copy.permissionCta | Tithe Tabs.dc.html:344 | none | final | pass |  |
| We can't read your calendar right now. | `Tithe/Screens/Redesign/ScheduleScreen.swift:417` | RedesignScheduleScreen.Copy.unreadableHeadline | Tithe Tabs.dc.html:349 | none | final | pass |  |
| Your events aren't shown. Nothing is changed. | `Tithe/Screens/Redesign/ScheduleScreen.swift:418` | RedesignScheduleScreen.Copy.unreadableSub | Tithe Tabs.dc.html:351 | none | final | pass |  |
| Try again | `Tithe/Screens/Redesign/ScheduleScreen.swift:419` | RedesignScheduleScreen.Copy.unreadableCta | Tithe Tabs.dc.html:218 | Tithe/Screens/SettingsView.swift:400 | final | pass |  |
| M | `Tithe/Screens/Redesign/ScheduleScreen.swift:437` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043 | none | final | pass | doc cites :1044-1047 |
| 10 | `Tithe/Screens/Redesign/ScheduleScreen.swift:437` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 10` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| T | `Tithe/Screens/Redesign/ScheduleScreen.swift:437` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043 | none | final | pass | doc cites :1044-1047 |
| 11 | `Tithe/Screens/Redesign/ScheduleScreen.swift:437` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 11` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| W | `Tithe/Screens/Redesign/ScheduleScreen.swift:438` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043 | none | final | pass | doc cites :1044-1047 |
| 12 | `Tithe/Screens/Redesign/ScheduleScreen.swift:438` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 12` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| T | `Tithe/Screens/Redesign/ScheduleScreen.swift:438` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043 | none | final | pass | doc cites :1044-1047 |
| 13 | `Tithe/Screens/Redesign/ScheduleScreen.swift:438` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 13` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| F | `Tithe/Screens/Redesign/ScheduleScreen.swift:439` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1044 | none | final | pass | doc cites :1044-1047 |
| 14 | `Tithe/Screens/Redesign/ScheduleScreen.swift:439` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 14` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| S | `Tithe/Screens/Redesign/ScheduleScreen.swift:439` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1044 | none | final | pass | doc cites :1044-1047 |
| 15 | `Tithe/Screens/Redesign/ScheduleScreen.swift:439` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 15` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| S | `Tithe/Screens/Redesign/ScheduleScreen.swift:440` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1044 | none | final | pass | doc cites :1044-1047 |
| 16 | `Tithe/Screens/Redesign/ScheduleScreen.swift:440` | RedesignScheduleScreen.Fixture.days | Tithe Tabs.dc.html:1043-1044 | none | final | pass | hand-corrected: the day strip's `num: 16` is an unquoted numeric prop; the mechanical hit was elsewhere; doc cites :1044-1047 |
| Morning routine | `Tithe/Screens/Redesign/ScheduleScreen.swift:468` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites :1049-1066 |
| Deep work | `Tithe/Screens/Redesign/ScheduleScreen.swift:469` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1289 | none | final | pass | doc cites :1049-1066 |
| Gym | `Tithe/Screens/Redesign/ScheduleScreen.swift:470` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1517 | none | final | pass | doc cites :1049-1066 |
| Prep for review | `Tithe/Screens/Redesign/ScheduleScreen.swift:471` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1051 | none | final | pass | doc cites :1049-1066 |
| Lunch with Maya | `Tithe/Screens/Redesign/ScheduleScreen.swift:472` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1052 | none | final | pass | doc cites :1049-1066 |
| Night routine | `Tithe/Screens/Redesign/ScheduleScreen.swift:473` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1053 | none | final | pass | doc cites :1049-1066 |
| Morning routine | `Tithe/Screens/Redesign/ScheduleScreen.swift:474` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites :1049-1066 |
| Deep work | `Tithe/Screens/Redesign/ScheduleScreen.swift:475` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1289 | none | final | pass | doc cites :1049-1066 |
| Prep for board meeting | `Tithe/Screens/Redesign/ScheduleScreen.swift:476` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1056 | none | final | pass | doc cites :1049-1066 |
| Tithe hour | `Tithe/Screens/Redesign/ScheduleScreen.swift:477` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1057 | none | final | pass | doc cites :1049-1066 |
| Run | `Tithe/Screens/Redesign/ScheduleScreen.swift:478` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1058 | none | final | pass | doc cites :1049-1066 |
| Client review | `Tithe/Screens/Redesign/ScheduleScreen.swift:479` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1059 | none | final | pass | doc cites :1049-1066 |
| Deep work | `Tithe/Screens/Redesign/ScheduleScreen.swift:480` | RedesignScheduleScreen.Fixture.events | Tithe Prototype.dc.html:1289 | none | final | pass | doc cites :1049-1066 |
| Meditation | `Tithe/Screens/Redesign/ScheduleScreen.swift:481` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1061 | none | final | pass | doc cites :1049-1066 |
| Tennis | `Tithe/Screens/Redesign/ScheduleScreen.swift:482` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1062 | none | final | pass | doc cites :1049-1066 |
| Long walk | `Tithe/Screens/Redesign/ScheduleScreen.swift:483` | RedesignScheduleScreen.Fixture.events | Tithe Tabs.dc.html:1063 | none | final | pass | doc cites :1049-1066 |
| (hour - 12)p | `Tithe/Screens/Redesign/ScheduleScreen.swift:496` | RedesignScheduleScreen.Fixture | none | none | derived | pass |  |
| (hour)a | `Tithe/Screens/Redesign/ScheduleScreen.swift:496` | RedesignScheduleScreen.Fixture | none | none | derived | pass |  |
| (fmt(event.start)) – (fmt(event.end)) | `Tithe/Screens/Redesign/ScheduleScreen.swift:515` | RedesignScheduleScreen.Fixture | none | none | derived | pass |  |
| Shielded | `Tithe/Screens/Redesign/ScheduleScreen.swift:516` | RedesignScheduleScreen.Fixture | Tithe Tabs.dc.html:861 | Tithe/ShieldCopy.swift:40 | final | pass |  |
| Shield this | `Tithe/Screens/Redesign/ScheduleScreen.swift:516` | RedesignScheduleScreen.Fixture | Tithe Tabs.dc.html:1234 | none | final | pass |  |
| Wednesday 12 | `Tithe/Screens/Redesign/ScheduleScreen.swift:521` | RedesignScheduleScreen.Fixture.agendaLabel | Tithe Tabs.dc.html:1421 | none | final | pass | doc cites :1421 |
| (day.filter(.isShielded).count) of (day.count) shielded | `Tithe/Screens/Redesign/ScheduleScreen.swift:527` | RedesignScheduleScreen.Fixture | none | none | derived | pass |  |
| PM | `Tithe/Screens/Redesign/ScheduleScreen.swift:535` | RedesignScheduleScreen.Fixture.fmt.meridiem | Tithe Tabs.dc.html:1070 | none | final | pass |  |
| AM | `Tithe/Screens/Redesign/ScheduleScreen.swift:535` | RedesignScheduleScreen.Fixture.fmt.meridiem | Tithe Tabs.dc.html:1070 | none | final | pass |  |
| %02d | `Tithe/Screens/Redesign/ScheduleScreen.swift:537` | RedesignScheduleScreen.Fixture.fmt.mm | none | Tithe/Components/CoreLoopControls.swift:357 | derived | pass | minute zero-padding format |
| (twelve)(mm) (meridiem) | `Tithe/Screens/Redesign/ScheduleScreen.swift:538` | RedesignScheduleScreen.Fixture.fmt | none | none | derived | pass |  |
| still yours | `Tithe/Screens/Redesign/SessionExitScreens.swift:97` | ExitPendingScreen.Copy.figureLabel | Tithe Prototype.dc.html:1364 | Tithe/Utilities/CopyBank.swift:398 | final | pass |  |
| What will you spend it on? | `Tithe/Screens/Redesign/SessionExitScreens.swift:98` | ExitPendingScreen.Copy.headline | Tithe Prototype.dc.html:1365 | Tithe/Utilities/CopyBank.swift:2162 | final | pass |  |
| Keep going | `Tithe/Screens/Redesign/SessionExitScreens.swift:99` | ExitPendingScreen.Copy.keepGoing | Tithe Prototype.dc.html:399 | Tithe/Utilities/CopyBank.swift:2166 | final | pass |  |
| Hold to step away | `Tithe/Screens/Redesign/SessionExitScreens.swift:100` | ExitPendingScreen.Copy.holdToStepAway | Tithe Prototype.dc.html:1366 | Tithe/Utilities/CopyBank.swift:2173 | final | pass |  |
| Your Tithe is due | `Tithe/Screens/Redesign/SessionExitScreens.swift:178` | ExitConfirmScreen.Copy.figureLabel | Tithe Prototype.dc.html:1374 | Tithe/Utilities/CopyBank.swift:1873 | final | pass |  |
| Move it and step away | `Tithe/Screens/Redesign/SessionExitScreens.swift:179` | ExitConfirmScreen.Copy.primaryCTA | Tithe Prototype.dc.html:1376 | Tithe/Utilities/CopyBank.swift:2216 | final | pass |  |
| Go back | `Tithe/Screens/Redesign/SessionExitScreens.swift:180` | ExitConfirmScreen.Copy.secondaryCTA | Tithe Prototype.dc.html:1379 | Tithe/Design/TitheDesignSystem.swift:1437 | final | pass |  |
| (duration) reclaimed. | `Tithe/Screens/Redesign/SessionExitScreens.swift:236` | SessionCompleteScreen.Copy.headline | none | none | derived | pass |  |
| Finished on its own. Nothing is due. | `Tithe/Screens/Redesign/SessionExitScreens.swift:237` | SessionCompleteScreen.Copy.sub | Tithe Prototype.dc.html:1388 | Tithe/Utilities/CopyBank.swift:2270 | final | pass |  |
| Done | `Tithe/Screens/Redesign/SessionExitScreens.swift:238` | SessionCompleteScreen.Copy.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| How do you want to settle it? | `Tithe/Screens/Redesign/SessionExitScreens.swift:314` | FitnessExitScreen.Copy.headline | Tithe Prototype.dc.html:1402 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/SessionExitScreens.swift:315` | FitnessExitScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Carry it forward | `Tithe/Screens/Redesign/SessionExitScreens.swift:322` | FitnessExitScreen.Copy.cards | Tithe Prototype.dc.html:1397 | Tithe/Views/FitnessExitDecisionView.swift:565 | final | pass |  |
| Two days to deliver the\nmovement. | `Tithe/Screens/Redesign/SessionExitScreens.swift:332` | FitnessExitScreen.Copy.cards | Tithe Prototype.dc.html:1397 | none | final | pass |  |
| Keep reclaiming | `Tithe/Screens/Redesign/SessionExitScreens.swift:336` | FitnessExitScreen.Copy.cards | Tithe Prototype.dc.html:1398 | Tithe/Utilities/CopyBank.swift:2138 | final | pass |  |
| Still to reclaim. Nothing is carried. | `Tithe/Screens/Redesign/SessionExitScreens.swift:338` | FitnessExitScreen.Copy.cards | Tithe Prototype.dc.html:1398 | none | final | pass |  |
| Start reclaiming | `Tithe/Screens/Redesign/SessionSetupScreen.swift:69` | SessionSetupScreen.Variant.ctaLabel | SetTermsADark.dc.html:536 | Tithe/Utilities/CopyBank.swift:1988 | final | pass | doc cites SetTermsADark.dc.html:533, Tithe Commit Flow.dc.html:137 |
| Close | `Tithe/Screens/Redesign/SessionSetupScreen.swift:107` | SessionSetupScreen | SetTermsADark.dc.html:89 | Tithe/Design/TitheDesignSystem.swift:1362 | derived (VoiceOver) | pass |  |
| (Copy.pathName), change path | `Tithe/Screens/Redesign/SessionSetupScreen.swift:129` | SessionSetupScreen | none | none | derived (VoiceOver) | pass |  |
| Future | `Tithe/Screens/Redesign/SessionSetupScreen.swift:322` | SessionSetupScreen.Copy.pathName | SetTermsADark.dc.html:329 | Tithe/OnboardingState.swift:53 | final | pass | doc cites :321 |
| Chase savings 4021 | `Tithe/Screens/Redesign/SessionSetupScreen.swift:323` | SessionSetupScreen.Copy.pathDestination | SetTermsADark.dc.html:329 | none | final | pass |  |
| What’s your attention worth? | `Tithe/Screens/Redesign/SessionSetupScreen.swift:326` | SessionSetupScreen.Copy.amountNote | SetTermsADark.dc.html:335 | Tithe/Utilities/CopyBank.swift:1953 | final | pass | doc cites :426 |
| $10 | `Tithe/Screens/Redesign/SessionSetupScreen.swift:328` | SessionSetupScreen.Copy.rangeLow | Tithe Prototype.dc.html:1187 | none | final | pass | range label on the router-only node; FD-34 records that '$10' to '$500' contradicts the $200 cap (OnboardingStore TitheAmountPolicy); doc cites :427-428 |
| $500 | `Tithe/Screens/Redesign/SessionSetupScreen.swift:329` | SessionSetupScreen.Copy.rangeHigh | none | none | divergent (node range label; contradicts the shipped $200 cap, FD-34) | pass | FD-34: the router-only SessionSetupScreen's range labels ('$10' to '$500') contradict CL-9's $200 cap; the lane keeps the shipped builder for this node |
| Time to reclaim | `Tithe/Screens/Redesign/SessionSetupScreen.swift:330` | SessionSetupScreen.Copy.timeSection | SetTermsADark.dc.html:134 | Tithe/Utilities/CopyBank.swift:1960 | final | pass |  |
| Date | `Tithe/Screens/Redesign/SessionSetupScreen.swift:331` | SessionSetupScreen.Copy.dateLabel | SetTermsADark.dc.html:138 | Tithe/AppGroup.swift:324 | final | pass |  |
| Today | `Tithe/Screens/Redesign/SessionSetupScreen.swift:333` | SessionSetupScreen.Copy.dateValue | SetTermsADark.dc.html:450 | Tithe/Screens/SessionSetupView.swift:520 | final | pass | doc cites :449 |
| Starts | `Tithe/Screens/Redesign/SessionSetupScreen.swift:334` | SessionSetupScreen.Copy.startsLabel | SetTermsADark.dc.html:145 | Tithe/Utilities/CopyBank.swift:1962 | final | pass |  |
| Ends | `Tithe/Screens/Redesign/SessionSetupScreen.swift:335` | SessionSetupScreen.Copy.endsLabel | SetTermsADark.dc.html:152 | Tithe/Utilities/CopyBank.swift:1963 | final | pass |  |
| Length | `Tithe/Screens/Redesign/SessionSetupScreen.swift:336` | SessionSetupScreen.Copy.lengthLabel | SetTermsADark.dc.html:159 | Tithe/Utilities/CopyBank.swift:1964 | final | pass |  |
| 9:00 AM | `Tithe/Screens/Redesign/SessionSetupScreen.swift:339` | SessionSetupScreen.Copy.startsValue | SetTermsADark.dc.html:429 | none | final | pass | doc cites :432, :434 |
| 11:30 AM | `Tithe/Screens/Redesign/SessionSetupScreen.swift:340` | SessionSetupScreen.Copy.endsValue | SetTermsADark.dc.html:429 | none | final | pass |  |
| 2h 30m | `Tithe/Screens/Redesign/SessionSetupScreen.swift:341` | SessionSetupScreen.Copy.lengthValue | SetTermsADark.dc.html:429 | none | derived | pass | hand-corrected: the node computes the duration from `mins: 150`; the literal '2h 30m' is the fixture's rendering |
| End early and $25 redirects to your Future. | `Tithe/Screens/Redesign/SessionSetupScreen.swift:343` | SessionSetupScreen.Copy.consequence | SetTermsADark.dc.html:566 | none | derived | pass | template `End early and ${bigValue} redirects to your ${path}.` instantiated with the fixture; FD-34 keeps the shipped builder for this node; doc cites :564 |
| From your calendar | `Tithe/Screens/Redesign/SessionSetupScreen.swift:344` | SessionSetupScreen.Copy.suggestionEyebrow | SetTermsADark.dc.html:170 | Tithe/Utilities/CopyBank.swift:1971 | final | pass |  |
| Deep Work is on your calendar, 9:00 AM to 11:30 AM. | `Tithe/Screens/Redesign/SessionSetupScreen.swift:345` | SessionSetupScreen.Copy.suggestionText | SetTermsADark.dc.html:624 | none | final | pass |  |
| Use this time | `Tithe/Screens/Redesign/SessionSetupScreen.swift:346` | SessionSetupScreen.Copy.suggestionCTA | SetTermsADark.dc.html:172 | Tithe/Utilities/CopyBank.swift:1972 | final | pass |  |
| Linked accounts. | `Tithe/Screens/Redesign/SettingsScreens.swift:163` | SettingsRecordScreen.headline | Tithe Prototype.dc.html:1502 | none | final | pass |  |
| Presets. | `Tithe/Screens/Redesign/SettingsScreens.swift:164` | SettingsRecordScreen.headline | Tithe Prototype.dc.html:1513 | none | final | pass |  |
| History. | `Tithe/Screens/Redesign/SettingsScreens.swift:165` | SettingsRecordScreen.headline | Tithe Prototype.dc.html:1524 | none | final | pass |  |
| Your data. | `Tithe/Screens/Redesign/SettingsScreens.swift:166` | SettingsRecordScreen.headline | Tithe Prototype.dc.html:1536 | none | final | pass |  |
| What Tithe holds, and where it sits. | `Tithe/Screens/Redesign/SettingsScreens.swift:172` | SettingsRecordScreen.sub | Tithe Prototype.dc.html:1537 | none | final | pass |  |
| Unlinking removes the account Tithe watches. Open Tithes stay open. | `Tithe/Screens/Redesign/SettingsScreens.swift:180` | SettingsRecordScreen.footnote | Tithe Prototype.dc.html:1507 | none | final | pass |  |
| Relink | `Tithe/Screens/Redesign/SettingsScreens.swift:187` | SettingsRecordScreen.cta | Tithe Prototype.dc.html:1508 | Tithe/Screens/SettingsView.swift:905 | final | pass |  |
| New preset | `Tithe/Screens/Redesign/SettingsScreens.swift:188` | SettingsRecordScreen.cta | Tithe Prototype.dc.html:1519 | none | final | pass |  |
| Done | `Tithe/Screens/Redesign/SettingsScreens.swift:189` | SettingsRecordScreen.cta | Tithe Prototype.dc.html:1389 | Tithe/Screens/PermissionsSequenceView.swift:547 | final | pass |  |
| Export everything | `Tithe/Screens/Redesign/SettingsScreens.swift:190` | SettingsRecordScreen.cta | Tithe Prototype.dc.html:1544 | none | final | pass |  |
| Unlink both | `Tithe/Screens/Redesign/SettingsScreens.swift:198` | SettingsRecordScreen.secondary | Tithe Prototype.dc.html:1508 | none | final | pass |  |
| Delete account | `Tithe/Screens/Redesign/SettingsScreens.swift:199` | SettingsRecordScreen.secondary | Flow - Settings.dc.html:104 | none | final | pass |  |
| Chase Checking | `Tithe/Screens/Redesign/SettingsScreens.swift:208` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1479 | none | final | pass |  |
| Source | `Tithe/Screens/Redesign/SettingsScreens.swift:208` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1504 | Tithe/AppGroup.swift:194 | final | pass |  |
| Ending 4289 | `Tithe/Screens/Redesign/SettingsScreens.swift:208` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1504 | none | final | pass |  |
| Chase Savings | `Tithe/Screens/Redesign/SettingsScreens.swift:209` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1479 | none | final | pass |  |
| Destination | `Tithe/Screens/Redesign/SettingsScreens.swift:209` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1505 | Tithe/Models/LedgerNarrative.swift:447 | final | pass |  |
| Ending 7714 | `Tithe/Screens/Redesign/SettingsScreens.swift:209` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1505 | none | final | pass |  |
| Morning routine | `Tithe/Screens/Redesign/SettingsScreens.swift:214` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1288 | none | final | pass |  |
| 1h 30m | `Tithe/Screens/Redesign/SettingsScreens.swift:214` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1515 | none | final | pass |  |
| 6 apps shielded | `Tithe/Screens/Redesign/SettingsScreens.swift:214` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1515 | none | final | pass |  |
| Deep work | `Tithe/Screens/Redesign/SettingsScreens.swift:215` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1289 | none | final | pass |  |
| 14 apps shielded | `Tithe/Screens/Redesign/SettingsScreens.swift:215` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1516 | none | final | pass |  |
| 8 apps shielded | `Tithe/Screens/Redesign/SettingsScreens.swift:216` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1517 | none | final | pass |  |
| Deep work | `Tithe/Screens/Redesign/SettingsScreens.swift:222` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1289 | none | final | pass |  |
| 3h reclaimed | `Tithe/Screens/Redesign/SettingsScreens.swift:222` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1526 | none | final | pass |  |
| Aug 25 | `Tithe/Screens/Redesign/SettingsScreens.swift:222` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1526 | none | final | pass |  |
| Morning routine | `Tithe/Screens/Redesign/SettingsScreens.swift:223` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1288 | none | final | pass |  |
| 1h 30m reclaimed | `Tithe/Screens/Redesign/SettingsScreens.swift:223` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1527 | none | final | pass |  |
| Aug 25 | `Tithe/Screens/Redesign/SettingsScreens.swift:223` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1526 | none | final | pass |  |
| Deep work | `Tithe/Screens/Redesign/SettingsScreens.swift:224` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1289 | none | final | pass |  |
| 38m reclaimed | `Tithe/Screens/Redesign/SettingsScreens.swift:224` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1528 | none | final | pass |  |
| Aug 24, stepped away | `Tithe/Screens/Redesign/SettingsScreens.swift:224` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1528 | none | final | pass |  |
| Evening wind down | `Tithe/Screens/Redesign/SettingsScreens.swift:225` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1290 | none | final | pass |  |
| 1h 30m reclaimed | `Tithe/Screens/Redesign/SettingsScreens.swift:225` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1527 | none | final | pass |  |
| Aug 23 | `Tithe/Screens/Redesign/SettingsScreens.swift:225` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1529 | none | final | pass |  |
| App usage and shield activity | `Tithe/Screens/Redesign/SettingsScreens.swift:229` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1539 | none | final | pass |  |
| On device | `Tithe/Screens/Redesign/SettingsScreens.swift:229` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1539 | none | final | pass |  |
| Never leaves your iPhone | `Tithe/Screens/Redesign/SettingsScreens.swift:230` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1539 | none | final | pass |  |
| Reclaimed time and history | `Tithe/Screens/Redesign/SettingsScreens.swift:231` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1540 | none | final | pass |  |
| Synced | `Tithe/Screens/Redesign/SettingsScreens.swift:231` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1540 | none | final | pass |  |
| So your record survives a new phone | `Tithe/Screens/Redesign/SettingsScreens.swift:232` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1540 | none | final | pass |  |
| Bank connection | `Tithe/Screens/Redesign/SettingsScreens.swift:233` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1541 | Tithe/Utilities/CopyBank.swift:1692 | final | pass |  |
| Read only | `Tithe/Screens/Redesign/SettingsScreens.swift:233` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1541 | none | final | pass |  |
| Balances and transfers in, nothing out | `Tithe/Screens/Redesign/SettingsScreens.swift:234` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1541 | none | final | pass |  |
| Health activity | `Tithe/Screens/Redesign/SettingsScreens.swift:241` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1542 | none | final | pass |  |
| On device | `Tithe/Screens/Redesign/SettingsScreens.swift:241` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1539 | none | final | pass |  |
| Steps and workouts, read when a\nTithe is carried | `Tithe/Screens/Redesign/SettingsScreens.swift:242` | SettingsRecordScreen.rows | Tithe Prototype.dc.html:1542 | none | final | pass |  |
| Delete your account. | `Tithe/Screens/Redesign/SettingsScreens.swift:375` | SettingsDeleteScreen.Copy.headline | Tithe Prototype.dc.html:1549 | none | final | pass |  |
| Your record, your schedule and your linked accounts are removed.  | `Tithe/Screens/Redesign/SettingsScreens.swift:376` | SettingsDeleteScreen.Copy.sub | Tithe Prototype.dc.html:1550 | none | final | pass |  |
| Open Tithes are not cancelled by deleting. | `Tithe/Screens/Redesign/SettingsScreens.swift:377` | SettingsDeleteScreen.Copy | Tithe Prototype.dc.html:1550 | none | final | pass |  |
| This cannot be undone. | `Tithe/Screens/Redesign/SettingsScreens.swift:378` | SettingsDeleteScreen.Copy.footnote | Tithe Prototype.dc.html:1551 | Tithe/Screens/SettingsView.swift:446 | final | pass |  |
| Delete everything | `Tithe/Screens/Redesign/SettingsScreens.swift:379` | SettingsDeleteScreen.Copy.primaryCTA | Tithe Prototype.dc.html:1552 | none | final | pass |  |
| Keep my account | `Tithe/Screens/Redesign/SettingsScreens.swift:380` | SettingsDeleteScreen.Copy.secondaryCTA | Tithe Prototype.dc.html:1553 | none | final | pass |  |
| Back | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:133` | ShieldConfirmScreen | Tithe Prototype.dc.html:96 | Tithe/OnboardingContainerView.swift:126 | derived (VoiceOver) | pass |  |
| Two hours. Reclaim them. | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:172` | ShieldConfirmScreen.Copy.headline | Tithe Shield.dc.html:116 | none | final | pass |  |
| Take my Tithe | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:173` | ShieldConfirmScreen.Copy.confirmLabel | Tithe Shield.dc.html:121 | none | final | pass |  |
| Stay in session | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:174` | ShieldConfirmScreen.Copy.quietCTA | Tithe Shield.dc.html:125 | none | final | pass |  |
| Ended early. | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:290` | ShieldEndedScreen.Copy.headline | Tithe Shield.dc.html:214 | none | final | pass |  |
| Shields are down. The transfer shows on Home once it is pending. | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:291` | ShieldEndedScreen.Copy.note | Tithe Shield.dc.html:219 | none | final | pass |  |
| Back to shield | `Tithe/Screens/Redesign/ShieldPhaseScreens.swift:292` | ShieldEndedScreen.Copy.quietCTA | Tithe Shield.dc.html:98 | none | final | pass |  |
| Show password | `Tithe/Screens/Redesign/SignInScreen.swift:350` | SignInScreen | Tithe Sign In.dc.html:65 | none | derived (VoiceOver) | pass |  |
| Create an account | `Tithe/Screens/Redesign/SignInScreen.swift:436` | SignInScreen.Copy.createAccount | Tithe Sign In.dc.html:108 | Tithe/Utilities/CopyBank.swift:103 | final | pass |  |
| Sign in | `Tithe/Screens/Redesign/SignInScreen.swift:437` | SignInScreen.Copy.signIn | Tithe Sign In.dc.html:109 | Tithe/Screens/Screen3_SignIn.swift:318 | final | pass |  |
| Create with Apple | `Tithe/Screens/Redesign/SignInScreen.swift:438` | SignInScreen.Copy.createWithApple | Tithe Sign In.dc.html:113 | Tithe/Utilities/CopyBank.swift:109 | final | pass |  |
| Continue with Apple | `Tithe/Screens/Redesign/SignInScreen.swift:439` | SignInScreen.Copy.continueWithApple | Tithe Sign In.dc.html:113 | Tithe/Utilities/CopyBank.swift:114 | final | pass |  |
| Or use your email | `Tithe/Screens/Redesign/SignInScreen.swift:440` | SignInScreen.Copy.orEmail | Tithe Sign In.dc.html:61 | none | final | pass |  |
| Email | `Tithe/Screens/Redesign/SignInScreen.swift:441` | SignInScreen.Copy.emailPlaceholder | Tithe Sign In.dc.html:62 | Tithe/Services/AuthService.swift:191 | final | pass |  |
| Password | `Tithe/Screens/Redesign/SignInScreen.swift:442` | SignInScreen.Copy.passwordPlaceholder | Tithe Sign In.dc.html:64 | none | final | pass |  |
| Create account | `Tithe/Screens/Redesign/SignInScreen.swift:443` | SignInScreen.Copy.createAccountCTA | Tithe Sign In.dc.html:114 | none | final | pass |  |
| Sign in | `Tithe/Screens/Redesign/SignInScreen.swift:444` | SignInScreen.Copy.signInCTA | Tithe Sign In.dc.html:109 | Tithe/Screens/Screen3_SignIn.swift:318 | final | pass |  |
| Back | `Tithe/Screens/Redesign/SignInScreen.swift:445` | SignInScreen.Copy.back | Tithe Permissions.dc.html:37 | Tithe/OnboardingContainerView.swift:126 | final | pass |  |
| The world profits from your attention. It is time you did too. | `Tithe/Screens/Redesign/SignInScreen.swift:446` | SignInScreen.Copy.aboutHeadline | Tithe Sign In.dc.html:110 | Tithe/Utilities/CopyBank.swift:124 | final | pass |  |
| Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay. | `Tithe/Screens/Redesign/SignInScreen.swift:447` | SignInScreen.Copy.aboutBody | Tithe Sign In.dc.html:111 | Tithe/Utilities/CopyBank.swift:129 | final | pass |  |
| Your schedule. | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:91` | StartingScheduleScreen.Copy.headline | Tithe Prototype.dc.html:1285 | none | final | pass |  |
| A draft, based on what you told us. Change anything now or later. | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:92` | StartingScheduleScreen.Copy.sub | Tithe Prototype.dc.html:1286 | none | final | pass |  |
| Looks right | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:93` | StartingScheduleScreen.Copy.cta | Tithe Prototype.dc.html:1292 | none | final | pass |  |
| Start from nothing | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:94` | StartingScheduleScreen.Copy.secondary | Tithe Prototype.dc.html:1292 | none | final | pass |  |
| Morning routine | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:121` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| Mon–Fri | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:121` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| 7:00–8:30 AM | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:121` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| Deep work | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:122` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1289 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| Mon–Fri | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:122` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1288 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| 9:00–11:30 AM | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:122` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1289 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| Evening wind down | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:123` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1290 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| Daily | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:123` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1290 | Tithe/Screens/SettingsView.swift:503 | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| 9:30–11:00 PM | `Tithe/Screens/Redesign/StartingScheduleScreen.swift:123` | RedesignScheduleRow.draft | Tithe Prototype.dc.html:1290 | none | final | pass | doc cites Tithe Prototype.dc.html:1270-1274 |
| With Tithe, you get to set the price. | `Tithe/Screens/Redesign/TaglineScreen.swift:36` | TaglineScreen.Copy.headline | Tithe Prototype.dc.html:1021 | Tithe/Screens/Screen4_Tagline.swift:43 | final | pass |  |
| Continue | `Tithe/Screens/Redesign/TaglineScreen.swift:37` | TaglineScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| Your Tithe. | `Tithe/Screens/Redesign/TheDealScreen.swift:58` | TheDealScreen.Copy.headline | Tithe Prototype.dc.html:1089 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/TheDealScreen.swift:59` | TheDealScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
| You set the value | `Tithe/Screens/Redesign/TheDealScreen.swift:74` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1071 | none | final | pass |  |
| $25 | `Tithe/Screens/Redesign/TheDealScreen.swift:74` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1071 | none | final | pass |  |
| You move it | `Tithe/Screens/Redesign/TheDealScreen.swift:75` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1072 | none | final | pass |  |
| Only if you end early | `Tithe/Screens/Redesign/TheDealScreen.swift:75` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1072 | none | final | pass |  |
| Tithe verifies | `Tithe/Screens/Redesign/TheDealScreen.swift:76` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1073 | none | final | pass |  |
| And never touches your money | `Tithe/Screens/Redesign/TheDealScreen.swift:76` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1073 | none | final | pass |  |
| You set the value | `Tithe/Screens/Redesign/TheDealScreen.swift:80` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1071 | none | final | pass |  |
| $25 | `Tithe/Screens/Redesign/TheDealScreen.swift:80` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1071 | none | final | pass |  |
| You give it yourself | `Tithe/Screens/Redesign/TheDealScreen.swift:81` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1082 | none | final | pass |  |
| Only if you end early | `Tithe/Screens/Redesign/TheDealScreen.swift:81` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1072 | none | final | pass |  |
| Tithe verifies | `Tithe/Screens/Redesign/TheDealScreen.swift:82` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1073 | none | final | pass |  |
| And never touches your money | `Tithe/Screens/Redesign/TheDealScreen.swift:82` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1073 | none | final | pass |  |
| You name the movement | `Tithe/Screens/Redesign/TheDealScreen.swift:86` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1076 | none | final | pass |  |
| Before you start reclaiming | `Tithe/Screens/Redesign/TheDealScreen.swift:86` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1076 | none | final | pass |  |
| It is carried | `Tithe/Screens/Redesign/TheDealScreen.swift:87` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1077 | none | final | pass |  |
| If you step away early | `Tithe/Screens/Redesign/TheDealScreen.swift:87` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1077 | none | final | pass |  |
| You deliver it | `Tithe/Screens/Redesign/TheDealScreen.swift:88` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1078 | none | final | pass |  |
| On your own word | `Tithe/Screens/Redesign/TheDealScreen.swift:88` | TheDealScreen.Copy.dealCells | Tithe Prototype.dc.html:1078 | none | final | pass |  |
| Your attention has a price. | `Tithe/Screens/Redesign/ThesisScreen.swift:41` | ThesisScreen.Copy.headline | Tithe Prototype.dc.html:1006 | none | final | pass |  |
| Continue | `Tithe/Screens/Redesign/ThesisScreen.swift:42` | ThesisScreen.Copy.cta | Tithe Prototype.dc.html:39 | Tithe/Screens/Screen11_FitnessConfig.swift:267 | final | pass |  |
