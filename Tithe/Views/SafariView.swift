import SafariServices
import SwiftUI

/// SwiftUI wrapper for SFSafariViewController.
/// Used to open Every.org donation links in an in-app browser.
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.barCollapsingEnabled = false

        let safari = SFSafariViewController(url: url, configuration: config)
        safari.preferredBarTintColor = UIColor(TitheColors.espressoDeep)
        safari.preferredControlTintColor = UIColor(TitheColors.cream)
        safari.dismissButtonStyle = .close
        return safari
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
