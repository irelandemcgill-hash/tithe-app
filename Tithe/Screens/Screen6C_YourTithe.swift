import SwiftUI

// MARK: - Screen 6C — Your Tithe (Onboarding Redesign Task 5, spec §3/§4)
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `theDealBackdrop` photo ground, replacing the shipped dusk-espresso
// `CommitmentCover` + hand-rolled terms-list/close-line layout. The node
// (`Tithe Prototype.dc.html`, case 'theDeal') is a `statement: true` node
// carrying the headline (`CopyBank.YourTithe.headline`, "Your Tithe." — Task
// 1's recorded-miss fix, the ALREADY-SHIPPED pin, UNTOUCHED here) plus a
// method-aware FACT-CELL TRIPLET, not the shipped four-line terms + weighted
// close.
//
// Fact-cell grammar reused verbatim from the commitReview precedent
// (`CommitReviewView.swift`'s `factCellCard`/`FactCell`,
// `Tithe/Components/CoreLoopControls.swift`): the same `FactCell` component
// (eyebrow left, value right-aligned, baseline-aligned row) inside the same
// `TitheDark.ink.opacity(0.09)` rounded-rect card — reused, not
// reinvented, per the brief's explicit instruction.
//
// Method-aware cells: `CopyBank.YourTithe.cells(for:)` (an `extension
// CopyBank.YourTithe`, this task — the ORIGINAL `enum YourTithe` block from
// Task 1 is not edited, only extended) — a pure function, same posture as
// `CopyBank.PathConcrete.sub(for:)` (this same task), node verbatim:
//   future    "You set the value"/"$25" · "You move it"/"Only if you end
//             early" · "Tithe verifies"/"And never touches your money"
//   wellbeing "You name the movement"/"Before you start reclaiming" · "It is
//             carried"/"If you step away early" · "You deliver it"/"On your
//             own word"
//   cause     "You set the value"/"$25" · "You give it yourself"/"Only if
//             you end early" · "Tithe verifies"/"And never touches your
//             money"
// `.none` defensive-only, same rationale as `Screen6B_PathConcrete`'s
// matching note (the fork's Continue CTA is disabled until a method is
// chosen — this screen never actually sees a nil `selectedMethod` in the
// shipped flow).
//
// The "$25" figure is the node's own ILLUSTRATIVE example, not the member's
// live `titheAmount` — unlike `CommitReviewView` (which renders during an
// actual session, after the member has set their real amount), theDeal sits
// BEFORE the `.amount` screen in the sequence table (`OnboardingState.swift`:
// theDeal precedes algorithmAudit precedes ... precedes amount), so there is
// no real member value to show yet. Rendering the node's own fixed "$25"
// here is verbatim-correct, not a hardcoding regression.
//
// `theDealBackdrop` was registered `mounted: false` in `ImagerySlot.swift`
// (Task 2) — flipped to `true` here.
//
// Entrance/routing unchanged, same posture as the rest of this slice.

struct Screen6C_YourTithe: View {
    @EnvironmentObject var state: OnboardingState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var contentRevealed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            StatementScreen(slot: .theDealBackdrop) {
                VStack(alignment: .leading, spacing: 24) {
                    StatementHeadline(CopyBank.YourTithe.headline)
                    factCells
                }
            } cta: {
                continueCTA
            }

            backButton
        }
        .opacity(contentRevealed ? 1 : 0)
        .accessibilityHidden(!contentRevealed)
        .onAppear(perform: reveal)
    }

    private func reveal() {
        withAnimation(TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion)) {
            contentRevealed = true
        }
    }

    // MARK: - Fact-cell triplet (commitReview precedent, reused verbatim —
    // see file header).

    private var factCells: some View {
        VStack(spacing: 8) {
            ForEach(Array(CopyBank.YourTithe.cells(for: state.selectedMethod).enumerated()), id: \.offset) { _, cell in
                factCellCard(cell.eyebrow, cell.value)
            }
        }
    }

    private func factCellCard(_ eyebrow: String, _ value: String) -> some View {
        FactCell(eyebrow: eyebrow, value: value)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 17)
            .padding(.vertical, 14)
            .background(TitheDark.ink.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Back chevron (sibling overlay, top-leading — see
    // Screen2_Problem's matching comment for the derivation).

    private var backButton: some View {
        Button {
            state.goBack()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(TitheDark.ink80)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
        .accessibilityLabel("Back")
        .padding(.leading, 8)
        .padding(.top, 8)
    }

    // MARK: - CTA (filled pill, TitheDark family — see Screen1_Thesis's
    // matching comment for the color-token derivation from the node).
    //
    // Font retargeted `ctaLabel15` -> `ctaLabel17` (Task 18(b), §L.1/§L.2,
    // 2026-09-01): a primary filled pill, the node's own 17px/700/0.02em
    // CTA grammar (`node-theDeal.html` data-dc-tpl="261", "Continue").

    private var continueCTA: some View {
        Button {
            state.advance()
        } label: {
            Text(CopyBank.YourTithe.cta)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
    }
}

#Preview {
    Screen6C_YourTithe()
        .environmentObject(OnboardingState())
}
