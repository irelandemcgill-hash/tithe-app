import SwiftUI
import WebKit

/// WKWebView wrapper for displaying legal pages (Privacy Policy, Terms of Service)
/// inline within a NavigationStack. Loads the canonical web URL so content stays
/// in sync without app updates.
struct LegalWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .systemBackground
        webView.scrollView.backgroundColor = .systemBackground
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
