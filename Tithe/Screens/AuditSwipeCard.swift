import SwiftUI

// MARK: - Audit swipe card (swipe spec — the signature interaction)
//
// A draggable card: right = yes, left = no. The card tilts toward the drag; the
// edge blushes green (right) / red (left) for binary cards. Two-option cards
// (1.4 / 2.2 / 4.3) never blush red — both sides go warm amber, and a stamp of
// the option appears toward the leaning side. The committed-answer line is
// revealed in the footer mid-gesture (no persistent labels on the face).
// No springs (Hard Rule #6): drag-follow is direct; release uses easeOut.

struct AuditSwipeCard: View {
    let card: AuditCard
    let onSwipe: (SwipeDirection) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drag: CGSize = .zero

    private let threshold: CGFloat = 110
    private let cardPaper = Color(hex: "#FBF8F1") // warm paper face

    // -1 (full left) … 0 … +1 (full right)
    private var progress: CGFloat { max(-1, min(1, drag.width / threshold)) }
    private var leaning: SwipeDirection? {
        if drag.width > 12 { return .right }
        if drag.width < -12 { return .left }
        return nil
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(cardPaper)
                .overlay(edgeBlush)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(AppColor.hair, lineWidth: 1)
                )

            content
                .padding(28)

            if let stamp = leaningStamp {
                stampView(stamp)
                    .padding(.top, 30)
                    .padding(.trailing, 28)
                    .frame(maxWidth: .infinity, alignment: leaning == .right ? .trailing : .leading)
                    .padding(.horizontal, 28)
                    .opacity(Double(min(1, abs(progress) * 1.4)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 560)
        .rotationEffect(.degrees(reduceMotion ? 0 : Double(progress) * 7), anchor: .bottom)
        .offset(x: drag.width, y: drag.height * 0.15)
        .gesture(
            DragGesture()
                .onChanged { drag = $0.translation }
                .onEnded { value in
                    if abs(value.translation.width) > threshold {
                        let dir: SwipeDirection = value.translation.width > 0 ? .right : .left
                        TitheHaptics.selection()
                        withAnimation(.easeOut(duration: 0.25)) {
                            drag.width = dir == .right ? 700 : -700
                        } completion: {
                            onSwipe(dir)
                        }
                    } else {
                        withAnimation(.easeOut(duration: 0.2)) { drag = .zero }
                    }
                }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(card.question)
        .accessibilityHint("Swipe right for \(card.rightLabel). Swipe left for \(card.leftLabel).")
    }

    // MARK: Face content

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppText.eyebrow(card.cluster.eyebrow, color: AppColor.ink40)

            Spacer(minLength: 0)

            Text(card.question.uppercased())
                .font(.custom(AppFont.blackFace, size: 34))
                .tracking(-0.68)
                .foregroundColor(AppColor.ink)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            // The committed-answer line — revealed as you lean; gentle prompt at rest.
            Text(footerText)
                .font(AppFont.body)
                .foregroundColor(AppColor.ink40)
                .fixedSize(horizontal: false, vertical: true)
                .animation(.easeOut(duration: 0.12), value: footerText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footerText: String {
        switch leaning {
        case .left:  return card.leftLabel
        case .right: return card.rightLabel
        case nil:    return "What's true for you right now."
        }
    }

    // MARK: Edge blush

    private var edgeBlush: some View {
        // Binary: right→green, left→red. Two-option: both warm amber.
        let warm = Color(hex: "#E6C24A")   // amber for two-option / yes-leaning
        let yes  = Color(hex: "#3E9B6C")   // green (right / yes)
        let no   = AppColor.red            // red (left / no) — binary only

        let rightColor = card.twoOption ? warm : yes
        let leftColor  = card.twoOption ? warm : no

        return RoundedRectangle(cornerRadius: 28, style: .continuous)
            .fill(
                LinearGradient(
                    colors: progress >= 0
                        ? [.clear, rightColor.opacity(Double(abs(progress)) * 0.32)]
                        : [leftColor.opacity(Double(abs(progress)) * 0.32), .clear],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .allowsHitTesting(false)
    }

    private var leaningStamp: String? {
        guard card.twoOption else { return nil }
        switch leaning {
        case .left:  return card.leftStamp
        case .right: return card.rightStamp
        case nil:    return nil
        }
    }

    private func stampView(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.custom(AppFont.blackFace, size: 16))
            .tracking(0.5)
            .foregroundColor(AppColor.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(AppColor.ink, lineWidth: 2)
            )
            .rotationEffect(.degrees(-8))
    }
}
