import SwiftUI

// MARK: - RedesignRootTabView
//
// STAGED, NOT LIVE (task #89). This is the Bright Studios brief's locked
// 5-tab IA (Dashboard / Schedule / Clarity / Community / Profile, order and
// names locked) as a skeleton — it compiles and can be previewed/run, but
// TitheApp.swift's actual root still shows the current 2-tab bar (Dashboard,
// Community). Do not wire this in as the real root yet — Clarity and Profile
// below are placeholders, not the real redesigned screens (those come from
// Daniel + follow-on wiring tasks); flipping the root before those exist
// would leave two tabs showing "not built yet."
//
// Worthy Habits (task #79 — RESOLVED, founder decision 2026-07): folds into
// Clarity. Not a separate tab, not left on the Dashboard card. See
// ClarityPlaceholderView below for what that means for the eventual screen.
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
        // Tokens, not raw system fonts/colors (a11y batch item 22 — house
        // rule; the surrounding file speaks the Tithe token system).
        VStack(spacing: TitheSpacing.md) {
            Text(CopyBank.Redesign.Navigation.communityComingSoonHeadline)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
            Text(CopyBank.Redesign.Navigation.communityComingSoonBody)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, TitheSpacing.xxxl)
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
///
/// Task #79 (RESOLVED, founder decision 2026-07): Worthy Habits folds into
/// Clarity — not a separate tab, not left on the Dashboard. This screen's
/// real content ends up being four things, not the brief's original three:
/// Algorithm Audit (entry point, already exists), Goals (#85, built),
/// Patterns (#86, built), and Habits (the existing quiz/tracker/streaks,
/// currently reached via Settings — HabitsView, DashboardHabitCard,
/// WorthyHabitPrompt). How those four sub-sections are laid out on one
/// screen is Daniel's call; this just confirms Habits belongs here at all.
private struct ClarityPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Clarity")
                .font(.title2)
            Text("Redesigned screen not built yet — Audit, Goals, Patterns, and Worthy Habits (folded in per task #79) all land here.")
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
/// Brief's Profile is NARROWER than today's Settings — 3 of today's 11
/// sections move OUT to other tabs in the 5-tab IA, not into Profile:
///   - Focus Schedules, Calendar        -> the new Schedule tab
///   - Algorithm Audit, Worthy Habits   -> the new Clarity tab (task #79)
///
/// Task #97 (RESOLVED, founder decision 2026-07): Session/Notifications,
/// Legal, and About — which the brief's Profile spec never mentions — fold
/// INTO Profile as three more sections, rather than a separate settings icon
/// on the Dashboard (the current app's own pattern — DashboardView's top-bar
/// person icon). Reasoning: the brief already describes Profile as "the
/// quietest tab... pure utility... no narrative" — exactly the register this
/// content is. A second, icon-triggered settings surface alongside a Profile
/// TAB that already covers "settings" would recreate the exact ambiguity a
/// single dedicated tab exists to remove (two places to check for
/// "notification preferences," inconsistent with iOS's own Settings.app
/// single-scroll convention). Daniel's Dashboard design should NOT include a
/// settings icon — Profile is the one door.
///
/// Full 9-section order (brief's 6, in their locked relative order, with the
/// 3 new ones inserted at the two natural seams — grouped by kind, not
/// alphabetical or arbitrary):
///   1. Identity          -> new (display name + "member since" — brief-only,
///                           doesn't exist in current SettingsView at all)
///   2. Your Redirect      -> SettingsView.titheSection (HIGH RISK — bank
///                           linking/revoke logic; port carefully, with review)
///   3. Your Apps          -> new (current app has no "manage blocked apps"
///                           entry in Settings at all — FamilyActivityPicker
///                           is only reachable from session setup today)
///   4. Appearance         -> SettingsView.appearanceSection (LOW RISK — a
///                           plain 3-way enum toggle, no money/auth involved)
///   5. Session/Notifications -> SettingsView.sessionSection (LOW RISK —
///                           @AppStorage toggles). Grouped right after
///                           Appearance: both answer "how does the app
///                           behave/feel for me," not "what's my account."
///   6. Your Subscription  -> SettingsView.subscriptionSection (LOW RISK —
///                           reads status, deep-links to App Store; no local
///                           state mutation)
///   7. Account            -> SettingsView.accountSection (MEDIUM RISK —
///                           sign out / delete account). Kept in the brief's
///                           original spot rather than pushed to the very
///                           end — Legal/About below are lower-stakes,
///                           lower-frequency content than account deletion,
///                           so they're the ones that get bumped to last.
///   8. Legal              -> SettingsView.legalSection (Privacy/ToS links —
///                           zero logic, safe to port directly)
///   9. About              -> SettingsView.aboutSection (version number —
///                           zero logic, safe to port directly)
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
