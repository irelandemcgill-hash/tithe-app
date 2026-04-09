import SwiftUI

// MARK: - InviteLinkView

/// Branded invite link generation and sharing sheet.
///
/// Presents a "Generate Link" flow with brand styling, then offers
/// the iOS share sheet to send the invite URL via Messages, AirDrop, etc.
///
/// Usage: Present as a `.sheet` from FriendsListView empty state or "+" button.
struct InviteLinkView: View {

    @EnvironmentObject var communityService: CommunityService
    @Environment(\.dismiss) private var dismiss

    @State private var isGenerating = false
    @State private var showShareSheet = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 12)

            // Drag indicator
            RoundedRectangle(cornerRadius: 2)
                .fill(TitheColors.border.opacity(0.5))
                .frame(width: 40, height: 4)

            Spacer().frame(height: 8)

            // Headline
            Text("Invite to Your Table")
                .font(TitheTypography.headlineLarge)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)

            // Subtext
            Text("Share a private link with someone who takes their focus seriously. The connection is mutual and immediate.")
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)

            Spacer().frame(height: 8)

            if let inviteURL = communityService.inviteURL {
                // URL display
                VStack(spacing: 12) {
                    Text(inviteURL.absoluteString)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.courtGreen)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                                .fill(TitheColors.surface.opacity(0.6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                                        .strokeBorder(TitheColors.courtGreen.opacity(0.3), lineWidth: 0.5)
                                )
                        )

                    // Share button
                    Button {
                        showShareSheet = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 14, weight: .medium))
                            Text("Share Invite")
                                .font(TitheTypography.labelMedium)
                        }
                        .foregroundColor(TitheColors.accentForeground)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                                .fill(TitheColors.courtGreen)
                        )
                    }
                    .accessibilityLabel("Share invite link")
                }
            } else {
                // Generate button
                Button {
                    isGenerating = true
                    communityService.generateInviteLink()
                } label: {
                    Group {
                        if isGenerating {
                            ProgressView()
                                .tint(TitheColors.accentForeground)
                        } else {
                            Text("Generate Link")
                                .font(TitheTypography.labelMedium)
                        }
                    }
                    .foregroundColor(TitheColors.accentForeground)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                            .fill(TitheColors.courtGreen)
                    )
                }
                .disabled(isGenerating)
                .accessibilityLabel("Generate invite link")
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .background(TitheColors.background.ignoresSafeArea())
        .onChange(of: communityService.inviteURL) { _, newURL in
            if newURL != nil {
                isGenerating = false
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = communityService.inviteURL {
                InviteShareSheet(activityItems: [
                    "Join me on Tithe — \(url.absoluteString)" as Any,
                    url as Any
                ])
            }
        }
    }
}

// MARK: - InviteShareSheet (UIActivityViewController bridge)

private struct InviteShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    InviteLinkView()
        .environmentObject(CommunityService())
        .preferredColorScheme(.dark)
}
