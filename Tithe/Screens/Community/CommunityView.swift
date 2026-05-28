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

    // MARK: - Toast State

    @State private var toastVisible = false
    @State private var toastMessage: String = ""

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            TitheColors.background
                .ignoresSafeArea()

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

            // Toast overlay — auto-dismisses after 3 seconds
            if toastVisible {
                VStack {
                    Spacer().frame(height: 16)
                    Text(toastMessage)
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(TitheColors.accentForeground)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(TitheColors.accent)
                                .shadow(color: TitheColors.accent.opacity(0.3), radius: 12, x: 0, y: 4)
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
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
            withAnimation(.spring(duration: 0.35)) {
                toastVisible = true
            }
            try? await Task.sleep(for: .seconds(3))
            withAnimation(.easeOut(duration: 0.25)) {
                toastVisible = false
            }
            // Clear the service's toast so re-triggering on same name works
            try? await Task.sleep(for: .seconds(0.3))
            communityService.connectionToast = nil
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
                    .fill(TitheColors.surface.opacity(0.6))
                    .frame(height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .strokeBorder(TitheColors.border.opacity(0.5), lineWidth: 0.5)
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
