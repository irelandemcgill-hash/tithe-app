import SwiftUI

// MARK: - Algorithm Audit (UI 2.0 — A1–A5 reflective questionnaire)
//
// Replaces the swipe-card audit (archived: git tag swipe-audit-archive). A REFLECTIVE
// instrument — it does NOT touch selectedMethod / schedule / apps (those are set on
// their own screens), so the money flow is never pathless. Flow: A1 intro (slate) →
// A2 choose platforms (checklist) → A3 how each feeds you (per-platform segmented
// ratings) → A4 commitments (checklist) → A5 noted. Oxblood is the single selection
// accent. Skippable at every step. Self-contained; advances via onComplete.

struct AuditFlowView: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onComplete: () -> Void
    var onSkip: () -> Void

    // Internal (not private) so `shouldRestore(step:saved:)` and its test can
    // name it. Still nested — nothing outside this file has a reason to
    // reference audit navigation steps.
    enum Step: Int { case intro, platforms, ratings, commitments, noted }
    @State private var step: Step = .intro

    @State private var selectedPlatforms: Set<String> = []
    @State private var commitments: Set<String> = []
    @State private var ratings: [String: [Int]] = [:]   // platform -> per-statement rating (-1 = unset)
    @State private var ratingIndex = 0                   // index into orderedSelected

    private var orderedSelected: [AuditContent.Platform] {
        AuditContent.platforms.filter { selectedPlatforms.contains($0.name) }
    }

    var body: some View {
        Group {
            switch step {
            case .intro:       introStep
            case .platforms:   platformsStep
            case .ratings:     ratingsStep
            case .commitments: commitmentsStep
            case .noted:       notedStep
            }
        }
        .transition(.opacity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: step)
        .onAppear {
            // Explicit order in one closure — not two separate .onAppear
            // modifiers — so the restore check below always reads `step`
            // after any DEBUG override, never a stale value from race with
            // SwiftUI's unspecified multi-onAppear ordering.
            applyDebugStepIfNeeded()
            restoreIfNeeded()
        }
    }

    /// Whether an appearing audit should hydrate `@State` from the store.
    /// Pure so the rule is pinned independent of SwiftUI's view lifecycle;
    /// the view calls it. See `TitheTests/AuditResultStoreTests.swift`.
    static func shouldRestore(step: Step, saved: AuditResult?) -> Bool {
        step == .intro && (saved?.isRestorable ?? false)
    }

    /// The `ratings` dictionary as it should be saved: entries for platforms
    /// no longer in `selectedPlatforms` are dropped. `toggle(&selectedPlatforms, _)`
    /// (see Helpers below) only ever mutates the `Set` — a member who rates a
    /// platform in A3 and then unchecks it back in A2 leaves that platform's
    /// entry sitting in `ratings` in memory, invisible only because
    /// `orderedSelected` filters it out of the UI. Saving `ratings` unfiltered
    /// would persist input the member visibly withdrew. Pure so the rule is
    /// pinned. See `TitheTests/AuditResultStoreTests.swift`.
    static func normalizedRatings(_ ratings: [String: [Int]], selectedPlatforms: Set<String>) -> [String: [Int]] {
        ratings.filter { selectedPlatforms.contains($0.key) }
    }

    private func go(_ to: Step) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { step = to }
    }

    // MARK: A1 — Intro (slate cover)

    private var introStep: some View {
        ZStack {
            AppGradient.slate.ignoresSafeArea()
            LinearGradient(colors: [.clear, AppColor.ink.opacity(0.4)],
                           startPoint: .center, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                AppText.eyebrow("The Algorithm Audit", color: AppColor.cream72)
                AppText.displayTitle("A clear look at your feeds.", color: AppColor.champagne)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.sm)
                Text("The platforms you use are built to hold your attention. Before you commit, you should see exactly how. Four minutes, honestly answered.")
                    .font(AppFont.body).foregroundColor(AppColor.cream72).lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.md)
                GhostPill(title: "Begin the audit", surface: .dark) { go(.platforms) }
                    .padding(.top, Space.lg)
                AuditSkipRow(onSkip: onSkip, surface: .dark).padding(.top, Space.xxs)
            }
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.xxl)
        }
    }

    // MARK: A2 — Choose platforms (checklist)

    private var platformsStep: some View {
        auditScaffold(stepLabel: "01 / 04", onBack: { go(.intro) }) {
            AppText.displayTitle("Which platforms compete for your attention?")
                .fixedSize(horizontal: false, vertical: true)
            Text("Choose the ones you reach for without deciding to.")
                .font(AppFont.body).foregroundColor(AppColor.ink62)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Space.xs)
            VStack(spacing: 0) {
                ForEach(Array(AuditContent.platforms.enumerated()), id: \.element.name) { i, p in
                    if i != 0 { Rectangle().fill(AppColor.hair).frame(height: 1) }
                    ChecklistRow(title: p.name, subtitle: p.subtitle,
                                 isOn: selectedPlatforms.contains(p.name)) {
                        toggle(&selectedPlatforms, p.name)
                    }
                }
            }
            .padding(.top, Space.md)
        } cta: {
            SolidPill(title: "Continue", isEnabled: !selectedPlatforms.isEmpty) {
                ratingIndex = 0; go(.ratings)
            }
            AuditSkipRow(onSkip: onSkip)
        }
    }

    // MARK: A3 — How each feeds you (per-platform segmented ratings)

    private var ratingsStep: some View {
        let platforms = orderedSelected
        let platform = platforms.indices.contains(ratingIndex) ? platforms[ratingIndex] : nil
        let isLast = ratingIndex >= platforms.count - 1
        return auditScaffold(stepLabel: "02 / 04",
                             onBack: { if ratingIndex > 0 { ratingIndex -= 1 } else { go(.platforms) } }) {
            if let platform {
                HStack(alignment: .firstTextBaseline) {
                    AppText.displayTitle(platform.name)
                    Spacer(minLength: Space.sm)
                    Text("\(ratingIndex + 1) of \(platforms.count)")
                        .font(AppFont.bodySmall).foregroundColor(AppColor.ink40)
                }
                Text("How often does it do this to you?")
                    .font(AppFont.body).foregroundColor(AppColor.ink62)
                    .padding(.top, Space.xs)

                VStack(alignment: .leading, spacing: Space.lg) {
                    ForEach(AuditContent.statements.indices, id: \.self) { si in
                        VStack(alignment: .leading, spacing: Space.sm) {
                            Text(AuditContent.statements[si])
                                .font(AppFont.body).foregroundColor(AppColor.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            SegmentedRating(options: AuditContent.ratingOptions,
                                            selectedIndex: ratingFor(platform.name, si)) { r in
                                setRating(platform.name, si, r)
                            }
                        }
                    }
                }
                .padding(.top, Space.lg)
            }
        } cta: {
            SolidPill(title: isLast ? "Continue" : "Next platform") {
                if isLast { go(.commitments) } else { ratingIndex += 1 }
            }
            AuditSkipRow(onSkip: onSkip)
        }
    }

    // MARK: A4 — Commitments (checklist)

    private var commitmentsStep: some View {
        auditScaffold(stepLabel: "03 / 04", onBack: { go(.ratings) }) {
            AppText.displayTitle("What will you change?")
                .fixedSize(horizontal: false, vertical: true)
            Text("Concrete steps, not intentions. Pick the ones you'll keep.")
                .font(AppFont.body).foregroundColor(AppColor.ink62)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Space.xs)
            VStack(spacing: 0) {
                ForEach(Array(AuditContent.commitments.enumerated()), id: \.element.title) { i, c in
                    if i != 0 { Rectangle().fill(AppColor.hair).frame(height: 1) }
                    ChecklistRow(title: c.title, subtitle: c.subtitle,
                                 isOn: commitments.contains(c.title)) {
                        toggle(&commitments, c.title)
                    }
                }
            }
            .padding(.top, Space.md)
        } cta: {
            SolidPill(title: "Save these") {
                // Founder ruling G2: the next screen says "Your audit is
                // saved." This is where that becomes true — the single
                // transition into `.noted`. Position (step, ratingIndex) is
                // deliberately not saved; it is navigation, not a result.
                AuditResultStore().save(
                    AuditResult(selectedPlatforms: selectedPlatforms,
                                ratings: Self.normalizedRatings(ratings, selectedPlatforms: selectedPlatforms),
                                commitments: commitments,
                                completedAt: Date())
                )
                go(.noted)
            }
            AuditSkipRow(onSkip: onSkip)
        }
    }

    // MARK: A5 — Noted (terminal)

    private var notedStep: some View {
        ZStack {
            AuditMistGround()
            VStack(alignment: .leading, spacing: 0) {
                Spacer()
                AppText.displayHero("Noted.")
                Text("Your audit is saved. You can revisit it, or run it again, whenever your patterns shift.")
                    .font(AppFont.body).foregroundColor(AppColor.ink62).lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Space.md)
                Rectangle().fill(AppColor.hair).frame(height: 1).padding(.vertical, Space.lg)
                Text("Now the part that holds: choosing what your attention is worth.")
                    .font(AppFont.body).foregroundColor(AppColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                SolidPill(title: "Continue") { onComplete() }
            }
            .padding(.horizontal, Space.xl)
            .padding(.top, Space.top)
            .padding(.bottom, Space.xxl)
        }
    }

    // MARK: Paper-step scaffold (step header + scroll + pinned CTA)

    @ViewBuilder
    private func auditScaffold<Content: View, CTA: View>(
        stepLabel: String,
        onBack: @escaping () -> Void,
        @ViewBuilder content: () -> Content,
        @ViewBuilder cta: () -> CTA
    ) -> some View {
        ZStack(alignment: .bottom) {
            AuditMistGround()

            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    AuditBackRow(onBack: onBack)
                    HStack {
                        Spacer()
                        AppText.eyebrow(stepLabel, color: AppColor.ink40)
                    }
                }
                .padding(.top, Space.top)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) { content() }
                        .padding(.top, Space.md)
                        .padding(.bottom, 132)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, Space.xl)

            VStack(spacing: Space.xxs) { cta() }
                .padding(.horizontal, Space.xl)
                .padding(.bottom, Space.xl)
                .padding(.top, Space.lg)
                .background(
                    LinearGradient(colors: [AppColor.mist.opacity(0), AppColor.mist],
                                   startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea().allowsHitTesting(false)
                )
        }
    }

    // MARK: Helpers

    private func toggle(_ set: inout Set<String>, _ key: String) {
        if set.contains(key) { set.remove(key) } else { set.insert(key) }
        TitheHaptics.selection()
    }

    private func ratingFor(_ platform: String, _ statement: Int) -> Int? {
        guard let arr = ratings[platform], arr.indices.contains(statement), arr[statement] >= 0 else { return nil }
        return arr[statement]
    }

    private func setRating(_ platform: String, _ statement: Int, _ value: Int) {
        var arr = ratings[platform] ?? Array(repeating: -1, count: AuditContent.statements.count)
        if arr.count != AuditContent.statements.count { arr = Array(repeating: -1, count: AuditContent.statements.count) }
        arr[statement] = value
        ratings[platform] = arr
        TitheHaptics.selection()
    }

    private func restoreIfNeeded() {
        let saved = AuditResultStore().load()
        guard Self.shouldRestore(step: step, saved: saved), let saved else { return }
        selectedPlatforms = saved.selectedPlatforms
        ratings = saved.ratings
        commitments = saved.commitments
    }

    private func applyDebugStepIfNeeded() {
        #if DEBUG
        guard let s = ProcessInfo.processInfo.environment["TITHE_AUDIT_STEP"] else { return }
        if selectedPlatforms.isEmpty {
            selectedPlatforms = Set(AuditContent.platforms.prefix(3).map { $0.name })
        }
        switch s {
        case "platforms":   step = .platforms
        case "ratings":     step = .ratings
        case "commitments": step = .commitments
        case "noted":       step = .noted
        default: break
        }
        #endif
    }
}

// MARK: - Audit content (A2–A4 — verbatim from the UI 2.0 mockups)

enum AuditContent {
    struct Platform { let name: String; let subtitle: String }
    struct Commitment { let title: String; let subtitle: String }

    static let platforms: [Platform] = [
        Platform(name: "Instagram", subtitle: "Reels, Stories, the Explore grid"),
        Platform(name: "TikTok",    subtitle: "The For You feed"),
        Platform(name: "YouTube",   subtitle: "Shorts and recommendations"),
        Platform(name: "X",         subtitle: "The timeline"),
        Platform(name: "Reddit",    subtitle: "Home and r/all"),
    ]

    static let statements: [String] = [
        "Plays the next video before you choose to keep watching.",
        "Puts accounts you don't follow in front of you.",
        "Notifies you to come back after you've left.",
        "Keeps the feed loading so there's no end to reach.",
    ]

    static let ratingOptions = ["Never", "Rarely", "Sometimes", "Often"]

    static let commitments: [Commitment] = [
        Commitment(title: "Turn off their notifications",  subtitle: "No badges, no pulls back in"),
        Commitment(title: "Move them off the home screen", subtitle: "One more step to reach them"),
        Commitment(title: "Grayscale during a session",   subtitle: "The color is part of the hook"),
        Commitment(title: "Log out after each session",   subtitle: "End the autoplay of habit"),
    ]
}

// MARK: - Mist instrument ground (preserved — used by setup screens)

struct AuditMistGround: View {
    var body: some View {
        RadialGradient(
            colors: [AppColor.mistLight, AppColor.mist],
            center: UnitPoint(x: 0.75, y: 0.06),
            startRadius: 0, endRadius: 620
        )
        .ignoresSafeArea()
    }
}

// MARK: - Back / skip chrome (preserved)

private struct AuditBackRow: View {
    var canGoBack: Bool = true
    let onBack: () -> Void
    var body: some View {
        HStack {
            if canGoBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .imageScale(.large)
                        .foregroundColor(AppColor.ink62)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
            } else {
                Color.clear.frame(width: 44, height: 44)
            }
            Spacer()
        }
    }
}

private struct AuditSkipRow: View {
    let onSkip: () -> Void
    var surface: AppSurface = .light
    var body: some View {
        Button(action: onSkip) {
            Text("Skip for now")
                .font(AppFont.bodyMedium)
                .foregroundColor(surface == .light ? AppColor.ink40 : AppColor.cream72)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
    }
}

#Preview {
    AuditFlowView(onComplete: {}, onSkip: {})
        .environmentObject(OnboardingState())
}
