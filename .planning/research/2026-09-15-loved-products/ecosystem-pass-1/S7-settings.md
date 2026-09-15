# S7 · Settings and Profile — loved-products scorecard (pass 1, 2026-09-15)

Branch `redesign-2026-09` @ `8c50865`. Read-only. Every claim below is **verified** (cited
`file:line`) unless marked *inferred* or *not verified*.

## Surface as read

The redesign draws six nodes. `RedesignProfileScreen` (`Tithe/Screens/Redesign/ProfileScreen.swift:35`)
is the Settings tab root: avatar, "Ireland", "Reclaiming since March 2026" (`:388`), a "Your Future"
card carrying the member's own line (`:390`), **Connected** (Screen Time On, Google Calendar On,
Apple Health Connect, `:393-397`), **Open** (Fitness balance, "1,500 steps carried", Settle, `:348-353`),
**Settings** (five chevron rows: Redirect destinations · Defaults · Shield rules · Worthy habits ·
Notifications "Shield only", `:400-408`), **Your data** (four location+limit rows, `:412-417`) plus
"Export or delete your record" (`:359`), and a "Sign out" outline pill (`:357`).
`SettingsRecordScreen` (`SettingsScreens.swift:35`) is one view over four nodes — `setLinked`
(Relink / Unlink both, with the only footnote, `:180`), `setPresets`, `setHistory` (whose third row
reads "Aug 24, stepped away", `:224`), `setData` ("What Tithe holds, and where it sits.", `:172`).
`SettingsDeleteScreen` (`:311`) is the one statement screen: rouge `TitheHoldButton`, "This cannot be
undone." (`:378`), "Keep my account" (`:380`).
**All six are fixture-only.** Their sole call sites are `Tithe/Debug/DebugScreenRouter.swift:769-779`;
every action is a closure default (`ProfileScreen.swift:44-46`, `SettingsScreens.swift:44-46`, `:312-314`).
Until plan 9, what a member sees is `Tithe/Screens/SettingsView.swift:75-104` — thirteen sections,
~40 controls, including four notification toggles that default **true** (`:67-70`;
`NotificationService.swift:94-99`).

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **Behind** | `ProfileScreen.swift:405` vs `SettingsView.swift:157-176`, `:187-228` | The redesign states a when ("Shield rules · 3 recurring events") but owns no screen to set one; the shipped route's My Schedules / Starting schedule / calendar sync is the richer cue machinery and has no redesign counterpart. |
| Q2 Nothing contingent | **Ahead** | `ProfileScreen.swift:400-417`, `SettingsScreens.swift:204-245`; contrast `SettingsView.swift:472-482` | No status that can be lost anywhere in the six nodes — no streak, no badge, no tier, and no trial countdown; the shipped "Trial (N days left)" / "Expired" row is the one expiring status and the redesign drops it (see F4 for the cost of dropping it *entirely*). |
| Q3 The lapse is not a wound | **Ahead** | `SettingsScreens.swift:224`, and its rule at `:218-220` | "Deep work · 38m reclaimed · Aug 24, stepped away" — the early end is a note beside what was reclaimed, never a zero and never a verdict. |
| Q4 Value before the ask | **At** | `ProfileScreen.swift:412-417`; `SettingsScreens.swift:180`, `:228-243` | Settings sits after the account, so the question narrows to "does it give before it asks": the data rows and the unlink footnote ("Open Tithes stay open") both state the reassurance before the destructive control, not after. |
| Q5 Friction tells the truth | **Behind** | `SettingsView.swift:1083` (key read nowhere: `NotificationService.swift:16`, `:96` only); `ProfileScreen.swift:407` | The delete hold is honest friction (`SettingsScreens.swift:352-358`), but the shipped "Absence Notifications" toggle gates nothing at all and the redesign's "Notifications · Shield only" is false against the shipped default set. |
| Q6 Timing handed to the member | **Behind** | `NotificationService.swift:94-99`, `:333-334`, `:465-466`, `:505-524`; `CopyBank.swift:1036` | Four categories default on; the weekly summary fires Sunday 19:00 and neither Settings names the day; the body is a pointer ("Your session history has the details"), not the content. Covered by **PC-2 (FD-58)** and **PC-7 (P-19)**. |
| Q7 Quiet, immediate acknowledgement | **Behind** | no `TitheHaptics` in `ProfileScreen.swift` or `SettingsScreens.swift`; only `TitheHoldButton.swift:209`, `:241` | The one acknowledged act on the whole surface is deleting your account; toggling, relinking, signing out and every row tap are silent in code. |
| Q8 An artefact | **At** | `ProfileScreen.swift:388`, `:390`; `SettingsScreens.swift:221-226` | Profile already carries a tenure line and the member's own written Future sentence, and History is a real record — but nothing here is yet the thing you would mind losing. Covered by **PC-11 (FD-65)**; see F7 for a copy conflict inside PC-11. |
| Q9 A published refusal | **Behind** | `ProfileScreen.swift:412-417`; `SettingsScreens.swift:228-243`; design-law.md:40 | The Oura-style "Your data" section exists and is the strongest refusal surface in the app (each row a location *and* a limit) — but it says what Tithe *holds*, never what Tithe *never does*. Covered by **PC-8 (P-20)**. |
| Q10 The end is the memory | **At** | `SettingsScreens.swift:311-381`; `SettingsView.swift:437-439` | `setDelete` itself is the calmest screen in the section — bottom-anchored statement, 900ms hold, "Keep my account" — but nothing is drawn for *after* deletion, and on the shipped route a failed deletion is swallowed into a log line. |

## Findings

- **F1 · high · `ProfileScreen.swift:407` vs `NotificationService.swift:94-99` · Q6, Q9, Q5** — the
  Profile row states "Notifications · Shield only"; the code registers all four categories `true`, so
  a member also gets schedule reminders (`:333-334`), a 10-minute "session starts" calendar alert
  (`:465-466`), a Sunday 19:00 summary (`:505-524`) and four trial-upsell pushes (`:217-218`).
  The member is told a refusal the app does not keep. Effect if fixed: the row becomes true and the
  onboarding promise ("That is all Tithe will ever send you", `PermissionsScreen.swift:777`) stops
  being contradicted by Settings. Cost: low. **Covered by PC-2 (FD-58)**, with one correction for the
  founder: PC-2's third clause ("the audit check-in is removed from the default set") is *already
  true in code* — `AuditService.swift:476-478` only cancels the push and `NotificationService.swift:531`
  has no preference gate because nothing schedules it. PC-2 should be executed as two clauses, not three.
- **F2 · high · `SettingsView.swift:1083` · Q5, Q9 — NEW** — the "Absence Notifications" toggle writes
  `tithe.notif.streaksEnabled`, and that key is read **nowhere** in the app: the only other occurrences
  are its declaration (`NotificationService.swift:16`) and its default registration (`:96`). The
  re-engagement ping it claims to gate was deleted in the 2026-07 audit (`:138-140`, `:158-161`).
  The member experiences a control that promises a refusal and changes nothing — the exact shape Q5
  is written against. Effect if fixed: one fewer false control before C7. Cost: trivial to delete,
  but it removes a shipped member-facing string.
- **F3 · high · `ProfileScreen.swift:400-408` + `SettingsScreens.swift:39` · Q5, Q6 — NEW** — the five
  Settings rows and the five sub-screens do not map. No row leads to `setLinked`, `setPresets` or
  `setHistory`; no node exists for Redirect destinations, Defaults, Shield rules, Worthy habits or
  Notifications. This is not an implementation omission: the prototype's row is a bare `<button>` with
  no route (`Tithe Tabs.dc.html:751-760`), and the connection rows carry no chevron at all
  (`ProfileScreen.swift:202-226`), so linked bank accounts have no entry point from the root. At C7 a
  member taps a Settings row and nothing is defined to happen. Effect if fixed: Settings becomes
  navigable. Cost: medium (plan 9 IA, and at least two rows imply screens nobody has drawn).
- **F4 · high · the C7 loss list · Q2, Q9 — NEW** — three shipped controls have no counterpart in the
  six nodes and are not optional: **Subscription status + "Manage Subscription"**
  (`SettingsView.swift:455-470`, the member's only in-app route to cancel), **Privacy Policy** and
  **Terms of Service** (`:1255-1266` — followed by App Review, and the app's link into
  `takeyourtithe.com/privacy` and `/terms` per CLAUDE.md's apex-only constraint), and **Version**
  (`:1273-1277`, the first thing support asks for). Effect if fixed: C7 does not ship a Settings that
  App Review rejects. Cost: medium — the prototype draws no such rows, so this is a design draw plus copy.
- **F5 · medium · `SettingsView.swift:437-439` · Q10, Q5 — NEW** — account deletion catches its error,
  logs it, and shows the member nothing: the dialog closes and the spinner stops exactly as on success.
  Sign-out two branches above does surface its failure (`:429-433`, `:64`), so the omission is
  inconsistent as well as silent. The last thing a leaving member sees is a false completion. The
  redesign inherits the gap differently — `setDelete`'s `deleteAction` is a fixture closure
  (`SettingsScreens.swift:312`, `:357`) and no failure state and no post-deletion terminal exist among
  the six nodes, so Q10's calmest-last-screen is undrawn on both routes. Cost: low for the alert;
  a draw for the terminal.
- **F6 · medium · `NotificationService.swift:505-524`, `CopyBank.swift:1036` · Q6** — the weekly
  summary is titled "Your Week in Focus" and its body points elsewhere ("Your session history has the
  details"); the day (Sunday) and hour (19:00) are stated in no member-facing string, and the shipped
  "Summaries" toggle (`SettingsView.swift:1088`) names no cadence. **Covered by PC-7 (P-19)** — with
  the note that PC-7's "Settings names the day" currently has **no row to live in**: the redesign's
  Notifications row leads nowhere (F3), so P-19 needs a destination before it can be drawn.
- **F7 · medium · `ProfileScreen.swift:388` vs `SettingsView.swift:110-115` · Q8** — tenure exists in
  both routes and in neither form PC-11 asks for. The prototype's final string is "Reclaiming since
  March 2026" (the Tabs component's own fallback, which is what renders and what
  `reference/profile.png` shows, `:383-388`); PC-11 proposes "with Tithe since March". Adopting PC-11's
  wording rewrites a founder-final member-facing string — a **P-item, not the design draw FD-65
  currently describes**. Separately, the redesign line is a hardcoded constant while the shipped route
  computes it from the auth account's creation date (`SettingsView.swift:111-114`), so the real gap on
  this row is wiring, not copy. **Covered by PC-11**, with the conflict to resolve.
- **F8 · medium · `SettingsScreens.swift:228-243` + `design-law.md:40` · Q9 — NEW, not verified** — the
  "Your data" section is the app's transparency surface and `10-settings.md`'s own acceptance line
  requires "`setData` claims match the shipped storage behaviour". Two claims I could not settle:
  "Reclaimed time and history · Synced" and "Health activity · On device · Steps and workouts, read
  when a Tithe is carried". The precedent for worrying is in the repo: the onboarding Health footnote
  ("Tithe reads step count and active minutes. Nothing else.", `PermissionsScreen.swift:790`) is
  flagged *in the file itself* as the D8 overclaim, because calories and workouts are goal types too
  (`SettingsView.swift:500-507` switches on all four). A refusal surface that overclaims is worse
  than no refusal surface. Cost: low to verify; any correction is copy.

## Every member-facing control in the shipped Settings the six redesign nodes do not carry

Lost at C7 unless drawn. Verified by enumeration of `Tithe/Screens/SettingsView.swift:75-1277`.

| Shipped control | file:line | Nearest redesign row | Status |
|---|---|---|---|
| My Schedules | `:159-161` | "Shield rules · 3 recurring events" (`ProfileScreen.swift:405`) | row exists, **no node** |
| Starting schedule flow | `:165-182` | — | **absent** |
| Calendar sync toggle | `:190-220` | "Google Calendar · On" (connection row, no chevron) | **no control** |
| Choose calendars | `:225-227` | — | **absent** |
| Connect / Disconnect Google Calendar | `:232-267` | connection row, not tappable | **no control** |
| Account row (name / email) | `:355-358` | header name only | value lost |
| Sign Out (+ confirm dialog, + failure alert) | `:360-433` | "Sign out" pill (`ProfileScreen.swift:357`) | present, **no confirm, no failure state** |
| Delete Account | `:398-446` | `setDelete` | present and better |
| **Subscription status** | `:457-460` | — | **absent (F4)** |
| **Manage Subscription (App Store)** | `:465-470` | — | **absent (F4)** |
| Method switcher | `:555-573` | "Redirect destinations · Future, Fitness, Philanthropy" | row exists, **no node** |
| Cause / charity picker | `:578-593` | — | **absent** |
| Fitness goal editor (steps / calories / minutes / workouts) | `:598-612` | — | **absent** |
| Active minutes row | `:615-618` | — | **absent** |
| Tithe amount | `:621-624` | — | **absent** |
| Monthly standard editor | `:637-648` | — | **absent** |
| Link / change checking (source) account | `:651-667` | `setLinked` rows + "Relink" | covered, **unreachable (F3)** |
| Link / change destination account | `:669-691` | `setLinked` | covered, **unreachable (F3)** |
| **Remove linked accounts (Nacha ACH revocation)** | `:694-717` | "Unlink both" (`SettingsScreens.swift:199`) | shape covered; the **revocation language is absent** — shipped says "revokes your authorization for Tithe to debit your account… Any tithe you already owe still stands" (`:714`), redesign says only "Open Tithes stay open" (`:180`). Counsel-adjacent. |
| Tithe History (money ledger) | `:731-733` | `ledger` node lives in the obligation section, not Settings | route lost from Settings |
| Manage habits | `:963-965` | "Worthy habits · 5 chosen, in the terms" | row exists, node is plan 8 |
| Retake values quiz | `:968-973` | — | **absent** |
| **Algorithm Audit history** | `:997-1019` | — | **absent** — the most distinctive thing in the shipped Settings |
| **Retake the audit** | `:1023-1036` | — | **absent** |
| Notifications: Reminders | `:1071` | "Notifications · Shield only" | row exists, **no node** |
| Notifications: Absence Notifications | `:1083` | — | dead control (F2); deletion is the fix |
| Notifications: Summaries | `:1088` | — | **no node** — and PC-7/P-19 needs one |
| Notifications: Subscription | `:1096` | — | **no node** |
| Session Sounds | `:1115` | — | **absent** |
| Presets | `:1119-1121` | `setPresets` | covered, **unreachable (F3)** |
| Session History | `:1125-1127` | `setHistory` | covered, **unreachable (F3)** |
| Appearance (System / Light / Dark) | `:1149-1156` | — | **absent** (may be intended: the redesign is dark-only — *inferred*) |
| Shield ground (Espresso / Photograph) | `:1188-1194` | — | **absent** |
| **Privacy Policy** | `:1257-1259` | — | **absent (F4)** |
| **Terms of Service** | `:1263-1265` | — | **absent (F4)** |
| **Version** | `:1274-1277` | — | **absent (F4)** |

Gained at C7, with no shipped equivalent: the whole **"Your data"** section
(`ProfileScreen.swift:412-417`, `SettingsScreens.swift:228-243`) and the **"Your Future"** card
(`:390`). Both are Q9/Q8 wins the shipped Settings has nothing like.

## Proposed changes (NEW findings only)

- **PC-S7-a (F2) · remove the dead "Absence Notifications" row.** `SettingsView.swift:1083` and, with
  it, `tithe.notif.streaksEnabled` (`NotificationService.swift:16`, `:96`). Decision: **eng** for the
  key; **founder nod** for deleting a shipped member-facing string. The redesign already drops it, so
  this only affects the pre-C7 route.
- **PC-S7-b (F3) · plan 9 defines the row → node map.** Each of the five Profile rows names its
  destination, each of the five sub-screens names its entry, and the rows with no screen
  (Redirect destinations, Defaults, Notifications) are either drawn or removed from the root.
  Decision: **plan** (plan 9 IA) + **FD** for any row that requires a screen the prototype does not have.
- **PC-S7-c (F4) · draw Subscription, Legal and Version into the Profile root.** Three rows, one new
  section or an extension of the Settings section. Decision: **FD** (new rows, prototype-absent) +
  **P** (copy). Non-negotiable before a build goes to App Review.
- **PC-S7-d (F5) · the deletion exit.** (i) an alert on the shipped delete failure path, matching the
  sign-out alert already at `SettingsView.swift:429-433`; (ii) a drawn terminal for what a member sees
  after a successful deletion. Decision: **eng** for (i); **FD + P** for (ii).
- **PC-S7-e (F8) · verify the `setData` claims against the shipped storage behaviour** before C7, per
  `10-settings.md`'s own acceptance line. Decision: **eng** to verify; any correction is **P** (copy).

Also for the founder, not a change: **PC-2 should execute as two clauses, not three** — its audit
check-in clause is already satisfied in code (`AuditService.swift:476-478`).

## Not verified

- Whether `setData`'s "Synced" and "On device" claims are true of the shipped app (F8). Needs a trace
  of the reclaimed-time store and the HealthKit read set; I read Settings, not the stores.
- Whether the four notification toggles have any *effective* reach on a real device: I verified the
  code gates, not the delivered pushes. No build was run (brief: read-only).
- Whether SwiftUI `Toggle` supplies a system haptic on this surface (Q7). I verified only that no
  `TitheHaptics` call exists in either file; the platform behaviour is *inferred*, not measured.
- Whether dropping Appearance at C7 is intended (the redesign ground is dark throughout) or an
  oversight. *Inferred* as intended; not stated in `10-settings.md` or `08-other-tabs.md`.
- Where `setLinked` is meant to be entered from. No route exists in the prototype markup
  (`Tithe Tabs.dc.html:726-729` connection rows carry no chevron and no handler).
