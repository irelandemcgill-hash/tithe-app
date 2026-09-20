import SwiftUI
import SwiftData

// MARK: - RedesignHabitsFlow
//
// Worthy Habits plan (2026-09-14), Task 1 (rulings H3, H5, H7-H10, H14; C-1 to C-3, R-8 to
// R-12). The seam between the redesign `RedesignHabitsScreen` and the member's own practice:
// one pushed surface that carries every habits node, entered from the Clarity tab's card
// ("All habits") or from its unset link ("Take the quiz").
//
// WHAT IT READS AND WRITES (and nothing else — pinned in `RedesignHabitsFlowPinTests`):
//   · `RedesignHabitsWrites` for every read and every write of a habit (R-12).
//   · `QuizViewModel`, the SHIPPED quiz's own model, for the three quiz steps and the save.
//     The engine behind it is never named here; `RedesignHabitsMapping.recommended` is.
//   · `HabitsService` for exactly two facts: `isBound()` (H10 — the bound family is drawn but
//     dead by design in this phase) and nothing else. No `setBound(`, no session, no shield.
//
// BOUNDARY, constraint 6: a habit's own words never leave the device. No `TitheLog` line here
// carries a name, a label or the custom text; `Firestore` and `Analytics` are not named.
//
// BOUNDARY, money path: none of the nine money-path files is named, and nothing here reads or
// writes an amount, a schedule, a session or the shield.
struct RedesignHabitsFlow: View {

    /// Where the member came in. `.habits` is the card's "All habits"; `.quiz` is the unset
    /// card's "Take the quiz", which opens on the first quiz step rather than on a list the
    /// member has not built yet.
    enum Entry: String, Identifiable, Hashable {
        case habits, quiz
        var id: String { rawValue }
    }

    /// R-10 — what the cue chooser was opened ON. A proposal has no row on file yet (it is
    /// saved when "Keep these" is pressed) and a custom habit does not exist until its CTA, so
    /// the two of them are held by the flow and written the moment their habit lands.
    enum CueTarget: Equatable, Hashable {
        case habit(id: String)
        case proposal(index: Int)
        case custom
    }

    enum Step: Equatable, Hashable {
        case loading, habits, quizValues, quizWeighs, quizPace, proposal, library, custom, bind
        case cue(CueTarget)
    }

    let entry: Entry

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    /// Fix plan A Task 4b, Step 1(a). A rest day is chosen for A DAY and midnight ends it
    /// (`RedesignHabitsWrites.isRestDay` compares the stored day with now), but `onAppear`
    /// fires once and an app left open across midnight never appears again — so the count
    /// line stayed suppressed into a day the member never rested.
    @Environment(\.scenePhase) private var scenePhase
    /// D18 (UX audit 2026-09-20): the step cross-fade below was the one transition in this
    /// tree that never checked Reduce Motion.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var habitsService: HabitsService
    @StateObject private var viewModel = QuizViewModel()

    @State private var step: Step = .loading
    /// The resolver's answer for the ROOT step only — `.habits`, `.empty` or `.unreadable`.
    /// Every other step is its own screen and needs no resolving.
    @State private var screen: RedesignHabitsScreen.Screen?
    @State private var records: [SchemaV3.WorthyHabit] = []
    @State private var customText = ""
    @State private var customCategory = 0
    @State private var isUnreadable = false
    @State private var isRestDay = false

    // The cue chooser's own three pieces of state, plus where to return to.
    @State private var cueSelected: Int?
    @State private var cueOwnWords = ""
    @State private var cueReturn: Step = .habits
    /// Cues chosen on the proposal screen, keyed by the habit's own `curatedID` — written
    /// after `saveResults` puts the rows on file. A swap replaces a row, so its cue is dropped
    /// with it.
    ///
    /// ⚠️ CORRECTED 2026-09-15 (final review, Minor 1): this was keyed by ROW INDEX and
    /// resolved through `viewModel.confirmedHabits`, which is `recommendedHabits` FILTERED
    /// (`QuizViewModel.swift:32-34`). Any row leaving the list between the choice and the save
    /// shifts every index after it, so the member's cue landed on the next habit down. The key
    /// is now the habit itself and no shift can misattribute it.
    @State private var proposalCues: [String: String] = [:]
    /// The cue chosen for a custom habit before that habit exists.
    @State private var customCue = ""
    #if DEBUG
    /// Task 2. The seeded view-model / step / forced-input arm runs ONCE per push, so a second
    /// `onAppear` cannot throw the member back to the node's own step mid-walk.
    @State private var hasSeeded = false
    #endif

    var body: some View {
        Group {
            if let node = currentScreen {
                RedesignHabitsScreen(
                    screen: node,
                    bound: habitsService.isBound(),
                    // U-8 (2026-09-20 UX heuristic audit): hides the "Put them in the terms"
                    // entry point on the live route while `HabitsService.isBindingAvailable` is
                    // false — the switch it opens is drawn but dead
                    // (`HabitsService.swift:125-142`).
                    isBindingAvailable: habitsService.isBindingAvailable,
                    content: content,
                    backAction: back,
                    primaryAction: primary,
                    addAction: { step = .library },
                    retakeAction: { startQuiz() },
                    bindAction: { step = .bind },
                    customAction: { step = .custom },
                    toggleChip: toggleChip,
                    selectPace: selectPace,
                    swap: swapProposal,
                    markHabit: markHabit,
                    toggleLibrary: toggleLibrary,
                    // C-2 (2026-09-15, final review Important 1): the setter stores what the
                    // field handed it and the ONE cap for presentation lives in `content`,
                    // below.
                    //
                    // ✅ CLOSED 2026-09-15 (fix plan A Task 4b, Step 0). The display finding
                    // this comment used to carry — 71 characters rendered, 60 saved — is fixed
                    // where it had to be, in the field: `RedesignHabitsScreen.custom`'s
                    // `TextField` now binds a `@State` buffer of its own and truncates THAT on
                    // change, so the sixty-first character never survives being typed. What
                    // arrives here is therefore already capped; the cap in `content` and the
                    // one in `RedesignHabitsWrites.addCustom` stay as the backstops they were.
                    customTextChanged: { customText = $0 },
                    selectCustomCategory: { customCategory = $0 },
                    cueHabit: { openCue(.habit(id: $0), returningTo: .habits) },
                    cueProposal: { openCue(.proposal(index: $0), returningTo: .proposal) },
                    cueCustom: { openCue(.custom, returningTo: .custom) },
                    selectCue: { cueSelected = $0 },
                    // The same, for the cue chooser's own-words twin.
                    cueOwnWordsChanged: { cueOwnWords = $0 },
                    toggleRestDay: toggleRestDay
                )
                .id(step)
                .transition(.opacity)
            } else {
                // The one frame before the first read answers. The ground and the chrome, and
                // no claim about the member's practice — showing `.empty` here would tell a
                // member with five habits that they have none (Do-NOT #9).
                TitheHabitsShell(theme: .espresso, quizProgress: nil, backAction: back) { EmptyView() }
            }
        }
        .animation(TitheAnimation.motion(.easeOut(duration: 0.24), reduceMotion: reduceMotion), value: step)
        // VoiceOver second wave (G8; STAGED, not granted): every step after the push swaps in
        // place. Reads the step, speaks nothing of its own, decides nothing.
        .titheAnnouncesScreenChange(on: step)
        .onAppear {
            // Minor (fix round 1): `onAppear` fires again when the push is re-entered or the
            // scene comes back, and `startQuiz()` CLEARS every answer. Read before `reload()`,
            // which is what moves `.loading` on, so a second appearance cannot throw away a
            // quiz the member is halfway through.
            let isFirstAppearance = step == .loading
            refreshRestDay()
            reload()
            #if DEBUG
            applySeedIfNeeded()
            #endif
            if entry == .quiz && isFirstAppearance { startQuiz() }
        }
        // Task 4b, Step 1(a). The one thing `onAppear` cannot cover: an app left OPEN across
        // midnight. The scene coming back to `.active` re-asks the same question `onAppear`
        // asked, and yesterday's rest day answers false on its own.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshRestDay() }
        }
    }

    // MARK: - Seeds (DEBUG) — Task 2

    #if DEBUG
    /// `-titheSeedHabits <node>`: the rows are already on file (the Clarity tab writes them on
    /// its own appear, and `HabitsSeed.apply` is once-per-process), so what is left here is the
    /// state that lives on this view — the quiz answers, the forced unreadable input and the
    /// step the node's capture is.
    ///
    /// The forced arm runs AFTER `reload()` deliberately: a successful fetch sets
    /// `isUnreadable = false` and re-resolves, so forcing before the read would be erased by it
    /// and `habUnreadable` would capture `.empty` — the very collapse Do-NOT #9 forbids.
    private func applySeedIfNeeded() {
        let arguments = ProcessInfo.processInfo.arguments
        guard !hasSeeded, let node = HabitsSeed.node(arguments: arguments) else { return }
        hasSeeded = true
        HabitsSeed.apply(to: modelContext, node: node)
        HabitsSeed.seedQuiz(viewModel: viewModel, node: node)
        reload()
        if HabitsSeed.forcesUnreadable(arguments: arguments) {
            records = []
            isUnreadable = true
            screen = RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: 0)
        }
        step = HabitsSeed.stepFor(node: node)
    }
    #endif

    // MARK: - Which screen

    private var currentScreen: RedesignHabitsScreen.Screen? {
        switch step {
        case .loading: return nil
        case .habits: return screen
        case .quizValues:
            return .quizValues(selection: viewModel.selectedCategories.isEmpty ? .none : .some)
        case .quizWeighs: return .quizWeighs
        case .quizPace: return .quizPace
        case .proposal: return .proposal
        case .library: return .addLibrary
        case .custom: return .custom
        case .bind: return .bind
        case .cue: return .cue
        }
    }

    // MARK: - The content

    private var content: RedesignHabitsContent {
        var c = RedesignHabitsContent.fixture
        c.selectedCategories = Set(viewModel.selectedCategories.compactMap { HabitCategory.allCases.firstIndex(of: $0) })
        c.selectedWeighs = Set(viewModel.selectedStressSources.compactMap { StressSource.allCases.firstIndex(of: $0) })
        c.selectedPace = PacePreference.allCases.firstIndex(of: viewModel.pacePreference) ?? 1
        c.proposalHeadline = RedesignHabitsMapping.proposalHeadline(count: viewModel.recommendedHabits.count)
        // Task 4b, Step 1(c): a cue already chosen for a proposal is DRAWN on its row, so the
        // member can see what they set before "Keep these" writes it. Keyed by the habit, like
        // the map itself.
        c.proposals = RedesignHabitsMapping.proposals(viewModel.recommendedHabits,
                                                      cues: proposalCues)
        // R-8 (P-18): the practice's own tenure, a tally over every active habit's completion
        // days. Absent below one day, so a member on day zero sees the count row exactly as it
        // has always been drawn and never "0 days practised".
        c.tenureLabel = RedesignHabitsMapping.tenure(
            daysPractised: RedesignHabitsMapping.daysPractised(
                completionDates: records.flatMap(\.completions).map(\.completedAt)
            )
        )
        c.habits = records.map {
            RedesignHabitRowContent(id: $0.id.uuidString,
                                    label: $0.name,
                                    cue: $0.habitDescription ?? "",
                                    tenure: RedesignHabitsMapping.tenure(daysActive: $0.daysActive),
                                    marked: $0.isCompletedToday)
        }
        c.library = RedesignHabitsMapping.libraryGroups()
        c.addedLibraryLabels = RedesignHabitsMapping.addedLabels(
            activeCuratedIDs: Set(records.compactMap(\.curatedID))
        )
        // C-2 — the ONE cap, applied here at presentation rather than in the setter. Everything
        // the screen is told about the custom field now derives from a single capped value:
        // what is drawn, what the counter counts (so it can never read negative), and what the
        // CTA is gated on. The write caps again on its own way in
        // (`RedesignHabitsWrites.addCustom`), which is the backstop.
        //
        // The field itself now truncates too (Task 4b, Step 0 — `RedesignHabitsScreen`'s own
        // `@State` buffer), so this is the second of three caps rather than the only one.
        c.customText = RedesignHabitsMapping.customCapped(customText)
        c.customRemaining = RedesignHabitsMapping.customRemaining(c.customText)
        c.customCategory = customCategory
        c.customGated = RedesignHabitsMapping.customGated(c.customText)
        // R-10 / R-9 — live content is the only thing that turns these on.
        c.offersCue = true
        c.cueSelected = cueSelected
        c.cueOwnWords = RedesignHabitsMapping.customCapped(cueOwnWords)
        // Task 4b, Step 0: capped like every other drawn cue. `setCue` stores at most sixty
        // (`RedesignHabitsWrites.setCue`), so a row that drew more would promise a cue the
        // member will not get back.
        c.cueChosen = RedesignHabitsMapping.customCapped(customCue)
        c.isRestDay = isRestDay
        c.showsRestDayControl = true
        return c
    }

    // MARK: - The read (H9, R-12)

    /// One pass over the member's practice. A THROWN fetch is a store that cannot be read,
    /// which is the unreadable screen's own fact — never `.empty`, which would tell a member
    /// with a full practice that they have chosen nothing (Do-NOT #9). `try?` collapses
    /// exactly those two into one, which is why it is pinned out of this file.
    private func reload() {
        do {
            records = try RedesignHabitsWrites.activeHabits(in: modelContext)
            isUnreadable = false
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: habits fetch failed; unreadable, not empty")
            records = []
            isUnreadable = true
        }
        screen = RedesignHabitsResolver.resolve(isUnreadable: isUnreadable, activeCount: records.count)
        if step == .loading { step = .habits }
    }

    // MARK: - The primary action, per step

    private func primary() {
        switch step {
        case .loading:
            break
        case .habits:
            // The habits view's CTA is "Add a habit" and is handled by `addAction`; the only
            // primary on this root is the unreadable screen's "Try again".
            if screen == .unreadable { reload() }
        case .quizValues:
            // H3 / FD-54: the gate is emptiness. The shipped `canProceedFromWhatMatters` is a
            // two-to-four range and is NOT what the node draws.
            guard !RedesignHabitsMapping.valuesGated(selected: content.selectedCategories) else { return }
            step = .quizWeighs
        case .quizWeighs:
            step = .quizPace
        case .quizPace:
            generateProposal()
            step = .proposal
        case .proposal:
            // FD-79 (fix round 1, Important 2): a retake NEVER deactivates. The shipped
            // `saveResults` turns off every curated habit that is not in the new proposal
            // (`QuizViewModel.swift:57-60`), which would take a member's library-added habits
            // away without a word. `QuizViewModel.swift` is not edited: what was active before
            // the save is snapshotted here and put back after it. `records` IS that snapshot —
            // it is the container's own view of the active practice, loaded before the quiz
            // began and untouched by it.
            let preservedCuratedIDs = Set(records.compactMap(\.curatedID))
            viewModel.saveResults(context: modelContext)
            reactivateAfterRetake(curatedIDs: preservedCuratedIDs)
            applyProposalCues()
            // T5-1 (fix round 1). Either write above may have already raised `isUnreadable`;
            // reloading here regardless would re-read a store that is still fine and clear the
            // flag before a frame ever draws it — silent again. Gated on the same state, no new
            // state added.
            if !isUnreadable { reload() }
            step = .habits
        case .library:
            // T5-2 (fix round 2). The library sheet draws no unreadable state of its own while
            // open, so a `toggleLibrary` write that failed inside it looks fine — Done's own
            // reload must not be the thing that then silently clears the failure it never showed.
            if !isUnreadable { reload() }
            step = .habits
        case .custom:
            guard !content.customGated else { return }
            addCustomHabit()
            step = .habits
        case .bind:
            // H10: the bound flow is drawn and dead in this phase. "Leave it off" is the only
            // answer this screen can give, and it is the one it is drawn with.
            step = .habits
        case .cue(let target):
            commitCue(for: target)
            step = cueReturn
        }
    }

    // MARK: - Back

    private func back() {
        switch step {
        case .custom:
            step = .library
        case .bind, .library:
            step = .habits
        case .quizPace:
            step = .quizWeighs
        case .quizWeighs:
            step = .quizValues
        case .quizValues:
            // Entered ON the quiz with nothing on file: there is no list behind this screen to
            // go back to, so back leaves the flow.
            if entry == .quiz && records.isEmpty { dismiss() } else { step = .habits }
        case .proposal:
            step = .quizPace
        case .cue:
            step = cueReturn
        case .habits, .loading:
            dismiss()
        }
    }

    // MARK: - The quiz

    private func startQuiz() {
        viewModel.selectedCategories = []
        viewModel.selectedStressSources = []
        viewModel.pacePreference = .moderate
        proposalCues = [:]
        step = .quizValues
    }

    private func toggleChip(_ index: Int) {
        switch step {
        case .quizValues:
            guard HabitCategory.allCases.indices.contains(index) else { return }
            let category = HabitCategory.allCases[index]
            if viewModel.selectedCategories.contains(category) {
                viewModel.selectedCategories.remove(category)
            } else {
                viewModel.selectedCategories.insert(category)
            }
        case .quizWeighs:
            guard StressSource.allCases.indices.contains(index) else { return }
            let source = StressSource.allCases[index]
            if viewModel.selectedStressSources.contains(source) {
                viewModel.selectedStressSources.remove(source)
            } else {
                viewModel.selectedStressSources.insert(source)
            }
        default:
            break
        }
        // Fix plan A, Task 1 (ruling A-3's de-duplication). The chip's own tick moved into
        // `HabitsChip` (`HabitsContentBlocks.swift`), which is the only control that calls this
        // and which also covers `habCustom`'s categories — silent until now, because
        // `selectCustomCategory` never came through here. Firing again here would be two ticks
        // for one chip.
    }

    private func selectPace(_ index: Int) {
        guard PacePreference.allCases.indices.contains(index) else { return }
        viewModel.pacePreference = PacePreference.allCases[index]
        TitheHaptics.play(.selection)
    }

    /// C-3 / FD-54 (c) / ecosystem S8 (i). `viewModel.generateRecommendations()` is the shipped
    /// model's own step and is what clears `deselectedHabitIDs`, which `confirmedHabits` and
    /// `saveResults` both read — so it is called, not bypassed. Its LIST is then re-derived
    /// from the same answers through the pure mapping, because the shipped model hands the
    /// engine `Array(Set)`: the categories are ordered BEFORE the engine so the same answers
    /// return the same proposal on every launch, and the result is topped up from the UNCHOSEN
    /// values AFTER it so a pace the chosen values cannot fill is still filled. The engine
    /// itself is untouched and is not named in this file.
    private func generateProposal() {
        let ordered = RedesignHabitsMapping.orderedCategories(viewModel.selectedCategories)
        let stress = Array(viewModel.selectedStressSources)
        viewModel.generateRecommendations()
        viewModel.recommendedHabits = RedesignHabitsMapping.toppedUp(
            proposals: RedesignHabitsMapping.recommended(categories: ordered, stress: stress,
                                                         pace: viewModel.pacePreference),
            chosen: ordered,
            stress: stress,
            pace: viewModel.pacePreference
        )
        proposalCues = [:]
    }

    /// Ruling H4 — Swap cycles the row's own category. The row's cue goes with the habit it
    /// was chosen for rather than transferring to whatever replaces it.
    private func swapProposal(_ index: Int) {
        let replaced = proposalCuratedID(at: index)
        viewModel.recommendedHabits = RedesignHabitsMapping.swapped(
            proposals: viewModel.recommendedHabits, at: index
        )
        if let replaced, replaced != proposalCuratedID(at: index) { proposalCues[replaced] = nil }
        TitheHaptics.play(.selection)
    }

    /// Which habit a proposal ROW currently is. The row is how the member points at a habit;
    /// the habit is what a cue belongs to, and the two stop agreeing the moment the list moves.
    private func proposalCuratedID(at index: Int) -> String? {
        guard viewModel.recommendedHabits.indices.contains(index) else { return nil }
        return viewModel.recommendedHabits[index].id
    }

    // MARK: - The writes

    /// Hunt #16 (2026-09-20). A write that failed is a store that cannot be read, which is the
    /// unreadable screen's own fact — the same conclusion `reload()`'s catch already reaches
    /// (`:274-277`). One place, so the six arms below cannot drift apart. No haptic: nothing
    /// happened, and a haptic would acknowledge an act that did not land (Do-NOT #7, as
    /// amended).
    private func setUnreadable() {
        isUnreadable = true
        screen = RedesignHabitsResolver.resolve(isUnreadable: true, activeCount: records.count)
    }

    /// PC-9 — a haptic on every mark. `.tap` is the soft acknowledgement of a secondary tap:
    /// marking a habit is acknowledged, never celebrated (`.success` is the celebratory rung
    /// and is not used here), and unmarking feels exactly the same as marking.
    private func markHabit(_ id: String) {
        guard let uuid = UUID(uuidString: id) else { return }
        do {
            try RedesignHabitsWrites.toggleTodayMark(habitID: uuid, in: modelContext)
            TitheHaptics.play(.tap)
            reload()
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: a mark could not be written")
            setUnreadable()
        }
    }

    /// H7 — the library row toggles. Added rows come off by deactivation, so their history
    /// survives and adding them back reactivates the same row with the member's own cue on it.
    private func toggleLibrary(_ label: String) {
        guard let curated = CuratedHabit.library.first(where: { $0.name == label }) else { return }
        do {
            if content.addedLibraryLabels.contains(label) {
                try RedesignHabitsWrites.deactivate(curatedID: curated.id, in: modelContext)
                reload()
            } else {
                try RedesignHabitsWrites.addCurated(curated, in: modelContext)
                reload()
                // R-10: after Add, the cue chooser opens for that row.
                if let added = records.first(where: { $0.curatedID == curated.id }) {
                    openCue(.habit(id: added.id.uuidString), returningTo: .library)
                }
            }
            TitheHaptics.play(.selection)
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: a library change could not be written")
            setUnreadable()
        }
    }

    /// Fix round 1, Important 1. The cue is attached to the row this write ACTUALLY ADDED, and
    /// to nothing else.
    ///
    /// The first version wrote it to `records.last` unconditionally. When `addCustom` threw,
    /// nothing was added and `records.last` was an EXISTING habit — so a failed write silently
    /// overwrote the cue on a habit the member already had. The row is now identified by
    /// difference against a snapshot taken before the write; a write that added nothing yields
    /// nil and no cue is written at all.
    private func addCustomHabit() {
        // Minor: the same bounds check `toggleChip` already makes. The chips are drawn from
        // this enum, so an out-of-range index is a bug elsewhere — and the right answer to it
        // is to write nothing, not to trap.
        guard HabitCategory.allCases.indices.contains(customCategory) else { return }
        let cue = customCue
        let before = Set(records.map(\.id))
        var wroteSuccessfully = true
        do {
            // `customText` is the RAW field now (C-2, corrected 2026-09-15); `addCustom` trims
            // and caps it itself, so what lands on file is what the field was showing.
            try RedesignHabitsWrites.addCustom(name: customText,
                                               category: HabitCategory.allCases[customCategory],
                                               in: modelContext)
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: a habit could not be written")
            wroteSuccessfully = false
            setUnreadable()
        }
        // Hunt #16. A failed write must never eat what the member typed — the old code cleared
        // both fields unconditionally right here, whatever `addCustom` did.
        guard wroteSuccessfully else { return }
        customText = ""
        customCue = ""
        reload()
        guard !cue.isEmpty,
              let added = RedesignHabitsMapping.newlyAdded(before: before, after: records.map(\.id))
        else { return }
        writeCue(cue, to: added)
        // T5-2 (fix round 2). Found by the same audit as the `.library` site: `writeCue` can
        // fail here too, and an unconditional reload would silently clear the flag it just set.
        if !isUnreadable { reload() }
    }

    // MARK: - R-10 · the cue

    /// `returningTo` is explicit rather than derived from the target, because the SAME target
    /// is opened from two places: the habits row (which returns to the list) and the library's
    /// Add (which returns to the library, so a member adding three habits is not thrown out of
    /// the sheet three times).
    private func openCue(_ target: CueTarget, returningTo destination: Step) {
        cueOwnWords = ""
        cueSelected = nil
        switch target {
        case .habit(let id):
            if let uuid = UUID(uuidString: id),
               let existing = records.first(where: { $0.id == uuid })?.habitDescription {
                preselect(existing)
            }
        case .proposal(let index):
            preselect(proposalCuratedID(at: index).flatMap { proposalCues[$0] } ?? "")
        case .custom:
            preselect(customCue)
        }
        cueReturn = destination
        step = .cue(target)
    }

    /// A cue already on file opens the chooser on the row it was chosen from — a preset if it
    /// is one of P-16's five, the member's own words otherwise.
    private func preselect(_ cue: String) {
        guard !cue.isEmpty else { return }
        if let index = RedesignHabitsScreen.Copy.cueOptions.firstIndex(of: cue) {
            cueSelected = index
        } else {
            cueSelected = RedesignHabitsScreen.Copy.cueOwnWordsIndex
            cueOwnWords = cue
        }
    }

    private var chosenCue: String {
        guard let selected = cueSelected,
              RedesignHabitsScreen.Copy.cueOptions.indices.contains(selected) else { return "" }
        return selected == RedesignHabitsScreen.Copy.cueOwnWordsIndex
            ? cueOwnWords
            : RedesignHabitsScreen.Copy.cueOptions[selected]
    }

    private func commitCue(for target: CueTarget) {
        let cue = chosenCue
        guard !cue.isEmpty else { return }
        switch target {
        case .habit(let id):
            guard let uuid = UUID(uuidString: id) else { return }
            writeCue(cue, to: uuid)
            // T5-1 (fix round 1). Same gate as the `.proposal` step: a failed `writeCue` already
            // raised `isUnreadable`, and reloading regardless would silently clear it.
            if !isUnreadable { reload() }
        case .proposal(let index):
            guard let curatedID = proposalCuratedID(at: index) else { return }
            proposalCues[curatedID] = cue
        case .custom:
            customCue = cue
        }
    }

    /// FD-79's second half: the correction, made after the shipped save rather than inside it.
    ///
    /// ⚠️ CORRECTED 2026-09-20 (hunt #16): "A failure here is logged and nothing else" was the
    /// bug — a write that could not put the member's habits back is exactly the fact the
    /// unreadable screen exists to carry, and the member still has their proposal either way.
    private func reactivateAfterRetake(curatedIDs: Set<String>) {
        guard !curatedIDs.isEmpty else { return }
        do {
            try RedesignHabitsWrites.reactivate(curatedIDs: curatedIDs, in: modelContext)
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: a retake could not put back what was already chosen")
            setUnreadable()
        }
    }

    /// The proposal's cues land the moment `saveResults` has put the rows on file — matched by
    /// `curatedID`, which is what the proposal row and the saved row have in common.
    ///
    /// ⚠️ CORRECTED 2026-09-15 (final review, Minor 1): the map was keyed by row index and the
    /// index was resolved through `viewModel.confirmedHabits` — a FILTERED list
    /// (`QuizViewModel.swift:32-34`). A habit dropping out of the proposal shifts every index
    /// behind it, so the cue the member wrote for one habit was written onto the next one down.
    /// The key is the habit's own id now, so there is no index left to shift.
    private func applyProposalCues() {
        guard !proposalCues.isEmpty else { return }
        do {
            let all = try RedesignHabitsWrites.activeHabits(in: modelContext)
            let onFile = Dictionary(uniqueKeysWithValues: all.compactMap { habit in
                habit.curatedID.map { (habit.id, $0) }
            })
            for write in RedesignHabitsMapping.cueWrites(proposalCues, onFile: onFile) {
                writeCue(write.cue, to: write.habitID)
            }
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: the cues could not be attached")
            setUnreadable()
        }
        proposalCues = [:]
    }

    private func writeCue(_ cue: String, to habitID: UUID) {
        do {
            try RedesignHabitsWrites.setCue(habitID: habitID, cue: cue, in: modelContext)
        } catch {
            TitheLog.general.error("RedesignHabitsFlow: a cue could not be written")
            setUnreadable()
        }
    }

    // MARK: - R-9 · the rest day

    /// Chosen for TODAY, and midnight ends it. The rows still toggle on a rest day and the
    /// tenure tally is unaffected — what changes is that the day's count is not computed and
    /// not shown.
    /// Task 4b, Step 1(a). One named place, called from `onAppear` and from the scene coming
    /// back to `.active`, so the two cannot drift apart.
    private func refreshRestDay() {
        isRestDay = RedesignHabitsWrites.isRestDay()
    }

    private func toggleRestDay() {
        isRestDay.toggle()
        RedesignHabitsWrites.setRestDay(isRestDay)
        TitheHaptics.play(.selection)
    }
}
