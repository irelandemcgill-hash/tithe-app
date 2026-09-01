import SwiftUI

// MARK: - CommitReviewView ("Your Tithe" — core-loop rebuild, Task 7, CL-7)
//
// Spec §4.3 (`.planning/specs/2026-08-29-core-loop-rebuild-design.md`), CL-7:
// the "Your Tithe" triplet vocabulary model, replacing the built prototype's
// own "Two hours. Reclaim them." headline (founder ruling). Step 3 — the
// last step — of `SetupFlowView`'s three-step container; its `SlideToCommit`
// is where the session actually starts (Controller Ruling A: the setup
// step's own CTA no longer starts the session directly — it advances to this
// screen instead, and `SetupFlowView` wires `onCommit` to the exact
// `sessionService.startSession(durationMinutes:activitySelection:)` +
// `dismiss()` call `SessionSetupView.beginSession()` used to make itself).
//
// Ground is the radial `#342624 → #1A1211 → #0E0908` (spec §4.3) — screen-
// specific, not a `TitheDark` token (no other screen carries this radial).
// The bottom 340pt photo goes through `commitReviewGround`'s
// `EditorialImageView` mount exactly like every other imagery slot — no
// per-image tuning at this call site, per R9.
struct CommitReviewView: View {

    @EnvironmentObject var onboardingState: OnboardingState

    /// Fires on the top-left back chevron — `SetupFlowView` wires this to
    /// `SetupFlowModel.goBack()` (review → paths).
    var onBack: () -> Void = {}
    /// Fires once `SlideToCommit` crosses its 72% threshold and releases —
    /// `SetupFlowView` wires this to the preserved session-start call.
    var onCommit: () -> Void = {}

    private static let bottomPhotoHeight: CGFloat = 340

    var body: some View {
        ZStack {
            radialGround.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                EditorialImageView(slot: .commitReviewGround)
                    .frame(height: Self.bottomPhotoHeight)
            }
            .ignoresSafeArea(edges: .bottom)

            VStack(spacing: 0) {
                topBar
                Spacer().frame(height: 32)
                contentColumn
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 44)
        }
        .showThirds()
    }

    // MARK: - Ground (spec §4.3 — radial, screen-specific)

    private var radialGround: some View {
        TitheDark.radial(top: TitheDark.radialTopEspresso)
    }

    // MARK: - Top bar (quiet back chevron + symbol top-center, spec §3/§5)

    private var topBar: some View {
        ZStack {
            Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                .accessibilityHidden(true)
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheDark.ink80)
                        .frame(width: 42, height: 42)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.leading, -6)
        }
        .frame(height: 42)
        .padding(.top, 24)
    }

    // MARK: - Content column (decision-moment layout, spec §4.3)

    /// F3 fix (founder gate, 2026-08-30): the node (`Tithe Commit Flow.
    /// dc.html`'s `isReview` branch) lays this whole column into a
    /// `top:120;bottom:44` container with a SINGLE `flex:1` between the fact
    /// cells and the honesty line — headline/cells stay pinned near the top,
    /// and that one flexible gap pushes the honesty line + `SlideToCommit`
    /// all the way down to the container's bottom edge. This view used to
    /// wrap `contentColumn` in an outer trailing `Spacer()` (in the parent
    /// `body`) with only a `Spacer(minLength: 24)` inside — since nothing
    /// gave this column itself the extra height to distribute, that inner
    /// spacer never expanded past its 24pt floor, and the whole block
    /// (including the honesty line and the slide control) sat packed
    /// together right under `topBar`, landing on the STILL-FADING-IN top
    /// portion of `commitReviewGround`'s photo instead of its fully-masked,
    /// legible bottom band — exactly the illegibility the founder flagged.
    /// `.frame(maxHeight: .infinity, alignment: .top)` here (with the outer
    /// trailing `Spacer()` removed) gives this VStack the parent's full
    /// remaining height, so the SAME internal `Spacer(minLength: 24)` now
    /// has real room to expand and reproduces the node's stacking exactly.
    private var contentColumn: some View {
        VStack(spacing: 0) {
            // Font retargeted `title34` -> `title34Bold` (Task 18(c), dated
            // scope addition 2026-09-01). Verified against this screen's
            // own governing artifact, `Tithe Commit Flow.dc.html`'s
            // `isReview` branch (the same file `factValue19`'s doc comment
            // already cites for this screen's `reviewCells` styling):
            // `font-weight:700` on that branch's headline div, consistent
            // across the 2026-08-28/-30/-31 drops. That branch's headline
            // text ("Two hours. Reclaim them.") and size (30px) differ from
            // what ships here ("Your Tithe" at 34pt) — a pre-existing
            // content/size divergence this task does not touch (Task 18
            // corrects WEIGHT, not copy or size) — but the weight signal
            // itself is unambiguous and this is the only concrete style
            // evidence for this screen's review-headline role. No tracking
            // change — `title34Bold` carries no tracking of its own, same
            // as `title34`, and this call site was untracked before.
            Text(CopyBank.CommitReview.headline)
                .font(TitheType.title34Bold)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 28)

            factCells

            Spacer(minLength: 24)

            Text(CopyBank.CommitReview.honestyLine)
                .font(TitheType.fineprint14)
                .foregroundColor(TitheDark.ink62)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)

            Spacer().frame(height: 16)

            SlideToCommit(
                label: CopyBank.CommitReview.slideLabel,
                releaseLabel: CopyBank.CommitReview.slideReleaseLabel,
                onCommit: onCommit
            )
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var factCells: some View {
        VStack(spacing: 8) {
            factCellCard(CopyBank.CommitReview.factSetValueEyebrow, setValueText)
            factCellCard(CopyBank.CommitReview.factMoveEyebrow, CopyBank.CommitReview.factMoveValue)
            factCellCard(CopyBank.CommitReview.factVerifyEyebrow, CopyBank.CommitReview.factVerifyValue)
        }
    }

    private func factCellCard(_ eyebrow: String, _ value: String) -> some View {
        FactCell(eyebrow: eyebrow, value: value)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 17)
            .padding(.vertical, 14)
            .background(TitheDark.ink.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Live value (spec §4.3: dollar amount, or fitness unit target)

    private var isFitness: Bool { onboardingState.selectedMethod == .wellbeing }

    /// "YOU SET THE VALUE"'s value — the member's actual stake, never the
    /// spec's illustrative `$25`. Fitness shows the live unit target instead
    /// of a dollar figure (spec §4.3: "fitness shows the unit target").
    private var setValueText: String {
        if isFitness {
            guard let goal = CompoundFitnessGoal.fromOnboarding() else { return "—" }
            return "\(Int(goal.primary.target).formatted()) \(fitnessNoun(goal.primary.type))"
        }
        return CopyBank.CommitReview.setValueMoney(amount: Int(onboardingState.titheAmount))
    }

    private func fitnessNoun(_ type: FitnessGoalType) -> String {
        switch type {
        case .steps: return "steps"
        case .activeCalories: return "calories"
        case .exerciseMinutes: return "active minutes"
        case .specificWorkout: return "workouts"
        }
    }
}

// MARK: - Preview

#Preview {
    CommitReviewView()
        .environmentObject(OnboardingState())
}
