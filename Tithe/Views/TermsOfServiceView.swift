import SwiftUI
import WebKit

// MARK: - Terms of Service View
// Loads the canonical terms of service from takeyourtithe.com/terms.
// Single source of truth — updates to the web version appear in-app automatically.

struct TermsOfServiceView: View {

    var body: some View {
        LegalWebView(url: URL(string: "https://takeyourtithe.com/terms")!)
            .navigationTitle("Terms of Service")
            .navigationBarTitleDisplayMode(.inline)
            .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    NavigationStack {
        TermsOfServiceView()
    }
    .preferredColorScheme(.dark)
}
