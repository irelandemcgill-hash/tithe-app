import SwiftUI

// MARK: - FriendsListView

/// Displays the user's connected friends with live session status dots.
///
/// Friends are pre-sorted by CommunityService: active (isInSession == true) first,
/// then alphabetical within each group.
///
/// Features:
///   - Green dot (TitheColors.courtGreen) when friend isInSession, gray when not
///   - Username search via .searchable — calls communityService.searchUsers(query:)
///   - Empty state with brand CTA when no friends connected
///   - ShareLink / share sheet when inviteURL is set
struct FriendsListView: View {

    let friends: [FriendStatus]

    @EnvironmentObject var communityService: CommunityService
    @EnvironmentObject var authService: AuthService

    // MARK: - Search State

    @State private var searchQuery: String = ""
    @State private var searchResults: [FriendStatus] = []
    @State private var isSearching: Bool = false

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if friends.isEmpty && searchQuery.isEmpty {
                emptyStateView
            } else {
                // Search bar
                searchBar

                Spacer().frame(height: 16)

                // Existing friends list
                if !friends.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(friends) { friend in
                            friendRow(friend)
                            if friend.id != friends.last?.id {
                                Divider()
                                    .padding(.leading, 28)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .fill(TitheColors.surface.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                                    .strokeBorder(TitheColors.border.opacity(0.4), lineWidth: 0.5)
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: TitheSpacing.radiusMd))
                }

                // Search results section
                if !searchResults.isEmpty {
                    Spacer().frame(height: 20)

                    Text("Search Results")
                        .font(TitheTypography.captionLarge)
                        .foregroundColor(TitheColors.secondaryText)
                        .textCase(.uppercase)
                        .tracking(1.2)
                        .padding(.leading, 4)
                        .padding(.bottom, 10)

                    VStack(spacing: 0) {
                        ForEach(searchResults) { result in
                            searchResultRow(result)
                            if result.id != searchResults.last?.id {
                                Divider()
                                    .padding(.leading, 28)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                            .fill(TitheColors.surface.opacity(0.5))
                            .overlay(
                                RoundedRectangle(cornerRadius: TitheSpacing.radiusMd)
                                    .strokeBorder(TitheColors.border.opacity(0.4), lineWidth: 0.5)
                            )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: TitheSpacing.radiusMd))
                }

                // Invite button for users who already have friends
                Spacer().frame(height: 24)
                inviteFloatingButton
            }
        }
        // Share sheet when invite URL is generated
        .sheet(item: Binding(
            get: { communityService.inviteURL.map { IdentifiableURL(url: $0) } },
            set: { _ in communityService.inviteURL = nil }
        )) { identifiable in
            ShareSheet(url: identifiable.url)
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .light))
                .foregroundColor(TitheColors.secondaryText)

            TextField(CopyBank.Community.searchPlaceholder, text: $searchQuery)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .onChange(of: searchQuery) { _, newQuery in
                    if newQuery.isEmpty {
                        searchResults = []
                    }
                }
                .onSubmit {
                    performSearch()
                }

            if !searchQuery.isEmpty {
                Button {
                    searchQuery = ""
                    searchResults = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(TitheColors.secondaryText.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                .fill(TitheColors.surface.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                        .strokeBorder(TitheColors.border.opacity(0.5), lineWidth: 0.5)
                )
        )
    }

    // MARK: - Friend Row

    private func friendRow(_ friend: FriendStatus) -> some View {
        HStack {
            Text(friend.displayName)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            // Status dot — green if in session, gray if idle
            Circle()
                .fill(friend.isInSession ? TitheColors.courtGreen : Color.gray.opacity(0.3))
                .frame(width: 10, height: 10)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(friend.displayName), \(friend.isInSession ? "in session" : "offline")")
    }

    // MARK: - Search Result Row

    private func searchResultRow(_ result: FriendStatus) -> some View {
        HStack {
            Text(result.displayName)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)

            Spacer()

            // Invite button for search results
            Button("Invite") {
                communityService.generateInviteLink()
            }
            .font(TitheTypography.labelSmall)
            .foregroundColor(TitheColors.accentForeground)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(TitheColors.courtGreen)
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Search result: \(result.displayName), invite button")
    }

    // MARK: - Floating Invite Button (for users with existing friends)

    private var inviteFloatingButton: some View {
        Button {
            communityService.generateInviteLink()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                Text(CopyBank.Community.inviteButtonTitle)
                    .font(TitheTypography.labelMedium)
            }
            .foregroundColor(TitheColors.accentForeground)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                    .fill(TitheColors.courtGreen)
            )
        }
        .accessibilityLabel("Generate invite link")
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(alignment: .center, spacing: 16) {
            Spacer().frame(height: 32)

            Text(CopyBank.Community.emptyStateHeadline)
                .font(TitheTypography.headlineMedium)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)

            Text(CopyBank.Community.emptyStateSubheadline)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)

            Spacer().frame(height: 8)

            Button {
                communityService.generateInviteLink()
            } label: {
                Text(CopyBank.Community.inviteButtonTitle)
                    .font(TitheTypography.labelMedium)
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                            .fill(TitheColors.courtGreen)
                    )
            }
            .accessibilityLabel("Generate invite link")

            Spacer().frame(height: 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
    }

    // MARK: - Search Action

    private func performSearch() {
        let query = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        let uid = authService.currentUser?.uid ?? ""
        Task {
            let results = await communityService.searchUsers(query: query, currentUID: uid)
            await MainActor.run {
                searchResults = results
            }
        }
    }
}

// MARK: - Identifiable URL Wrapper (for .sheet item binding)

private struct IdentifiableURL: Identifiable {
    let id = UUID()
    let url: URL
}

// MARK: - Share Sheet (UIActivityViewController bridge)

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview("With Friends") {
    FriendsListView(friends: [
        FriendStatus(id: "1", displayName: "Alex Chen", isInSession: true, connectedAt: Date()),
        FriendStatus(id: "2", displayName: "Maya Osei", isInSession: false, connectedAt: Date()),
        FriendStatus(id: "3", displayName: "Jordan Lee", isInSession: true, connectedAt: Date()),
    ])
    .environmentObject(CommunityService())
    .environmentObject(AuthService())
    .padding()
    .background(TitheColors.background)
    .preferredColorScheme(.dark)
}

#Preview("Empty State") {
    FriendsListView(friends: [])
        .environmentObject(CommunityService())
        .environmentObject(AuthService())
        .padding()
        .background(TitheColors.background)
        .preferredColorScheme(.dark)
}
