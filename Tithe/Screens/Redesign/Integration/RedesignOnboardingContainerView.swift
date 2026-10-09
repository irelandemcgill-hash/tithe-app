import SwiftUI

/// Part 2 plan 1. Same state machine as `OnboardingContainerView` (`OnboardingState.currentScreen`),
/// redesign screens for the nodes this plan wires, the SHIPPED view for every other case
/// (fallback parity pinned by `RedesignOnboardingContainerPinTests`). Reached only behind
/// `REDESIGN_ENABLED` (Gate 1, `TitheApp.swift`).
struct RedesignOnboardingContainerView: View {
    @EnvironmentObject var state: OnboardingState
    @EnvironmentObject var authService: AuthService
    // Plan 1b, Task 3: the three permission services `PermissionsSequenceView` reaches
    // (`Tithe/Screens/PermissionsSequenceView.swift:390-392`), injected by Gate 1's modifier
    // chain (`TitheApp.swift` ~:461-471) under the same names. Consumed by
    // `RedesignPermissionsFlow`'s `init` below (`.familyControls`), not by this view directly.
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var healthKitService: HealthKitService
    // Plan 2, Task 4 (G15, ruling B5). Gate 1's modifier chain (`TitheApp.swift`
    // `.environmentObject(donationService)`) already carries this — the shipped
    // `Screen9C_CharityPicker` reads it the same way (`Screen6_Redirect.swift:156`).
    // Consumed by the `.charityPicker` case below, to perform the shipped screen's second
    // write (`donationService.selectCharity(charity)`) alongside `state.selectedCharity`.
    @EnvironmentObject var donationService: DonationService
    // PROPOSAL (plan 3, Task 2): Gate 1's modifier chain already carries this
    // (`TitheApp.swift` `.environmentObject(subscriptionService)`; the shipped `Screen13_Paywall`
    // reads it the same way). Consumed by the `.paywall` case below through `PaywallLiveBridge`.
    @EnvironmentObject var subscriptionService: SubscriptionService
    // Plan 3, Task 3 (G10; ruling C2). The shipped `StartingScheduleFlowView.acceptAll`
    // (`:207-226`) writes through the SwiftData context and `ScheduleService`, and builds its
    // signal from `AuditService`; Gate 1's modifier chain already injects both services
    // (`TitheApp.swift` `.environmentObject(auditService)`, `.environmentObject(scheduleService)`)
    // and the root's `.modelContainer` supplies the context. Consumed by the `.startingSchedule`
    // case below, which performs the shipped writes in the shipped order.
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var scheduleService: ScheduleService
    @EnvironmentObject var auditService: AuditService
    // Plan 3, Task 4 (G14; ruling C5): the shipped `Screen14_Celebration` success haptic
    // (`:150-153`), fired once, guarded against a re-appearance the same way.
    @State private var didFireCelebrationHaptic = false
    /// G2e, opened from the threshold's quiet pill (ruling 7; plan 2026-09-28-email-sign-in).
    @State private var showEmailSheet = false
    @State private var emailSheetMode: EmailAuthRegister.Mode = .create
    // Part 2 plan 2, Task 6 (staged proposal on `proposal/link-accounts-live-bridge`, this
    // branch only). Gate 1's modifier chain (`TitheApp.swift` `.environmentObject(bankService)`)
    // already carries this, the same instance the shipped `Screen9B_LinkAccounts` reads.
    // Consumed by the `.linkAccounts` case below to construct `LinkAccountsLiveBridge`.
    @EnvironmentObject var bankService: BankConnectionService

    /// Part 2 plan 2, Task 6 (staged proposal, this branch only). Holds the live bridge's
    /// identity stable across body re-evaluations: `linkAccountsLiveBridge()` below returns the
    /// SAME instance every render (constructing one only the first time it is called), so
    /// `RedesignLinkFlow`'s `@StateObject` model and the `.sheet` this container hands it are
    /// always driven by the one bridge, never a fresh throwaway one a later render would
    /// silently replace it with.
    @State private var linkAccountsLiveBridgeBox = LinkAccountsLiveBridgeBox()

    var body: some View {
        Group {
            switch state.currentScreen {
            case .manifesto:
                // A back from How it works re-enters at beat 5, where the member left (addendum 67).
                ManifestoScreen(onComplete: { state.advance() },
                                initialBeat: ManifestoScreen.entryBeat(afterBack: state.lastNavigationWasBack))
            case .thesis:
                ThesisScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .problem:
                ProblemScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .tagline:
                TaglineScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .intent:
                Screen5_Intent()                                   // orphaned in the shipped flow; parity
            case .howItWorks:
                HowItWorksScreen(primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .redirect:
                // U-2 (UX audit 2026-09-20): `ForkScreen`'s init now accepts `backAction`
                // (`ForkScreen.swift`), wired here like every neighbouring case — the back
                // arrow previously did nothing (the property's no-op default, never passed).
                ForkScreen(initialSelection: state.selectedMethod.map(RedesignPathMapping.path(for:)),
                           primaryAction: { path in state.selectedMethod = RedesignPathMapping.method(for: path); state.advance() },
                           backAction: { state.goBack() })
            case .pathConcrete:
                PathConcreteScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                                   primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .theDeal:
                TheDealScreen(path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                              primaryAction: { state.advance() }, backAction: { state.goBack() })
            case .algorithmAudit:
                RedesignAuditFlow(onComplete: { state.advance() }, onSkip: { state.skipAlgorithmAudit() }, onBack: { state.goBack() })
            case .familyControls:
                // Plan 1b, Task 3. `RedesignPermissionsFlow` owns the model that drives
                // `PermissionsScreen` from real permission outcomes (request, denial, Health
                // by path, Done rows derived from the services' own facts). `includesHealth`
                // mirrors the shipped `PermissionsSequence.steps(includesFitness:)` gate —
                // Health only on the Fitness path (ruling R18) —
                // `state.selectedMethod == .wellbeing` is the same condition
                // `RedesignPathMapping` and the rest of this container already use for it.
                RedesignPermissionsFlow(onComplete: { state.advance() }, focus: focusAuthService, health: healthKitService,
                                        includesHealth: state.selectedMethod == .wellbeing)
            case .appSelection:
                RedesignAppSelectionFlow(onComplete: { state.advance() }, onBack: { state.goBack() })
            case .signIn:
                // R14 (task-4 controller ruling): `SignInScreen` invokes only
                // `toSignInWithApple` (`SignInScreen.swift:290`) — `toCreateAccount` is
                // declared (`:52`) but never called by the screen body, and the email/password
                // fields are cosmetic (A8/D9: email auth is proposed, not shipped). Wired here
                // to exactly what the shipped `Screen3_SignIn` does, verbatim:
                // `Screen3_SignIn.swift:444` (`if isSignedIn { state.advance() } else {
                // authService.startSignInWithApple() }`) and the success-path `.onChange` at
                // `Screen3_SignIn.swift:313-314`. `toCreateAccount` is left at its `{}`
                // default; no email sheet is presented.
                // Ruling R19 (final-review wave): the forward-arrival skip from
                // `Screen3_SignIn.swift:306-311` verbatim — an already-signed-in member who
                // arrives here going FORWARD is advanced past the node without seeing it; a
                // member who navigated BACK to it (`state.lastNavigationWasBack`) still sees it,
                // exactly as the shipped screen does.
                // Hunt #6 (2026-09-20). This case read neither `authService.errorMessage` nor
                // `authService.isLoading`, so a member with no Apple Account (or a token-exchange
                // failure) tapped into silence — the first interactive screen in Release. The
                // shipped `SignInView.swift:51-71` reads both of these; wired here to the same
                // facts.
                // U-4 (2026-09-20 UX heuristic audit): `backAction` wired to `state.goBack()`,
                // which routes `.signIn` to `.theDeal` (`OnboardingState.swift:811-818`, D14) —
                // the same target the sequence used before sign-in moved to this position.
                SignInScreen(
                    toSignInWithApple: {
                        if authService.currentUser != nil { state.advance() } else { authService.startSignInWithApple() }
                    },
                    toContinueWithEmail: { mode in
                        emailSheetMode = mode
                        showEmailSheet = true
                    },
                    backAction: { state.goBack() },
                    errorLine: showEmailSheet ? nil : authService.errorMessage,
                    isWorking: authService.isLoading
                )
                .onAppear {
                    if authService.currentUser != nil && !state.lastNavigationWasBack {
                        state.advance()
                    }
                    #if DEBUG
                    // Step 2, Task 10: the capture seam for G2e's disabled Continue.
                    if OnboardingSeed.opensEmailSheet(arguments: ProcessInfo.processInfo.arguments) {
                        emailSheetMode = .create
                        showEmailSheet = true
                    }
                    #endif
                }
                .onChange(of: authService.currentUser) { _, newUser in
                    if newUser != nil { state.advance() }
                }
                .sheet(isPresented: $showEmailSheet) {
                    EmailAuthSheet(mode: emailSheetMode)
                        .environmentObject(authService)
                        .titheTypeCeiling()
                }
            case .amount:
                // Plan 2, Task 2 (G3, G4, ruling B1). `.amount` is reached only with
                // `selectedMethod == .future` or `.cause` (`OnboardingState.nextScreen`'s
                // `.appSelection` branch routes `.wellbeing` to `.fitnessConfig` instead), so
                // the `?? .future` fallback below mirrors `.pathConcrete`/`.theDeal`'s own
                // defensive default rather than ever actually selecting the unreachable
                // `.fitness` screen mapping.
                RedesignAmountFlow(
                    path: RedesignPathMapping.path(for: state.selectedMethod ?? .future),
                    initialValue: state.titheAmount,
                    onContinue: { value in state.titheAmount = value; state.advance() },
                    onBack: { state.goBack() }
                )
            case .kycCollection: Color.clear.onAppear { state.advance() }      // parity with the shipped container
            case .linkAccounts:
                // Part 2 plan 2, Task 6 (staged proposal on `proposal/link-accounts-live-bridge`,
                // cut from this lane's Task 5 head; money-path HARD GATE, founder converts). The
                // live bridge Task 5's own doc comment named as follow-up now renders on every
                // launch (the DEBUG seed branch stays, for capture/QA): `RedesignLinkFlow` is
                // wired everywhere `.linkAccounts` is reached, so this case joins
                // `RedesignOnboardingContainerPinTests.wiredCases` on THIS branch (never on the
                // lane, where the bare shipped fallback is still what Release renders). No new
                // `REDESIGN_ENABLED` site: this is inside the existing one.
                #if DEBUG
                if let seed = OnboardingSeed.link(arguments: ProcessInfo.processInfo.arguments) {
                    RedesignLinkFlow(
                        bridge: SeededLinkAccountsBridge(outcomeLinked: seed.outcomeLinked, account: ScreenFixtures.linkedSourceAccount, failureLine: seed.failureLine),
                        initial: RedesignLinkFlowModel.seededState(
                            step: seed.step,
                            destination: RedesignLinkMapping.destination(for: state.destinationType),
                            account: ScreenFixtures.linkedSourceAccount
                        ),
                        saveDestination: { type in state.destinationType = type },
                        setLinked: { purpose, account in
                            if purpose == .source { state.linkedAccount = account } else { state.linkedDestinationAccount = account }
                        },
                        onComplete: { state.advance() },
                        onBack: { state.goBack() }
                    )
                } else {
                    liveLinkAccountsFlow
                }
                #else
                liveLinkAccountsFlow
                #endif
            case .healthKitPriming: Color.clear.onAppear { state.advance() }
            case .fitnessConfig:
                // Plan 2, Task 3 (G12, G13, G14, G19). `RedesignFitnessFlow` owns the model that
                // drives `FitGoalScreen`/`FitTargetScreen` from the shipped fitness store, on
                // `FitnessGoalPolicy`'s founder-ruled dial band (ruling B3), writing through the
                // same single-unit save the shipped `Screen11_FitnessConfig` uses.
                RedesignFitnessFlow(onComplete: { state.advance() }, onBack: { state.goBack() }, store: OnboardingStore())
            case .notifications: Color.clear.onAppear { state.advance() }
            case .paywall:
                // Plan 3, Task 1 (G1, G2, G3, G6; ruling C1), CONVERTED by Task 2's proposal: the
                // live bridge renders `RedesignPaywallFlow` on every launch over
                // `PaywallLiveBridge` (the shipped `Screen13_Paywall` handlers over
                // `SubscriptionService`, case for case); the DEBUG seeded branch stays so the
                // diff loop's `-titheSeedPaywall` captures keep their seeded outcomes.
                #if DEBUG
                if let seed = OnboardingSeed.paywall(arguments: ProcessInfo.processInfo.arguments) {
                    RedesignPaywallFlow(
                        bridge: SeededPaywallBridge(entry: seed.entry, purchaseOutcome: seed.outcome),
                        forwardArrival: !state.lastNavigationWasBack,
                        initialSelection: ScreenFixtures.redesignPlanSelection,
                        onAdvance: { state.advance() },
                        onBack: { state.goBack() }
                    )
                } else {
                    livePaywall
                }
                #else
                livePaywall
                #endif
            case .startingSchedule:
                // Plan 3, Task 3 (G8 to G12; rulings C2, C3). The OB-1 hybrid: the shipped intake
                // hands its draft to the node-grammar reveal through `onDraft`; "Looks right"
                // performs the shipped `acceptAll` writes below (`StartingScheduleFlowView.swift:
                // 207-226`, verbatim), hands the draft's earliest hour to
                // `state.startingScheduleEarliestHour` (the OB-1 celebration handoff), and
                // advances; "Start from nothing" writes nothing and advances. `makeSignal` is
                // the shipped `buildDraft` signal (`:191-200`), used only by the DEBUG seeded
                // route; on the live route the shipped intake builds its own.
                RedesignStartingScheduleFlow(
                    writer: ScheduleWriter { blocks in
                        let cal = Calendar.current
                        for block in blocks {
                            guard let start = cal.date(from: DateComponents(hour: block.startHour, minute: block.startMinute)) else { continue }
                            let end = start.addingTimeInterval(TimeInterval(block.durationMinutes * 60))
                            let schedule = SchemaV4.FocusSchedule(dayOfWeek: block.dayOfWeek, startTime: start, endTime: end)
                            schedule.redirectMethod = block.redirectMethod
                            schedule.redirectAmount = block.redirectAmount
                            schedule.appSelectionData = block.appSelectionData
                            modelContext.insert(schedule)
                            scheduleService.register(schedule)
                        }
                        TitheHaptics.commit()
                    },
                    makeSignal: {
                        AuditSignal(
                            selectedPlatformCount: auditService.selectedPlatforms.count,
                            titheMethod: state.selectedMethod?.rawValue,
                            titheAmount: state.titheAmount,
                            appSelectionData: AppGroup.defaults.data(forKey: AppGroup.Keys.blockedAppsData)
                        )
                    },
                    setEarliestHour: { hour in state.startingScheduleEarliestHour = hour },
                    onComplete: { state.advance() }
                )
            case .celebration:
                // Plan 3, Task 4 (G13, G14; rulings C4, C5). The hour is the accepted draft's
                // earliest block, read as the node's bare 12-hour number; nil (no draft accepted)
                // drops the line. "Enter Tithe" is the shipped exit (`Screen14_Celebration.swift:
                // 127`), `completeOnboarding()`, never `advance()`.
                CelebrationScreen(
                    startHour: RedesignCelebrationMapping.displayHour(from24: state.startingScheduleEarliestHour),
                    primaryAction: { state.completeOnboarding() }
                )
                .onAppear {
                    if !didFireCelebrationHaptic {
                        didFireCelebrationHaptic = true
                        TitheHaptics.success()
                    }
                }
            case .charityPicker:
                // Plan 2, Task 4 (G15, ruling B5). `RedesignCharityFlow` renders the shipped
                // catalogue (`Charity.curated`) over `CharityPickerScreen`'s row model and, on
                // Continue, hands the container the picked `Charity` — the container performs
                // the shipped screen's two writes in the shipped order
                // (`Screen6_Redirect.swift:213-215`).
                RedesignCharityFlow(
                    catalogue: Charity.curated,
                    initialSelection: state.selectedCharity,
                    onPick: { charity in
                        state.selectedCharity = charity
                        donationService.selectCharity(charity)
                        state.advance()
                    },
                    onBack: { state.goBack() }
                )
            }
        }
        // VoiceOver fix wave 2026-09-21 (G6): every node is swapped in place; tell VoiceOver.
        .titheAnnouncesScreenChange(on: state.currentScreen)
    }

    /// PROPOSAL (plan 3, Task 2). Annual preselected: the shipped default (`Screen13_Paywall
    /// .swift:114-119`, "annual preferred is house law") and the node's own acceptance line.
    private var livePaywall: some View {
        RedesignPaywallFlow(
            bridge: PaywallLiveBridge(service: subscriptionService),
            forwardArrival: !state.lastNavigationWasBack,
            initialSelection: .annual,
            onAdvance: { state.advance() },
            onBack: { state.goBack() }
        )
    }

    // MARK: - Live link accounts (Part 2 plan 2, Task 6; staged proposal, this branch only)

    /// The initial `LinkFlowState` for the live route: the shipped restore-from-facts rule
    /// (`Screen9B_LinkAccounts.swift:88-93`, `RedesignLinkFlowModel.initialStep`), read from the
    /// real linked-account facts rather than a seed.
    private var liveLinkAccountsFlow: some View {
        let bridge = linkAccountsLiveBridgeBox.bridge(bankService: bankService, state: state)
        return RedesignLinkFlow(
            bridge: bridge,
            liveBridge: bridge,
            initial: LinkFlowState(
                step: RedesignLinkFlowModel.initialStep(sourceLinked: state.linkedAccount != nil, destinationLinked: state.linkedDestinationAccount != nil),
                destination: RedesignLinkMapping.destination(for: state.destinationType),
                sourceAccount: state.linkedAccount,
                destinationAccount: state.linkedDestinationAccount,
                isRequesting: false
            ),
            saveDestination: { type in state.destinationType = type },
            setLinked: { purpose, account in
                if purpose == .source { state.linkedAccount = account } else { state.linkedDestinationAccount = account }
            },
            onComplete: { state.advance() },
            onBack: { state.goBack() }
        )
    }
}

/// Plain reference-type cache, held in `@State` so its OWN identity survives every body
/// re-evaluation of `RedesignOnboardingContainerView` (the container itself has no environment
/// dependency to construct at init time, so it cannot hold `LinkAccountsLiveBridge` directly in
/// a `@StateObject`). `bridge(bankService:state:)` builds the real bridge exactly once, on the
/// first call, using whatever `bankService`/`state` are current at that moment (both stable,
/// app-lifetime environment objects), and returns that SAME instance on every later call, so
/// `RedesignLinkFlow`'s `@StateObject` model and this container's `.sheet` never observe two
/// different bridge instances.
final class LinkAccountsLiveBridgeBox {
    private var stored: LinkAccountsLiveBridge?

    @MainActor
    func bridge(bankService: BankConnectionService, state: OnboardingState) -> LinkAccountsLiveBridge {
        if let stored { return stored }
        let created = LinkAccountsLiveBridge(bankService: bankService, state: state)
        stored = created
        return created
    }
}
