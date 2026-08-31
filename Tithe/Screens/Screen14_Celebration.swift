import SwiftUI

// MARK: - Screen 14 — Celebration (Onboarding Redesign Task 11, OB-1/OB-4 —
// spec §2, §3, §4 item 4).
//
// Rebuilt on the shared `StatementScreen` scaffold: the full-bleed
// `celebrationBackdrop` photo ground, replacing the shipped sky-ground
// terminal layout (a bare headline word, a method-aware stake summary, a
// brand-reserved close line, and a generic filled CTA) entirely. The node
// (`Tithe Prototype.dc.html`, case 'celebration') is a `statement: true`
// node carrying only a headline, a dynamic sub, and a CTA — no stake
// summary, no back button (`back: false`, matched here by omitting
// `onBack` on `StatementChrome`, the same posture `Screen1_Thesis` holds
// for its own `back: false` node).
//
// Copy:
//   - headline `CopyBank.Celebration.headline`, node verbatim.
//   - dynamic sub derived from the accepted starting-schedule draft's
//     earliest block (`CopyBank.Celebration.reclaimLine(startHour24:)`, a
//     pure function — TitheTests/OnboardingRedesignCopyTests.swift pins
//     it, including the no-draft fallback: `nil` when the member chose
//     "Start from nothing" at the reveal, in which case this sub line is
//     simply omitted, never a fabricated placeholder).
//   - CTA `CopyBank.Celebration.cta` — completes onboarding, same
//     `state.completeOnboarding()` call the shipped screen's own close CTA
//     made.
//
// OB-4: the shipped close line naming the brand-reserved phrase
// (feedback.md:171 — held for a different surface) is REMOVED. The node
// carries no line above the CTA besides the dynamic sub; nothing replaces
// it. See `CopyBank.swift`'s `Celebration` doc comment for the full OB-4
// citation and the exact retired string, kept there rather than repeated
// here (TitheTests/OnboardingRedesignCopyTests.swift's retired-literal pin
// scans this file's own source for a regression, so the string itself
// stays out of this header).
//
// The terminal success haptic (shipped behavior, unrelated to copy/layout)
// is kept — this is still the hand-off moment from onboarding into the core
// loop, and the guard against re-firing on a re-appearance (e.g. returning
// from a sheet) is preserved verbatim.
//
// Routing UNCHANGED: `state.completeOnboarding()` is the same call the
// shipped CTA made (spec §7: "never touch routing").

struct Screen14_Celebration: View {
    @EnvironmentObject var state: OnboardingState

    @State private var didFireSuccessHaptic = false

    var body: some View {
        StatementChrome {
            StatementScreen(slot: .celebrationBackdrop) {
                VStack(alignment: .leading, spacing: 12) {
                    StatementHeadline(CopyBank.Celebration.headline)
                    if let reclaimLine = CopyBank.Celebration.reclaimLine(startHour24: state.startingScheduleEarliestHour) {
                        StatementSub(reclaimLine)
                    }
                }
            } cta: {
                StatementContinueCTA(title: CopyBank.Celebration.cta) {
                    state.completeOnboarding()
                }
            }
        }
        .onAppear {
            // Terminal moment of onboarding — one success haptic, guarded so a
            // re-appearance (e.g. returning from a sheet) never repeats it.
            if !didFireSuccessHaptic {
                didFireSuccessHaptic = true
                TitheHaptics.success()
            }
        }
    }
}

#Preview {
    Screen14_Celebration()
        .environmentObject(OnboardingState())
}
