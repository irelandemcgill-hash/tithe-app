import SwiftUI

// MARK: - RedesignPushChrome
//
// Plan 7 Task 0 (prerequisite to Phase 8). The three plan 6 push flows (`RedesignFulfillFlow`,
// `RedesignLedgerFlow`, `RedesignDebtSettleFlow`) each hand-rolled the identical two
// `.toolbar(.hidden, …)` lines for the identical reason — one shared modifier replaces all three.
extension View {
    /// The chrome every redesign push off Home applies under the shipped NavigationStack.
    ///
    /// D1 (2026-09-29): the tab bar is the shell's DRAWN `TitheTabBar`, overlaid on the TabView, so a
    /// push does not cover it by itself the way the native bar used to be covered on push. Each of these
    /// screens is a full push, same as the fixture route's standalone frame, so the push takes the shell's
    /// bar away explicitly (`titheHidesShellTabBar()`: the bar and the bottom inset it gives the tab pages
    /// go for as long as the push is on screen, and return on pop). The system nav bar is hidden too:
    /// these screens draw their own back chevron (`TitheSessionChrome`, built for the fixture route's
    /// bare frame with no system chrome at all), and a real `NavigationStack` push would otherwise ALSO
    /// draw iOS 26's own circular glass back button behind it, a double back button (measured).
    func titheRedesignPush() -> some View {
        self.titheHidesShellTabBar().toolbar(.hidden, for: .navigationBar)
    }
}
