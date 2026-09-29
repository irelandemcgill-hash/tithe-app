import SwiftUI

/// The handoff's framed photo for decision states (README: "Framed photo (decision states):
/// 150px tall, radius 22px, object-fit: cover"; Playbook: "Never full-bleed behind a question
/// about money"). Draws under the date on H6, H7 and H9; every other Home state that carries a
/// photograph draws it full-bleed behind the content (`RedesignHomeScreen.photoTreatment(for:)`).
///
/// Decorative: the photograph carries no information, so it is hidden from VoiceOver.
struct TitheFramedPhoto: View {
    let assetName: String
    /// Vertical shift of the photograph inside its frame, from the centred `cover` fit. Zero for
    /// H6 and H7 (measured against the board pictures, mean squared error 226 and 7 on 0 to 255
    /// channels); H9's lamb sits lower in its source and is shifted up (`RedesignHomeScreen`).
    var verticalOffset: CGFloat = 0

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.height)
            .overlay(Image(assetName).resizable().scaledToFill().offset(y: verticalOffset))
            .clipShape(RoundedRectangle(cornerRadius: Metrics.radius, style: .continuous))
            .accessibilityHidden(true)
    }

    enum Metrics {
        /// README: "150px tall".
        static let height: CGFloat = 150
        /// README: "radius 22px".
        static let radius: CGFloat = 22
    }
}
