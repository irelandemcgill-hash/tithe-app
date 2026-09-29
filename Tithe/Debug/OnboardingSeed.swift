#if DEBUG
import Foundation

/// Part 2 plan 1. `-titheSeedOnboarding <OnboardingScreen case name>` puts the shipped state
/// machine on that screen (and `-titheSeedMethod future|wellbeing|cause` sets the path) so the
/// diff loop can capture a node THROUGH THE REAL ROUTE instead of the fixture router. This is a
/// second DEBUG seed seam alongside the existing `TITHE_START_SCREEN`/`TITHE_START_METHOD`
/// environment-variable override in `OnboardingState.applyDebugStartOverridesIfNeeded()`
/// (`OnboardingState.swift`); this one runs after it, so a launch that sets both wins with this
/// seed's value.
enum OnboardingSeed {
    static func screen(named name: String) -> OnboardingScreen? {
        OnboardingScreen.allCases.first { "\($0)" == name }
    }
    static func method(named name: String) -> TitheMethod? {
        switch name { case "future": return .future; case "wellbeing": return .wellbeing; case "cause": return .cause; default: return nil }
    }
    /// Step 2, Task 10 capture aid. `-titheSeedEmailSheet` (with `-titheSeedOnboarding signIn`):
    /// the sign-in screen opens G2e, the email sheet, in create mode on appear, so its disabled
    /// Continue (the glass pill at the 55% floor) can be captured without a tap. Reads and writes
    /// nothing else.
    static func opensEmailSheet(arguments: [String]) -> Bool {
        arguments.contains("-titheSeedEmailSheet")
    }

    /// Returns true when a seed was applied.
    @discardableResult
    static func apply(to state: OnboardingState, arguments: [String]) -> Bool {
        guard let name = arguments.value(after: "-titheSeedOnboarding"), let screen = screen(named: name) else { return false }
        state.isOnboardingComplete = false
        if let m = arguments.value(after: "-titheSeedMethod").flatMap(method(named:)) { state.selectedMethod = m }
        // Plan 2, Task 2 (G3/G4): the seeded route must show the SAME figure the fixture route
        // shows (`RedesignAmountFlow`'s `initialValue` reads `state.titheAmount` straight
        // through), or a seeded capture of `.amount` would diverge from `DebugScreenRouter`'s
        // `ScreenFixtures.redesignAmountInitialValue`-driven one — same reasoning as
        // `appSelectionSet(arguments:)` above, which seeds what a screen SHOWS for capture
        // rather than leaving it to whatever happened to persist.
        if screen == .amount { state.titheAmount = ScreenFixtures.redesignAmountInitialValue }
        // Plan 3, Task 4 (G13, G16): `-titheSeedCelebrationHour <0-23>` hands the celebration
        // node a drafted hour on the seeded route, the way an accepted schedule would; the
        // fixture route shows `ScreenFixtures.redesignStartHour` (7). Absent, the node renders
        // its no-draft variant (line dropped), which is also what a real "Start from nothing"
        // produces.
        if screen == .celebration, let hour = celebrationHour(arguments: arguments) { state.startingScheduleEarliestHour = hour }
        state.currentScreen = screen
        return true
    }

    // MARK: - Task 3: audit sub-flow seeding
    //
    // `RedesignAuditFlow` is a self-contained sub-flow with its own local `@State` step (not an
    // `OnboardingScreen` case), so it reads these two seeds itself rather than through
    // `apply(to:arguments:)` above. Parse-only, pure — `RedesignAuditFlow` owns the step-name
    // lookup (an unrecognized `-titheSeedAuditStep` value is simply not applied, same
    // "no crash on a bad seed" discipline `screen(named:)` establishes for `apply(to:arguments:)`).

    /// `-titheSeedAuditStep intro|platforms|ratings|commitments|noted`.
    static func auditStep(arguments: [String]) -> String? {
        arguments.value(after: "-titheSeedAuditStep")
    }

    /// `-titheSeedAuditPlatforms "Instagram,TikTok"` — comma-separated platform labels.
    /// Returns nil when the flag is absent (distinct from an explicit empty selection, which the
    /// flag cannot express and callers do not need to — the flow's own default is already empty).
    static func auditPlatforms(arguments: [String]) -> Set<String>? {
        guard let raw = arguments.value(after: "-titheSeedAuditPlatforms") else { return nil }
        return Set(raw.split(separator: ",").map(String.init))
    }

    // MARK: - Task 5: cover 1 (gateScreenTime) real-route seeding
    //
    // Cover 1 (`TitheApp.swift`'s `fullScreenCover` on the Gate 4 shell) presents when
    // `focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized`. A fresh
    // simulator already starts with Family Controls unauthorized, but
    // `FocusAuthorizationService`'s existing `#if DEBUG` env-var bypass
    // (`TITHE_SESSION_PHASE`/`TITHE_OBLIGATION_STATE`, used to walk the boot gates straight to
    // the Gate 4 shell for capture) force-authorizes as a side effect — which would hide the
    // gate this task wires. This flag is a second, narrower seed read only by
    // `FocusAuthorizationService`'s own `#if DEBUG` blocks (never by `OnboardingSeed.apply`
    // above): when present, it tells that service to leave `isAuthorized` false (or force it
    // false if the simulator's `AuthorizationCenter` happens to already report `.approved`)
    // instead of taking the usual force-true branch (Controller Ruling R16).
    static let revokedScreenTimeArgument = "-titheSeedRevokedScreenTime"

    /// Pure parser — true iff `arguments` contains the flag verbatim (no value follows it; it is
    /// a switch, not a `key value` pair like the other seeds in this file).
    static func isRevokedScreenTimeSeeded(arguments: [String]) -> Bool {
        arguments.contains(revokedScreenTimeArgument)
    }

    // MARK: - Task 3: appSelection display-count seed

    /// `-titheSeedAppSelectionSet <apps>,<categories>`: display counts for the post-pick
    /// capture. Tokens cannot be minted on a simulator; this seeds what the screen SHOWS,
    /// never what is persisted.
    static func appSelectionSet(arguments: [String]) -> (apps: Int, categories: Int)? {
        guard let raw = arguments.value(after: "-titheSeedAppSelectionSet") else { return nil }
        let parts = raw.split(separator: ",").map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == 2, let a = parts[0], let c = parts[1] else { return nil }
        return (a, c)
    }

    // MARK: - Task 3: permissions node seeding

    /// `-titheSeedPermissions <screenTime|notifications|health|done>
    /// [-titheSeedPermissionsDenied] [-titheSeedPermissionsGrants 1,1,0]`. Lets the diff loop
    /// capture any of `RedesignPermissionsFlow`'s states through the real route: the step to
    /// land on, whether the current step shows the denied line, and the three grant facts the
    /// bridge returns AND the Done rows read (`RedesignPermissionsFlow`'s own doc comment). This
    /// seed exists precisely because a simulator cannot produce a real Screen Time denial on its
    /// own — `FocusAuthorizationService.requestAuthorization()` treats the request's thrown
    /// error there as a GRANT (`FocusAuthorizationService.swift:302-307`) — so the seed fakes the
    /// denial to still walk and capture every state. An unrecognized step name (e.g. a typo) is
    /// simply not applied, the same "no crash on a bad seed" discipline `screen(named:)`
    /// establishes above.
    static func permissions(arguments: [String]) -> (step: PermissionsStep, denied: Bool, grants: (Bool, Bool, Bool))? {
        guard let name = arguments.value(after: "-titheSeedPermissions"),
              let step = PermissionsStep.allCases.first(where: { "\($0)" == name }) else { return nil }
        let denied = arguments.contains("-titheSeedPermissionsDenied")
        let grants = arguments.value(after: "-titheSeedPermissionsGrants").flatMap(parseGrants) ?? (false, false, false)
        return (step, denied, grants)
    }

    /// `"1,0,1"` -> `(true, false, true)`. Pure — nil on anything but exactly three
    /// comma-separated tokens, so a malformed value falls back to the default grants above
    /// rather than crashing the seed parse.
    private static func parseGrants(_ raw: String) -> (Bool, Bool, Bool)? {
        let parts = raw.split(separator: ",").map { $0 == "1" }
        guard parts.count == 3 else { return nil }
        return (parts[0], parts[1], parts[2])
    }

    // MARK: - Task 3 (plan 2): fitness node seeding
    //
    // `-titheSeedFitness <fitGoal|fitTarget> [-titheSeedFitnessUnit steps|calories|minutes|
    // workouts] [-titheSeedFitnessDial min,max,step,value]`. Read by `RedesignFitnessFlow`
    // itself (not by `apply(to:arguments:)` above), the same way `permissions(arguments:)` above
    // is read by `RedesignPermissionsFlow`: lets the diff loop capture either step of the real
    // fitness route, and (`-titheSeedFitnessDial`, ruling B3) override the live dial's bounds/
    // step/starting value so a seeded `fitTarget` capture can match the fixture route's
    // illustrative 500...5,000/250/1,500 numbers exactly.
    static func fitness(arguments: [String]) -> (step: RedesignFitnessStep, unit: RedesignFitnessUnit,
                                                  dial: (min: Double, max: Double, step: Double, value: Double)?)? {
        guard let stepName = arguments.value(after: "-titheSeedFitness") else { return nil }
        let step: RedesignFitnessStep
        switch stepName {
        case "fitGoal": step = .fitGoal
        case "fitTarget": step = .fitTarget
        default: return nil
        }
        let unit = arguments.value(after: "-titheSeedFitnessUnit").flatMap { RedesignFitnessUnit(rawValue: $0) } ?? .steps
        let dial = arguments.value(after: "-titheSeedFitnessDial").flatMap(parseDial)
        return (step, unit, dial)
    }

    /// `"500,5000,250,1500"` -> `(500, 5000, 250, 1500)`. Pure: nil on anything but exactly
    /// four comma-separated numeric tokens, so a malformed value simply leaves the override
    /// unapplied rather than crashing the seed parse.
    private static func parseDial(_ raw: String) -> (min: Double, max: Double, step: Double, value: Double)? {
        let parts = raw.split(separator: ",").map { Double($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == 4, let min = parts[0], let max = parts[1], let step = parts[2], let value = parts[3] else { return nil }
        return (min, max, step, value)
    }

    // MARK: - Task 4 (plan 2): charity catalogue seeding
    //
    // `-titheSeedCharityCatalogue spec`. Read by `RedesignCharityFlow` itself (not by
    // `apply(to:arguments:)` above), the same way `fitness(arguments:)` above is read by
    // `RedesignFitnessFlow`: lets a seeded `.charityPicker` capture show the five spec names
    // (`RedesignCause.allCases.map(\.row)`) instead of the live route's `Charity.curated`, so
    // it can match the fixture route's own capture byte-for-byte (ruling B5). Any other value,
    // or the flag's absence, leaves the live catalogue in place.
    static func charityCatalogue(arguments: [String]) -> Bool {
        arguments.value(after: "-titheSeedCharityCatalogue") == "spec"
    }

    // MARK: - Task 5 (plan 2): link node seeding
    //
    // `-titheSeedLink <choose|checking|consent|complete> [-titheSeedLinkOutcome linked|exited|failed]`.
    // Read by the container's `.linkAccounts` case directly (not by `apply(to:arguments:)`
    // above, which only sets the top-level `OnboardingScreen`): lets the diff loop capture any
    // of the four link-flow steps through the real route. `outcomeLinked` (default true, i.e.
    // "linked") governs what the seeded bridge's `requestLink` returns for whichever step's own
    // Continue is tapped; the step the flow LANDS ON always starts from the shipped
    // restore-from-facts shape (`RedesignLinkFlowModel.initialStep`'s own `:88-93` rule), built
    // by `RedesignLinkFlowModel.seededState(step:destination:account:)`. An unrecognized step
    // name is simply not applied, the same "no crash on a bad seed" discipline `screen(named:)`
    // establishes above.
    //
    // W-2 (whole-plan review, 2026-09-19): `failed` is the third outcome, so the FAILED state of
    // `linkChecking`/`linkConsent` is capturable through the real route. It answers `.failed`
    // carrying `CopyBank.LinkFailure.exchangeFailed` — the shipped exchange-failure line, the
    // one a member most often meets (Plaid Link itself succeeded, the token exchange did not).
    // DEBUG-only, in the seed layer: the live route reaches the same state through the live
    // bridge's real mapper, with no hook of its own.
    static func link(arguments: [String]) -> (step: LinkStep, outcomeLinked: Bool, failureLine: String?)? {
        guard let name = arguments.value(after: "-titheSeedLink") else { return nil }
        let step: LinkStep
        switch name {
        case "choose": step = .choose
        case "checking": step = .checking
        case "consent": step = .consent
        case "complete": step = .complete
        default: return nil
        }
        let seededOutcome = arguments.value(after: "-titheSeedLinkOutcome")
        let outcomeLinked = seededOutcome != "exited"
        let failureLine = seededOutcome == "failed" ? CopyBank.LinkFailure.exchangeFailed : nil
        return (step, outcomeLinked, failureLine)
    }
    // MARK: - Task 1 (plan 3): paywall node seeding
    //
    // `-titheSeedPaywall <ready|entitled|unavailable> [-titheSeedPaywallOutcome
    // subscribed|pending|cancelled|failed]`. Read by the container's `.paywall` case directly
    // (not by `apply(to:arguments:)` above), the same way `link(arguments:)` is: lets the diff
    // loop capture the paywall node through the real route over `SeededPaywallBridge`. `entry`
    // is what `prepare` returns (`ready` = products available; `entitled` = the shipped
    // already-entitled case, advances on a forward arrival; `unavailable` = the shipped
    // store-unreachable state, pill disabled); `outcome` (default `subscribed`) is what
    // `purchase` returns when the pill is tapped. An unrecognized entry name is simply not
    // applied, the same "no crash on a bad seed" discipline `screen(named:)` establishes above;
    // an unrecognized outcome falls back to the default.
    static func paywall(arguments: [String]) -> (entry: PaywallEntry, outcome: PaywallPurchaseOutcome)? {
        guard let name = arguments.value(after: "-titheSeedPaywall") else { return nil }
        let entry: PaywallEntry
        switch name {
        case "ready": entry = .ready(productsAvailable: true)
        case "entitled": entry = .entitled
        case "unavailable": entry = .ready(productsAvailable: false)
        default: return nil
        }
        let outcome: PaywallPurchaseOutcome
        switch arguments.value(after: "-titheSeedPaywallOutcome") {
        case "pending": outcome = .pending(message: ScreenFixtures.paywallPendingMessage)
        case "cancelled": outcome = .cancelled
        case "failed": outcome = .failed(message: ScreenFixtures.paywallFailedMessage)
        default: outcome = .subscribed
        }
        return (entry, outcome)
    }
    // MARK: - Task 3 (plan 3): starting schedule node seeding
    //
    // `-titheSeedSchedule <intake|reveal> [-titheSeedScheduleRows spec]
    // [-titheSeedScheduleAnswers <timing>,<amount>,<days>]`. Read by
    // `RedesignStartingScheduleFlow` itself (not by `apply(to:arguments:)` above), the same way
    // `fitness(arguments:)` is read by `RedesignFitnessFlow`: `reveal` with `spec` rows renders
    // the frame's three literal rows (`RedesignScheduleRow.draft`) so a seeded capture matches
    // the fixture route byte for byte (ruling C3); `reveal` with answers builds a REAL draft
    // through `StartingScheduleBuilder.build`, the live-route capture. Answers use the shipped
    // enums' raw values (`morning|workday|evening|lateNight`, `oneShortBlock|coupleBlocks|
    // structuredDay`, `everyDay|weekdays|weekends`); a malformed triple leaves `answers` nil.
    // An unrecognized step name is simply not applied.
    static func schedule(arguments: [String]) -> (step: StartingScheduleStep, specRows: Bool, answers: IntakeAnswers?)? {
        guard let name = arguments.value(after: "-titheSeedSchedule") else { return nil }
        let step: StartingScheduleStep
        switch name {
        case "intake": step = .intake
        case "reveal": step = .reveal
        default: return nil
        }
        let specRows = arguments.value(after: "-titheSeedScheduleRows") == "spec"
        let answers = arguments.value(after: "-titheSeedScheduleAnswers").flatMap(parseAnswers)
        return (step, specRows, answers)
    }

    /// `"morning,coupleBlocks,weekdays"` -> `IntakeAnswers`. Pure; nil on anything but three
    /// recognized raw values.
    private static func parseAnswers(_ raw: String) -> IntakeAnswers? {
        let parts = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count == 3,
              let timing = AttentionTiming(rawValue: parts[0]),
              let amount = FocusAmount(rawValue: parts[1]),
              let days = DayChoice(rawValue: parts[2]) else { return nil }
        return IntakeAnswers(timing: timing, amount: amount, days: days.coverage)
    }

    // MARK: - Task 4 (plan 3): celebration hour seed

    /// `-titheSeedCelebrationHour <0-23>`, the 24-hour value `OnboardingState
    /// .startingScheduleEarliestHour` would hold after an accepted draft. Applied by
    /// `apply(to:arguments:)` above when the seeded screen is `.celebration`. Out-of-range or
    /// non-numeric values are simply not applied.
    static func celebrationHour(arguments: [String]) -> Int? {
        guard let raw = arguments.value(after: "-titheSeedCelebrationHour"), let hour = Int(raw), (0...23).contains(hour) else { return nil }
        return hour
    }
}
#endif
