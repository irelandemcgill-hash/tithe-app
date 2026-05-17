import SwiftUI
import WebKit

// MARK: - Privacy Policy View
// Loads the canonical privacy policy from takeyourtithe.com/privacy.
// Single source of truth — updates to the web version appear in-app automatically.

struct PrivacyPolicyView: View {

    var body: some View {
        LegalWebView(url: URL(string: "https://takeyourtithe.com/privacy")!)
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
    .preferredColorScheme(.dark)
}
