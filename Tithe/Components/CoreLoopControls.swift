import SwiftUI

// MARK: - Core loop gate controls (UI 2.0 core-loop rebuild, spec §4.3/§4.6/§5)
//
// The two gate controls the exit chain hangs on: `SlideToCommit` (commitReview,
// §4.3 — lives beside `SlideToAct` in AppControls.swift, since that's the view
// it ports its drag/velocity/VoiceOver machinery from) and `HoldToConfirm`
// (exitPending, §4.6 — this file). Both delegate their threshold/timing state
// to a small pure, mutating-struct model (`SlideCommitModel` /
// `HoldConfirmModel`) so `CoreLoopControlsTests` can drive the 72% commit
// threshold and the 900ms hold duration directly, with no view or simulator
// involved. The models are value types — cheap to copy into `@State`, and a
// `release()`/`releaseEarly()`/fire latches so a stray gesture callback after
// the gate has already resolved can never re-fire or un-commit it.

// MARK: - SlideCommitModel

/// Progress/threshold model backing `SlideToCommit` (spec §4.3). The view
/// calls `update(fraction:)` continuously while dragging and `release()` on
/// drag end (or its VoiceOver custom-action equivalent) — this struct owns
/// the 72% commit math so XCTest can pin it without touching SwiftUI.
struct SlideCommitModel {
    /// Fraction of the track already crossed, 0...1. Reads 0 immediately
    /// after a below-threshold `release()` snaps it back.
    private(set) var fraction: Double = 0
    /// True once `fraction` has reached `threshold`. Drives the
    /// "Slide to commit" → "Release to commit" label swap (`label(default:release:)`).
    private(set) var pastThreshold: Bool = false
    /// True once `release()` has been called while `pastThreshold` was true.
    /// Latches — once set, `update`/`release` are no-ops.
    private(set) var committed: Bool = false

    /// Fraction of the track the knob must cross to commit. Locked at 72%
    /// per spec §4.3 — injectable only so tests can exercise other values
    /// without duplicating the model.
    let threshold: Double

    init(threshold: Double = 0.72) {
        self.threshold = threshold
    }

    /// Called continuously while dragging with the knob's current fraction
    /// of the track (0...1, clamped by the caller against the track width).
    mutating func update(fraction: Double) {
        guard !committed else { return }
        self.fraction = fraction
        self.pastThreshold = fraction >= threshold
    }

    /// Called on drag end (or the VoiceOver custom-action path). Commits if
    /// past threshold; otherwise snaps `fraction` back to zero — the
    /// visual "snap-back" the view animates.
    mutating func release() {
        guard !committed else { return }
        if pastThreshold {
            committed = true
        } else {
            fraction = 0
            pastThreshold = false
        }
    }

    /// Picks between the persistent track label and the past-threshold label
    /// — the swap the view renders ("Slide to commit" → "Release to commit",
    /// spec §4.3). A pure function so the swap itself is unit-testable
    /// without a view.
    func label(default defaultLabel: String, release releaseLabel: String) -> String {
        pastThreshold ? releaseLabel : defaultLabel
    }
}

// MARK: - HoldConfirmModel

/// Progress/timing model backing `HoldToConfirm` (spec §4.6). The view calls
/// `tick(elapsed:)` with the total held duration while the gesture is active
/// and `releaseEarly()` when the gesture ends before firing — this struct
/// owns the 900ms fire math so XCTest can pin it without a timer or a view.
struct HoldConfirmModel {
    /// 0...1 — how far through `duration` the current (or most recent) hold
    /// has progressed. Reset to 0 by `releaseEarly()`/`invalidate()` unless
    /// already fired.
    private(set) var progress: Double = 0
    /// True once `tick(elapsed:)` has observed `elapsed >= duration`.
    /// Latches — once set, `tick`/`releaseEarly`/`invalidate` are no-ops, so
    /// a lingering gesture callback after completion can't reset or re-fire
    /// the control.
    private(set) var fired: Bool = false

    /// Bumped by `invalidate()` — e.g. the hosting view disappearing
    /// mid-hold (a phase change dismissing the exit-chain cover this control
    /// lives on, for instance). `tick(elapsed:)` only advances/fires while
    /// `activeGeneration` matches `generation`; `invalidate()` desyncs them,
    /// so a `tick` call that arrives after invalidation — e.g. from a
    /// `DispatchQueue.asyncAfter` completion the view scheduled before the
    /// gesture was cancelled and could only best-effort cancel — can never
    /// fire against it. Starts equal so a fresh model ticks normally with no
    /// explicit `beginHold()` required.
    private(set) var generation: Int = 0
    private var activeGeneration: Int = 0

    /// Seconds the gesture must be held to fire. Locked at 900ms per spec
    /// §4.6, injectable (default 0.9) so a view config stays pinnable.
    let duration: Double

    init(duration: Double = 0.9) {
        self.duration = duration
    }

    /// Marks the start of a hold, resyncing to the current generation. The
    /// view calls this when the gesture begins — including a fresh press
    /// after a prior hold was cancelled by `invalidate()`. No-op once fired.
    mutating func beginHold() {
        guard !fired else { return }
        activeGeneration = generation
    }

    /// Called continuously while the hold gesture is active with the total
    /// elapsed hold time in seconds. Fires exactly at `elapsed >= duration`
    /// — but only for a hold whose generation hasn't been invalidated.
    mutating func tick(elapsed: Double) {
        guard !fired, activeGeneration == generation else { return }
        progress = duration > 0 ? min(elapsed / duration, 1) : 1
        if elapsed >= duration {
            fired = true
            progress = 1
        }
    }

    /// Called when the hold gesture ends before firing — resets `progress`
    /// to zero (the "release before 900ms" case, spec §4.6). No-op once
    /// already fired.
    mutating func releaseEarly() {
        guard !fired else { return }
        progress = 0
    }

    /// Cancels any hold in flight — bumps `generation` so a `tick` call that
    /// captured the prior generation (a scheduled completion callback the
    /// view could only best-effort cancel) can never fire against it, and
    /// resets the visible progress. Call when the hosting view disappears
    /// mid-hold. No-op once already fired (a completed hold can't be
    /// un-fired by a late disappearance).
    mutating func invalidate() {
        guard !fired else { return }
        generation += 1
        progress = 0
    }
}

// MARK: - Hold to confirm (UI 2.0 core-loop — exitPending's gate 2, §4.6)

/// The exitPending step-away gate: a transparent pill that fires only after a
/// full 900ms continuous hold — releasing early resets the rouge progress
/// fill to zero, so a member can't "flick" past it the way a tap or short
/// swipe would. Progress/timing state lives in `HoldConfirmModel` (above) so
/// XCTest drives the 900ms threshold without a timer or a view.
///
/// Rouge `rgba(211,41,41,0.5)` — `TitheColors.rouge.opacity(0.5)`, the exact
/// value the spec pins — is this control's ONLY sanctioned appearance in the
/// exit chain (spec §4.6): nothing else in the core-loop screens uses rouge.
struct HoldToConfirm: View {
    var label: String = "Hold to step away"
    let duration: Double
    let onConfirm: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: HoldConfirmModel
    /// Drives the visible fill width. Kept separate from `model.progress` so
    /// the fill can animate smoothly (`withAnimation(.linear(duration:))`)
    /// while the model stays a plain, non-animated value the timer callback
    /// updates in one shot at completion.
    @State private var visualProgress: CGFloat = 0
    /// Bumped on every press-down/release/cancel so a delayed completion
    /// callback from a superseded press can recognize it's stale and no-op.
    /// This is a VIEW-level convenience only, scoped to a single live view
    /// instance — the actual cross-lifetime guarantee (a hold can't fire
    /// after the view disappears) is `HoldConfirmModel`'s own generation
    /// counter, invalidated in `.onDisappear` below.
    @State private var pressToken = UUID()

    init(label: String = "Hold to step away", duration: Double = 0.9, onConfirm: @escaping () -> Void) {
        self.label = label
        self.duration = duration
        self.onConfirm = onConfirm
        _model = State(initialValue: HoldConfirmModel(duration: duration))
    }

    private let pillHeight: CGFloat = 52

    // Borderless by default (spec/node treatment, founder-gate-2 §6: the v2
    // node's "Hold to step away" pill carries no visible stroke at any zoom
    // — verified directly against the node, fix-wave micro-round 2026-08-30,
    // computed style 0px border/transparent background all the way to the
    // button root). `Capsule().fill(Color.clear)` keeps the exact shape
    // geometry the background rouge fill, text overlay, and `contentShape`
    // below all key off, without drawing a hairline the node doesn't have.
    // Only one call site exists today (`EarlyExitDecisionView`) — a default
    // change is the right scope (YAGNI); reach for a `showsBorder` param
    // instead if a second consumer ever needs the outlined treatment back.
    var body: some View {
        GeometryReader { geo in
            Capsule()
                .fill(Color.clear)
                .background(alignment: .leading) {
                    Capsule()
                        .fill(TitheColors.rouge.opacity(0.5))
                        .frame(width: geo.size.width * visualProgress)
                        .allowsHitTesting(false)
                }
                .overlay(
                    Text(label)
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink)
                        .allowsHitTesting(false)
                )
                .contentShape(Capsule())
        }
        .frame(height: pillHeight)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in startHold() }
                .onEnded { _ in endHold() }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(.isButton)
        // VoiceOver users can't perform a timed hold gesture — the default
        // activation (double-tap) fires immediately, the accessible
        // equivalent SlideToAct establishes for its own non-drag path.
        .accessibilityAction { performHoldViaVoiceOver() }
        // The hosting screen can be torn down mid-hold from OUTSIDE this
        // view's own gesture — e.g. a phase change dismissing the cover this
        // control lives on in the exit chain, with no `.onEnded` ever
        // firing. Without this, the `DispatchQueue.asyncAfter` completion
        // `startHold()` schedules below would still land after `duration`
        // and fire `onConfirm()` against a dead call site. `invalidate()`
        // desyncs the model's generation so that completion's `tick` call
        // becomes a guaranteed no-op even though it still runs.
        .onDisappear { cancelHold() }
    }

    private func startHold() {
        guard !model.fired, visualProgress == 0 else { return }
        model.beginHold()
        let token = UUID()
        pressToken = token
        withAnimation(reduceMotion ? nil : .linear(duration: duration)) {
            visualProgress = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            guard pressToken == token, !model.fired else { return }
            model.tick(elapsed: duration)
            fire()
        }
    }

    private func endHold() {
        guard !model.fired else { return }
        pressToken = UUID() // invalidates any in-flight completion callback
        model.releaseEarly()
        withAnimation(reduceMotion ? nil : AppMotion.snapBack) {
            visualProgress = 0
        }
    }

    /// The disappearance path: unlike `endHold()`, there is no gesture-end
    /// event to hang this on, so it runs from `.onDisappear` instead.
    /// `model.invalidate()` is the real guarantee (guards `tick` even if a
    /// scheduled completion still runs); resetting `pressToken`/
    /// `visualProgress` is just tidy state for a view instance that might
    /// still be alive (e.g. scrolled off-screen, not actually deallocated).
    private func cancelHold() {
        guard !model.fired else { return }
        pressToken = UUID()
        model.invalidate()
        visualProgress = 0
    }

    private func fire() {
        visualProgress = 1
        TitheHaptics.holdComplete()
        onConfirm()
    }

    private func performHoldViaVoiceOver() {
        guard !model.fired else { return }
        model.beginHold()
        model.tick(elapsed: duration)
        visualProgress = 1
        fire()
    }
}

// MARK: - DialModel (CountdownDial tick math, spec §4.4)

/// Pure tick math backing `CountdownDial` (spec §4.4 — 60 ticks at 6°
/// spacing). Given the session's `total` and `remaining` duration in
/// minutes, this computes how many of the 60 ticks read as "elapsed" and
/// formats the center "H:MM" label. A plain value type — no view, no
/// `Date`/`Timer` — so `CoreLoopControlsTests` can pin the tick count,
/// per-tick length/opacity, and center-string format directly, the same way
/// `SlideCommitModel`/`HoldConfirmModel` isolate their gate math above.
struct DialModel {
    /// Number of ticks around the ring — locked at 60 per spec §4.4.
    static let tickCount = 60

    /// Total session duration, in minutes.
    let total: Double
    /// Remaining duration, in minutes. May exceed `total` transiently (a
    /// deadline nudged later) — `elapsedTickCount` clamps that back to 0
    /// elapsed instead of going negative.
    let remaining: Double

    /// How many of the 60 ticks read as elapsed (ink@0.66) vs. remaining
    /// (ink@0.16) — `floor(elapsedFraction * 60)`, clamped 0...60.
    let elapsedTickCount: Int

    init(total: Double, remaining: Double) {
        self.total = total
        self.remaining = remaining
        let elapsedFraction: Double
        if total > 0 {
            elapsedFraction = 1 - (remaining / total)
        } else {
            // No well-defined fraction for a zero/negative total — a fully
            // drained `remaining` reads as fully elapsed, anything else as
            // not-yet-started, rather than dividing by zero.
            elapsedFraction = remaining <= 0 ? 1 : 0
        }
        let clamped = min(1, max(0, elapsedFraction))
        elapsedTickCount = min(Self.tickCount, max(0, Int(floor(clamped * Double(Self.tickCount)))))
    }

    /// Tick length in points — every 5th tick (0, 5, 10, ...) is the long
    /// 13px mark; the rest are 8px (spec §4.4). Pure function of the index
    /// alone, independent of elapsed state — this is the rule the brief's
    /// mutant drops (all ticks 8px) to confirm `testDialModelTickLengths`
    /// actually exercises it.
    func length(forTick index: Int) -> CGFloat {
        index % 5 == 0 ? 13 : 8
    }

    /// Tick opacity — `index < elapsedTickCount` reads as elapsed (ink@0.66),
    /// otherwise remaining (ink@0.16). Spec §4.4.
    func opacity(forTick index: Int) -> Double {
        index < elapsedTickCount ? 0.66 : 0.16
    }

    /// Minute-precision "H:MM" center label — no seconds; hours may be 0.
    /// Exposed as a `static` function (not just an instance property) so
    /// tests can pin the format directly against a bare minute value
    /// without constructing a full total/remaining pair.
    static func formatCenter(minutes: Double) -> String {
        let wholeMinutes = max(0, Int(minutes.rounded(.down)))
        let hours = wholeMinutes / 60
        let mins = wholeMinutes % 60
        return "\(hours):\(String(format: "%02d", mins))"
    }

    /// The center label for this model's own `remaining` duration.
    var centerString: String {
        Self.formatCenter(minutes: remaining)
    }
}

// MARK: - CountdownDial (shield's active-session dial, spec §4.4)

/// The shield screen's centerpiece: a 296×296 ring of 60 tick marks (spec
/// §4.4) with the remaining time as "H:MM" in the center, under a caller-
/// supplied caption (e.g. "left to reclaim" — that copy pin lives with the
/// shield screen task, not this shared component). Tick math lives entirely
/// in `DialModel` above; this view is a thin renderer over it.
struct CountdownDial: View {
    /// Total session duration, in minutes.
    let total: Double
    /// Remaining duration, in minutes.
    let remaining: Double
    /// Caption under the center figure (e.g. "left to reclaim").
    let subtitle: String

    private static let size: CGFloat = 296
    /// Distance from center to a tick's OUTER end, inset from the full
    /// 296×296 frame so even the longest (13px) tick stays inside it.
    private static let tickRadius: CGFloat = size / 2 - 4

    private var model: DialModel { DialModel(total: total, remaining: remaining) }

    var body: some View {
        ZStack {
            ForEach(0..<DialModel.tickCount, id: \.self) { index in
                tick(at: index)
            }
            VStack(spacing: 6) {
                Text(model.centerString)
                    .font(TitheType.dialFigure58)
                    .monospacedDigit()
                    .foregroundColor(TitheDark.ink)
                Text(subtitle)
                    .font(TitheType.caption)
                    .foregroundColor(TitheDark.ink70)
            }
        }
        .frame(width: Self.size, height: Self.size)
        // One accessible element carrying both the figure and the caption —
        // VoiceOver shouldn't have to swipe between 61 separate tick views
        // and a two-line label to get "1:12 left to reclaim."
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(model.centerString) \(subtitle)"))
    }

    private func tick(at index: Int) -> some View {
        let length = model.length(forTick: index)
        return Capsule()
            .fill(TitheDark.ink.opacity(model.opacity(forTick: index)))
            .frame(width: 2, height: length)
            .offset(y: -(Self.tickRadius - length / 2))
            .rotationEffect(.degrees(Double(index) * 6))
    }
}

// MARK: - FactCell (labeled fact tile, spec §4.3 commitReview)

/// A single slim ROW fact — commitReview's three FactCells (spec §4.3:
/// "YOU SET THE VALUE" / "$25", etc.), but generic enough for any core-loop
/// screen that needs the same label/value pairing.
///
/// Fix wave 2026-08-30 (F3, founder gate): the triplet was shipping as three
/// oversized, chunky rounded tiles. `Tithe Commit Flow.dc.html`'s `isReview`
/// branch (the served v2 node — .planning/specs/2026-08-29-core-loop-
/// rebuild-design.md §4.3's "measured decision layout") sets each
/// `reviewCells` row's value at 19pt MEDIUM (`factValue19`), tracked
/// −0.02em, at 56%-opacity ink for the eyebrow — not the 32pt regular this
/// cell shipped with. That size alone (32 -> 19) is what made the built
/// triplet read as chunky: the padding (14/17), radius (16) and fill
/// (`ink.opacity(0.09)`) `CommitReviewView.factCellCard` already wraps this
/// in were already the node's own numbers.
///
/// Fix wave 2 (2026-08-30, treatment gap): F3 fixed the TYPE but kept a
/// label-over-value VStack, judging the node's row direction unsafe for
/// this screen's longer pinned values ("and never touches your money", 29
/// chars). That judgment call was the actual remaining gap flagged against
/// `commitreview-reference-node.png` — the node's row IS the treatment
/// (`display:flex;flex-direction:row;align-items:baseline;justify-content:
/// space-between`, eyebrow left, value right-aligned), not an optional
/// layout the built screen could substitute a stack for. Transcribed here
/// as an `HStack` with `.firstTextBaseline` alignment (node's
/// `align-items:baseline`): the eyebrow gets `layoutPriority(1)` so it never
/// compresses, and the value gets `.frame(maxWidth: .infinity, alignment:
/// .trailing)` + `.lineLimit(2)` so it claims the remaining row width and
/// wraps to a right-aligned second line under Dynamic Type or a long value
/// — spec §5's own contract ("fact cells wrap to two lines"), now met by
/// the row itself rather than by falling back to a stack. Only
/// `factSetValueEyebrow`'s value is genuinely short-form (currency or a
/// fitness unit target); `factMoveValue`/`factVerifyValue` are the two rows
/// that actually exercise the 2-line wrap on a real device width — checked
/// on-simulator against `commitreview-ours.png`, not just reasoned about.
struct FactCell: View {
    let eyebrow: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(eyebrow.uppercased())
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink.opacity(0.56))
                .layoutPriority(1)
            Text(value)
                .font(TitheType.factValue19)
                .tracking(TitheType.Tracking.factValue19)
                .foregroundColor(TitheDark.ink)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        // One accessible element ("you set the value, $25") rather than two
        // VoiceOver stops for a single fact.
        .accessibilityElement(children: .combine)
    }
}

// MARK: - ProtoPill (small labeled pill)

/// A small labeled pill on the dark ground — tile surface, hairline stroke,
/// caption type. Mirrors the prototype's path-pill treatment without
/// carrying any of that comp's path-specific behavior (selection state,
/// icon, etc.) — just the shared visual shell, kept minimal per YAGNI.
struct ProtoPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(TitheType.caption)
            .foregroundColor(TitheDark.ink80)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(TitheDark.tile)
                    .overlay(Capsule().strokeBorder(TitheDark.hairline, lineWidth: 1))
            )
    }
}

// MARK: - SwipeDeck (vertical-scroll-reserving card deck, spec §5)

/// A generic horizontal-paging card deck, built now with NO consumer this
/// slice (a future task wires a screen to it). Per spec §5 ("SwipeDeck
/// reserves vertical for scroll"), its drag gesture only claims the touch
/// stream once a drag is horizontal-dominant — a vertical-dominant drag
/// leaves the gesture's state untouched, so the touch stream stays
/// available to an ancestor `ScrollView`. This is the same
/// `.highPriorityGesture` construct `SlideToCommit` already uses
/// (`AppControls.swift`) to claim a horizontal drag on a screen with no
/// competing horizontal gesture; here it's additionally gated on direction
/// so a vertical scroll isn't blocked the way an ungated `highPriorityGesture`
/// would block it.
///
/// Kept intentionally minimal (YAGNI) — no configuration surface beyond the
/// cards themselves and an index binding; no page indicator, no spacing
/// knob, no programmatic animation override.
struct SwipeDeck<Content: View>: View {
    @Binding var index: Int
    let cardCount: Int
    let content: (Int) -> Content

    @GestureState private var dragOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(index: Binding<Int>, cardCount: Int, @ViewBuilder content: @escaping (Int) -> Content) {
        self._index = index
        self.cardCount = cardCount
        self.content = content
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            HStack(spacing: 0) {
                ForEach(0..<cardCount, id: \.self) { i in
                    content(i)
                        .frame(width: width)
                }
            }
            .offset(x: -CGFloat(index) * width + dragOffset)
            .highPriorityGesture(
                DragGesture(minimumDistance: 12)
                    .updating($dragOffset) { value, state, _ in
                        guard isHorizontalDominant(value) else { return }
                        state = value.translation.width
                    }
                    .onEnded { value in
                        guard isHorizontalDominant(value) else { return }
                        let threshold = width * 0.3
                        var newIndex = index
                        if value.translation.width < -threshold, index < cardCount - 1 {
                            newIndex += 1
                        } else if value.translation.width > threshold, index > 0 {
                            newIndex -= 1
                        }
                        withAnimation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.85)) {
                            index = newIndex
                        }
                    }
            )
            .animation(reduceMotion ? nil : .interactiveSpring(), value: dragOffset)
        }
        .clipped()
    }

    /// A drag only belongs to this deck once its horizontal translation
    /// outpaces its vertical translation — otherwise it's a scroll gesture
    /// meant for the parent, per spec §5.
    private func isHorizontalDominant(_ value: DragGesture.Value) -> Bool {
        abs(value.translation.width) > abs(value.translation.height)
    }
}

// MARK: - StakeSliderModel (sessionSetup's drag slider curve, spec §2 CL-9 / §4.1)

/// Pure curve math backing sessionSetup's stake slider: a 0...1 drag fraction
/// maps to a dollar amount (or, reused unchanged for the fitness 4-up row, a
/// native-unit target) on an exponential curve — CL-9 locks the money case at
/// `min: 10, max: 200, exponent: 2.2`. A plain value type, same posture as
/// `SlideCommitModel`/`HoldConfirmModel`/`DialModel` above: no view, no
/// `Double` state beyond its own three constants, so `CoreLoopControlsTests`
/// pins the curve directly.
///
/// `min`/`max` shadow Swift's global `min`/`max` functions inside this type's
/// own methods — disambiguated there with the `Swift.` prefix, same tension
/// `SlideCommitModel.threshold` sidesteps by not needing the global at all.
struct StakeSliderModel {
    /// Floor of the range (spec: $10 — `TitheAmountPolicy.floor`).
    let min: Double
    /// Ceiling of the range (spec: $200 — `TitheAmountPolicy.cap`; CL-9 locks
    /// this against the prototype's own stale $500 mock).
    let max: Double
    /// Curve exponent — CL-9 locks this at 2.2. A higher exponent compresses
    /// the low end of the drag range more tightly (most of the track reads as
    /// "cheap", with the top of the track accelerating quickly to the cap).
    let exponent: Double

    init(min: Double = TitheAmountPolicy.floor, max: Double = TitheAmountPolicy.cap, exponent: Double = 2.2) {
        self.min = min
        self.max = max
        self.exponent = exponent
    }

    /// The unrounded curve value for a fraction — exposed separately from
    /// `value(forFraction:)` so a test can pin the exact exponential midpoint
    /// (`10 + 190 * pow(0.5, 2.2)`) without whole-dollar rounding noise, and
    /// so the curve's strict monotonicity can be verified independent of
    /// where two adjacent whole-dollar amounts happen to collide (inevitable
    /// at the compressed low end of a $190 range sampled at 100 points — see
    /// `CoreLoopControlsTests.testStakeSliderModelRawCurveIsStrictlyMonotonic`).
    /// Fraction is clamped to 0...1 first so an out-of-range caller degrades
    /// to an endpoint rather than extrapolating past it.
    func rawValue(forFraction fraction: Double) -> Double {
        let clamped = Swift.min(1, Swift.max(0, fraction))
        return min + (max - min) * pow(clamped, exponent)
    }

    /// Dollar (or native-unit) value for a 0...1 slider fraction, rounded to
    /// the nearest whole unit — the same `.rounded()` convention
    /// `StakeDial`'s drag handler uses (Screen9_Amount.swift). The floor and
    /// cap are returned exactly (not `rawValue`'s clamped-then-curved
    /// result) so `value(forFraction: 0) == min` and `value(forFraction: 1)
    /// == max` hold precisely rather than "to within rounding".
    func value(forFraction fraction: Double) -> Double {
        if fraction <= 0 { return min }
        if fraction >= 1 { return max }
        return rawValue(forFraction: fraction).rounded()
    }

    /// Inverse of `value(forFraction:)` — the slider fraction that reproduces
    /// a given amount, e.g. to seed the knob position from a stored value on
    /// appear. The amount clamps into `min...max` first so an out-of-range
    /// stored value (an older policy's cap, say) degenerates to an endpoint
    /// fraction instead of a NaN from a negative base or an out-of-domain
    /// `pow`.
    func fraction(forValue value: Double) -> Double {
        guard max > min else { return 0 }
        let clamped = Swift.min(max, Swift.max(min, value))
        return pow((clamped - min) / (max - min), 1 / exponent)
    }
}
