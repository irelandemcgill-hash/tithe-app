import SwiftUI
import UIKit

/// Branded confirmation card shown after a consequence completes (savings transfer or charity donation).
/// Matches Tithe design system: Court Green background, Cream text.
/// Auto-dismisses to Dashboard after 3.5 seconds (8 seconds with VoiceOver running) so
/// screen-reader users have time to navigate through icon, title, and detail before the
/// view vanishes. Manual dismiss button provided as fallback.
struct ConsequenceConfirmationView: View {

    @EnvironmentObject private var consequenceService: ConsequenceService
    @EnvironmentObject private var sessionService: SessionService

    /// Fix plan A (2026-09-15), row A10 / ruling A-5. TRUE keeps the shipped ceremony exactly as
    /// it is — this view is the shipped consequence acknowledgement and 3.5 s of it is shipped
    /// behaviour, so the default is the shipped route's own answer and nothing on Release passes
    /// anything else. Under `REDESIGN_ENABLED` the SAME view is the FALLBACK cover for every
    /// `(method, outcome)` pair `RedesignExitChain.consequenceNodeApplies` refuses (DATED
    /// CORRECTION 2026-09-30, step 3 Task 11: a Philanthropy exit that lands `.owed` is no longer
    /// among them; it draws the redesign E5) — and there it is the
    /// last screen of the flow rather than a receipt after one. A last screen that vanishes
    /// mid-read is row A10, so the flag arm of `TitheApp`'s consequence cover passes false and the
    /// cover then holds until the member's own Continue.
    var autoDismisses: Bool = true

    /// Auto-dismiss interval. Doubled-plus when VoiceOver is active because each
    /// element takes ~1-2 seconds to discover, focus, and hear with the default
    /// speech rate. 3.5s is barely enough to read one element with VoiceOver.
    private var autoDismissDelay: TimeInterval {
        UIAccessibility.isVoiceOverRunning ? 8.0 : 3.5
    }

    var body: some View {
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
                    dismiss()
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
                let announcement = "\(titleText). \(detailText)"
                UIAccessibility.post(notification: .announcement, argument: announcement)
            }
        }
        .task {
            // Auto-dismiss timer. Lives in `.task` (not an unstructured Task in
            // onAppear) so SwiftUI cancels it when this cover tears down — an
            // orphaned timer would otherwise survive a manual "Continue" and
            // fire dismiss() again seconds later, yanking a just-started NEW
            // session back to idle. `try? Task.sleep` swallows the cancellation
            // error and falls through, so the explicit isCancelled guard is
            // load-bearing, not defensive decoration.
            //
            // Row A10: the guard sits BEFORE the sleep, not after it. Guarding after would still
            // let the cover stand for 3.5 s and then merely decline to dismiss — the same screen
            // with a later clock — and would hold a live task for no reason.
            guard autoDismisses else { return }
            try? await Task.sleep(for: .seconds(autoDismissDelay))
            guard !Task.isCancelled else { return }
            dismiss()
        }
    }

    // MARK: - Computed Properties

    private var currentOutcome: ConsequenceOutcome? {
        if case .confirmed(let outcome) = consequenceService.consequencePhase {
            return outcome
        }
        return nil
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

    private func dismiss() {
        Self.acknowledge(consequenceService: consequenceService, sessionService: sessionService)
    }

    /// Part 2 plan 5 (G13, ruling L11): the acknowledgment the redesign `conseqConfirm` Done
    /// makes under `REDESIGN_ENABLED` — the same guard, the same two calls, one body.
    static func acknowledge(consequenceService: ConsequenceService, sessionService: SessionService) {
        // Idempotency guard: the auto-dismiss timer and the manual Continue
        // button can race at the boundary. Only the first call — while the
        // consequence is still .confirmed — may reset state; a second call
        // must not returnToIdle(), which is unconditional and would eject
        // whatever session the user starts next.
        guard case .confirmed = consequenceService.consequencePhase else { return }
        consequenceService.resetForNewSession()
        sessionService.returnToIdle()
    }
}

