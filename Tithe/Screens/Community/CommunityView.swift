import SwiftUI

// MARK: - CommunityView

/// Root view for the Community tab.
///
/// Manages Firestore listener lifecycle:
///   - onAppear / .active scenePhase → startListening(uid:)
///   - onDisappear / .background scenePhase → stopListening()
///
/// Listener lifecycle follows COMM-05 pattern to prevent unnecessary Firestore reads
/// while the tab is not visible or the app is backgrounded.
struct CommunityView: View {

    @EnvironmentObject var communityService: CommunityService
    @EnvironmentObject var authService: AuthService
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Toast State

    @State private var toastVisible = false
    @State private var toastMessage: String = ""
    /// Distinguishes success (accent capsule) from invite-error (destructive capsule)
    /// presentations on the same toast surface. Set immediately before showing.
    @State private var toastIsError = false

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            TitheColors.background
                .ignoresSafeArea()
                // Ambient presence warmth — the background tint scales with
                // active friend density. Zero active friends leaves the canvas
                // neutral; many active friends produces a barely perceptible
                // skye warmth that reads as felt rather than announced.
                .ambientPresence(
                    isActive: communityService.hasActiveFriends,
                    intensity: ambientIntensity
                )

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Spacer().frame(height: 20)

                    // Header — "The Collective"
                    Text(CopyBank.Community.statsHeaderTitle)
                        .font(TitheTypography.displaySmall)
                        .foregroundColor(TitheColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28)
                        .accessibilityAddTraits(.isHeader)

                    Spacer().frame(height: 8)

                    Text(CopyBank.Community.statsSubtitle)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.secondaryText)
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 32)

                    if let error = communityService.loadError {
                        // Error state
                        communityErrorView(message: error)
                            .padding(.horizontal, 20)
                    } else if communityService.isLoading {
                        // Loading shimmer
                        communityLoadingShimmer
                            .padding(.horizontal, 20)
                    } else {
                        // Aggregate stats — 2×2 grid
                        AggregateStatsView(stats: communityService.stats)
                            .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 36)

                    // Divider
                    Rectangle()
                        .fill(TitheColors.divider)
                        .frame(height: 0.5)
                        .padding(.horizontal, 28)

                    Spacer().frame(height: 28)

                    // "Your Circle" header
                    Text(CopyBank.Community.friendsHeaderTitle)
                        .font(TitheTypography.headlineLarge)
                        .foregroundColor(TitheColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28)
                        .accessibilityAddTraits(.isHeader)

                    Spacer().frame(height: 20)

                    // Friends list or empty state
                    FriendsListView(friends: communityService.friends)
                        .padding(.horizontal, 20)

                    Spacer().frame(height: 60)
                }
            }

            // Toast overlay — auto-dismisses after 3 seconds. Distinguishes
            // success and invite-error presentations via toastIsError so
            // destructive copy ("No invites remaining.", "That invite has
            // expired.") never reads as an accent-coloured success.
            if toastVisible {
                let capsuleColor = toastIsError ? TitheColors.destructive : TitheColors.accent
                let foreground = toastIsError ? TitheColors.cream : TitheColors.accentForeground
                VStack {
                    Spacer().frame(height: 16)
                    Text(toastMessage)
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(foreground)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(capsuleColor)
                                .shadow(color: capsuleColor.opacity(TitheOpacity.medium), radius: 12, x: 0, y: 4)
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                        // Announce errors via aria-live equivalent so VoiceOver
                        // hears the message without having to navigate to the
                        // ephemeral toast.
                        .accessibilityAddTraits(.isStaticText)
                    Spacer()
                }
                .padding(.top, 8)
                .zIndex(1)
            }
        }
        .onAppear {
            startListeningIfNeeded()
        }
        .onDisappear {
            communityService.stopListening()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background:
                communityService.stopListening()
            case .active:
                startListeningIfNeeded()
            default:
                break
            }
        }
        // Watch for connectionToast — show for 3 seconds then clear
        .task(id: communityService.connectionToast) {
            guard let toast = communityService.connectionToast, !toast.isEmpty else { return }
            toastMessage = toast
            toastIsError = false
            withAnimation(TitheAnimation.motion(.spring(duration: 0.35), reduceMotion: reduceMotion)) {
                toastVisible = true
            }
            try? await Task.sleep(for: .seconds(3))
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                toastVisible = false
            }
            // Clear the service's toast so re-triggering on same name works
            try? await Task.sleep(for: .seconds(0.3))
            communityService.connectionToast = nil
        }
        // Watch for inviteError — show for 4 seconds (slightly longer than
        // success because users need to read and understand the recovery
        // instruction) then clear.
        .task(id: communityService.inviteError) {
            guard let error = communityService.inviteError, !error.isEmpty else { return }
            // If a success toast is currently animating, wait its turn rather
            // than fighting it. The state machine only ever drives one toast
            // visible at a time.
            while toastVisible {
                try? await Task.sleep(for: .milliseconds(150))
            }
            toastMessage = error
            toastIsError = true
            withAnimation(TitheAnimation.motion(.spring(duration: 0.35), reduceMotion: reduceMotion)) {
                toastVisible = true
            }
            try? await Task.sleep(for: .seconds(4))
            withAnimation(TitheAnimation.motion(TitheAnimation.standard, reduceMotion: reduceMotion)) {
                toastVisible = false
            }
            try? await Task.sleep(for: .seconds(0.3))
            communityService.inviteError = nil
        }
        .navigationBarHidden(true)
    }

    // MARK: - Loading Shimmer

    private var communityLoadingShimmer: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                    .fill(TitheColors.surface.opacity(TitheOpacity.heavy))
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .strokeBorder(TitheColors.border.opacity(TitheOpacity.half), lineWidth: 0.5)
                    )
                    .redacted(reason: .placeholder)
            }
        }
    }

    // MARK: - Error State

    private func communityErrorView(message: String) -> some View {
        VStack(spacing: 14) {
            Text(message)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)

            Button {
                startListeningIfNeeded()
            } label: {
                Text(CopyBank.Community.retryLabel)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.interactive)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    // MARK: - Ambient Presence Intensity

    /// 0.0 (no active friends) to 1.0 (every friend in session). Drives the
    /// ambient warmth gradient on the background. The `max(_, 1)` guard
    /// avoids a divide-by-zero on first load when `friends.count == 0`.
    private var ambientIntensity: Double {
        let total = max(communityService.friends.count, 1)
        return Double(communityService.activeFriendCount) / Double(total)
    }

    // MARK: - Helpers

    private func startListeningIfNeeded() {
        let uid = authService.currentUser?.uid ?? ""
        communityService.startListening(uid: uid)
    }
}

// MARK: - Preview

#Preview {
    CommunityView()
        .environmentObject(CommunityService())
        .environmentObject(AuthService())
        .preferredColorScheme(.dark)
}
