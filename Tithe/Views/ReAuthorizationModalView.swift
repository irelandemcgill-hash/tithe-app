import SwiftUI

// MARK: - ReAuthorizationModalView (Onboarding Redesign Task 8 — cold start
// + app selection to node, spec's "gateScreenTime" assignment)
//
// Blocking full-screen modal shown when Family Controls permission is
// revoked or membership has been suspended (3 strikes). Cannot be
// dismissed — the member must re-authorize to continue using the app.
// Presented from `TitheApp.swift`'s `.fullScreenCover(isPresented:
// focusAuthService.isMembershipRevoked || !focusAuthService.isAuthorized)`
// with `.interactiveDismissDisabled()` — Gate 4 (the authenticated tab
// shell), NOT part of the cold-start splash sequence itself. Verified in
// code (not asserted from a task title, per the repo's sourcing rule):
// `TitheApp.swift`'s root `Group` only reaches the tab shell (and this
// cover) past Gate 0 (`.ephemeral` store) / Gate 1 (onboarding incomplete)
// / Gate 2 (signed out) / Gate 3 (no entitlement) — a member mid-onboarding
// or on a fresh install never sees this screen. "Tabs-adjacent... assigned
// here by the matrix" (task-8-brief.md) names exactly that split: this
// screen's TRIGGER lives beside Tabs; its RESTYLE is this task's to do.
//
// Restyled onto the 'gateScreenTime' node (`Tithe Prototype.dc.html`):
// `{ ground: '#1E1515', back: false, headline: 'Screen Time access was
// turned off.', sub: 'Tithe needs Screen Time access to shield your time.
// Nothing is shielded until it is back on.', cta: 'Open Settings',
// secondaryLabel: 'Not now' }`. The node's own `stmt` derivation (`dark &&
// !hasBlock && !!d.headline`, and this case carries no `choices`/`photo`)
// puts it in the SAME flat-statement family `AuditFlowView.introStep`
// already established for this exact grammar: no back chevron (`back:
// false`), flat `TitheDark.gateGround`, `ExitGateGrain`, `StatementHeadline`/
// `StatementSub`, the CTA stack anchored at the shared statement bottom.
// The node's own icon-less markup (no `hasFigure`) is why the shipped
// `lock.shield` SF Symbol is dropped rather than restyled — the node genuinely
// carries no figure for this case.
//
// SERVICE WIRING — UNCHANGED, traced end to end (task-8-report.md carries
// the full trace): `focusAuthService.requestAuthorization()` (which calls
// `AuthorizationCenter.shared.requestAuthorization(for: .individual)` in
// `FocusAuthorizationService.swift` — that file is untouched by this task),
// the `isAuthorized`/`isMembershipRevoked`/`lastFailure` reads, the
// `requestFailed` re-entrancy guard, and the Settings-URL fallback are all
// byte-identical to the pre-restyle file — only Text/View chrome moved.
//
// WIRING-FLAGs (deliberately NOT adopted from the node — see
// `CopyBank.ScreenTimeGate.reauthorizeHeadline`'s own doc comment for the
// full reasoning, mirrored briefly here):
//   - The primary CTA keeps the label "Enable Access" (`enableCTA`, bound
//     to `requestAuthorization()`), NOT the node's "Open Settings" — that
//     label is reserved for the genuine Settings-opening fallback button
//     below, and reusing it on the primary would mislabel what the button
//     actually does.
//   - The node's `secondaryLabel: 'Not now'` is NOT implemented. This gate
//     is a documented undismissable block guarding the 3-strike
//     membership-revocation system (`.interactiveDismissDisabled()` at its
//     `TitheApp.swift` call site) — wiring a dismiss affordance is new
//     behavior, not a restyle, and this task's "keep service wiring
//     exactly" instruction does not authorize it.

struct ReAuthorizationModalView: View {

    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isRequesting = false
    @State private var requestFailed = false

    // MARK: - Body

    var body: some View {
        ZStack {
            TitheDark.gateGround.ignoresSafeArea()
            ExitGateGrain()

            if dynamicTypeSize.isAccessibilitySize {
                accessibilityLayout
            } else {
                standardLayout
            }
        }
        .showThirds()
    }

    // MARK: - Content column (headline, sub, revoked notice — shared by both layouts)

    @ViewBuilder
    private var content: some View {
        StatementHeadline(CopyBank.ScreenTimeGate.reauthorizeHeadline)

        StatementSub(CopyBank.ScreenTimeGate.reauthorizeSub)
            .padding(.top, 16)

        if focusAuthService.isMembershipRevoked {
            Text(CopyBank.ScreenTimeGate.revokedNotice)
                .font(TitheType.body17)
                .foregroundColor(TitheColors.rougeWarm)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 16)
        }
    }

    // MARK: - CTA stack (enable button + conditional failure path)

    @ViewBuilder
    private var ctaStack: some View {
        StatementContinueCTA(title: CopyBank.ScreenTimeGate.enableCTA) {
            requestAccess()
        }

        // Failure path — the request threw or the member declined Apple's
        // sheet. This gate is undismissable by design, so the failure must
        // be visible and Settings must be reachable.
        if requestFailed {
            Text(CopyBank.ScreenTimeFailure.line(for: focusAuthService.lastFailure ?? .generic))
                .font(TitheType.small15)
                .foregroundColor(TitheColors.rougeWarm)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)

            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text(CopyBank.ScreenTimeGate.openSettingsCTA)
                    .font(TitheType.body17)
                    .foregroundColor(TitheDark.ink80)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
            .padding(.top, 4)
        }
    }

    private func requestAccess() {
        guard !isRequesting else { return }
        isRequesting = true
        Task {
            await focusAuthService.requestAuthorization()
            isRequesting = false
            requestFailed = !focusAuthService.isAuthorized
        }
    }

    // MARK: - Standard layout (content's TOP edge at the shared statement anchor)
    //
    // Same shape as `AuditFlowView.introStandardLayout` — a `GeometryReader`
    // measures the screen's own height, a `Spacer` holds the content
    // column's top edge at `StatementMetrics.default.anchorFraction`, and a
    // second, unconstrained `Spacer` (the spring) pushes the CTA stack to
    // the bottom.

    private var standardLayout: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: geo.size.height * StatementMetrics.default.anchorFraction)
                content
                Spacer() // the spring — pushes the CTA stack to the bottom
                ctaStack
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    // MARK: - Accessibility-size fallback (AX5 reachability — 2026-07-06 QA
    // finding: a fixed layout that neither scrolls nor shrinks silently
    // clips content at accessibility sizes)

    private var accessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    content
                    Spacer().frame(height: 32)
                    ctaStack
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, 32)
                .padding(.vertical, 34)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

// MARK: - Preview

#Preview {
    ReAuthorizationModalView()
        .environmentObject(FocusAuthorizationService())
}
