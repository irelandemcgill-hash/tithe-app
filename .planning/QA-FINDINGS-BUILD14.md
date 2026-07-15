# Build-14 QA walk — findings intake (feeds build 15)

*Started 2026-07-13. One row per finding from the founder's on-device walk of
`QA-RUNSHEET-BUILD14.md`. Build 15 is the fix batch for whatever lands here
(ROADMAP-AUG-1 Week 1). Fixed-in-place items keep their row for provenance.*

| # | Leg | Finding | Severity | State |
|---|---|---|---|---|
| 1 | Paywall | StoreKit products never loaded → both radios unfillable, Begin CTA a silent no-op (guard returned with nothing selected; fetch failure swallowed). Root cause was ASC-side (no Paid Apps agreement, no products — both stood up Jul 11–13, verified on device Jul 13, gate #6 closed). App must never fail silently regardless. | Launch-critical | **Fixed** — `f4a2add` (SubscriptionService.productsUnavailable + visible "App Store can't be reached" + retry on Screen13 and PaywallView; CTA disabled while unselectable). Rides build 15. |
| 2 | Google Calendar | Connected Google Calendar, then expected Google calendars in Settings → Choose Calendars — they don't appear unless the member's Google account is also added to iOS (Settings → Apps → Calendar → Calendar Accounts). Architecture is correct (write rail = server-side app.created; read rail = EventKit only), but the connected state implies the picker will show Google. Founder himself hit this. | UX — member confusion, support-ticket generator | **Fixed — rides build 15 (2026-07-15).** Hint lives in Settings under the Google row (the picker is Apple's `EKCalendarChooser` — uninjectable): shows when `calendarSyncEnabled && isConnected && !hasGoogleSource()`. Detection: `CalendarService.containsGoogleSource` (pure, 6 tests) over `EventStoreProtocol.sourceDescriptors()` (CalDAV + gmail/google title heuristic; renamed accounts → harmless false-positive hint). String: `CopyBank.CalendarSync.googleSourceHint` — flagged for CMO register review, non-blocking. |
| 3 | Settings → YOUR TITHE | Method / Daily steps / Active minutes / Tithe amount rows are display-only (`settingsRow` has no action; SettingsView.swift:408-431) — founder expected them editable. Three distinct cases: (a) **Method** — read-only is the ruling of record (Decision #13: method-change = gated wizard; roadmap "NOT before Aug 1" list names the wizard); (b) **Daily steps / Active minutes** (wellbeing benchmarks) — genuine gap, no member path to adjust after onboarding; (c) **Tithe amount** — money-path parameter (feeds server cap checks + consent records), and moot at launch under savings-dark. | (b) UX gap; (a)/(c) scope-as-ruled | **PARKED — founder deferred to later review (Jul 13); nothing builds until ruled.** Standing proposal when reviewed: (b) → benchmark editor with an anti-loophole guard — edits apply to future sessions only / disabled while a consequence is armed (else a member can drop the target to dodge a firing consequence); copy via CopyBank. (a) → stays read-only per Decision #13. (c) → rides the rail-activation package post-launch. |

## Notes

- Paywall pass condition met on hardware Jul 13: live prices, annual pre-selected,
  sandbox purchase completed through Apple's payment sheet (Settings shows
  Subscription Status: Active).
- Founder's fresh GCal connect (post-production consent screen) minted a durable
  token — the runsheet's disconnect→reconnect leg still runs once to exercise the
  disconnect control itself.
