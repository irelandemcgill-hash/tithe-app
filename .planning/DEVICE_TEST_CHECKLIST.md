---
created: 2026-03-28
purpose: Physical device testing before TestFlight submission
total_items: 14
---

# Physical Device Test Checklist

> All items below require a physical iOS device (not Simulator).
> Run the full automated suite first: `xcodebuild test -scheme Tithe -destination 'platform=iOS Simulator,name=iPhone 16e'`
> Then deploy to device and work through each item in order.

---

## Phase 1: App Group Infrastructure

### 1.1 Extension Reads App Group Value
| Field | Value |
|-------|-------|
| Phase | 1 |
| Req ID | INFRA-01 |
| Why manual | Shield Configuration Extension cannot be unit tested in Simulator |

**Steps:**
1. Build and deploy Tithe to physical device via Xcode
2. Grant Screen Time / Family Controls permission when prompted
3. Navigate to Dashboard and start a session with at least one app blocked
4. Wait for the session to become active
5. Attempt to open one of the blocked apps

**Expected result:** The ShieldConfigurationExtension reads session state from the shared App Group container and displays a branded shield over the blocked app.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 1.2 Reboot Data Preservation
| Field | Value |
|-------|-------|
| Phase | 1 |
| Req ID | INFRA-02 |
| Why manual | Requires actual device reboot cycle |

**Steps:**
1. Start a session with a duration of at least 10 minutes
2. Verify the session is active and timer is counting down
3. Power off the device completely (hold side button + volume, slide to power off)
4. Wait 10 seconds, then power the device back on
5. Unlock the device and relaunch Tithe

**Expected result:** The app detects the persisted session, reconciles the elapsed time, and resumes the active session with the correct remaining duration.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 2: Session Data Persistence

### 2.1 Preset Pills Appear on Dashboard
| Field | Value |
|-------|-------|
| Phase | 2 |
| Req ID | SESS-04 |
| Why manual | UI layout verification |

**Steps:**
1. Launch the app (fresh install or after onboarding)
2. Navigate to the Dashboard screen
3. Look below the timer ring area

**Expected result:** Preset duration pills (e.g., 15m, 30m, 1h) are visible and tappable. Tapping a pill loads that duration into the session setup.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 2.2 Stats Update After Session Completes
| Field | Value |
|-------|-------|
| Phase | 2 |
| Req ID | SESS-02, SESS-03 |
| Why manual | Requires running an actual timer to completion |

**Steps:**
1. Note the current session count and total time on the Dashboard stat cards
2. Start a 1-minute session
3. Wait for the session to complete naturally (do not cancel)
4. Return to the Dashboard

**Expected result:** Session count increments by 1. Total time increases by 1 minute. Streak updates if applicable.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 3: Session Management Service

### 3.1 Seven-Second Hold-to-Confirm Button
| Field | Value |
|-------|-------|
| Phase | 3 |
| Req ID | LIFE-01 |
| Why manual | Gesture timing and haptic feedback require real device |

**Steps:**
1. From the Dashboard, tap "Take Your Tithe" (or equivalent CTA)
2. Configure a session (select apps, set duration)
3. On the confirmation screen, press and hold the confirm button
4. Observe the progress bar filling over 7 seconds
5. Release early (before 7 seconds) -- verify it cancels
6. Press and hold again for the full 7 seconds

**Expected result:** Progress bar fills linearly over 7 seconds. Early release cancels and resets. Completing the full hold starts the session. Haptic feedback fires at completion.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 3.2 End-to-End Session Flow
| Field | Value |
|-------|-------|
| Phase | 3 |
| Req ID | LIFE-01 |
| Why manual | Full UI navigation flow |

**Steps:**
1. Launch app to Dashboard
2. Tap "Take Your Tithe" to enter Setup
3. Select apps/categories to block, set duration to 1 minute
4. Hold confirm button for 7 seconds to start
5. Observe Active Session screen with countdown timer
6. Wait for timer to reach zero

**Expected result:** Flow proceeds: Dashboard -> Setup -> Active Session -> Success/Complete screen. Each transition is smooth with no crashes.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 3.3 Background/Foreground Resume
| Field | Value |
|-------|-------|
| Phase | 3 |
| Req ID | LIFE-02 |
| Why manual | Requires real app lifecycle events |

**Steps:**
1. Start a session with at least 5 minutes duration
2. Note the current remaining time
3. Press the home button (or swipe up) to background the app
4. Wait 30-60 seconds
5. Reopen Tithe from the app switcher or home screen

**Expected result:** The timer shows the correct remaining time (wall-clock accurate, not paused while backgrounded). Session state is fully intact.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 3.4 Force-Kill Resume
| Field | Value |
|-------|-------|
| Phase | 3 |
| Req ID | LIFE-02 |
| Why manual | Requires force-terminating the app process |

**Steps:**
1. Start a session with at least 10 minutes duration
2. Note the current remaining time
3. Swipe up to go to the app switcher
4. Swipe Tithe up to force-kill it
5. Wait 30-60 seconds
6. Tap the Tithe icon to relaunch

**Expected result:** The app detects the persisted session on launch, reconciles elapsed time, and resumes with the correct remaining duration. No data loss.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 3.5 Timer Reaches Zero Visually
| Field | Value |
|-------|-------|
| Phase | 3 |
| Req ID | LIFE-04 |
| Why manual | Visual transition requires real rendering |

**Steps:**
1. Start a 1-minute session
2. Watch the timer countdown on the Active Session screen
3. Observe the moment the timer reaches 0:00

**Expected result:** Timer displays 0:00 (or equivalent), then automatically transitions to the success/completion state. No manual interaction required. Shields are removed. Celebration or completion UI appears.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 4: Focus Enforcement

### 4.1 Shields Block Apps During Session
| Field | Value |
|-------|-------|
| Phase | 4 |
| Req ID | FOCUS-01 |
| Why manual | ManagedSettings shields only function on physical device |

**Steps:**
1. Start a session that blocks at least 2 specific apps (e.g., Instagram, Twitter)
2. Press home to go to the home screen
3. Tap one of the blocked apps

**Expected result:** A shield overlay appears instead of the app launching. The shield displays branded Tithe content (Court Green background, quote, etc.). The app is not accessible.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 4.2 Re-Auth Modal on 3 Strikes
| Field | Value |
|-------|-------|
| Phase | 4 |
| Req ID | FOCUS-05 |
| Why manual | Requires triggering membership revocation flow on device |

**Steps:**
1. Start a session with blocked apps
2. Trigger 3 membership revocations (the specific mechanism depends on implementation -- e.g., repeated permission check failures, or manually advancing strike count via debug tools)
3. Observe what happens after the 3rd strike

**Expected result:** After 3 strikes, membership is revoked. On next app launch, a re-authorization modal appears requiring the user to re-grant Screen Time permissions before they can start new sessions.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 5: Shield UI Branding

### 5.1 Branded Shield Renders Correctly
| Field | Value |
|-------|-------|
| Phase | 5 |
| Req ID | FOCUS-02, FOCUS-03 |
| Why manual | Shield rendering only visible on physical device |

**Steps:**
1. Start a session with at least one app blocked
2. Attempt to open the blocked app
3. Inspect the shield overlay that appears

**Expected result:**
- Background color is Court Green (#1B3A2D)
- Typography uses Cormorant Garamond
- A motivational quote from the CopyBank pool is displayed
- "Give Up" and "Stay Strong" (or equivalent) buttons are visible and functional

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

### 5.2 Shield Appears for All Token Types
| Field | Value |
|-------|-------|
| Phase | 5 |
| Req ID | FOCUS-06 |
| Why manual | Requires testing both app tokens and category tokens on device |

**Steps:**
1. Start a session blocking individual apps (app tokens)
2. Try to open a blocked app -- verify shield appears
3. End the session
4. Start a new session blocking a category (e.g., "Social Networking")
5. Try to open an app in that category -- verify shield appears

**Expected result:** Shields appear correctly for both individual app tokens and category-based tokens. The branded overlay is consistent across both types.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 7: Ledger and Pre-Launch Hardening

### 7.1 Review Notes Document Exists
| Field | Value |
|-------|-------|
| Phase | 7 |
| Req ID | INFRA-04 |
| Why manual | Documentation review, not code behavior |

**Steps:**
1. Check the project repository for App Store review notes documentation
2. Verify it contains required sections: Screen Time permission justification, Family Controls usage explanation, data handling description

**Expected result:** A review notes document exists with all required sections filled out and ready for App Store submission.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 8: Money Destinations — Savings + Investments + Charity

### 8.1 Investments Destination — Brokerage Link + ACH Credit
| Field | Value |
|-------|-------|
| Phase | 8 |
| Req ID | PAY-DEST-01 |
| Why manual | Real brokerage ACH routability + Plaid Auth + Dwolla funding-source creation can't be unit-tested |

**Context:** The Investments destination (`Screen9B_LinkAccounts` `destinationCard(.investments)`) reuses the me-to-me ACH rail — no new payments code. ACH credit to a brokerage works ONLY if the chosen account exposes routing/account numbers that Plaid Auth returns and Dwolla can build a funding source from. Brokerage **cash-management / sweep** accounts (Fidelity CMA, Schwab Bank, Robinhood spending, Wealthfront Cash) are `depository` in Plaid and work; **pure `investment` holding accounts usually do NOT.**

**Steps:**
1. Onboarding → choose "Investments" as the destination.
2. Plaid Link → connect a brokerage account in your own name. Test BOTH: a cash-management/ACH-capable account AND a pure investment account.
3. Confirm a Dwolla destination funding source is created (`dwollaDestFundingUrl` populated; `firebase functions:log` shows `createDwollaFundingSource` success).
4. Run a focus session, break early; confirm the consequence ACH credit lands in the brokerage account (sandbox first; then a small real-money smoke test pre-launch).
5. Settings → change the Investments account; confirm it re-links AND recreates the destination funding source (#65). On a non-ACH-routable choice, confirm the shown account REVERTS to the prior one + an error appears (it does not silently keep a broken account).
6. Settings → change the **Checking (source)** account; confirm it re-links AND recreates the SOURCE funding source (#74). Then run a transfer and confirm it debits the **NEW** checking account, not the old one.
7. Onboarding graceful failure: during BOTH the checking-source and the destination links, confirm the flow shows "Setting up transfers…" and only advances once the funding source succeeds; on failure it shows a retry error and does NOT advance (#69).

**Expected result:** An ACH-capable brokerage account links, the funding source is created, and the tithe credits the brokerage on early exit. A **non-ACH-routable account fails gracefully** with a clear message (not a silent dead end), ideally hinting to pick the brokerage's cash/banking account. Source and destination re-links in Settings always leave the displayed account matching the actual Dwolla funding source (no stale-account debits/credits).

- [ ] **PASS** / **FAIL** -- Notes: _______________

### 8.2 Savings Destination — Regression
**Steps:** repeat 8.1 with "Savings" selected, to confirm the original checking→savings path still works end to end.

- [ ] **PASS** / **FAIL** -- Notes: _______________

### 8.3 Charity Destination — Every.org Hand-off + Real Donation Round Trip
| Field | Value |
|-------|-------|
| Phase | 8 |
| Req ID | PAY-CHAR-01 |
| Why manual | The donation itself (card/Apple Pay in SFSafariViewController) and Every.org's real redirect round-trip cannot occur on Simulator; DEBUG mock mode masks the live path (the shipped P0 hid exactly here) |

**Context:** Added 2026-07-06 — this path previously had **no** device item despite being the path that shipped the P0. Charity moves real money out (unlike me-to-me savings), so the real-money step is founder-run with a small amount.

**Steps:**
1. Release-mode (or `TITHE_DONATION_MODE=live` DEBUG) build on device, method = A Worthy Cause, a charity selected. Start a session, break early, confirm at the exit screen.
2. Confirm the SafariView cover presents Every.org with the correct charity slug, the exact stake amount, and `success_url`/`exit_url` parameters (visible in the page URL).
3. Complete a **small real donation** (founder only). Confirm Apple Pay is offered inside the web view (device-only capability).
4. Confirm Every.org's redirect fires and the app returns **automatically** to the consequence confirmation (no manual app-switch), and the Ledger records the consequence **settled** — not owed.
5. Confirm the Every.org receipt email arrives; later, confirm disbursement on the Every.org dashboard ("1 to 3 business days" claim held).

**Expected result:** Live hand-off presents with correct URL; payment completes; `success_url` round-trip lands back in-app; ledger settles; receipt received.

- [ ] **PASS** / **FAIL** -- Notes: _______________

### 8.4 Charity — Exit, Timeout, Ledger Re-settle, Shield Teardown
| Field | Value |
|-------|-------|
| Phase | 8 |
| Req ID | PAY-CHAR-02 |
| Why manual | Real SFSafariViewController Done-button semantics, 5-minute wall-clock timeout, and Family Controls teardown require device |

**Steps:**
1. Trigger the charity hand-off (as 8.3 step 1) and tap Safari's **Done/Close without donating** → confirm the consequence records as **owed** in the Ledger, with no crash and a dignified return.
2. Trigger again and leave the donation page open past **5 minutes** → confirm the timeout auto-records **owed**.
3. From the Ledger, settle the owed charity item → confirm the same hand-off presents and a completed donation marks it **settled** (deep-link round trip from the ledger path).
4. On the early-exit confirm (step 1), verify blocked apps become accessible immediately after confirming (shield teardown fires on the charity path).

**Expected result:** Both non-payment paths resolve to owed without data loss; the ledger re-settle round-trip works; shields clear on confirm.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Phase 9: Starting Schedule (#50)

### 9.1 Onboarding — final-beat placement
| Field | Value |
|-------|-------|
| Phase | 9 |
| Req ID | SS-ONB-01 |
| Why manual | Full onboarding run + Family Controls app-selection reuse can't be sim-tested |

**Steps:**
1. Run a fresh onboarding to the end (any method). After the paywall, confirm the Starting Schedule appears as the final beat **before** the celebration screen, in the espresso theme (matches the rest of onboarding; check the top safe-area inset / notch).
2. Answer the 3 questions (timing / amount / days); confirm "Build it" stays disabled until all three are picked.
3. On the reveal, confirm the locked copy ("a place to start.") and the draft blocks (correct days, times, per-block consequence). "Make it mine" → confirm schedules appear in Settings → Focus Schedules → My Schedules, with the onboarding app selection attached, and that you land on celebration.
4. "Not now" path: confirm it skips to celebration with no schedules written.
5. Confirm you cannot navigate back into the step from celebration (no duplicate schedules).

**Expected:** the step themes correctly, gates on all 3 answers, writes correct editable schedules on accept, and is one-shot.

- [ ] **PASS** / **FAIL** -- Notes: _______________

### 9.2 Settings re-run
**Steps:** Settings → Focus Schedules → "Build a starting schedule" (light theme). Run intake → reveal → "Make it mine"; confirm new schedules are added (and editable) without disturbing existing ones. Confirm "Not now" writes nothing.

- [ ] **PASS** / **FAIL** -- Notes: _______________

---

## Summary

| Phase | Automated Tests | Manual Items | Manual Status |
|-------|----------------|--------------|---------------|
| 1 | 32 | 2 | [ ] Tested |
| 2 | 27 | 2 | [ ] Tested |
| 3 | 14 | 5 | [ ] Tested |
| 4 | 8 | 2 | [ ] Tested |
| 5 | 4 | 2 | [ ] Tested |
| 6 | 33 | 0 | N/A |
| 7 | 16 | 1 | [ ] Tested |
| 8 | 0 | 4 | [ ] Tested |
| 9 | 1 | 2 | [ ] Tested |
| **Total** | **135** | **20** | |

**Testing device:** _______________
**iOS version:** _______________
**Tester:** _______________
**Date completed:** _______________
**All items pass:** [ ] Yes / [ ] No
