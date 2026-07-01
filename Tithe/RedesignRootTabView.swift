import SwiftUI

// MARK: - RedesignRootTabView
//
// STAGED, NOT LIVE (task #89). This is the Bright Studios brief's locked
// 5-tab IA (Dashboard / Schedule / Clarity / Community / Profile, order and
// names locked) as a skeleton — it compiles and can be previewed/run, but
// TitheApp.swift's actual root still shows the current 2-tab bar (Dashboard,
// Community). Do not wire this in as the real root yet:
//
//   1. Worthy Habits has no home in this 5-tab IA and isn't mentioned in the
//      brief at all (task #79, founder decision still open) — flipping the
//      live root now could ship a navigation structure that silently drops
//      a working feature before that's decided.
//   2. Clarity and Profile below are placeholders, not the real redesigned
//      screens (those come from Daniel + follow-on wiring tasks).
//
// Where a screen already exists and works, this embeds the REAL thing
// (Dashboard, Schedule, Community) rather than faking it, so the skeleton is
// genuinely testable — not just a wall of "TODO" boxes.
//
// Fixes a small pre-existing gap along the way: the CURRENT live tab bar is
// icon-only (`tabItem { Image(systemName: "house") }`, no text) — every tab
// below has both an icon and a label, per accessibility/discoverability
// guidance (icon-only nav harms discoverability for anyone who doesn't
// already know the app).
struct RedesignRootTabView: View {

    @EnvironmentObject var onboardingState: OnboardingState
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var sessionService: SessionService
    @EnvironmentObject var focusAuthService: FocusAuthorizationService
    @EnvironmentObject var subscriptionService: SubscriptionService
    @EnvironmentObject var auditService: AuditService
    @EnvironmentObject var scheduleService: ScheduleService
    @ObservedObject var healthKitService: HealthKitService

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                DashboardView(healthKit: healthKitService)
            }
            .tabItem {
                Image(systemName: "house")
                Text(CopyBank.Redesign.Navigation.dashboardTab)
            }
            .tag(0)

            NavigationStack {
                ScheduleListView()
            }
            .tabItem {
                Image(systemName: "calendar")
                Text(CopyBank.Redesign.Navigation.scheduleTab)
            }
            .tag(1)

            NavigationStack {
                ClarityPlaceholderView()
            }
            .tabItem {
                Image(systemName: "sparkles")
                Text(CopyBank.Redesign.Navigation.clarityTab)
            }
            .tag(2)

            NavigationStack {
                CommunityComingSoonView()
            }
            .tabItem {
                Image(systemName: "person.2")
                Text(CopyBank.Redesign.Navigation.communityTab)
            }
            .tag(3)

            NavigationStack {
                ProfilePlaceholderView()
            }
            .tabItem {
                Image(systemName: "person.crop.circle")
                Text(CopyBank.Redesign.Navigation.profileTab)
            }
            .tag(4)
        }
        .tint(TitheColors.interactive)
    }
}

// MARK: - Community V1 "coming soon" (task #91)
//
// Brief: "Community ships as a coming-soon state in V1 -- not hidden. The
// user sees where the social layer will live." NOT a placeholder like
// Clarity/Profile below — this IS the locked V1 behavior, not a stand-in for
// missing work. The existing CommunityView (Phase 13 — aggregate stats,
// friends, invites, Firestore anti-spoof backend) is untouched and
// code-complete; it becomes the V2 foundation as-is once the social layer
// actually ships. Swapping this back to CommunityView() is the V2 cutover,
// not a "finish the placeholder" task.
struct CommunityComingSoonView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text(CopyBank.Redesign.Navigation.communityComingSoonHeadline)
                .font(.title2)
            Text(CopyBank.Redesign.Navigation.communityComingSoonBody)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)
        }
        .navigationTitle(CopyBank.Redesign.Navigation.communityTab)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Placeholders (screens that don't exist in the current build yet)

/// Task #85/#86's Goals + Patterns engines are built and tested — this
/// placeholder doesn't wire them in yet (that's real screen work, not a
/// skeleton concern), but they're ready whenever this becomes the real
/// Clarity screen.
private struct ClarityPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Clarity")
                .font(.title2)
            Text("Redesigned screen not built yet — Goals and Patterns data layers are ready (tasks #85, #86).")
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .navigationTitle(CopyBank.Redesign.Navigation.clarityTab)
    }
}

/// Task #90 — deliberately NOT a full port of SettingsView (950 lines,
/// including money-adjacent bank re-linking with optimistic-update-and-
/// revert-on-failure, Dwolla funding source creation, and ACH revocation).
/// Rewriting that in one autonomous pass would break this whole engagement's
/// standing rule: money-adjacent screens get reskinned, never logic-rewritten,
/// without direct founder review. This documents the actual consolidation
/// mapping instead, so whoever builds the real screen (Daniel's design + a
/// follow-on wiring task) has it, and is honest that "Your Redirect" is the
/// one section that needs the most care.
///
/// Brief's Profile is NARROWER than today's Settings — 4 of today's 11
/// sections move OUT to other tabs in the 5-tab IA, not into Profile:
///   - Focus Schedules, Calendar        -> the new Schedule tab
///   - Worthy Habits                    -> pending #79 (Clarity? own tab? cut?)
///   - Algorithm Audit                  -> the new Clarity tab
///
/// The 6 sections that DO belong in Profile, and their current source:
///   1. Identity       -> new (display name + "member since" — brief-only,
///                        doesn't exist in current SettingsView at all)
///   2. Your Redirect   -> SettingsView.titheSection (HIGH RISK — bank
///                        linking/revoke logic; port carefully, with review)
///   3. Your Apps       -> new (current app has no "manage blocked apps"
///                        entry in Settings at all — FamilyActivityPicker is
///                        only reachable from session setup today)
///   4. Appearance      -> SettingsView.appearanceSection (LOW RISK — a
///                        plain 3-way enum toggle, no money/auth involved)
///   5. Your Subscription -> SettingsView.subscriptionSection (LOW RISK —
///                        reads status, deep-links to App Store; no local
///                        state mutation)
///   6. Account         -> SettingsView.accountSection (MEDIUM RISK — sign
///                        out / delete account; UI wrapping existing calls)
///
/// Not addressed by the brief's Profile spec at all: Session/Notifications,
/// Legal, About. These need a home somewhere before Settings can retire —
/// flagged, not decided here.
private struct ProfilePlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Profile")
                .font(.title2)
            Text("Redesigned screen not built yet — see task #90's mapping in this file's comments. \"Your Redirect\" carries real bank-linking logic and needs founder review before porting, not just a visual pass.")
                .font(.footnote)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 32)
        .navigationTitle(CopyBank.Redesign.Navigation.profileTab)
    }
}
