import SwiftUI

// MARK: - Algorithm Audit (Onboarding Redesign Task 7 — restyle + the WANTS
// question, spec §2 items 2/(carried), §3, §4 item 2)
//
// Restyled onto TitheDark/TitheType (migrating off AppColor/AppFont/AppText,
// same discipline Task 4 established for the statement trio) and adopts the
// node's locked copy (`Tithe Prototype.dc.html`, cases 'auditIntro'/
// 'auditPlatforms'/'auditRatings'/'auditCommitments'/'auditNoted'). A
// REFLECTIVE instrument — it does NOT touch selectedMethod / schedule / apps
// (those are set on their own screens), so the money flow is never pathless.
// Flow: A1 intro (flat dark statement, no photo) → A2 choose platforms
// (hairline checklist) → A3 how each feeds you (per-platform segmented
// ratings) → A4 the WANTS question ("What do you want back?", replacing the
// shipped "What will you change?" commitments checklist — same Step case,
// new content and a new persisted field) → A5 noted (photo statement,
// `auditNotedBackdrop`, echoes the member's own wants). Skippable at every
// step. Self-contained; advances via onComplete.
//
// RATE_OPTS ruling (this task's step (a), `CopyBank.Audit`'s own doc comment
// carries the full evidence): the shipped 4-statement ×
// Never/Rarely/Sometimes/Often ratings ENGINE (`AuditContent.statements`/
// `.ratingOptions`, `AuditDarkSegmentedRating`, `AuditResult.ratings`) was
// KEPT unchanged by Task 7 (only the headline was adopted) — that ruling is
// itself now superseded FOR THIS STEP'S RENDERED UI:
//
// CORRECTION (2026-08-31, Task 13, register K.5): the ratings step (A3)
// adopts the node's own single-pick UI — ONE screen listing every selected
// platform, each with one row of 3 verdict capsules (`AuditVerdictCapsules`
// below), replacing the per-platform 4-statement PAGER this file used to
// render. The 4-statement ENGINE itself is NOT deleted — `AuditContent.
// statements`/`.ratingOptions`, `AuditDarkSegmentedRating`, the `ratings`
// @State, and `ratingFor`/`setRating`/`normalizedRatings` all stay exactly
// as Task 7 left them (per the task's own spec line: "moves to a future
// Clarity diagnostic — retained in the model, nothing deleted"). No step in
// this file renders them any longer; `ratings` is saved `[:]` going
// forward, the same "field frozen, still written empty" posture
// `AuditResult.commitments` has held since Task 7.
//
// New field: `AuditResult.platformVerdicts: [String: String]` (platform
// name -> `AuditVerdict.rawValue`), additive, decode-safe for every record
// saved before this task.
//
// CTA gating (Screen Interrogation — partial verdicts): the node's
// `auditRatings` case carries no disabled/gated CTA state anywhere in its
// render function (`Tithe Prototype.dc.html` models `cta: 'Continue'` as a
// plain string on every step, this one included) — the SAME posture the
// WANTS step already holds (Task 7: "Continue itself is never gated on a
// non-empty selection"). Resolved the same way here: a member who rates
// none, some, or all of their selected platforms can still tap Continue.
// Unrated platforms simply have no entry in `platformVerdicts`.
//
// Retake hydration: `restoreIfNeeded()` hydrates `platformVerdicts` from
// the saved `AuditResult` the same way it already hydrates `ratings`/
// `selectedWants` — a legacy record with no "platformVerdicts" key decodes
// to `[:]` (`AuditResult.init(from:)`), so this is safe for both a
// verdicts-era save and an older one.

struct AuditFlowView: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// AX5 reachability fallback for `introStep`, the one step in this file
    /// that does not go through `StatementScreen`/`StatementChrome` (no
    /// photo — see `introStep`'s own header comment) and so does not
    /// inherit their `ScrollView` fallback for free.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var onComplete: () -> Void
    var onSkip: () -> Void

    // Internal (not private) so `shouldRestore(step:saved:)` and its test can
    // name it. Still nested — nothing outside this file has a reason to
    // reference audit navigation steps. `.commitments` keeps its ORIGINAL
    // case name (nothing persists a `Step` value — it is pure in-memory
    // navigation state, unlike `AuditResult.commitments`) even though the
    // step now asks the WANTS question; renaming it would only cost a
    // diff, not buy correctness.
    enum Step: Int { case intro, platforms, ratings, commitments, noted }
    @State private var step: Step = .intro

    @State private var selectedPlatforms: Set<String> = []
    /// What the member wants back (Task 7, spec §4 item 2) — a `Set` for the
    /// same O(1) toggle `selectedPlatforms` already uses; `orderedWants`
    /// below derives the CANONICAL-ORDER array `AuditResult.wants` and the
    /// echo builder actually need.
    @State private var selectedWants: Set<String> = []
    /// The 4-statement engine's own storage — RETAINED (Task 7/Task 13
    /// ruling above), no longer written by any step's UI, always saved
    /// `[:]` going forward via `normalizedRatings` at the save site.
    @State private var ratings: [String: [Int]] = [:]   // platform -> per-statement rating (-1 = unset)
    /// Task 13's single-pick verdict per platform — platform name ->
    /// `AuditVerdict.rawValue`. See `AuditResult.platformVerdicts`'s doc
    /// comment for the persisted shape.
    @State private var platformVerdicts: [String: String] = [:]

    private var orderedSelected: [AuditContent.Platform] {
        AuditContent.platforms.filter { selectedPlatforms.contains($0.name) }
    }

    /// `selectedWants` in `AuditContent.wants`'s own CANONICAL order — never
    /// tap order. This is what gets persisted (`AuditResult.wants`) and what
    /// `notedEchoLine(for:)` reads, the same "filter the canonical list"
    /// derivation `orderedSelected` above already uses for platforms.
    private var orderedWants: [String] {
        AuditContent.wants.filter { selectedWants.contains($0) }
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

    /// The `platformVerdicts` dictionary as it should be saved (Task 13) —
    /// same "drop entries for deselected platforms" rule `normalizedRatings`
    /// above already holds, so a member who picks a verdict in A3 and then
    /// unchecks that platform back in A2 does not have the withdrawn
    /// platform's verdict survive the save. Pure so the rule is pinned. See
    /// `TitheTests/AuditResultStoreTests.swift`.
    static func normalizedVerdicts(_ verdicts: [String: String], selectedPlatforms: Set<String>) -> [String: String] {
        verdicts.filter { selectedPlatforms.contains($0.key) }
    }

    /// The auditNoted echo-builder (Task 7's named mutant target): PURE
    /// function, wants -> the member-facing sub line. `wants` MUST already
    /// be in `AuditContent.wants`'s canonical order (`orderedWants` above,
    /// or `AuditResult.wants` as persisted) — this function does not
    /// reorder its input, so a caller handing it tap-order input gets a
    /// tap-order sentence, not a defect in here.
    ///
    /// Node verbatim (`Tithe Prototype.dc.html`, case 'auditNoted'): an
    /// empty list is the skip path and renders the NEUTRAL tail alone, no
    /// echo prefix (spec §3: "neutral line on skip"). Two or more wants
    /// join with commas and a final "and", matching the node's own
    /// `picked.slice(0, -1).join(', ') + ' and ' + last` grammar.
    static func notedEchoLine(for wants: [String]) -> String {
        let phrases = wants.map { AuditContent.wantsEchoPhrase[$0] ?? $0 }
        guard !phrases.isEmpty else {
            return CopyBank.Audit.notedNeutralSub
        }
        let joined: String
        if phrases.count > 1 {
            joined = phrases.dropLast().joined(separator: ", ") + " and " + phrases[phrases.count - 1]
        } else {
            joined = phrases[0]
        }
        return "You want \(joined) back. " + CopyBank.Audit.notedNeutralSub
    }

    private func go(_ to: Step) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { step = to }
    }

    // MARK: A1 — Intro (flat dark statement, no photo — the node's own
    // 'auditIntro' carries no `photo:` key, unlike the seven StatementScreen
    // slots, so it hand-rolls the SAME anchor-fraction / AX5-ScrollView
    // discipline `StatementScreen` uses rather than going through that
    // scaffold's mandatory `slot:` photo parameter — same posture the fork
    // (Task 6) holds for its own genuinely-different layout.)

    private var introStep: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            if dynamicTypeSize.isAccessibilitySize {
                introAccessibilityLayout
            } else {
                introStandardLayout
            }
        }
        .showThirds()
    }

    @ViewBuilder
    private var introContent: some View {
        StatementHeadline(CopyBank.Audit.introHeadline)
        StatementSub(CopyBank.Audit.introSub)
            .padding(.top, 16)
    }

    @ViewBuilder
    private var introCTA: some View {
        StatementContinueCTA(title: CopyBank.Audit.introCTA) { go(.platforms) }
        auditSkipLink(CopyBank.Audit.introSkip, action: onSkip)
            .padding(.top, 4)
    }

    private var introStandardLayout: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: geo.size.height * StatementMetrics.default.anchorFraction)
                introContent
                Spacer() // the spring — pushes the CTA to the bottom
                introCTA
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    private var introAccessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    introContent
                    Spacer().frame(height: 32)
                    introCTA
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, 32)
                .padding(.vertical, 34)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    // MARK: A2 — Choose platforms (hairline checklist)

    private var platformsStep: some View {
        auditScaffold(stepLabel: "01 / 04", onBack: { go(.intro) }) {
            StatementHeadline(CopyBank.Audit.platformsHeadline)
            StatementSub(CopyBank.Audit.platformsSub)
                .padding(.top, 8)
            VStack(spacing: 0) {
                ForEach(Array(AuditContent.platforms.enumerated()), id: \.element.name) { i, p in
                    if i != 0 { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
                    AuditChoiceRow(title: p.name, isOn: selectedPlatforms.contains(p.name)) {
                        toggle(&selectedPlatforms, p.name)
                    }
                }
            }
            .padding(.top, 18)
        } cta: {
            StatementContinueCTA(title: CopyBank.Audit.cta, isEnabled: !selectedPlatforms.isEmpty) {
                go(.ratings)
            }
            auditSkipLink(CopyBank.Audit.skip, action: onSkip)
        }
    }

    // MARK: A3 — What did it give back? (one screen, every selected
    // platform, a single-pick verdict capsule row per platform — node's
    // `auditRatings` case, register K.5, Task 13. See this file's header
    // comment for the full RATE_OPTS/engine-preservation ruling and the
    // partial-verdicts CTA-gating resolution.)

    private var ratingsStep: some View {
        auditScaffold(stepLabel: "02 / 04", onBack: { go(.platforms) }) {
            StatementHeadline(CopyBank.Audit.ratingsHeadline)
            VStack(alignment: .leading, spacing: 26) {
                ForEach(orderedSelected, id: \.name) { platform in
                    VStack(alignment: .leading, spacing: 11) {
                        Text(platform.name)
                            .font(TitheType.body17).foregroundColor(TitheDark.ink)
                        AuditVerdictCapsules(
                            selected: AuditVerdict(rawValue: platformVerdicts[platform.name] ?? "")
                        ) { verdict in
                            setVerdict(platform.name, verdict)
                        }
                    }
                }
            }
            .padding(.top, 24)
        } cta: {
            // Always enabled — partial verdicts never gate Continue (this
            // file's header comment, "CTA gating" ruling).
            StatementContinueCTA(title: CopyBank.Audit.cta) { go(.commitments) }
            auditSkipLink(CopyBank.Audit.skip, action: onSkip)
        }
    }

    // MARK: A4 — The WANTS question ("What do you want back?", replacing
    // the shipped "What will you change?" commitments checklist — spec §4
    // item 2. Skippable BOTH ways: "Skip for now" below, and Continue
    // itself is never gated on a non-empty selection — a member who picks
    // nothing and taps Continue reaches `.noted`'s neutral line, the exact
    // "skip" path `notedEchoLine(for:)` is pinned against.)

    private var commitmentsStep: some View {
        auditScaffold(stepLabel: "03 / 04", onBack: { go(.ratings) }) {
            StatementHeadline(CopyBank.Audit.wantsHeadline)
            StatementSub(CopyBank.Audit.wantsSub)
                .padding(.top, 8)
            VStack(spacing: 0) {
                ForEach(Array(AuditContent.wants.enumerated()), id: \.element) { i, want in
                    if i != 0 { Rectangle().fill(TitheDark.hairline).frame(height: 1) }
                    AuditChoiceRow(title: want, isOn: selectedWants.contains(want)) {
                        toggle(&selectedWants, want)
                    }
                }
            }
            .padding(.top, 18)
        } cta: {
            StatementContinueCTA(title: CopyBank.Audit.cta) {
                // Founder ruling G2: the next screen says the audit is
                // saved. This is where that becomes true — the single
                // transition into `.noted`. Position (step) is deliberately
                // not saved; it is navigation, not a result. `commitments`
                // is saved EMPTY going forward — this step no longer
                // collects that field (AuditResult.commitments' own doc
                // comment); `wants` carries the new answer, in canonical
                // order. `ratings` is saved `[:]` going forward (Task 13
                // ruling — the 4-statement engine is retained but no
                // longer written); `platformVerdicts` carries this task's
                // new single-pick answer, normalized the same way
                // `ratings` always has been.
                AuditResultStore().save(
                    AuditResult(selectedPlatforms: selectedPlatforms,
                                ratings: Self.normalizedRatings(ratings, selectedPlatforms: selectedPlatforms),
                                commitments: [],
                                wants: orderedWants,
                                platformVerdicts: Self.normalizedVerdicts(platformVerdicts, selectedPlatforms: selectedPlatforms),
                                completedAt: Date())
                )
                go(.noted)
            }
            auditSkipLink(CopyBank.Audit.skip, action: onSkip)
        }
    }

    // MARK: A5 — Noted (terminal, photo statement — auditNotedBackdrop)

    private var notedStep: some View {
        StatementChrome(onBack: { go(.commitments) }) {
            StatementScreen(slot: .auditNotedBackdrop) {
                StatementHeadline(CopyBank.Audit.notedHeadline)
                StatementSub(Self.notedEchoLine(for: orderedWants))
                    .padding(.top, 16)
            } cta: {
                StatementContinueCTA(title: CopyBank.Audit.cta) { onComplete() }
            }
        }
    }

    // MARK: Dark checklist scaffold (step header + scroll + pinned CTA)
    //
    // TitheDark/TitheType restyle of the shipped light "paper" scaffold —
    // flat `gateGround` (the node's own '#1E1515'), `ExitGateGrain` overlay,
    // `StatementBackButton` (shared with the statement family), an eyebrow
    // step counter, and a bottom scrim that fades to the SAME flat ground
    // rather than `AppColor.mist`.

    @ViewBuilder
    private func auditScaffold<Content: View, CTA: View>(
        stepLabel: String,
        onBack: @escaping () -> Void,
        @ViewBuilder content: () -> Content,
        @ViewBuilder cta: () -> CTA
    ) -> some View {
        ZStack(alignment: .bottom) {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            VStack(alignment: .leading, spacing: 0) {
                ZStack {
                    StatementBackButton(action: onBack)
                    HStack {
                        Spacer()
                        Text(stepLabel)
                            .font(TitheType.eyebrow11)
                            .tracking(TitheType.Tracking.eyebrow11)
                            .textCase(.uppercase)
                            .foregroundColor(TitheDark.ink62)
                    }
                }
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) { content() }
                        .padding(.top, 20)
                        .padding(.bottom, 132)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 32)

            VStack(spacing: 8) { cta() }
                .padding(.horizontal, 32)
                .padding(.bottom, 34)
                .padding(.top, 24)
                .background(
                    LinearGradient(colors: [TitheDark.gateGround.opacity(0), TitheDark.gateGround],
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

    /// The 4-statement engine's own reader — RETAINED (Task 7/Task 13
    /// ruling), no longer called by any step's rendered UI now that
    /// `ratingsStep` no longer mounts `AuditDarkSegmentedRating`. Kept
    /// alongside `ratings`/`AuditContent.statements` for the future
    /// Clarity diagnostic rather than deleted.
    private func ratingFor(_ platform: String, _ statement: Int) -> Int? {
        guard let arr = ratings[platform], arr.indices.contains(statement), arr[statement] >= 0 else { return nil }
        return arr[statement]
    }

    /// The 4-statement engine's own writer — see `ratingFor` above.
    private func setRating(_ platform: String, _ statement: Int, _ value: Int) {
        var arr = ratings[platform] ?? Array(repeating: -1, count: AuditContent.statements.count)
        if arr.count != AuditContent.statements.count { arr = Array(repeating: -1, count: AuditContent.statements.count) }
        arr[statement] = value
        ratings[platform] = arr
        TitheHaptics.selection()
    }

    /// Task 13's single-pick verdict writer — the `ratingFor`/`setRating`
    /// pair's counterpart for `platformVerdicts` rather than `ratings`.
    private func setVerdict(_ platform: String, _ verdict: AuditVerdict) {
        platformVerdicts[platform] = verdict.rawValue
        TitheHaptics.selection()
    }

    private func restoreIfNeeded() {
        let saved = AuditResultStore().load()
        guard Self.shouldRestore(step: step, saved: saved), let saved else { return }
        selectedPlatforms = saved.selectedPlatforms
        ratings = saved.ratings
        // The retake flow follows the same question change: a member who
        // re-enters this SAME AuditFlowView (there is no separate retake
        // screen for this model — `AuditPlatformSelectionView`/
        // `AuditQuestionView`/`AuditCommitmentView` belong to the unrelated
        // reflective-questionnaire system, `AuditService`/`SchemaV4.
        // AuditResponse` — see task-7-report.md's corrected finding) gets
        // their saved wants restored here, the same way `ratings` already
        // is. `saved.wants` decodes to `[]` for a legacy record with no
        // "wants" key (`AuditResult.init(from:)`), so this line is safe for
        // both a fresh WANTS-era save and an old pre-WANTS one.
        selectedWants = Set(saved.wants)
        // Task 13: `platformVerdicts` restored the same way, decoding to
        // `[:]` for any record saved before this field existed.
        platformVerdicts = saved.platformVerdicts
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

    /// Frozen legacy checklist (pre-Task 7 "What will you change?" step, now
    /// replaced by the WANTS question below). Left in place — never deleted
    /// — because `testPersistenceKeysAreFrozenToTheDisplayStringsMemberData
    /// IsKeyedBy` pins these exact titles as the keys a LEGACY `AuditResult.
    /// commitments` was saved under; deleting this array would not un-save
    /// those old records, only orphan the reader's ability to explain them.
    static let commitments: [Commitment] = [
        Commitment(title: "Turn off their notifications",  subtitle: "No badges, no pulls back in"),
        Commitment(title: "Move them off the home screen", subtitle: "One more step to reach them"),
        Commitment(title: "Grayscale during a session",   subtitle: "The color is part of the hook"),
        Commitment(title: "Log out after each session",   subtitle: "End the autoplay of habit"),
    ]

    /// The WANTS question's own checklist (Task 7, spec §4 item 2) — node
    /// verbatim (`Tithe Prototype.dc.html`'s `WANTS` constant). CANONICAL
    /// order — `AuditFlowView.orderedWants`/`AuditResult.wants` both derive
    /// from filtering THIS array, never tap order. Also the persistence key
    /// `AuditResult.wants` is keyed by these exact display strings, same
    /// discipline `platforms`/`commitments` above already hold — a rename
    /// here orphans a saved audit's wants exactly the way a platform/
    /// commitment rename would.
    static let wants: [String] = ["My mornings", "Evenings at home", "Focus at work", "Time with people"]

    /// auditNoted's echo phrase per want — node verbatim (the `wl` map in
    /// `Tithe Prototype.dc.html`'s `auditNoted` case). Deliberately NOT a
    /// mechanical `.lowercased()`/prefix transform: "Time with people" maps
    /// to "time with people" WITHOUT a leading "your" (the other three all
    /// get one) — the node's own choice, transcribed exactly rather than
    /// derived, so this table is the single place that choice lives.
    static let wantsEchoPhrase: [String: String] = [
        "My mornings": "your mornings",
        "Evenings at home": "your evenings at home",
        "Focus at work": "your focus at work",
        "Time with people": "time with people",
    ]
}

// MARK: - AuditVerdict (Task 13, register K.5 — the node's single-pick
// ratings model)
//
// `RawValue` IS the persisted code in `AuditResult.platformVerdicts` —
// `testPlatformVerdictCodesArePinnedToTheirRawValues` freezes these three
// exact strings the same way `AuditContent.platforms`/`.statements` are
// frozen for `selectedPlatforms`/`ratings`. `CaseIterable`'s declaration
// order is also the on-screen capsule order (left to right), matching the
// node's own RATE_OPTS ordering: Worth it, Not sure, Not worth it.
enum AuditVerdict: String, CaseIterable {
    case worthIt, notSure, notWorthIt

    var label: String {
        switch self {
        case .worthIt:    return CopyBank.Audit.verdictWorthIt
        case .notSure:    return CopyBank.Audit.verdictNotSure
        case .notWorthIt: return CopyBank.Audit.verdictNotWorthIt
        }
    }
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

// MARK: - Skip link (dark, TitheDark family)
//
// Replaces the shipped `AuditSkipRow` (AppColor/AppFont, a light/dark
// `AppSurface` switch) now that every step in this file is dark ground —
// one style, no surface parameter to drift out of sync. The back control
// itself is `StatementBackButton` (shared with the statement family,
// `StatementChrome.swift`), reused directly rather than duplicated here.

private func auditSkipLink(_ title: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(title)
            .font(TitheType.body17)
            .foregroundColor(TitheDark.ink62)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
    }
    .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
}

// MARK: - AuditChoiceRow (hairline checklist row, dark)
//
// Node verbatim (`Tithe Prototype.dc.html`'s shared `hasChoices` row
// markup): name at `TitheType.choiceRowName19`, a trailing circular
// selection indicator — filled `TitheDark.blue` with an `inkOnBlue`
// checkmark when selected, a plain hairline-stroked ring when not. Used by
// BOTH the platforms checklist and the WANTS checklist — neither carries a
// per-choice subtitle line, so both fall to this same treatment rather than
// the fork's card-block grammar (which needs a line on every choice).

private struct AuditChoiceRow: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(title)
                    .font(TitheType.choiceRowName19)
                    .tracking(TitheType.Tracking.choiceRowName19)
                    .foregroundColor(TitheDark.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                selectionMark
            }
            .padding(.vertical, 16)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel(title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
        .accessibilityValue(isOn ? "Selected" : "Not selected")
    }

    @ViewBuilder
    private var selectionMark: some View {
        if isOn {
            Circle()
                .fill(TitheDark.blue)
                .frame(width: 22, height: 22)
                .overlay(
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(TitheDark.inkOnBlue)
                )
        } else {
            Circle()
                .strokeBorder(TitheDark.ink.opacity(0.30), lineWidth: 1)
                .frame(width: 22, height: 22)
        }
    }
}

// MARK: - AuditDarkSegmentedRating (dark restyle of `SegmentedRating`)
//
// PRESERVED, UNUSED (Task 13, register K.5): the 4-statement engine's own
// control — no step in this file mounts it any longer (`ratingsStep` now
// renders `AuditVerdictCapsules` below). Kept, not deleted, alongside
// `AuditContent.statements`/`.ratingOptions` and `ratingFor`/`setRating`
// for a future Clarity diagnostic — the same "moves to a future Clarity
// diagnostic, retained in the model, nothing deleted" ruling this file's
// header comment carries in full.
//
// Same shape as the shipped `SegmentedRating` (`AppControls.swift`) — a
// fixed-option segmented control, one segment highlighted — restyled onto
// TitheDark: selected fills `TitheDark.blue` with `inkOnBlue` text (the
// node's own `on ? bg:'#A8C8E6', ink:'#1E1515'` for its `rateRows`
// buttons — RATE_OPTS ruling above: engine unchanged, only the color
// language is this node's dark family), unselected is a hairline-bordered
// ring at `TitheDark.ink.opacity(0.24)`/`ink62` text (nearest locked rung
// to the node's own 0.66, same "round to the nearest rung" discipline the
// fork's cellRow holds for its own unselected ink).

private struct AuditDarkSegmentedRating: View {
    let options: [String]
    let selectedIndex: Int?
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(options.indices, id: \.self) { i in
                let on = selectedIndex == i
                Button { onSelect(i) } label: {
                    Text(options[i])
                        .font(TitheType.small15)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .foregroundColor(on ? TitheDark.inkOnBlue : TitheDark.ink62)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(on ? TitheDark.blue : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(on ? Color.clear : TitheDark.ink.opacity(0.24), lineWidth: 1)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel(options[i])
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - AuditVerdictCapsules (Task 13, register K.5 — the node's own
// single-pick UI)
//
// One row of 3 fully-rounded capsule pills, `AuditVerdict.allCases` order
// (Worth it / Not sure / Not worth it). Node verbatim (`Tithe Prototype.
// dc.html`'s `rateRows[].opts` button: `border-radius:999px`, on ?
// bg:'#A8C8E6' ink:'#1E1515' border:'#A8C8E6' : bg:transparent
// ink:rgba(245,241,234,0.66) border:rgba(245,241,234,0.24)`) — the same
// `TitheDark.blue`/`inkOnBlue`/`ink62`/`ink.opacity(0.24)` token mapping
// `AuditDarkSegmentedRating` above already holds for that exact color
// language, differing only in shape: `Capsule()` (999px) here rather than
// that control's `RoundedRectangle(cornerRadius: 10)`, and a 44pt min
// tap target (accessibility floor) rather than the node's literal 40px.

private struct AuditVerdictCapsules: View {
    let selected: AuditVerdict?
    let onSelect: (AuditVerdict) -> Void

    var body: some View {
        HStack(spacing: 7) {
            ForEach(AuditVerdict.allCases, id: \.self) { verdict in
                let on = selected == verdict
                Button { onSelect(verdict) } label: {
                    Text(verdict.label)
                        .font(TitheType.small15)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                        .multilineTextAlignment(.center)
                        .foregroundColor(on ? TitheDark.inkOnBlue : TitheDark.ink62)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(on ? TitheDark.blue : Color.clear, in: Capsule())
                        .overlay(
                            Capsule().strokeBorder(on ? Color.clear : TitheDark.ink.opacity(0.24), lineWidth: 1)
                        )
                        .contentShape(Capsule())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.7))
                .accessibilityLabel(verdict.label)
                .accessibilityAddTraits(on ? [.isSelected] : [])
            }
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    AuditFlowView(onComplete: {}, onSkip: {})
        .environmentObject(OnboardingState())
}
