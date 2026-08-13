import XCTest
@testable import Tithe

// MARK: - PermissionsSequenceTests
//
// Pins for the flow-board permissions sequence (comp "Tithe Permissions",
// founder D-rulings 2026-08-12). What is being defended, by name:
//
//   - The STEP ORDER: Screen Time first — it is the one requirement, and the
//     comp, the board caption, and the sequence's whole chrome policy assume
//     it. A reorder dies here.
//   - The FITNESS GATE: Health is asked ONLY when the member's redirect is
//     Fitness. An unconditional Health ask dies here.
//   - The CHROME POLICY: Back and Later are hidden on step 1 — Screen Time
//     cannot be skipped. A Later on step 1 dies here.
//   - D8, VERBATIM: the Health footnote is the founder's code-true read set,
//     and it must stay in sync with `HealthKitService.readTypes` (steps,
//     active minutes, calories, workouts).
//   - D6, VERBATIM: the Notifications step ships the props-default reminders
//     register; the "no reminders / no streaks" register is dead for this
//     surface.
//   - ONE COPY SOURCE for the Screen Time denial: the sequence reads the same
//     `CopyBank.ScreenTimeFailure.line(for:)` constants as 07b, the re-auth
//     gate, and the session-setup alert. A drifting duplicate dies here.
//   - The DONE CHECKLIST reports grant facts, never the comp's mock values.
//
// Mutation table in the lane report; every kill was run, not reasoned about.
final class PermissionsSequenceTests: XCTestCase {

    private typealias Sequence = PermissionsSequence
    private typealias Bank = CopyBank.Permissions

    // MARK: Step order + fitness gate

    func testStepOrderIsScreenTimeThenNotificationsThenHealth() {
        XCTAssertEqual(
            Sequence.steps(includesFitness: true),
            [.screenTime, .notifications, .health],
            "the ruled order: Screen Time first (the one requirement), then the shield, then Health"
        )
        XCTAssertEqual(
            Sequence.steps(includesFitness: false),
            [.screenTime, .notifications],
            "without Fitness the sequence is exactly the two universal asks, in order"
        )
    }

    func testHealthStepAppearsOnlyWhenRedirectIncludesFitness() {
        XCTAssertFalse(
            Sequence.steps(includesFitness: false).contains(.health),
            "Health shows ONLY when the member sends their time to Fitness — asking everyone is the mutant"
        )
        XCTAssertEqual(
            Sequence.steps(includesFitness: true).filter { $0 == .health }.count, 1,
            "the Fitness member is asked exactly once"
        )
        XCTAssertEqual(
            Sequence.steps(includesFitness: true).last, .health,
            "and the ask comes last, after the universal steps"
        )
    }

    // MARK: Chrome policy

    func testBackAndLaterHiddenOnStepOneOnly() {
        XCTAssertFalse(Sequence.showsLater(atIndex: 0),
                       "Screen Time is mandatory — Later on step 1 is the mutant")
        XCTAssertFalse(Sequence.showsBack(atIndex: 0),
                       "the comp hides Back on step 1")
        for index in 1...2 {
            XCTAssertTrue(Sequence.showsLater(atIndex: index),
                          "Later shows on step \(index + 1)")
            XCTAssertTrue(Sequence.showsBack(atIndex: index),
                          "Back shows on step \(index + 1)")
        }
    }

    func testOnlySkippableStepsCarryNotNow() {
        XCTAssertNil(Sequence.copy(for: .screenTime).notNow,
                     "no secondary escape on the mandatory step (B10: the comp's hidden Later is the whole expression)")
        XCTAssertEqual(Sequence.copy(for: .notifications).notNow, Bank.Notifications.notNow)
        XCTAssertEqual(Sequence.copy(for: .health).notNow, Bank.Health.notNow)
    }

    /// C1 (2026-08-13 review): a `.restricted`/`.accountOrNetwork` member can
    /// NEVER grant Screen Time, so a step-1 with no exit is an unrecoverable
    /// lockout. The escape exists exactly when a denial has been recorded —
    /// never on the happy path (B10 stays founder-open).
    func testStepOneRevealsAnEscapeOnlyAfterADenialIsRecorded() {
        // Happy path: the one requirement offers no skip, anywhere.
        XCTAssertNil(Sequence.escapeLabel(for: .screenTime, recordedFailure: nil),
                     "no escape before a denial — Screen Time is the one requirement")

        // The lockout walk: step 1 with a recorded .restricted failure (the
        // supervised/MDM device) MUST offer an advance affordance.
        for failure in [FocusAuthorizationFailure.restricted, .accountOrNetwork, .cancelled, .generic] {
            XCTAssertEqual(
                Sequence.escapeLabel(for: .screenTime, recordedFailure: failure),
                Bank.ScreenTime.deniedNotNow,
                "a member whose grant can never succeed (\(failure)) must still have a way forward"
            )
        }

        // The skippable steps carry their escape unconditionally.
        XCTAssertEqual(Sequence.escapeLabel(for: .notifications, recordedFailure: nil),
                       Bank.Notifications.notNow)
        XCTAssertEqual(Sequence.escapeLabel(for: .health, recordedFailure: nil),
                       Bank.Health.notNow)
    }

    /// I3 (2026-08-13 review): Back from .appSelection re-enters the sequence
    /// at its DONE state — the reviewable checklist — never step 1, which
    /// would re-prompt permissions the member already answered.
    func testBackEntryOpensTheChecklistNotStepOne() {
        XCTAssertEqual(
            Sequence.entryState(backEntry: true, stepCount: 3),
            Sequence.EntryState(stepIndex: 2, isDone: true),
            "back entry opens the done checklist"
        )
        XCTAssertEqual(
            Sequence.entryState(backEntry: true, stepCount: 2),
            Sequence.EntryState(stepIndex: 1, isDone: true)
        )
        XCTAssertEqual(
            Sequence.entryState(backEntry: false, stepCount: 3),
            Sequence.EntryState(stepIndex: 0, isDone: false),
            "forward entry starts at step 1"
        )
    }

    // MARK: D8 — the Health footnote, verbatim

    func testHealthFootnotePinsTheD8RulingVerbatim() {
        XCTAssertEqual(
            Bank.Health.footnote,
            "Tithe reads steps, active minutes, calories, and workouts \u{2014} only what verifies your goal. Nothing else.",
            "D8 RULED verbatim — the code-true read set (HealthKitService.readTypes: stepCount, appleExerciseTime, activeEnergyBurned, workoutType). Changing either side means re-syncing both and re-ruling."
        )
        XCTAssertEqual(Sequence.copy(for: .health).footnote, Bank.Health.footnote,
                       "and the step renders the bank's line, not a copy")
    }

    // MARK: D6 — the Notifications register, verbatim

    func testNotificationsStepPinsTheD6RegisterVerbatim() {
        let copy = Sequence.copy(for: .notifications)
        // D18: the kicker is NOT rendered; the bank keeps it as the record.
        XCTAssertEqual(Bank.Notifications.kicker, "The shield")
        XCTAssertEqual(copy.headline, "Don\u{2019}t leave it to willpower.")
        XCTAssertEqual(
            copy.sub,
            "Allow notifications so Tithe can remind you when a session is coming up and let you know when your time has paid off.",
            "D6 register with D15's cut applied verbatim (the on-track notification was dropped; aspiration never ships)"
        )
        XCTAssertEqual(copy.cta, "Turn On Notifications")
        XCTAssertNil(copy.footnote,
                     "the dead register's footnote (\"No reminders. No encouragement. No streaks.\") must not resurface")
    }

    func testScreenTimeStepPinsThePropsDefaultRegister() {
        let copy = Sequence.copy(for: .screenTime)
        // D18: the kicker is NOT rendered; the bank keeps it as the record.
        XCTAssertEqual(Bank.ScreenTime.kicker, "The one requirement")
        XCTAssertEqual(copy.headline, "Protect the time you set aside.")
        XCTAssertEqual(copy.sub, "Tithe uses Screen Time access to shield the apps you choose during a session.")
        XCTAssertEqual(copy.cta, "Allow Screen Time Access")
        XCTAssertEqual(
            copy.footnote,
            "Your information is confidential and protected by Apple. All of your information will stay on your iPhone."
        )
    }

    // MARK: Denied lines — one copy source per step

    func testScreenTimeDeniedLineReusesTheFailureBank() {
        for failure in [FocusAuthorizationFailure.cancelled, .restricted, .accountOrNetwork, .generic] {
            XCTAssertEqual(
                Sequence.deniedLine(for: .screenTime(failure)),
                CopyBank.ScreenTimeFailure.line(for: failure),
                "the sequence, 07b, the re-auth gate and the session-setup alert share ONE copy source per bucket — a duplicate drifts (\(failure))"
            )
        }
    }

    func testNotificationsAndHealthDeniedLinesComeFromTheBank() {
        XCTAssertEqual(Sequence.deniedLine(for: .notifications), Bank.Notifications.denied)
        XCTAssertEqual(Sequence.deniedLine(for: .health), Bank.Health.denied)
    }

    // MARK: B2 — retired vocabulary tripwire

    /// "hold" is retired product language (B2). The comp's STEPS fallbacks
    /// carried it three times on this surface; none of them shipped. This
    /// sweeps every line the sequence can render so it cannot creep back in
    /// a copy edit.
    func testRetiredHoldVocabularyStaysOutOfTheSequence() {
        var lines: [String] = []
        for step in Sequence.steps(includesFitness: true) {
            let copy = Sequence.copy(for: step)
            lines.append(contentsOf: [copy.headline, copy.sub, copy.cta])
            if let footnote = copy.footnote { lines.append(footnote) }
            if let notNow = copy.notNow { lines.append(notNow) }
            if let escape = Sequence.escapeLabel(for: step, recordedFailure: .cancelled) {
                lines.append(escape)
            }
        }
        for failure in [FocusAuthorizationFailure.cancelled, .restricted, .accountOrNetwork, .generic] {
            lines.append(Sequence.deniedLine(for: .screenTime(failure)))
        }
        lines.append(Sequence.deniedLine(for: .notifications))
        lines.append(Sequence.deniedLine(for: .health))
        lines.append(contentsOf: [
            Bank.Done.kicker, Bank.Done.headline, Bank.Done.sub, Bank.Done.cta, Bank.Done.footnote,
            Bank.Vignette.notificationTitle, Bank.Vignette.notificationBody, Bank.Vignette.healthCaption,
        ])
        for line in lines {
            XCTAssertFalse(line.lowercased().contains("hold"),
                           "retired vocabulary (B2) in shipped permissions copy: \"\(line)\"")
        }
    }

    // MARK: Done checklist — grant facts

    func testConnectedRowsReportGrantFacts() {
        // Fitness member, everything granted.
        XCTAssertEqual(
            Sequence.connectedRows(
                includesFitness: true, screenTimeGranted: true,
                notificationsGranted: true, healthVerified: true
            ),
            [
                .init(name: "Screen Time", granted: true),
                .init(name: "Notifications", granted: true),
                .init(name: "Apple Health", granted: true),
            ]
        )
        // Fitness member who escaped step 1 (C1) and skipped both optional
        // asks: the checklist says so — the comp's mock ("Shield only",
        // Health always On, everything checked) never ships.
        XCTAssertEqual(
            Sequence.connectedRows(
                includesFitness: true, screenTimeGranted: false,
                notificationsGranted: false, healthVerified: false
            ),
            [
                .init(name: "Screen Time", granted: false),
                .init(name: "Notifications", granted: false),
                .init(name: "Apple Health", granted: false),
            ]
        )
    }

    /// I1 (2026-08-13 review): a row rendered from a revoked or never-granted
    /// state says Off and carries `granted == false` — the flag the view keys
    /// the check glyph off, so an Off row can never wear the skye check.
    /// Hardcoding any row On (the old Screen Time row) dies here.
    func testRevokedPermissionRowShowsOffWithNoCheck() {
        let rows = Sequence.connectedRows(
            includesFitness: true, screenTimeGranted: false,
            notificationsGranted: true, healthVerified: false
        )
        XCTAssertEqual(rows[0].state, "Off",
                       "Screen Time reports the live authorization fact, never a hardcoded On")
        XCTAssertFalse(rows[0].granted)

        // The state word and the glyph fact can never disagree, on any row
        // in any combination.
        for fitness in [true, false] {
            for st in [true, false] {
                for notif in [true, false] {
                    for health in [true, false] {
                        for row in Sequence.connectedRows(
                            includesFitness: fitness, screenTimeGranted: st,
                            notificationsGranted: notif, healthVerified: health
                        ) {
                            XCTAssertEqual(row.state == "On", row.granted,
                                           "\(row.name): state \(row.state) disagrees with granted \(row.granted)")
                        }
                    }
                }
            }
        }
    }

    func testConnectedRowsOmitHealthWhenTheMemberWasNeverAsked() {
        let rows = Sequence.connectedRows(
            includesFitness: false, screenTimeGranted: true,
            notificationsGranted: true, healthVerified: false
        )
        XCTAssertEqual(rows.map(\.name), ["Screen Time", "Notifications"],
                       "a row for a permission the member never saw is a fabrication — the Health row follows the same Fitness gate as the step")
    }

    /// Done-state register record. D18 RULED (2026-08-13): kickers are not
    /// rendered on any of the four states — the kicker pin here guards the
    /// bank RECORD, not a rendering.
    func testDoneRegisterPinsThePropsDefaults() {
        XCTAssertEqual(Bank.Done.kicker, "Ready")
        XCTAssertEqual(Bank.Done.headline, "That is everything Tithe needs.")
        XCTAssertEqual(Bank.Done.sub, "Set your session. Set your redirect. Begin.")
        XCTAssertEqual(Bank.Done.cta, "Set the terms")
        XCTAssertEqual(Bank.Done.footnote, "You can change any of this later in Settings.")
    }
}

// MARK: - PermissionsRoutingTests
//
// The orphaning pins: .healthKitPriming and .notifications left the routed
// flow when their asks moved into PermissionsSequenceView (2026-08-12).
// Frozen-rawValue rule: both cases remain in the enum; FLOW position comes
// from nextScreen/previousScreen — which is exactly what these lock down,
// the same way CharityPickerRoutingTests locked the picker's insertion.
// D14 (2026-08-13) moved the sequence's POSITION — it now sits after the
// manifesto, and the method branch begins at .appSelection — but neither
// orphaning reversed; the pins here are updated to the D14 neighborhood.
// The full-spine walks live in ResequenceRoutingTests (ManifestoTests.swift).
@MainActor
final class PermissionsRoutingTests: XCTestCase {

    /// I3: Back from app selection lands on the sequence's slot (where the
    /// view's entry-state logic opens the DONE checklist — pinned in
    /// testBackEntryOpensTheChecklistNotStepOne). Named-case contract, no
    /// longer rawValue arithmetic.
    func testBackFromAppSelectionReturnsToThePermissionsSlot() {
        let state = OnboardingState()
        state.currentScreen = .appSelection

        state.goBack()
        XCTAssertEqual(state.currentScreen, .familyControls)
        XCTAssertTrue(state.lastNavigationWasBack,
                      "the back flag is what the sequence reads to open at DONE")
    }

    func testFitnessPathSkipsTheOrphanedHealthPriming() {
        // D14: the method branch begins at .appSelection (it lived at .signIn
        // until the re-sequencing moved the threshold ahead of permissions).
        let state = OnboardingState()
        state.selectedMethod = .wellbeing
        state.currentScreen = .appSelection

        state.advance()
        XCTAssertEqual(state.currentScreen, .fitnessConfig,
                       "fitness: app selection routes straight to fitness config — the Health ask already happened in the permissions sequence")

        state.goBack()
        XCTAssertEqual(state.currentScreen, .appSelection,
                       "and Back mirrors it without landing on the orphaned .healthKitPriming (or the pre-D14 .signIn)")
    }

    func testEveryPathLandsOnThePaywallPastTheOrphanedNotifications() {
        let table: [(TitheMethod, OnboardingScreen)] = [
            (.future, .linkAccounts),
            (.wellbeing, .fitnessConfig),
            (.cause, .charityPicker),
        ]
        for (method, lastSetupScreen) in table {
            let state = OnboardingState()
            state.selectedMethod = method
            state.currentScreen = lastSetupScreen

            state.advance()
            XCTAssertEqual(state.currentScreen, .paywall,
                           "\(method): \(lastSetupScreen) routes to the paywall — the Notifications ask already happened in the permissions sequence")

            state.goBack()
            XCTAssertEqual(state.currentScreen, lastSetupScreen,
                           "\(method): Back from the paywall returns to \(lastSetupScreen), never to the orphaned .notifications (whose defensive advance would bounce forward)")
        }
    }
}
