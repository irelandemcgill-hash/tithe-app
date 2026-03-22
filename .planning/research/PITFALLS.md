# Domain Pitfalls

**Domain:** iOS focus/productivity app with financial consequences (Family Controls + Plaid + HealthKit)
**Researched:** 2026-03-22
**Milestone scope:** Adding focus enforcement, session persistence, and financial transactions to existing app

---

## Critical Pitfalls

Mistakes that cause rewrites or major shipping blockers.

---

### Pitfall 1: ApplicationToken Invalidation (Shield Logic Breaks Silently)

**What goes wrong:** iOS periodically invalidates and replaces `ApplicationToken` values — the tokens that identify blocked apps across `ManagedSettings`, `ShieldConfigurationDataSource`, and `ShieldActionDelegate`. Your app stores tokens from `FamilyActivityPicker`, persists them to App Group UserDefaults, and wires them into the shield extension. Then iOS regenerates fresh tokens for the same apps, the stored tokens become stale, and the shield extension receives unknown token values it cannot map to any blocking context. Result: shield screens show the wrong UI, wrong copy, or fall back to blank/default state.

**Why it happens:** Apple does not document when or why token regeneration occurs. It has been confirmed to happen after iOS updates (e.g., iOS 17.5.1), after system reboots, and spontaneously without any apparent trigger. Multiple production app developers (ScreenZen, Jomo, Opal, one sec) have confirmed this independently.

**Consequences:** The entire blocking loop silently breaks for affected users. Users get blocked as expected but see the wrong shield UI, wrong reason text, or no brand customization. Worse, the `ShieldActionDelegate` receives the unknown token and cannot determine what to do on the "I need a break" action — potentially blocking the consequence trigger.

**Warning signs:**
- TestFlight users report "blocked app shows weird screen" or "app doesn't know why it's blocked"
- Token equality checks in `ShieldConfigurationDataSource.configuration(shielding:in:)` return false for all stored tokens
- Users report needing to re-select their blocked apps to restore functionality

**Prevention:**
- Never assert that a received token will match stored tokens. Write a defensive fallback path in `ShieldConfigurationDataSource` that returns a valid branded `ShieldConfiguration` even when the token is completely unknown.
- Implement a "re-authorize" flow: if token mismatch is detected, prompt user to re-open `FamilyActivityPicker` and reselect apps. This regenerates fresh tokens that match the system's current set.
- Log all token identity mismatches to detect degradation in production.
- Do not use token identity as the sole signal for "which session is active." Store session metadata separately (session ID, start time, consequence type) and look it up by session state, not by token.

**Phase:** Focus enforcement implementation phase — build defensively from the start, not as a hotfix.

---

### Pitfall 2: Family Controls Authorization Is User-Revocable at Any Time

**What goes wrong:** Individual authorization (the mode used by self-control apps, not parental control apps) can be revoked by the user in Settings with only a Face ID / Touch ID prompt — no separate Screen Time passcode is required. A user who wants to break focus early can simply go to Settings, disable the permission for Tithe, and all shields drop immediately. The `DeviceActivityMonitor` extension also stops firing.

**Why it happens:** Apple's individual authorization (`AuthorizationCenter.shared.requestAuthorization(for: .individual)`) is designed to be fully user-controlled. Unlike the family/parental flow where a parent controls a child's device, individual auth has no mechanism for one party to lock another out. Apple has not addressed this since the API shipped in iOS 16, and it remains unresolved as of iOS 26.3 beta.

**Consequences:** The financial consequence mechanism — the entire product differentiator — can be bypassed by any user who knows to check Settings. A motivated user can exit focus, avoid the Plaid transfer, and suffer no consequence. This is not a theoretical edge case; it is the obvious first thing a user trying to cheat will discover.

**Warning signs:**
- No warning signs at build time — this is a fundamental API limitation
- Session ends unexpectedly without the `DeviceActivityMonitor.intervalDidEnd` callback firing

**Prevention:**
- Frame the consequence in onboarding as a commitment device, not a technical lock. Tithe's brand voice ("Higher Self") and pledge framing already positions this correctly — lean into it rather than fighting the technical limitation.
- Detect authorization revocation by observing `AuthorizationCenter.shared.authorizationStatus` changes via Combine. When authorization drops to `.notDetermined`, treat this as an early session exit and trigger the consequence.
- Show a clear consequence warning during onboarding: "If you disable Tithe's permissions during a session, your tithe activates immediately."
- Accept that this app is a commitment tool relying on user intent, not a technical enforcement cage. The Plaid sandbox constraint (no actual transfers in v1) makes this acceptable for launch.

**Phase:** Focus enforcement phase AND onboarding copy pass.

---

### Pitfall 3: DeviceActivityMonitor Extension Cannot Write Data Back to the Main App

**What goes wrong:** Developers commonly assume that because App Groups allow shared UserDefaults between targets, the `DeviceActivityMonitor` extension can write session-end data (elapsed time, whether focus was broken, final state) back to the host app. It cannot. Apple intentionally blocks this for privacy reasons — the extension is sandboxed specifically to prevent sensitive usage data from leaking out of the extension process. `UserDefaults.synchronize()` inside the extension is a no-op by design.

**Why it happens:** The `DeviceActivityMonitor` extension runs in a separate process with restricted IPC. Apple's DTS has confirmed: "That's the intended behavior. For privacy reasons, device activity extensions are not allowed to pass sensitive user information out of the extension processes."

**Consequences:** Session state that needs to flow from extension to main app — "did the user exit early?", "which consequence should fire?", "how much focus time was completed?" — cannot be written by the extension and read by the app in the normal sense. Developers who build this naively will find it works in Simulator but fails on device.

**Warning signs:**
- Code works in Simulator but session end events don't trigger in host app on device
- UserDefaults values written inside extension are not visible in host app after extension terminates

**Prevention:**
- The extension CAN read from shared App Group UserDefaults (main app writes, extension reads). Design data flow in one direction: main app writes session configuration TO the extension; extension reads it on `intervalWillStart` / `eventDidReachThreshold`.
- For consequence triggering: the extension fires `intervalDidEnd`. At that point, the main app should already be handling the consequence based on session state it wrote before the session started (target duration, consequence type, amount). The extension just acts as the clock/trigger.
- Do not attempt to write session telemetry from the extension. Record completion state in the main app when it resumes foreground after the session ends.
- Test exclusively on physical device, not Simulator, for all DeviceActivity behavior.

**Phase:** Focus enforcement phase — architect data flow before writing any extension code.

---

### Pitfall 4: UserDefaults Prewarming Data Loss (Silent Streak/Session Reset)

**What goes wrong:** iOS occasionally prelaunches apps after device reboot before the first unlock (prewarming). At this point, UserDefaults is encrypted and returns default values — zeros, nils, empty strings — rather than stored values. If the app reads streak count or session history during prewarming and writes those defaults back as authoritative values, it permanently destroys user data. A user with a 60-day streak wakes up to find it reset to 0.

**Why it happens:** Apple started encrypting UserDefaults as a security measure. During prewarming (before first device unlock), the encryption keys are unavailable. iOS returns default values silently with no error. The bug was partially addressed in iOS 18 (later accesses update from file cache) but iOS 17 is still fully affected.

**Consequences:** Irreversible data loss for users on iOS 17. The app cannot distinguish "user has no streak" from "UserDefaults was unreadable at launch time." Any write after a zero-read bakes the loss in permanently.

**Warning signs:**
- User reports streak or session count randomly resetting after a reboot
- Crash logs show launch immediately after device boot before first unlock
- `UIScene.connectionOptions` show no user activity — clean cold launch

**Prevention:**
- Never write UserDefaults during app launch without first verifying the value is non-default (or explicitly fresh). Add a `hasLaunchedBefore` sentinel key: if it reads false on a device that should have data, you are in a prewarming state.
- Add a guard: if `UIApplication.shared.isProtectedDataAvailable` returns false, defer any UserDefaults reads until the `UIApplicationProtectedDataDidBecomeAvailable` notification fires.
- For session-critical data (streak count, total sessions, focus hours), consider migrating to SwiftData or Core Data with `.completeFileProtection` — but for v1, the `isProtectedDataAvailable` guard is the minimum viable fix.
- This is the specific risk flagged in PROJECT.md under "UserDefaults as primary persistence — ⚠️ Revisit."

**Phase:** Session persistence phase — implement the protection guard before writing any session data.

---

## Moderate Pitfalls

---

### Pitfall 5: App Store Review May Scrutinize the Financial Consequence Mechanism

**What goes wrong:** Apps that initiate financial transfers — even with explicit user consent — face elevated App Store scrutiny under Guideline 3.2.1(viii), which requires apps offering financial services to be submitted by the financial institution performing the service. Tithe is not a bank. The Plaid integration facilitates bank transfers initiated by a non-bank developer. A reviewer who characterizes Tithe as a "financial services app" rather than a "productivity app with user-authorized transfers" may reject it on these grounds.

**Why it happens:** The guideline is written for apps like lending marketplaces and investment platforms, but the language is broad. Apple reviewers are not always consistent in how they apply it. The financial consequence feature is genuinely novel and may not fit neatly into any reviewer's prior experience.

**Warning signs:**
- Rejection citing Guideline 3.2.1(viii) or 5.1.1(ix) (apps in regulated fields must be submitted by legal entity)
- Review held for extended period with no response — reviewer may be seeking guidance from their team
- Request for additional documentation about financial operations

**Prevention:**
- In App Store Review Notes, proactively describe the architecture: "Users authorize a one-time bank transfer to their own savings account or a charity as part of a voluntary productivity commitment. Tithe does not hold funds, does not offer financial advice, and does not provide financial services. Transfers are user-initiated via Plaid's bank linking SDK."
- The v1 constraint of Plaid sandbox (no real transfers) actually reduces this risk for the initial submission. Make clear in review notes that financial features are in sandbox/demo mode.
- Frame the app category as "Productivity" not "Finance" in App Store metadata.
- Have Terms of Service explicitly state users are initiating transfers on their own behalf.
- If rejected, appeal with the architecture explanation. One appeal per build — use it carefully.

**Phase:** App Store submission phase — write review notes before first submission.

---

### Pitfall 6: ManagedSettings Shield Not Refreshing for Foreground Apps

**What goes wrong:** If the main app applies a `ManagedSettingsStore` shield to an app that is currently in the foreground (i.e., the user opened Instagram, then immediately starts a focus session in Tithe while Instagram is visible), the shield overlay does not appear until the user closes and re-opens Instagram. The `ShieldConfigurationDataSource` is not triggered for already-running foreground apps.

**Why it happens:** The shield mechanism intercepts app launch, not app runtime. An already-running process is not re-checked against the shield store until it next attempts to come to foreground from the background.

**Consequences:** Users who start a session while a to-be-blocked app is open can continue using it indefinitely during that session — completely defeating the blocking mechanism.

**Warning signs:**
- QA test: block Instagram, verify Instagram is running in foreground before session start, start session — Instagram remains fully usable

**Prevention:**
- After applying shields, use `UIApplication.shared.open()` to force-navigate back to Tithe (or home screen), preventing the user from switching directly to a now-shielded app.
- In the session start flow, display a clear "switching to home screen" step as part of the session initiation UX — frame it as "Tithe is now active" rather than an abrupt redirect.

**Phase:** Focus enforcement phase — include this in QA checklist.

---

### Pitfall 7: DeviceActivity Schedule Precision Is Not Millisecond-Accurate

**What goes wrong:** `DeviceActivitySchedule` uses `DateComponents` for its `intervalStart` and `intervalEnd`. Developers building a "focus session for exactly 25 minutes" expect `intervalDidEnd` to fire at exactly T+25m. In practice, callback delivery can be delayed by 30-60 seconds depending on system state. If consequence logic depends on the session ending at the exact scheduled time, small delays cause incorrect behavior (e.g., the app believes the session is still active when the timer UI has already elapsed).

**Why it happens:** The system batches and coalesces background extension callbacks for battery efficiency. Extensions are not guaranteed real-time delivery.

**Prevention:**
- Use the in-app timer (or `TimelineView`) as the user-visible countdown. Treat `DeviceActivitySchedule` as the enforcement mechanism, not the precise timer.
- Store the session start timestamp and target duration. When the app comes to foreground, recompute elapsed time from the stored start timestamp rather than relying on the DeviceActivity callback timing.
- Add a 60-second grace buffer: if the app comes to foreground within 60 seconds after scheduled end and the monitor hasn't fired yet, do not trigger the consequence — wait for the `intervalDidEnd` callback.

**Phase:** Focus enforcement phase.

---

### Pitfall 8: OnboardingState as God Object Creates Cascade Failures

**What goes wrong:** `OnboardingState` currently manages screen navigation, tithe configuration, AND persistence. When session data is added to this object (streak, total sessions, session preferences), it becomes a single point of failure with unbounded scope. A bug in session persistence logic can break onboarding navigation. A navigation state bug can corrupt persisted session data. Adding Family Controls authorization state here compounds the blast radius.

**Why it happens:** This pattern is documented in CONCERNS.md as a known risk. Adding more responsibilities to an existing god object is the path of least resistance under time pressure.

**Warning signs:**
- Any change to session persistence requires reading the entire `OnboardingState` flow to understand side effects
- A bug in one screen breaks unrelated functionality

**Prevention:**
- Extract session data into a dedicated `SessionStore` ObservableObject before adding new persistence in this milestone.
- `OnboardingState` should own: onboarding navigation state and tithe configuration (bank/charity/health).
- `SessionStore` should own: current session state, streak, historical stats, session preferences from Screen6.
- Both can use App Group UserDefaults — but as separate, scoped stores, not one monolithic object.

**Phase:** Session persistence phase — extract before building, not after.

---

## Minor Pitfalls

---

### Pitfall 9: @AppStorage Reading Inside DeviceActivityMonitor Crashes on iOS 17

**What goes wrong:** Using `@AppStorage` to read shared UserDefaults values inside the `DeviceActivityMonitor` extension causes crashes on iOS 17. Writing is fine. Reading via `@AppStorage` inside an extension callback triggers: "Using kCFPreferencesAnyUser with a container is only allowed for System Containers."

**Prevention:** Use `UserDefaults(suiteName: "group.your.app.group")` directly for reads inside extension code. Never use `@AppStorage` in extension targets.

**Phase:** Focus enforcement phase.

---

### Pitfall 10: DeviceActivityReportExtension Info.plist / NSExtensionPrincipalClass Conflict

**What goes wrong:** `DeviceActivityReportExtension` built without `NSExtensionPrincipalClass` in Info.plist runs fine locally but cannot be uploaded to App Store Connect. Adding the key enables upload but breaks local device installation. This is a known Apple bug with no clean resolution.

**Prevention:** Tithe currently has `DeviceActivityMonitorExtension` (not a Report extension). If a Report extension is ever added, be aware of this conflict and plan for it. Defer Report extensions until the bug is resolved upstream.

**Phase:** N/A unless Report extension is added.

---

### Pitfall 11: Plaid LinkKit Requires Regular Updates or SDK Goes Out of Support

**What goes wrong:** Plaid recommends updating LinkKit at least quarterly. SDK versions are only supported for two years; with each major release, prior versions are deprecated. An app that ships with v5.6.1 and is not maintained will eventually fail to connect to Plaid's backend as the old SDK version is sunset.

**Prevention:** Pin the Plaid SPM dependency to a minor version range (not exact), and establish a quarterly update cadence. Test Plaid Link on physical device after every SDK update — the sandbox environment behaves differently than Simulator.

**Phase:** Post-launch maintenance concern. Note in handoff documentation.

---

### Pitfall 12: Family Controls Entitlement Requires All Extension Targets Separately

**What goes wrong:** Developers discover that after the main app's Family Controls entitlement is approved, their extension targets (ShieldConfigurationExtension, DeviceActivityMonitorExtension) also require separate entitlement approval. This blocks TestFlight distribution even when the main app is approved.

**Warning signs:** Main app entitlement shows "Approved" but extension submissions remain stuck on "Submitted."

**Prevention:** When the Family Controls entitlement is approved for the main app, immediately verify all extension bundle IDs are also listed in the approval. If not, proactively contact Apple Developer Support to add them — do not wait for a TestFlight rejection to discover the gap.

**Phase:** Immediately upon entitlement approval.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Session data persistence | UserDefaults prewarming data loss (Pitfall 4) | `isProtectedDataAvailable` guard on launch |
| Session data persistence | God object cascade failures (Pitfall 8) | Extract `SessionStore` before adding data |
| Focus enforcement wiring | ApplicationToken invalidation (Pitfall 1) | Defensive unknown-token fallback in shield extension |
| Focus enforcement wiring | Extension data sandboxing (Pitfall 3) | Design one-directional data flow before coding |
| Focus enforcement wiring | Authorization revocation bypass (Pitfall 2) | Observe auth status changes, trigger consequence on revoke |
| Focus enforcement wiring | Foreground app not shielded (Pitfall 6) | Force home screen navigation on session start |
| Focus enforcement wiring | `@AppStorage` crash in extension on iOS 17 (Pitfall 9) | Use raw `UserDefaults(suiteName:)` in extension |
| Shield UI branding | Token mismatch after iOS update (Pitfall 1) | Always return valid ShieldConfiguration for unknown tokens |
| App Store submission | Financial consequence scrutiny (Pitfall 5) | Proactive review notes, sandbox-mode framing |
| App Store submission | Entitlement coverage for extensions (Pitfall 12) | Verify all extension bundle IDs on entitlement approval |

---

## Sources

- [Apple's Screen Time API has some major issues — riedel.wtf (2024)](https://riedel.wtf/state-of-the-screen-time-api-2024/)
- [A Developer's Guide to Apple's Screen Time APIs — Medium (Julius Brussee)](https://medium.com/@juliusbrussee/a-developers-guide-to-apple-s-screen-time-apis-familycontrols-managedsettings-deviceactivity-e660147367d7)
- [Screen time API can be disabled easily — Apple Developer Forums](https://developer.apple.com/forums/thread/727291)
- [Setting values in UserDefaults in DeviceActivityMonitor — Apple Developer Forums](https://developer.apple.com/forums/thread/728044)
- [Device Activity monitor extension data — Apple Developer Forums](https://developer.apple.com/forums/thread/805859)
- [Shield Customisation Not Applying — Apple Developer Forums](https://developer.apple.com/forums/thread/725168)
- [UserDefaults and @AppStorage crashes — Apple Developer Forums](https://developer.apple.com/forums/thread/743175)
- [Beware UserDefaults: a tale of hard to find bugs, and lost data — Christian Selig (2024)](https://christianselig.com/2024/10/beware-userdefaults/)
- [Best iOS Data Storage Options 2025 — Level Up Coding](https://medium.com/@himalimarasinghe/best-ios-data-storage-options-2025-userdefaults-swift-data-realm-keychain-more-111e9c85672b)
- [App rejected — financial services requirement — Apple Developer Forums](https://developer.apple.com/forums/thread/118805)
- [App Store Review Guidelines — Apple Developer](https://developer.apple.com/app-store/review/guidelines/)
- [Plaid Link iOS Documentation](https://plaid.com/docs/link/ios/)
- [SwiftUI app lifecycle: issues with ScenePhase — Jesse Squires (2024)](https://www.jessesquires.com/blog/2024/06/29/swiftui-scene-phase/)
- [Efficiency awaits: Background tasks in SwiftUI — WWDC22](https://developer.apple.com/videos/play/wwdc2022/10142/)
