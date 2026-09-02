import SwiftUI

// MARK: - LapsedObligationView (obLapsed — Tabs & Surfaces Task 8)
//
// GREP FINDING (task recon, dated 2026-09-02): before this task, obLapsed had
// NO dedicated screen anywhere in the codebase. `grep -rn
// "CopyBank.Obligation.lapsedLine"` found exactly two render call sites —
// `HomeView.obligationNote(record:lapsed:unlinked:others:)` (feeding the
// note text of `HomeOutstandingHero`, the ordinary inline standing card
// Home already renders for BOTH `.outstanding` and `.lapsed`) and
// `LedgerRowView`'s `.lapsed` caption arm (`LedgerView.swift:499-500`). This
// file is the new full-screen escalation the plan's Task 8 asks for; the
// inline card and the Ledger caption are UNCHANGED and keep rendering
// exactly as before — this screen presents ON TOP of Home the moment
// `ObligationSurface.resolve` answers `.lapsed` (`HomeView.lapsedCoverBinding`),
// the same "escalation over inline card" relationship
// `ConsequenceStandingView` (Task 7) has to the fitness standing card, but
// AUTOMATIC rather than tap-triggered — the comp's own name for this node
// ("full-screen escalation") is a forcing function, not a destination the
// member navigates into.
//
// GRAMMAR: reuses `ConsequenceStandingView`'s shared composition (flat
// `TitheDark.gateGround` ground + `ExitGateGrain`, back-chevron-over-
// centered-monogram top bar, `statement38`/`Tracking.conseqStatement38`
// headline — the node's `font-weight:700;font-size:38px;letter-spacing:
// -0.038em` is the BYTE-IDENTICAL style string `node-conseqConfirm.html`/
// `node-conseqCompleted.html` dc-tpl 77 already carry, which is why this
// task reuses that token rather than minting a new one) — this is the
// "reuse where the node's grammar matches" instruction, not a parallel
// composition. Two divergences from that shared shape, both read directly
// off `node-obLapsed.html`: no eyebrow (dc-tpl 71 has no eyebrow child,
// unlike conseqConfirm's `photoContent`), and TWO footer controls (a filled
// primary pill + a quiet "View details" text button, dc-tpl 260/261/263)
// instead of ConsequenceStandingView's one "Done" pill.
//
// SUB-LINE TYPOGRAPHY NOTE (disclosed, not silently fixed): the node's own
// sub-line style string (dc-tpl 81: `font-size:19px;letter-spacing:-0.015em;
// color:rgba(245,241,234,0.76)`) is BYTE-IDENTICAL to conseqConfirm's/
// conseqCompleted's own sub-line CSS — yet both of those Task 7 screens
// render their sub-line via `TitheType.body17` + `TitheDark.ink80` (17pt/
// 0.80 opacity), not the node's literal 19pt/0.76. This screen follows that
// SAME already-shipped, already-reviewed precedent (`body17`/`ink80`) for
// consistency across the family rather than introducing a third,
// slightly-different rendering for what the raw CSS says is one shared
// role — but the discrepancy between the shipped tokens and the raw node
// value is real and unresolved; flagged here for a future consolidation
// pass, not fixed in this task (out of scope: it would mean re-touching
// two already-approved Task 7 screens).
struct LapsedObligationView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// "I've made the transfer" / "Link account" / "Give now" — the SAME
    /// unlinked/cause-aware CTA the inline `HomeOutstandingHero` card
    /// already computes (`HomeView.heroContent(for:)`'s `.outstanding`
    /// case). The node depicts only the common linked-savings case
    /// ("I've made the transfer"), but a lapsed record CAN be unlinked or a
    /// charity gift — hard-coding the node's single depicted string would
    /// render the wrong verb and the wrong action for those reachable
    /// states, so the caller passes the same live-derived title through.
    let ctaTitle: String
    /// True while a settle/claim/give attempt is in flight — dims and
    /// disables the primary pill so a second tap can't fire a second
    /// transition (`SettlementService.settle` is already idempotent-guarded
    /// at the call site via `obligationWorking`; this is the visual match).
    var isWorking = false
    var primaryAction: () -> Void = {}
    var viewDetails: () -> Void = {}
    var onDismiss: () -> Void = {}

    var body: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            VStack(alignment: .leading, spacing: 0) {
                topBar
                if dynamicTypeSize.isAccessibilitySize {
                    accessibilityBody
                } else {
                    standardBody
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 34)
        }
        .showThirds()
    }

    // MARK: - Top bar (back chevron + centered wordmark — same posture
    // `ConsequenceStandingView.topBar`/`ConsequenceConfirmationView
    // .photoTopBar` already give every dark full-bleed screen in this
    // family; the node draws this control at dc-tpl 56-58)

    private var topBar: some View {
        ZStack {
            Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                .accessibilityHidden(true)
            HStack {
                Button(action: onDismiss) {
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

    // MARK: - Standard layout (bottom-anchored headline/sub + footer, node
    // dc-tpl 66: `justify-content: flex-end; gap: 30px`)

    private var standardBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            textBlock
            Spacer().frame(height: 30)
            footer
        }
    }

    // MARK: - Accessibility-size fallback (AX5 reachability — same
    // ScrollView-with-minHeight idiom `SessionCompleteBody
    // .accessibilityLayout` establishes for this exact failure mode: a
    // fixed bottom-anchored layout that neither scrolls nor shrinks
    // silently clips content once Dynamic Type grows past the standard
    // range. `ConsequenceStandingView`'s own `completedBody` — this
    // screen's closest structural sibling — does NOT yet carry this
    // fallback; that is a pre-existing gap in an already-shipped, already-
    // reviewed Task 7 screen, not fixed here (out of this task's scope),
    // but not repeated here either.
    private var accessibilityBody: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    textBlock
                    Spacer().frame(height: 30)
                    footer
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.vertical, 4)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    // MARK: - Headline + sub (node dc-tpl 71/77/81 — no eyebrow)

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(CopyBank.Obligation.lapsedLine)
                .font(TitheType.statement38)
                .tracking(TitheType.Tracking.conseqStatement38)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(CopyBank.Obligation.lapsedSub)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink80)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: Self.subMeasure, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// ≈30ch measure at 17pt (node dc-tpl 81: `max-width: 30ch`) — the same
    /// fixed-point convention `SessionCompleteView.subMeasure`/
    /// `ConsequenceConfirmationView.photoContent`'s 280pt frame already use
    /// for this exact node measure.
    private static let subMeasure: CGFloat = 280

    // MARK: - Footer (node dc-tpl 260: filled primary pill + quiet text
    // button, gap 8, centered)

    private var footer: some View {
        VStack(spacing: 8) {
            Button(action: primaryAction) {
                Text(ctaTitle)
                    .font(TitheType.ctaLabel17)
                    .tracking(TitheType.Tracking.ctaLabel17)
                    .foregroundColor(TitheDark.inkOnBlue)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(TitheDark.blue, in: Capsule())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
            .disabled(isWorking)
            .opacity(isWorking ? 0.5 : 1)

            Button(action: viewDetails) {
                Text(CopyBank.Home.viewDetailsCTA)
                    .font(TitheType.small16)
                    .foregroundColor(TitheDark.ink.opacity(0.66))
                    .frame(minHeight: 44)
                    .padding(.horizontal, 18)
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .accessibilityLabel(CopyBank.Home.viewDetailsCTA)
            .accessibilityHint("Opens your ledger")
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("Lapsed — linked savings") {
    LapsedObligationView(ctaTitle: CopyBank.Obligation.claimCTA)
}

#Preview("Lapsed — unlinked") {
    LapsedObligationView(ctaTitle: CopyBank.Obligation.linkCTA)
}

#Preview("Lapsed — working") {
    LapsedObligationView(ctaTitle: CopyBank.Obligation.claimCTA, isWorking: true)
}
