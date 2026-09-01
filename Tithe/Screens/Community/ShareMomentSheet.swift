import SwiftUI

// MARK: - ShareMomentSheet (Community peer feed, J.2 override / spec §6)

/// The comp's "Show where yours went." → Share entry point. Presented as a
/// modal sheet from `CommunityFeedView` over the member's most recently
/// completed session. Opt-in, per moment, OFF by default
/// (`ShareMomentSheet.defaultIsOptedIn`, a named config pin so the default
/// can never silently flip) — the toggle must be turned on before the
/// confirm CTA does anything.
///
/// Renders ONLY the four fields `SharedMoment`'s public enumeration carries
/// — first name (`deriveFirstName`), duration, path label, and a preview of
/// the share timestamp. No amount, no charity name, no habit content, no
/// custom text: the preview cannot show what the write path never sends.
///
/// The share write itself is injected as a closure (`share`), the same
/// testable-seam convention `CommunityFeedService`'s own `RemoteFetch`/
/// `PresenceFetch` typealiases and `LedgerView`'s `FulfillSheet.performSettle`
/// use — this view never talks to Firestore directly.
///
/// Visual system: `TitheColors`/`TitheTypography`/`TitheSpacing`/`TitheRadius`
/// — the general adaptive system utility sheets use elsewhere in the app
/// (`FulfillSheet`), not `TitheTabsTheme` (that bridge is for the comp's tab
/// screens; no comp mockup exists for this sheet specifically).
struct ShareMomentSheet: View {

    /// Opt-in default (config pin — Step 1: "off by default"). A test
    /// asserts against this constant directly so a future edit that flips
    /// the toggle's initial value fails loudly instead of silently shipping
    /// share-by-default.
    static let defaultIsOptedIn = false

    let session: FocusSession
    let pathLabel: String
    let firstName: String
    let share: (FocusSession, String, String) async throws -> Void
    var onShared: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isOptedIn = ShareMomentSheet.defaultIsOptedIn
    @State private var isSharing = false
    @State private var shareFailed = false

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: TitheSpacing.xl)

            Text(CommunityPeerFeedCopy.shareRowPrompt)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.primaryText)
                .multilineTextAlignment(.center)

            Spacer().frame(height: TitheSpacing.lg)

            previewCard

            Spacer().frame(height: TitheSpacing.lg)

            optInRow

            if shareFailed {
                Spacer().frame(height: TitheSpacing.sm)
                Text(ShareMomentSheetCopy.shareFailedMessage)
                    .font(TitheTypography.bodyXSmall)
                    .foregroundColor(TitheColors.destructive)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            confirmButton
                .padding(.horizontal, TitheSpacing.xl)
                .padding(.bottom, TitheSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .background(TitheColors.background.ignoresSafeArea())
        .interactiveDismissDisabled(isSharing)
    }

    // MARK: - Preview (the exact four enumerated fields, nothing else)

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: TitheSpacing.sm) {
            previewRow(label: ShareMomentSheetCopy.previewNameLabel, value: firstName)
            previewRow(label: ShareMomentSheetCopy.previewDurationLabel, value: durationText)
            previewRow(label: ShareMomentSheetCopy.previewPathLabel, value: pathLabel)
            previewRow(label: ShareMomentSheetCopy.previewWhenLabel, value: ShareMomentSheetCopy.previewWhenValue)
        }
        .padding(TitheSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TitheColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: TitheRadius.card))
        .overlay(
            RoundedRectangle(cornerRadius: TitheRadius.card)
                .strokeBorder(TitheColors.border.opacity(TitheOpacity.half), lineWidth: TitheLayout.hairline)
        )
        .padding(.horizontal, TitheSpacing.xl)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(ShareMomentSheetCopy.previewNameLabel) \(firstName). "
            + "\(ShareMomentSheetCopy.previewDurationLabel) \(durationText). "
            + "\(ShareMomentSheetCopy.previewPathLabel) \(pathLabel)."
        )
    }

    private func previewRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(TitheTypography.captionLarge)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundColor(TitheColors.secondaryText)
            Spacer()
            Text(value)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)
        }
    }

    private var durationText: String {
        LedgerNarrative.formatDuration(seconds: session.durationSeconds)
    }

    // MARK: - Opt-in toggle (off by default)

    /// Step 0 fix (Tabs & Surfaces Task 4, folded from Task 3's review
    /// LOW-1): `.accessibilityLabel` on the `HStack` was a no-op without
    /// `.accessibilityElement(children: .combine)` — a plain `HStack` is
    /// not itself an accessibility element, so nothing was there for the
    /// label to attach to, and VoiceOver walked the `Text` (silent, no
    /// element of its own) and the `.labelsHidden()` `Toggle` (an
    /// unlabeled switch) as two separate, under-described stops instead of
    /// one row reading the opt-in prompt plus its on/off state. `.combine`
    /// collapses the row into one accessibility element the label
    /// modifier can actually attach to.
    private var optInRow: some View {
        HStack {
            Text(ShareMomentSheetCopy.optInLabel)
                .font(TitheTypography.bodySmall)
                .foregroundColor(TitheColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Toggle("", isOn: $isOptedIn)
                .tint(TitheColors.accent)
                .labelsHidden()
        }
        .padding(.horizontal, TitheSpacing.xl)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ShareMomentSheetCopy.optInLabel)
    }

    // MARK: - Confirm CTA

    private var confirmButton: some View {
        Button(action: confirm) {
            Text(isSharing ? ShareMomentSheetCopy.sharingLabel : ShareMomentSheetCopy.shareCTA)
                .font(TitheTypography.ctaMedium)
                .foregroundColor(TitheColors.interactiveForeground)
                .frame(maxWidth: .infinity, minHeight: TitheLayout.minTapTarget)
                .background(
                    (isOptedIn ? TitheColors.interactive : TitheColors.interactive.opacity(TitheOpacity.half)),
                    in: Capsule()
                )
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .disabled(!isOptedIn || isSharing)
        .accessibilityHint(isOptedIn ? "" : ShareMomentSheetCopy.confirmDisabledHint)
    }

    // MARK: - Actions

    /// "on confirm calls CommunityFeedService.share(...)" (Step 2). Guarded
    /// by `isOptedIn` twice (the button is also disabled) so a stray
    /// programmatic call can never fire an unconsented write. The share
    /// call is a single atomic Firestore document create — a dismiss mid-
    /// flight (this `Task` is detached from the view's lifetime, not a
    /// `.task` modifier) still runs it to completion; there is no partial
    /// write to leave behind either way.
    private func confirm() {
        guard isOptedIn, !isSharing else { return }
        isSharing = true
        shareFailed = false
        Task {
            do {
                try await share(session, pathLabel, firstName)
                isSharing = false
                onShared()
                dismiss()
            } catch {
                TitheLog.community.error("[ShareMomentSheet] share failed: \(error.localizedDescription)")
                isSharing = false
                shareFailed = true
            }
        }
    }
}

// MARK: - ShareMomentSheetCopy (staged strings — CopyBank candidates)

/// Staged locally, same convention as `CommunityPeerFeedCopy` (CopyBank is
/// not edited from this surface).
enum ShareMomentSheetCopy {
    static let previewNameLabel = "Name"
    static let previewDurationLabel = "Duration"
    static let previewPathLabel = "Path"
    static let previewWhenLabel = "When"
    /// The real `sharedAt` is server-stamped at write time
    /// (`FieldValue.serverTimestamp()`) — this sheet previews BEFORE that
    /// write happens, so it shows the honest approximation rather than a
    /// timestamp that has not been set yet.
    static let previewWhenValue = "Today"

    static let optInLabel = "Share this moment with members"
    static let shareCTA = "Share"
    static let sharingLabel = "Sharing…"
    static let confirmDisabledHint = "Turn on sharing to confirm"
    static let shareFailedMessage = "That didn't go through. Nothing was shared."
}
