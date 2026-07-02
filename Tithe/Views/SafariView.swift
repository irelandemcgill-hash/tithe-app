import SafariServices
import SwiftUI

/// SwiftUI wrapper for SFSafariViewController.
/// Used to open Every.org donation links in an in-app browser.
///
/// `onFinished` fires when the user taps Safari's Close button (or otherwise
/// dismisses the controller themselves) WITHOUT having hit one of the
/// tithe:// redirect URLs — the donation flow's "backed out" path. Callers
/// map it to the same handling as the exit_url deep link. It does NOT fire
/// on programmatic dismissal (the cover dropping after a deep-link return).
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    var onFinished: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinished: onFinished)
    }

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.barCollapsingEnabled = false

        let safari = SFSafariViewController(url: url, configuration: config)
        safari.preferredBarTintColor = UIColor(TitheColors.espressoDeep)
        safari.preferredControlTintColor = UIColor(TitheColors.cream)
        safari.dismissButtonStyle = .close
        safari.delegate = context.coordinator
        return safari
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}

    final class Coordinator: NSObject, SFSafariViewControllerDelegate {
        private let onFinished: (() -> Void)?

        init(onFinished: (() -> Void)?) {
            self.onFinished = onFinished
        }

        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onFinished?()
        }
    }
}

// MARK: - DonationOpenFailedView

/// Fallback for the donation hand-off cover when the Every.org URL cannot be
/// constructed (e.g. malformed charity slug). Presents the same "backed out"
/// exit path Safari's Close button uses — the obligation lands in the ledger
/// via the existing exit machinery rather than leaving a blank cover.
struct DonationOpenFailedView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: TitheSpacing.md) {
            Text("Couldn't open the donation page.")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.cream)
                .multilineTextAlignment(.center)
            Text("The obligation stays in your ledger.")
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
            Button("Close", action: onClose)
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.cream)
                .padding(.vertical, TitheSpacing.md)
                .padding(.horizontal, TitheSpacing.xxxl)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                        .stroke(TitheColors.cream.opacity(TitheOpacity.disabled), lineWidth: 1)
                )
                .padding(.top, TitheSpacing.sm)
        }
        .padding(.horizontal, TitheSpacing.onboardingHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TitheColors.espressoDeep.ignoresSafeArea())
    }
}
