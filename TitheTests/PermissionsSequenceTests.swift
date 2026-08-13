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
        XCTAssertEqual(copy.kicker, "The shield")
        XCTAssertEqual(copy.headline, "Don\u{2019}t leave it to willpower.")
        XCTAssertEqual(
            copy.sub,
            "Allow notifications so Tithe can remind you when a session is coming up, keep you on track, and let you know when your time has paid off.",
            "D6 RULED: the props-default reminders register, verbatim"
        )
        XCTAssertEqual(copy.cta, "Turn On Notifications")
        XCTAssertNil(copy.footnote,
                     "the dead register's footnote (\"No reminders. No encouragement. No streaks.\") must not resurface")
    }

    func testScreenTimeStepPinsThePropsDefaultRegister() {
        let copy = Sequence.copy(for: .screenTime)
        XCTAssertEqual(copy.kicker, "The one requirement")
        XCTAssertEqual(copy.headline, "Protect the time you set aside.")
        XCTAssertEqual(copy.sub, "Tithe uses Screen Time access to shield the apps you choose during a session")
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
                Sequence.deniedLine(for: .screenTime, screenTimeFailure: failure),
                CopyBank.ScreenTimeFailure.line(for: failure),
                "the sequence, 07b, the re-auth gate and the session-setup alert share ONE copy source per bucket — a duplicate drifts (\(failure))"
            )
        }
    }

    func testNotificationsAndHealthDeniedLinesComeFromTheBank() {
        XCTAssertEqual(
            Sequence.deniedLine(for: .notifications, screenTimeFailure: .cancelled),
            Bank.Notifications.denied
        )
        XCTAssertEqual(
            Sequence.deniedLine(for: .health, screenTimeFailure: .cancelled),
            Bank.Health.denied
        )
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
            lines.append(contentsOf: [copy.kicker, copy.headline, copy.sub, copy.cta])
            if let footnote = copy.footnote { lines.append(footnote) }
            if let notNow = copy.notNow { lines.append(notNow) }
            lines.append(Sequence.deniedLine(for: step, screenTimeFailure: .cancelled))
        }
        lines.append(contentsOf: [Bank.Done.headline, Bank.Done.sub, Bank.Done.cta, Bank.Done.footnote])
        for line in lines {
            XCTAssertFalse(line.lowercased().contains("hold"),
                           "retired vocabulary (B2) in shipped permissions copy: \"\(line)\"")
        }
    }

    // MARK: Done checklist — grant facts

    func testConnectedRowsReportGrantFacts() {
        // Fitness member, everything granted.
        XCTAssertEqual(
            Sequence.connectedRows(includesFitness: true, notificationsGranted: true, healthVerified: true),
            [
                .init(name: "Screen Time", state: "On"),
                .init(name: "Notifications", state: "On"),
                .init(name: "Apple Health", state: "On"),
            ]
        )
        // Fitness member who skipped both optional asks: the checklist says
        // so — the comp's mock ("Shield only", Health always On) never ships.
        XCTAssertEqual(
            Sequence.connectedRows(includesFitness: true, notificationsGranted: false, healthVerified: false),
            [
                .init(name: "Screen Time", state: "On"),
                .init(name: "Notifications", state: "Off"),
                .init(name: "Apple Health", state: "Off"),
            ]
        )
    }

    func testConnectedRowsOmitHealthWhenTheMemberWasNeverAsked() {
        let rows = Sequence.connectedRows(
            includesFitness: false, notificationsGranted: true, healthVerified: false
        )
        XCTAssertEqual(rows.map(\.name), ["Screen Time", "Notifications"],
                       "a row for a permission the member never saw is a fabrication — the Health row follows the same Fitness gate as the step")
    }
}

// MARK: - PermissionsRoutingTests
//
// The orphaning pins: .healthKitPriming and .notifications left the routed
// flow when their asks moved into PermissionsSequenceView (2026-08-12).
// Frozen-rawValue rule: both cases remain in the enum; FLOW position comes
// from nextScreen/previousScreen — which is exactly what these lock down,
// the same way CharityPickerRoutingTests locked the picker's insertion.
@MainActor
final class PermissionsRoutingTests: XCTestCase {

    func testFitnessPathSkipsTheOrphanedHealthPriming() {
        let state = OnboardingState()
        state.selectedMethod = .wellbeing
        state.currentScreen = .signIn

        state.advance()
        XCTAssertEqual(state.currentScreen, .fitnessConfig,
                       "fitness: signIn routes straight to fitness config — the Health ask already happened in the permissions sequence")

        state.goBack()
        XCTAssertEqual(state.currentScreen, .signIn,
                       "and Back mirrors it without landing on the orphaned .healthKitPriming")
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
