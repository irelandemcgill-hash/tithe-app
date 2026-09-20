# Pre-release silent-failure hunt — 2026-09-20 (read-only, citations as of `50ea566`)

> Saved by the controller from the hunter's report (the agent is read-only). A silent failure = an
> error, refusal, timeout or denial after which the member sees NOTHING, or a success-looking state.
> Route audited: the flagged RELEASE build with LIVE services. "Gated" = the fix touches a
> digest-pinned money-path file or the session engine, so it is a founder proposal.
> Status of each claim: the hunter's reading of the code; items 1, 6, 7, 9 re-verified by the controller.

| # | Sev | Where | What the member sees | Smallest fix | New string? | Gated |
|---|---|---|---|---|---|---|
| 1 | Crit | `ObligationPolicy.swift:176-177`; `RedesignObligationMapping.swift:138` | Day 8 of a PHILANTHROPY obligation offers "Confirm on my word": one tap closes a gift no charity received. Introduced by the FD-123(b) conversion (2026-09-19), which was ruled for the Future path | `guard record.method == .future` in `attest` and in `attestVisible` | no | yes (policy) / no (mapping) |
| 2 | Crit | `ConsequenceService.swift:392` | The 5-minute donation timeout tears Every.org out of Safari mid-payment; a card already submitted is recorded `.owed` and the ledger invites a second gift | drop `reset()` from the timeout arm | no | yes |
| 3 | Crit | `ConsequenceService.swift:452-458` | App killed mid-donation and reopened inside 5 min: NO record at all; the obligation is erased | write `.owed` outside the elapsed guard | no | yes |
| 4 | Crit | `ConsequenceService.swift:475-489` | A completed charity settlement is acknowledged by nothing; Home's card still says "Complete transfer" | set `consequencePhase = .confirmed(.completed)` | no | yes |
| 5 | Crit | `WitnessCheckService.swift:57-78` → `SettlementService.swift:238` | An undecodable server MATCH reads as "Tithe is watching for it"; the cursor already advanced, the credit is consumed, the window lapses | log the `.unknown` arms (not gated); map `.unknown` → `.failed` (gated) | no | part |
| 6 | Crit | `RedesignOnboardingContainerView.swift:104-118` | The redesigned sign-in reads neither `authService.errorMessage` nor `isLoading`: no Apple Account, or a token-exchange failure → the member taps and nothing happens, forever. First interactive screen in Release; the shipped `SignInView.swift:52-73` draws all three | render the message + loading as `SignInView` does | no (`CopyBank.SignIn.*` exist) | no |
| 7 | Crit | `SettingsView.swift:436-440` | A failed account deletion closes the sheet and says nothing; the data was NOT deleted | mirror the sign-out alert (`:397-401`) | title needs a P-item; body "Try again in a moment." exists | no |
| 8 | Crit | `HealthKitService.swift:527` (+5 sites) | Every Health query discards its error and resolves 0; with a verified read a query error means a delivered Fitness debt never settles and lapses at day 14 | `fetchTotal` returns `Double?`; refuse to judge on nil | no | consumer is |
| 9 | High | `PaywallScreen.swift:68-101` | No store-unreachable state: CTA dimmed with no reason, no retry, footnote still quotes $79.99 from the fallback constant. Both older paywalls draw a notice + retry | port the notice + retry | shipped strings exist; need register rows | no |
| 10 | High | `RedesignCommunityMapping.swift:41-43` | A failed feed draws stale bundled content as live; the only redesign tab with no unreadable state | add `unreadable` + `isFailed` | headline needs a P-number | no |
| 11 | High | `NotificationService.swift:40-42` | `add()` without completion: a member who revoked notifications keeps creating reminders that never schedule | use the completion handler and log | no | no |
| 12 | High | `ScheduleService.swift:112-116` | A block whose `startMonitoring` threw still renders as live and never fires (DeviceActivity's ~20-activity ceiling is reachable: onboarding writes up to 14) | surface or refuse | P-item | no |
| 13 | High | `ScheduleService.swift:280-282` | A refused adoption (obligation outstanding) is a log line only | route to Home's existing refusal notice | no | no |
| 14 | High | `DeviceActivityMonitorExtension.swift:77-79` | Missing selection → the block runs unshielded; `blockingConfirmed` has only writers | read it in adoption and refuse | no | adjacent |
| 15 | High | `HealthKitService.swift:219` | The Health-denied sentence is written and rendered nowhere | render on the Fitness obligation surface | no | no |
| 16 | High | `RedesignHabitsFlow.swift:452,475,502,614` | Failed habit writes: no haptic, row does not move; `addCustomHabit` ERASES what the member typed on failure | set `isUnreadable` (already drawn) | no | no |
| 17 | High | `ConsequenceScreens.swift:281-282` | A SUCCESSFUL donation terminal reads "Transfer pending … Tithe is watching for it." | parameterise the two lines | existing "Settled…" strings serve | no |
| 18 | High | `SettlementService.swift:360-370` | No charity set → "Couldn't check just now." where nothing was checked; no route to the cause picker | branch on `.cause` in `HomeView.applyObligationResult` | existing strings serve | fix site no |
| 19 | Med | `PaywallLiveBridge.swift:51,57,77` | Raw StoreKit `localizedDescription` shown to the member | a `memberMessage(for:)` | P-item | no |
| 20 | Med | `RedesignFulfillFlow.swift:33` | A charity obligation draws "to Future", "Complete transfer", "I've made the transfer", then opens Every.org | branch on `record.method` | `giveCTA`/`giveInstruction` are final | no |
| 21 | Med | `HomeView.swift:919` | The second identical start refusal never re-fires the notice | re-check when the setup cover closes | no | no |
| 22 | Med | `NotificationService.swift:256` | Trial-end reminders latch "scheduled" even when all adds were rejected | gate on `isAuthorized` | no | no |
| 23 | Med | `RedesignAppSelectionFlow.swift:39` | Deselecting everything leaves the old selection live: the screen says "choose" while sessions still shield the old apps | persist the empty selection | no | no |
| 24 | Med | `DonationService.swift:88-89` | `tithe://donation-complete` carries no nonce (also FD-127(3)) | nonce | no | yes |
| 25 | Med | `ConsequenceStore.swift:47-58,102-112` | A dropped record write while the caller draws `.confirmed` | return `Bool` | no | yes |
| 26 | Med | `LaunchConfigService.swift:13-15` vs `:45-58` | Comment says "never fails the member closed"; the code fails closed; on a slow fetch Future pops in mid-screen | correct the comment; behaviour is the founder's | no | yes |

**Most likely on the 2026-09-24 hardware walk:** (1) sign-in that does nothing on any auth error (#6); (2) a dead paywall with no network (#9); (3) the charity round trip: "Transfer pending" for money already given, a card that never clears, Safari vanishing at 5:00 (#17, #4, #2); (4) a Fitness debt that will not settle and says nothing (#8, #15); (5) "Confirm on my word" offered on a charity obligation (#1).

**Checked and properly surfaced (do not re-audit):** the data-container ladder and migration rollback; App Group unavailable; shield-restore failure; the first start refusal; Screen Time revoked later (the gate screen); permissions denial lines; `donateURL` nil; Safari Close → `.owed`; duplicate/late `donation-complete`; `SettlementService` `.failed`/`.withdrawn`/`.needsRelink` notices; the unreadable ledger vs empty; witness maintenance excluding charity records; presence failure hides the block; calendar BG resubmit; habits reads; the link-failure mapper.
