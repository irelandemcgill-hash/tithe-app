# S9 — Outside the screens (notifications, widget, Live Activity, watch) — loved-products scorecard (pass 1, 2026-09-15)

Read-only pass at `redesign-2026-09` / `8c50865`. Every claim below is **verified-in-code** with a
`file:line` unless it says *inferred*.

## Surface as read

Four surfaces speak for Tithe when no Tithe screen is on the glass.

1. **Notifications** — `Tithe/Services/NotificationService.swift` (570 lines) schedules **five live
   kinds** across **eleven possible deliveries**: session-complete (`:165-179`), the pre-session
   reminder for recurring schedules (`:333-379`) and for calendar-detected sessions (`:465-489`),
   the weekly summary (`:505-525`), four trial-upsell pushes (`:217-257`) and four post-trial
   pushes (`:270-303`). A sixth, the audit check-in (`:531-555`), is **dead** — its only caller
   cancels it (`AuditService.swift:476-478`). Every one carries `content.sound = .default` and a
   title of "Tithe", except the weekly summary ("Your Week in Focus", `:514`) and the dead audit
   one. Four preference keys, **all default `true`** (`:93-100`), gate four of them; the
   session-complete push is gated by nothing.
2. **The Live Activity** — `TitheWidgets/TitheWidgetsBundle.swift:31-113`, data model
   `Tithe/Models/TitheSessionAttributes.swift`, lifecycle `Tithe/Services/SessionLiveActivityController.swift`.
   Lock Screen and Dynamic Island: "In session", a system-rendered countdown, and the stake
   (`consequenceLine`). No updates, no buttons, no alerts.
3. **The Ledger widget** — `TitheWidgetsBundle.swift:120-222`. Three families. One number and the
   words "hours reclaimed", from two App-Group primitives.
4. **The watch** — `TitheWatch/TitheWatchApp.swift` (269 lines, a real embedded target,
   `Tithe.xcodeproj/project.pbxproj:610-618`). Three states: `heldView` (countdown + stake),
   `keptView` ("Kept.", six seconds), `readyView` (15/25/45 pills + Begin). Phone-authoritative
   via `Tithe/Services/WatchSessionBridge.swift`.

The promise the whole surface is measured against is the redesign's step 2:
**"The shield arrives when you reach for the feed." / "That is all Tithe will ever send you." /
"No reminders. No encouragement. No streaks."** (`Tithe/Screens/Redesign/PermissionsScreen.swift:777-780`),
and the standing it claims afterwards, **"Notifications — Shield only"**
(`ProfileScreen.swift:407`, `RedesignPermissionsFlowModel.swift:92-94`). No extension sends a
notification — verified: zero `UNMutableNotificationContent` under `ShieldConfigExtension/`,
`ShieldActionExtension/`, `DeviceActivityMonitorExtension/`. The shield is a Family Controls
configuration; it needs no notification permission at all.

## Scorecard

| Q | Score | Evidence (file:line) | One-line reason |
|---|---|---|---|
| Q1 The cue | **Behind** | `NotificationService.swift:360-376` vs `:518-521`, `:242-245`, `:291-294` | The session reminder rides a cue the member set (10 min before *their* block); the weekly summary, the four upsells and the four post-trial pushes ride hours the code picked (Sun 19:00, 10:00) and nothing on this surface ever asks *when*. |
| Q2 Nothing contingent | **Ahead** | `CopyBank.swift:1244-1253`; `TitheWidgetsBundle.swift:172-178` | Nothing here withholds or revokes. The Ledger number only grows, the lapsed-member series is reassurance ("Your data is still here."), and no notification, widget or watch state names a streak, a badge or a loss. |
| Q3 The lapse is not a wound | **Ahead** | `NotificationService.swift:155-160`; `SessionService.swift:1555` vs `:506-515`; `TitheWatchApp.swift:75-79` | No absence push exists — the 3-day re-engagement ping was removed. Only *completion* fires a notification; an early exit fires nothing, and the wrist's "Kept." is explicitly withheld from a broken session. The Ledger widget counts the elapsed part of a broken session too (`durationSeconds`, `SessionService.swift:511`), so a break never subtracts. |
| Q4 Value before the ask | **Behind** | `RedesignPermissionsBridge.swift:56-59`; `PermissionsScreen.swift:777-780` | The notification permission is requested in onboarding, before the member has received a single notification, and is asked for a benefit (the shield) that does not require it. Order is PC-4 / FD-60 territory. |
| Q5 Friction tells the truth | **At** | `TitheSessionAttributes.swift:19-27` + `SessionService.swift:713-733` + `TitheWidgetsBundle.swift:48-49,70-71,96-97`; `TitheWatchApp.swift:171` | **The countdown is true.** Both the Live Activity and the wrist render `timerInterval: startedAt...scheduledEnd` where `startedAt` is rehydrated from the App Group (`AppGroup.Keys.sessionStartedAt`) on relaunch, so a killed-and-restored app still shows the real minutes left. Marked down only by the watch's Begin, which can be lit while the phone refuses (F6). |
| Q6 Timing handed to the member | **Behind** | `NotificationService.swift:110-112`, `:506-524`, `:217-303`; no member-facing statement of the cadence anywhere (`grep "Sunday" Tithe/Screens/` returns only weekday-index comments) | Sunday 19:00 and the 10:00 conversion series are never stated to the member; granting the permission itself immediately schedules the recurring weekly push. Eight of the eleven deliveries are invoices (F2). |
| Q7 Quiet, immediate acknowledgement | **Behind** | `NotificationService.swift:166-171` (`sound = .default`), `:133-136` (two-string random pool); `SessionLiveActivityController.swift:62` | The only acknowledgement this surface gives is a spoken banner with a system chime, and a coin flip between two incompatible registers ("Session complete. Your attention stayed where you placed it." / "Logged."). The Lock Screen gives none at all — it just vanishes. The wrist is the one that gets it right: one word, six seconds, no haptic. |
| Q8 An artefact | **Behind** | `TitheWidgetsBundle.swift:120-222`, `:145-147` | The Ledger widget is the ecosystem's only candidate artefact and it is one decimal number — no record, no density, no tenure. A brand-new member's home screen reads "0.0 / hours reclaimed" (F7). PC-11 / FD-65 draws the record in-app; the widget is not named in it. |
| Q9 A published refusal | **Behind** | `PermissionsScreen.swift:779-780` vs `NotificationService.swift:93-100, 110-112` | The flattest refusal in the entire app lives here — "No reminders. No encouragement. No streaks." — and the code breaks all three halves of it within one tap (F1). A refusal the product contradicts scores below having none. (The other two refusal lists, `TitheWidgetsBundle.swift:17-19` and `TitheWatchApp.swift:12-14`, are **code comments, not member-facing copy** — per the CLAUDE.md sourcing rule they are not published refusals and are not scored as such.) |
| Q10 The end is the memory | **Behind** | `SessionLiveActivityController.swift:57-65` (`dismissalPolicy: .immediate`); `NotificationService.swift:168`; `TitheWatchApp.swift:196-201` | Three different endings for one event. Lock Screen: the activity disappears with no terminal beat. Phone: a chime and a coin-flip line. Wrist: "Kept." The calmest of the three is the one on the smallest screen, and the phone's is the loudest. |

## Findings

- **F1 · high · `PermissionsScreen.swift:777-780` + `NotificationService.swift:110-112, 93-100` ·
  Q9, Q6, Q5.** The redesign asks for notification permission under "That is all Tithe will ever
  send you." and "No reminders. No encouragement. No streaks." The grant handler's very next act
  is `scheduleWeeklySummary()` — a recurring Sunday 19:00 push. `notifRemindersEnabled` is
  registered `true`, so accepting the starting-schedule draft two screens later
  (`RedesignOnboardingContainerView.swift:190-200` → `ScheduleService.swift:95-101`) arms one
  repeating weekly reminder *per block*. The Done checklist then tells the member the row reads
  "Shield only" (`RedesignPermissionsFlowModel.swift:92-94`), and the Profile root repeats it
  (`ProfileScreen.swift:407`). **Member experience:** a member who chose Tithe partly because it
  said it would never nag gets a reminder before every scheduled block and a summary every Sunday
  evening, while the app's own settings page insists it sends the shield only. **If fixed:** the
  app's single strongest brand claim becomes true, and Q9 goes from Behind to Ahead. **Cost:**
  trivial (two default values and one call site). **Covered by PC-2 (FD-58).** Note for the
  founder: the shipped pre-C7 route does *not* have this defect — `CopyBank.Permissions.Notifications.sub`
  (`CopyBank.swift:942`) honestly promises reminders. The redesign inverted the promise without
  changing the code, and `PermissionsScreen.swift:50-73` already records that this is a known
  unreconciled D6/D15 divergence.

- **F2 · high · `NotificationService.swift:217-303`, `CopyBank.swift:1229-1253` · Q6, Q4. NEW —
  not covered by PC-2 or PC-7.** Eight scheduled pushes exist purely to convert: four trial
  upsells at 10:00 on days 11–14 ("Eleven days. The pattern is on the record." / "Twelve days.
  This is no longer a trial." / "Three days left. Your data is here when you decide." / "Last day.
  You already know.") and four post-trial pushes at 10:00 on +7/+14/+21/+28 days ("Your sessions
  are still on record." / "The hours you directed are still logged." / "Your history is here." /
  "Your data is still here."). All eight default ON (`:93-100`), none is on a cadence the member
  was told about, and the post-trial four reach a member who has already left. Against Q6's test —
  "is any push an invoice?" — every one of the eight is: they carry no value, only a reason to
  return and pay. **Member experience:** eight pushes in six weeks whose only content is the
  subscription. **If fixed:** the invoice count on this surface drops from eight to zero and the
  ratio of gifts to invoices inverts. **Cost:** low to remove or fold into one; **medium** if the
  founder wants the commercial cadence kept but made anticipatable (the trial's end date is the
  one honest cue available). **Decision needed: FD.** In the surface's defence — and worth saying
  plainly — the *register* of these lines is genuinely restrained; the problem is their existence
  and their count, not their words.

- **F3 · medium · `NotificationService.swift:165-179` · Q6, Q7. NEW.** `fireSessionComplete()`
  reads no preference key. A member who turns off Reminders, Absence, Summaries and Subscription
  in Settings still gets a banner with `sound = .default` after every completed session, and the
  body is `Copy.sessionComplete.randomElement()` — a coin flip between "Session complete. Your
  attention stayed where you placed it." and the bare "Logged." **Member experience:** the one
  notification the member cannot switch off is also the one whose voice changes at random.
  **If fixed:** every push on the surface becomes governable, and the acknowledgement stops being
  a lottery. **Cost:** trivial for the gate (one `guard`). The two-string pool is **founder copy —
  a P-item is needed** to choose one; do not rewrite either string. **Decision: eng (the gate) +
  P (the pool).**

- **F4 · medium · `SettingsView.swift:1074-1084` + `NotificationService.swift:11-16, 155-160` ·
  Q5, Q3. NEW.** Settings ships a toggle labelled **"Absence Notifications"** whose comment
  explains it "gates a re-engagement prompt that fires only after a multi-day gap". That
  notification does not exist — the 3-day re-engagement ping was deleted by the 2026-07 audit
  (`:155-160`), and `notifStreaksEnabled` has **no reader anywhere in the codebase** outside the
  defaults registration (verified by full-tree grep). **Member experience:** a control that does
  nothing, whose label tells a member who reads Settings carefully that Tithe watches for their
  absence and pings them about it — the exact thing Q3 says a loved product must not do, asserted
  by the app about itself when it is not even true. **If fixed:** a false self-description and a
  dead control both go. **Cost:** trivial (delete the row; the key stays registered to preserve
  legacy opt-out state, exactly as its own comment says). **Decision: eng**, with a one-line note
  in the plan-9 Settings work.

- **F5 · medium · `SessionLiveActivityController.swift:57-65` · Q10, Q7. NEW.** Every resolution —
  completion, early exit, fitness handoff — ends the Live Activity with `dismissalPolicy:
  .immediate`. **Member experience:** a member whose phone was locked through a kept session
  unlocks to find the Lock Screen surface simply gone; the peak-end moment on the one surface that
  was present for the whole session is a disappearance. The wrist, sixty lines of code away,
  already models the right answer (`TitheWatchApp.swift:196-201`: one word, six seconds, no
  celebration). **If fixed:** the calmest terminal in the product reaches the surface most likely
  to carry it. **Cost:** low (a final `ContentState` plus `.after(_:)`), but it needs **one new
  member-facing string** and therefore a **founder P-item** — the wrist's "Kept." is the obvious
  candidate and is already founder-shipped, though it sits outside the locked vocabulary (Member,
  Tithe, Shielded, Reclaimed, Carried, Settled). **Decision: FD + P.**

- **F6 · medium · `WatchSessionBridge.swift:56-72` + `TitheApp.swift:233-255` + `TitheWatchApp.swift:237-256`
  · Q5. NEW.** `canStartRemotely` models only the persisted-selection half of what the phone's
  handler checks; its own doc comment states "Begin can still light up in that state; the handler
  alone is the backstop." Both phone-side refusals (`loadOutcome == .ephemeral`, no persisted
  selection) `TitheLog…error(…)` and `return`. `requestStart` sends with `replyHandler: nil`
  (`TitheWatchApp.swift:67`) and no context is pushed back, so **nothing reaches the wrist**.
  **Member experience:** the member taps a lit Begin on their watch and the screen does not move,
  does not explain, does not retry. The disabled state's line is exemplary — "Your apps aren't set
  up yet. That happens on the phone." — and the live-but-refusing state has no equivalent.
  **If fixed:** the wrist's friction tells the truth in both states instead of one. **Cost:** low
  (a refusal reason in the application context). Needs **one string — founder P-item**; the
  existing line may be reusable verbatim for the no-selection case. **Decision: eng + P.**

- **F7 · low · `TitheWidgetsBundle.swift:141-147, 172-178, 199-214` · Q8, Q10. NEW.** With no
  sessions recorded, `snapshotEntry()` returns 0 and the widget renders **"0.0" over "hours
  reclaimed"** in all three families. This is CLAUDE.md's Do-NOT #8 ("Do not fill an empty module
  with zeros or a placeholder") on the one surface that sits on the member's home screen all day.
  A widget cannot disappear the way a Home module can, so the answer is a different first line,
  not a hidden widget. **Member experience:** the first thing a new member's home screen says
  about Tithe is zero. **If fixed:** the artefact starts with an invitation instead of a null.
  **Cost:** low. Needs **founder copy (P-item)** for the pre-first-session line. **Decision: P.**

- **F8 · low · `NotificationService.swift:514` · Q6, Q7. Partially covered by PC-7 (P-19).**
  PC-7 rewrites `weeklySummaryBody` ("Another week is on the record. Your session history has the
  details." — `CopyBank.swift:1036`) but names only the body. The **title** is "Your Week in
  Focus" — title-case marketing register, a possessive, and "Focus" as a product noun, against a
  surface where every other title is the bare word "Tithe". Whoever drafts P-19 should draft the
  title in the same breath or the postcard arrives in a marketing envelope. **Cost:** trivial.
  **Decision: fold into P-19.**

## Proposed changes (new findings only)

| # | Change | Decision needed |
|---|---|---|
| S9-1 (F2) | Decide the fate of the eight conversion pushes: remove, reduce to one at trial end, or keep and state the cadence. The strings themselves are approved copy; this is about count and anticipatability. | **FD** |
| S9-2 (F3) | Gate `fireSessionComplete()` behind a preference key, and collapse the two-string pool to one line. | **eng** (gate) + **P** (which line) |
| S9-3 (F4) | Remove the "Absence Notifications" row from Settings; keep the UserDefaults key registered for legacy opt-out state. | **eng** (fold into plan 9) |
| S9-4 (F5) | End the Live Activity on a final content state that persists briefly, instead of `.immediate`. | **FD** + **P** (the terminal line) |
| S9-5 (F6) | Push a refusal reason back to the watch when the phone declines a remote start, and render it where the disabled-state line renders. | **eng** + **P** |
| S9-6 (F7) | Give the Ledger widget a pre-first-session state that is not "0.0". | **P** |
| S9-7 (F8) | Draft the weekly summary's **title** alongside its body in P-19. | **P** (fold into P-19) |

## Not verified

- **Nothing was run.** No build, no simulator, no device. Delivery behaviour (whether iOS
  coalesces the 10:00 series, whether Focus modes suppress the weekly summary, how the Dynamic
  Island truncates `consequenceLine` at 1 line on a small device) is **not-yet-checked**.
- **Foreground presentation is inferred, not verified by execution.** No
  `UNUserNotificationCenterDelegate` exists anywhere under `Tithe/` (verified by grep), so iOS's
  default applies and the session-complete banner should not appear while the app is foreground.
  That is the documented default, not an observed fact here.
- **Whether the watch app is actually in the shipping distribution** — it is a target and is in
  the app's "Embed Watch Content" phase (`project.pbxproj:610-618`), but I did not check archive
  or App Store Connect configuration.
- **Widget colour behaviour in dark mode** was not examined; `TitheColors.background` /
  `primaryText` resolve through the design system and that is S-tokens' surface, not this one.
- **The upsell App-Group guard's real-world idempotence** (`:221-222, 256`) is pinned by a test
  (`NotificationServiceTests.swift:145-173`) but the post-trial path has **no equivalent guard** —
  it relies on `previousTrialExpired` being a process-lifetime flag
  (`SubscriptionService.swift:380-390`). Whether a relaunch after expiry can re-schedule the four
  post-trial pushes is **not-yet-checked**; it is arithmetic on a subscription boundary and sits
  next to the money path, so I did not trace it further. Worth one targeted look.
