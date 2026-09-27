# Tithe findings for the founder

Running list from the workbenches. Behaviour items need engineering; copy items are already drawn and flagged red in the boards.

## Decisions taken
- Brand mark stays off Home. Icon (not wordmark) appears on splash, the completion cover S6, and Settings.
- Surface grammar: glass blue = member acts; solid surface = Tithe reports; outline = step away; type only = reflection; red accent = the shield and its schedule (blocked apps, calendar shielding, scheduled time): a hairline outline, an icon or a track fill, a 3px edge mark, an icon or a track fill; no outlines, no filled widgets. Red never marks money, pending, or failure. On the Schedule board itself, blocks are glass blue (time the member chose); the red mark appears only on the agenda rows that name each rule.
- Only glass blue carries a stroke. Secondary pills are a quiet tone (cream 8%), not an outline.
- Cream never below 55% on espresso. Inactive tab labels at 55%.
- One number per screen at display scale; every other figure 30px or under. Headlines beside a hero number drop to 28px medium.
- Pending, attested and not-yet figures at 70% cream; verified 100%; settled 85%.

## Confirmed facts (27 Sept)
- Pricing: $9.99 monthly, $79.99 yearly ($6.67 a month). Yearly is the default selection on G3.
- Launch is dark-only. No light theme.

## Behaviour items (Universal states, U1 to U7)
- U1/U2: Screen Time revoked after onboarding. Home ranks it with shield failure. Mid-session, the clock is drawn as still counting and the shield as paused; confirm whether the clock should pause instead, and whether a session that ends with access still revoked counts as reclaimed.
- U3: offline during an active shield is not an error; shield is local. Record must sync on reconnect without duplicate entries.
- U4: Health revoked. Fitness redirect shows "Can't be read", not zero. Steps recorded while revoked must be backfilled from HealthKit on re-grant, not lost.
- U6: Your Data rows must reflect live reachability per source; never show a cached value as current.
- U7: end-early tithe set while offline must queue and post on reconnect; the member sees "Transfer pending" until then and is not asked to keep the app open.

## Behaviour items (Tree 6)
- H1 and gate G5 both fire on Screen Time revoked; one should go.
- H3 and H5 never render on the live route (covers S5, S6 sit on top). Dead code or remove the covers.
- H3 "End early" bypasses the unlock gate E1.
- H4 "View terms" opens the shipped month view, should open Schedule.
- H5 "moved to Future, pending" widget always nil.
- H6 copy claims bank confirms in two business days; code checks once per foreground for seven days.
- H6 Done pushes the ledger; should dismiss.
- H7 does not distinguish attested from verified settlement; the ledger does.
- H9 unreadable ranks below upcoming and settled; should outrank both.
- H11 "Where it redirects" module is passed nil today.
- H12 opens B8 where both choices only dismiss; nothing is written.
- Destination literal "Future" is fixed; should read the record (savings or cause name).

## Behaviour items (Trees 7 to 9)
- S1: saved app selection is deleted after every session; each setup reopens on "Select apps".
- S1/S3/Home: three different shielded counts and two clock formats.
- S3: engine refusal dismisses the cover silently; phase stays at setup and the paywall gate keys on it.
- S2 hides Future when savings are disabled; the onboarding fork does not.
- S5: "Stay focused" does nothing; schedule label passed as nil so the time bucket always shows.
- S7: presets are written but nothing on the redesign route reads them.
- E4 Future: "Tithe is watching for it" is untrue until the member claims the transfer.
- E4 Philanthropy: recorded amount is the requested amount, not verified. Kill during handoff within 5 min writes no record.
- E6: redesign Fitness exit (E6x) can never appear; shipped view shows every time. Ordinal off by one. Charity give-back wired but no card sets it.
- E7: earn-back progress polled but never shown; Live Activity ends while shields are up; poller not restored after kill.
- E8 renders when nothing is carried (discharged, no goal, Health unverified, shield restore failed).
- E8c fires at original session end, not after two days; minted debt reads "2 days remaining".
- B4 not linked: no path to Plaid Link from this route.
- B7 and shipped B9 ledgers coexist on the same route; B7 falls through to B9 when the store is unreadable.
- B8: both choices dismiss; nothing written; "Settled now" promised.
- Witness/attestation backend not deployed to production as of 2026-09-21.

## Behaviour items (Trees 10 to 11)
- D1: "Calendar" source label implies events are drawn; the grid shows focus schedules only. No add, edit or day tap on the tab. Proposed: draw calendar events as grey blocks, day tap drives the agenda, per-event "Shield this".
- D2: empty state gives no route to the schedule creator. Proposed: "Add a schedule" pill on the empty tab opening T2.
- D3: takes over even when schedules exist and are running.
- D4: names the calendar but the failing store is the schedule store; "Try again" is a no-op. Unreachable in practice (G1 blocks first).
- L1: "redirected this week" sums session durations. Habits count ignores the rest day. "Retake" comment says push, code presents a cover.
- L2: habits and audit unreachable from Clarity until a session exists.
- L3: a habits-register failure takes the whole tab to unreadable.
- K1: invite row leads to K10 which cannot turn anything on; bound status cell unreachable (binding schema not live).
- K6p: keeping silently reactivates previously active curated habits.
- K9: no reference design in the source.
- K10: dead by design; switch cannot be tapped. Hold and lifted screens exist only behind the debug router.

## Behaviour items (Trees 12 to 13)
- M1: "Share" row has no action. Failed fetch and empty feed both fall back to the bundled seed with no error state; quiet state unreachable.
- M3: reader hides nav and tab bar, draws no back control; Share lives in the hidden bar. Edge-swipe pop unverified.
- Community at launch: coming-soon tab needs the invite token service live (tokens parked) and a share-sheet payload; the 14-day offer needs backend support.
- Community: CommunityView, AggregateStatsView, FriendsListView, InviteLinkView compiled but unreachable in Release; invite tokens parked. App Store UGC answer depends on this.
- T1: fifth tab hosts the shipped SettingsView in both builds. No Screen Time or Health re-authorisation, no data export, no in-app paywall.
- T1: "Remove linked accounts" fails silently. Revoke dialog claims Tithe can debit; it never has (read-only Plaid). Counsel item.
- T2: context-menu Delete has no confirmation.
- T9: Future dims when savings flag is off; O6's "change it later" depends on this sheet.
- T9f: no Health permission path on the goal sheet.
- T11: the only bank-link surface in the app; B4 not-linked has no route to it.
- T13/T14: a second habits list and quiz coexist with Tree 11; shipped rows cannot be unmarked; shipped quiz save deactivates curated habits (FD-79 fix not applied).
- T16: presets written but never read on the redesign route.
- T17: early exits shown as "Redirected" in the destructive colour.
- T18: web views have no loading, error or offline state; /privacy and /terms slugs must survive site migration.

## Behaviour items (Trees 0, 1, 14, 15)
- A1: App Store listing marked STALE; describes a shield button, rotating quote, friends list, invites and Dwolla, none in the code. No description, What's New or Support URL.
- A2: invite tokens stored and never read.
- G2/O14: email sign-in requested; the build has Sign in with Apple only. Needs an email auth path (magic link or password) and the same option on the onboarding threshold.
- G3: shipped paywall shows "Fourteen days free" to ineligible members; no Terms or Privacy link. Watch start bypasses this gate.
- G5: "Not now" does nothing. Fires for members who never granted access with "was turned off".
- G6: "Your membership was suspended" overstates; subscription untouched (counsel #110).
- X1: Live Activity ends during Fitness earn-back while shields are up; behaviour at scheduled end with app killed unverified.
- X2: widget total counts ended-early elapsed time as reclaimed; not reloaded on account deletion.
- X3: shield shows no end time or destination; Fitness figure is a start snapshot; earn-back shows no figures.
- X6: refused watch start gives no feedback; selection flag pushed only on phase change; no subscription check on watch start.
- X7: reminder says "focus session"; "Three days left" fires at one day; weekly summary taps land on Home; O16 promises no reminders. Audit check-in never scheduled.
- X8: tithe://plaid-oauth has no producer; /invite/{token} does nothing.
- R3: killed on E1 to E3 loses the deferred exit; killed on E6 resumes with apps unblocked (FD-140(a) staged); killed after "Move it and step away" loses the confirmation; earn-back poller not restored.
