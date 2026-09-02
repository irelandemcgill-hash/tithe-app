import SwiftUI
import UIKit

/// Shown after a triggered consequence resolves (`TitheApp.swift`'s
/// `isConsequenceConfirmed` cover, presented the instant
/// `ConsequenceService.consequencePhase` reaches `.confirmed`).
///
/// TWO PATHS, deliberately different grammars (Tabs & Surfaces Task 7,
/// register §L.1):
///
///   - `.completed` — REBUILT this task as the bedroom-tithe photo
///     statement the All-Flows authority node specifies
///     (`node-conseqConfirm.html`, which SUPERSEDES the OLD prototype for
///     this screen per register §L). Reachable ONLY via the charity
///     (`.cause`) path when `DonationService`'s donation genuinely
///     completes (`ConsequenceService.swift` — mock-mode immediate success
///     or the real Every.org `tithe://donation-complete` callback); the
///     savings (`.future`) path never reaches `.completed` under Ruling H
///     (it is always recorded `.owed` — Tithe never auto-transfers).
///   - `.owed` (failure) — EXPLICITLY OUT OF SCOPE for this task: the
///     comp's `conseqConfirm` node has no failure variant, so this path
///     keeps its prior flat presentation unchanged — stated, not silently
///     dropped.
///
/// Both paths share one dismiss action, `dismissToTransferPending()` (see
/// that function's own doc comment for the resolver-test proof it exists
/// to close).
struct ConsequenceConfirmationView: View {

    @EnvironmentObject private var consequenceService: ConsequenceService
    @EnvironmentObject private var sessionService: SessionService
    @EnvironmentObject private var donationService: DonationService
    @EnvironmentObject private var onboardingState: OnboardingState

    /// Auto-dismiss interval. Doubled-plus when VoiceOver is active because each
    /// element takes ~1-2 seconds to discover, focus, and hear with the default
    /// speech rate. 3.5s is barely enough to read one element with VoiceOver.
    private var autoDismissDelay: TimeInterval {
        UIAccessibility.isVoiceOverRunning ? 8.0 : 3.5
    }

    var body: some View {
        Group {
            switch currentOutcome {
            case .completed:
                photoStatement
            default:
                flatStatement
            }
        }
        .onAppear {
            // Quiet, definitive click acknowledging the consequence landed.
            // The Tock tone is intentionally non-celebratory — a real transfer
            // or donation just executed; we mark the moment, we don't reward it.
            AudioService.shared.playConsequenceAcknowledged()
            // Push the confirmation through a UIAccessibility announcement so
            // VoiceOver users hear it immediately rather than having to navigate
            // to each element in turn. The 0.5s lead lets the modal finish
            // presenting before the announcement fires.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                UIAccessibility.post(notification: .announcement, argument: accessibilityAnnouncement)
            }
        }
        .task {
            // Auto-dismiss timer. Lives in `.task` (not an unstructured Task in
            // onAppear) so SwiftUI cancels it when this cover tears down — an
            // orphaned timer would otherwise survive a manual "Done"/"Continue"
            // tap and fire dismissToTransferPending() again seconds later,
            // yanking a just-started NEW session back to idle. `try? Task.sleep`
            // swallows the cancellation error and falls through, so the
            // explicit isCancelled guard is load-bearing, not defensive
            // decoration.
            try? await Task.sleep(for: .seconds(autoDismissDelay))
            guard !Task.isCancelled else { return }
            dismissToTransferPending()
        }
    }

    // MARK: - Photo statement (.completed — All-Flows authority, Task 7)

    private var photoStatement: some View {
        ZStack {
            EditorialImageView(slot: .bedroomTithe)
                .ignoresSafeArea()

            ExitGateGrain()

            VStack(spacing: 0) {
                photoTopBar
                Spacer()
                photoContent
            }
            .padding(.horizontal, 34)
            .padding(.bottom, 34)
        }
        .accessibilityHidden(false)
    }

    /// Back chevron + centered wordmark — same posture `CommitReviewView
    /// .topBar` already gives every dark full-bleed screen in this family.
    /// The node draws a back control here (`node-conseqConfirm.html`
    /// dc-tpl 56); this statement screen has no earlier step to return to
    /// (it is a terminal confirmation, not a decision), so back routes to
    /// the SAME dismissal "Done" does rather than a distinct undo — there
    /// is nothing to undo, only somewhere to stop looking at.
    private var photoTopBar: some View {
        ZStack {
            Monogram(color: TitheDark.blue.opacity(0.92), height: 26)
                .accessibilityHidden(true)
            HStack {
                Button(action: dismissToTransferPending) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(TitheDark.ink80)
                        .frame(width: 42, height: 42)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOpacityStyle(pressedOpacity: 0.6))
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.leading, -6)
        }
        .frame(height: 42)
        .padding(.top, 24)
    }

    private var photoContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(CopyBank.Home.pendingEyebrow)
                .textCase(.uppercase)
                .font(TitheType.eyebrow11)
                .tracking(TitheType.Tracking.eyebrow11)
                .foregroundColor(TitheDark.ink62)

            Text(photoHeadline)
                .font(TitheType.statement38)
                .tracking(TitheType.Tracking.conseqStatement38)
                .foregroundColor(TitheDark.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Text(CopyBank.Obligation.watchingLine)
                .font(TitheType.body17)
                .foregroundColor(TitheDark.ink80)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 280, alignment: .leading)

            Spacer().frame(height: 4)

            photoDoneButton
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// TEMPLATE — `stake` is the live donation amount, `cause` the member's
    /// real selected charity name, never a fixed mock value (house §8 rule).
    /// Falls back honestly when a name is unavailable rather than inventing
    /// one — `CopyBank.ConseqConfirm.headline` itself carries no default.
    private var photoHeadline: String {
        let amount = Int(recordAmount.rounded())
        let cause = donationService.selectedCharity?.name ?? onboardingState.destinationType.label
        return CopyBank.ConseqConfirm.headline(amount: amount, cause: cause)
    }

    /// The amount to render — read from the just-recorded record when one
    /// exists (the figure that actually moved, not a possibly-stale
    /// onboarding default), falling back to `onboardingState.titheAmount`
    /// only if the ledger read comes back empty.
    private var recordAmount: Double {
        consequenceService.mostRecentRecordAmount ?? onboardingState.titheAmount
    }

    private var photoDoneButton: some View {
        Button(action: dismissToTransferPending) {
            Text(CopyBank.Home.doneCTA)
                .font(TitheType.ctaLabel17)
                .tracking(TitheType.Tracking.ctaLabel17)
                .foregroundColor(TitheDark.inkOnBlue)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(TitheDark.blue, in: Capsule())
        }
        .buttonStyle(PressOpacityStyle(pressedOpacity: 0.85))
        .accessibilityHint("Returns to Home")
    }

    // MARK: - Flat statement (.owed and every other case — UNCHANGED,
    // out of scope for this task's comp grammar; the comp's conseqConfirm
    // node has no failure variant)

    private var flatStatement: some View {
        ZStack {
            TitheColors.espressoDeep.ignoresSafeArea()

            VStack(spacing: TitheSpacing.xxl) {
                Spacer()

                // Icon — hidden from VoiceOver. SF Symbol names ("heart.fill",
                // "checkmark.circle.fill") read as technical strings; the title
                // text already conveys the semantic meaning.
                Image(systemName: iconName)
                    .font(.system(size: 64))
                    .foregroundColor(TitheColors.cream)
                    .accessibilityHidden(true)

                // Title
                Text(titleText)
                    .font(TitheTypography.headlineLarge)
                    .foregroundColor(TitheColors.cream)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                // Detail
                Text(detailText)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(TitheColors.cream.opacity(TitheOpacity.intense))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TitheSpacing.onboardingHorizontal)

                Spacer()

                // Manual dismiss fallback
                Button("Continue") {
                    dismissToTransferPending()
                }
                .font(TitheTypography.bodyMedium)
                .foregroundColor(TitheColors.cream)
                .padding(.vertical, TitheSpacing.md)
                .padding(.horizontal, TitheSpacing.xxxl)
                .overlay(
                    RoundedRectangle(cornerRadius: TitheSpacing.radiusPill)
                        .stroke(TitheColors.cream.opacity(TitheOpacity.disabled), lineWidth: 1)
                )
                .padding(.bottom, TitheSpacing.safeBottom)
            }
        }
    }

    // MARK: - Computed Properties

    private var currentOutcome: ConsequenceOutcome? {
        if case .confirmed(let outcome) = consequenceService.consequencePhase {
            return outcome
        }
        return nil
    }

    /// VoiceOver announcement — branches the same way the rendered body
    /// does, so a screen-reader member hears the photo statement's own
    /// words rather than the flat path's.
    private var accessibilityAnnouncement: String {
        switch currentOutcome {
        case .completed:
            return "\(CopyBank.Home.pendingEyebrow). \(photoHeadline). \(CopyBank.Obligation.watchingLine)"
        default:
            return "\(titleText). \(detailText)"
        }
    }

    private var iconName: String {
        switch currentOutcome {
        case .completed:
            return isCharityMethod ? "heart.fill" : "checkmark.circle.fill"
        case .owed:
            return "clock.fill"
        default:
            return "checkmark.circle.fill"
        }
    }

    private var titleText: String {
        switch currentOutcome {
        // "Donation made" / "Transfer initiated" were receipt-language —
        // belonged to a nonprofit's thank-you page or a bank confirmation.
        // The fragment forms hold the gravity of the moment without
        // performing gratitude (charity) or fintech process (savings).
        case .completed:
            return isCharityMethod ? "given." : "on its way."
        // "Noted" softened the fact. The consequence did not complete;
        // the copy states that plainly without scolding.
        case .owed:
            return "not completed."
        default:
            return "Done"
        }
    }

    private var detailText: String {
        switch currentOutcome {
        // Present tense, no hedging. Charity outcomes resolve immediately
        // when this view appears (the donation deep link confirmed) —
        // "on its way" implied in-progress, which was inaccurate.
        case .completed:
            return isCharityMethod
                ? "the donation is complete."
                : "the transfer is in motion."
        // Names the failure, then points — without teaching — toward where the
        // obligation now lives and can be fulfilled. CMO revised "the record
        // remains" → "it's in your ledger" once the Settlement path existed:
        // "remains" implied permanence, but the obligation is now settle-able.
        // "your ledger" places ownership on the user and points toward the
        // fulfill action without a CTA. Deliberately NOT "you can settle this"
        // — that would be pedagogical and badly-timed right after a failure.
        // Method-aware for the same reason `.completed` is: only .future and
        // .cause reach this view (.wellbeing sets .executing → .pending and never
        // .confirmed, so it never presents here). Saying "transfer" on the charity
        // path named a bank mechanic that was never involved — the member sent a
        // donation through Every.org, not a transfer.
        case .owed:
            return isCharityMethod
                ? "the donation did not complete. it's in your ledger."
                : "the transfer did not execute. it's in your ledger."
        default:
            return ""
        }
    }

    /// True when the selected method is .cause (charity donation path).
    private var isCharityMethod: Bool {
        let rawValue = AppGroup.defaults.string(forKey: AppGroup.Keys.selectedMethod) ?? ""
        return TitheMethod(rawValue: rawValue) == .cause
    }

    // MARK: - Actions

    /// Shared dismiss action for BOTH the rebuilt photo statement and the
    /// unchanged flat statement — `guard case .confirmed` already covers
    /// every outcome, so this was never outcome-specific.
    ///
    /// Idempotency guard: the auto-dismiss timer and the manual Done/Continue
    /// button can race at the boundary. Only the first call — while the
    /// consequence is still .confirmed — may reset state; a second call
    /// must not returnToIdle(), which is unconditional and would eject
    /// whatever session the user starts next.
    ///
    /// RESOLVER-TEST PROOF (Tabs & Surfaces Task 7, plan Step 1/2): the
    /// WIRING-FLAG this closes is "does dismissing this screen land Home on
    /// `.transferPending` (obPending) by itself?" It does NOT, purely from
    /// `resetForNewSession()`/`returnToIdle()` — `ObligationSurface.resolve`
    /// needs the record's `claimedAt` set to classify it `.pendingWitness`
    /// (`ObligationPolicy.state`), and nothing upstream of this function
    /// sets it (traced: `ConsequenceService.claimJustRecordedIfOwed`'s own
    /// doc comment). `claimJustRecordedIfOwed()` below is the real,
    /// non-money-moving fix — `ConsequenceConfirmationViewTests` proves both
    /// halves: the gap (a fresh unclaimed `.owed` record resolves
    /// `.outstanding`, not `.pending`) and the close (calling this function
    /// flips that same record to `.pending`).
    private func dismissToTransferPending() {
        guard case .confirmed = consequenceService.consequencePhase else { return }
        consequenceService.claimJustRecordedIfOwed()
        consequenceService.resetForNewSession()
        sessionService.returnToIdle()
    }
}
