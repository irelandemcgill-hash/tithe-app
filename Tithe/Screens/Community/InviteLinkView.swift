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
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) private var dismiss

    @State private var isGenerating = false
    @State private var showShareSheet = false

    /// First name for the share line's canonical member-proposal grammar —
    /// "[Name] thinks you belong here." Falls back to the anonymous form.
    private var shareSenderName: String {
        if let first = authService.currentUser?.displayName?
            .split(separator: " ").first, !first.isEmpty {
            return String(first)
        }
        return "A member"
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 12)

            // Drag indicator
            RoundedRectangle(cornerRadius: 2)
                .fill(TitheColors.border.opacity(TitheOpacity.half))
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

            // Remaining-invites line. Only renders once the count has loaded
            // from Firestore — avoids the flicker of "3 of 3 remaining"
            // collapsing to the true count a beat later for a user who has
            // already exhausted their cap.
            if communityService.inviteCountLoaded {
                Text(remainingInvitesText)
                    .font(TitheTypography.captionLarge)
                    .foregroundColor(remainingInvitesColor)
                    .textCase(.uppercase)
                    .tracking(0.8)
                    .padding(.top, 4)
                    .accessibilityLabel("\(communityService.inviteCount) of \(communityService.inviteLimit) invites remaining")
            }

            Spacer().frame(height: 8)

            if let inviteURL = communityService.inviteURL {
                // URL display
                VStack(spacing: 12) {
                    Text(inviteURL.absoluteString)
                        .font(TitheTypography.bodyXSmall)
                        .foregroundColor(TitheColors.accent)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                                .fill(TitheColors.surface.opacity(TitheOpacity.heavy))
                                .overlay(
                                    RoundedRectangle(cornerRadius: TitheSpacing.radiusSm)
                                        .strokeBorder(TitheColors.accent.opacity(TitheOpacity.medium), lineWidth: 0.5)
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
                                .fill(TitheColors.accent)
                        )
                    }
                    .accessibilityLabel("Share invite link")
                }
            } else {
                // Generate button — disabled when the backend cap is exhausted.
                // The visual stays present so the surface doesn't collapse;
                // the label and styling shift to communicate non-interactivity.
                let isExhausted = communityService.inviteCountLoaded && communityService.inviteCount <= 0
                let buttonDisabled = isGenerating || isExhausted

                Button {
                    isGenerating = true
                    communityService.generateInviteLink()
                } label: {
                    Group {
                        if isGenerating {
                            ProgressView()
                                .tint(TitheColors.accentForeground)
                        } else if isExhausted {
                            // Lowercase per brand register for the disabled state —
                            // quieter than the Title Case default. Parallel to
                            // "Extend an Invitation" without ceremonial weight.
                            Text("no invitations to extend")
                                .font(TitheTypography.labelMedium)
                        } else {
                            Text("Extend an Invitation")
                                .font(TitheTypography.labelMedium)
                        }
                    }
                    .foregroundColor(isExhausted ? TitheColors.secondaryText : TitheColors.accentForeground)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                            .fill(isExhausted ? TitheColors.surface : TitheColors.accent)
                    )
                }
                .disabled(buttonDisabled)
                // A11y label mirrors the visual button label so VoiceOver users
                // hear the same brand voice sighted users see.
                .accessibilityLabel(isExhausted ? "no invitations to extend" : "Generate invite link")
                // A11y hint, exhausted state: the prior copy named an inaccurate
                // mechanic ("Complete an Algorithm Audit to earn another invitation").
                // The actual backend replenishment fires when an invitee completes
                // their first session — not on audit completion. F1 backend
                // verified: onSessionEvent increments inviter's count by 1
                // (capped at inviteLimit) when invitee's session count == 1.
                .accessibilityHint(isExhausted ? "when someone you invited completes their first session, this restores" : "")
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
                    // Canonical member-proposal grammar (brand voice) — the
                    // share payload IS the growth surface.
                    "\(shareSenderName) thinks you belong here. \(url.absoluteString)" as Any,
                    url as Any
                ])
                .titheTypeCeiling()
            }
        }
    }

    // MARK: - Remaining Invites

    /// Caption line under the subtext. Format matches the brand voice:
    /// observational, no exclamation, no apology. Singular/plural handled
    /// inline rather than via a stringsdict — the count range is small.
    /// "Remaining" dropped — the count is self-explanatory and the word
    /// added accountant's quota-meter energy. The rouge color shift at 0
    /// communicates exhaustion visually without editorializing.
    private var remainingInvitesText: String {
        let remaining = communityService.inviteCount
        let limit = communityService.inviteLimit
        let unit = remaining == 1 ? "invitation" : "invitations"
        return "\(remaining) of \(limit) \(unit)"
    }

    /// Destructive color when the cap is exhausted so the line reads as
    /// a state, not just a fact. Secondary text otherwise.
    private var remainingInvitesColor: Color {
        communityService.inviteCount <= 0 ? TitheColors.destructive : TitheColors.secondaryText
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
