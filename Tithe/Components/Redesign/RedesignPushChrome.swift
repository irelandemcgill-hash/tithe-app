import SwiftUI

// MARK: - RedesignPushChrome
//
// Plan 7 Task 0 (prerequisite to Phase 8). The three plan 6 push flows (`RedesignFulfillFlow`,
// `RedesignLedgerFlow`, `RedesignDebtSettleFlow`) each hand-rolled the identical two
// `.toolbar(.hidden, …)` lines for the identical reason — one shared modifier replaces all three.
extension View {
    /// The chrome every redesign push off Home applies under the shipped NavigationStack on iOS 26:
    /// the floating tab bar does not auto-hide on push and the stack draws a second back control.
    ///
    /// iOS 26's floating tab bar does not auto-hide on a `NavigationStack` push the way the
    /// pre-26 bar did (measured this session: captured with the bar still drawn, covering the
    /// CTA) — each of these screens is a full push, same as the fixture route's standalone frame,
    /// so the bar is hidden explicitly rather than relied on. The system nav bar is hidden too:
    /// these screens draw their own back chevron (`TitheSessionChrome`, built for the fixture
    /// route's bare frame with no system chrome at all), and a real `NavigationStack` push would
    /// otherwise ALSO draw iOS 26's own circular glass back button behind it — a double back
    /// button, measured this session.
    func titheRedesignPush() -> some View {
        self.toolbar(.hidden, for: .tabBar).toolbar(.hidden, for: .navigationBar)
    }
}
