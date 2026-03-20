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
        safari.preferredBarTintColor = UIColor(red: 0.082, green: 0.165, blue: 0.118, alpha: 1) // titheGreen
        safari.preferredControlTintColor = UIColor(red: 0.961, green: 0.941, blue: 0.906, alpha: 1) // titheCream
        safari.dismissButtonStyle = .close
        return safari
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
