import Foundation

// MARK: - CopyBank
//
// Centralized copy for the Tithe app, organized by surface to match the
// structure of `.planning/copy/inventory.md`. New rewrites land here in
// the section that corresponds to their inventory surface.
//
// Voice (from strategy docs + four rounds of CMO collaboration):
//   - Observational, factual, quietly authoritative
//   - The app notices. The app does not coach.
//   - No em dashes, no exclamation points, no emoji, no bold (italics only)
//   - "Invitation" not "invite" (register consistency)
//   - Lowercase as default in long-form / disabled-state UI; sentence case
//     acceptable in active UI labels
//   - Banned vocabulary is a list of *thinking modes* to avoid, not just words
//
// Per-block status convention (CMO request, round 4 wrap-up):
//   - `// approved` — current text is brand-approved, in production
//   - `// pending review` — added or changed; needs a CMO pass (live queue
//     in HANDOFF.json → pending_brand_review_queue.active)
//   - `// deferred` — locked design but not yet shipped (e.g. founding
//     member acknowledgment lives elsewhere when implemented)
//
// Test for every string: "Would a considered person find this patronizing?"

enum CopyBank {

    // ============================================================
    // MARK: 2. Dashboard
    // ============================================================
    // Inventory: section 2 (DashboardView.swift)

    /// Rotating dashboard greetings selected via `randomDashboard()`.
    /// Currently consumed by the `currentQuote` selection logic in DashboardView.
    // approved
    static let dashboardGreetings = [
        "Ready when you are.",
        "What will you protect today?",
        "Your time. Your direction.",
        "Whenever you are ready.",
    ]

    // ============================================================
    // MARK: 3. Active Session (block screen)
    // ============================================================
    // Inventory: section 3.2 — rotating block-screen greetings.
    // Rotates every 45s via Combine timer in ActiveSessionView; index
    // randomized on appear; also consumed by DashboardView quote card.

    /// Rotating block-screen greetings selected via `randomGreeting()`
    /// or iterated by index in `ActiveSessionView.rotatingQuote`.
    // approved
    static let blockScreenGreetings = [
        "Your attention is the most valuable thing you own.",
        "What you protect today compounds tomorrow.",
        "This hour is accounted for.",
        "Silence has a return on investment.",
        "The only screen worth watching is the one you chose.",
        "Nothing here requires your attention. That is the point.",
        "Time set aside is time that belongs to you.",
        "Your attention is not available right now.",
        "Focus is not a feeling. It is a decision you already made.",
        "The work you are not doing on your phone is the work that matters.",
    ]

    // ============================================================
    // MARK: 5. Session Complete
    // ============================================================
    // Inventory: section 5.3 — script line pool.
    // SessionCompleteView selects one via `randomComplete()` for the
    // .completed phase (natural completion). Fitness terminal states do
    // not use this pool; their detail lines live inline.

    /// Rotating script-line copy shown beneath the hero word on the
    /// natural-completion screen.
    // approved
    static let sessionComplete = [
        "Noted.",
        "On the record.",
        "That time is yours.",
        "Logged.",
        "Done.",
    ]

    // ============================================================
    // MARK: 7. Community
    // ============================================================
    // Inventory: section 7 (CommunityView, FriendsListView,
    // InviteLinkView, AggregateStatsView). The error-toast strings
    // for invite flows live inline in CommunityService.swift; the
    // remaining-invites caption + Generate-button labels live inline
    // in InviteLinkView.swift. CMO cleared the entire Community tab
    // in round 3 of the surface review cycle.

    /// All Community tab copy. Voice: observational, relational. Never
    /// algorithmic, never gamified.
    enum Community {

        // Empty state — FriendsListView
        // approved (round 3)

        /// Empty state headline shown when user has no friends connected.
        static let emptyStateHeadline = "This is a members\u{2019} table."

        /// Empty state subheadline — invite prompt.
        static let emptyStateSubheadline = "Invite someone worth sitting with."

        /// Label for the generate-invite button in FriendsListView empty state
        /// and the post-empty "Add" affordance (FriendsListView lines 210, 246).
        static let inviteButtonTitle = "Generate Invite Link"

        /// Prefix for the connection toast: "Connected with {name}".
        static let connectionToastPrefix = "Connected with"

        /// Placeholder text for the username search field.
        static let searchPlaceholder = "Search by name"

        // Aggregate stats — "The Collective" header
        // approved (round 3)

        /// Header label for the global stats section.
        static let statsHeaderTitle = "The Collective"

        /// Header label for the friends list section.
        static let friendsHeaderTitle = "Your Circle"

        /// Label for total hours focused stat.
        static let hoursLabel = "Hours Reclaimed"

        /// Label for total redirected stat.
        static let redirectedLabel = "Redirected"

        /// Label for active members stat.
        static let activeLabel = "Returning Daily"

        /// Label for live members stat.
        static let liveLabel = "Members Active"

        /// Subtitle shown below "The Collective" header.
        static let statsSubtitle = "Community Focus Activity"

        // Error + retry — surfaced via CommunityView toast
        // approved

        /// Error message when community data fails to load.
        static let loadErrorMessage = "Could not load community data."

        /// Retry button label.
        static let retryLabel = "Try again"
    }

    // ============================================================
    // MARK: 8. Algorithm Audit
    // ============================================================
    // Inventory: section 8. All audit copy lives here EXCEPT the
    // per-platform question content, which lives in AuditQuestionBank.swift
    // (an editorial-heavy surface deferred to its own dedicated CMO pass
    // per the round 4 wrap-up).

    /// All Algorithm Audit copy. Voice: observational, factual. The audit
    /// surfaces mechanisms, it does not judge usage.
    enum AlgorithmAudit {

        // Onboarding entry + platform selection
        // approved

        /// Section title used in Settings and notification content.
        static let sectionTitle = "Algorithm Audit"

        /// Onboarding intro headline.
        static let onboardingIntro = "The platforms you use are designed to keep you scrolling. This is how."

        // Audit intro screen — DRAFT, pending tithe-cmo review (warm register).
        /// Intro screen title.
        static let introTitle = "A clear look at your feeds."
        /// Intro screen body (observational, non-judgmental). Reuses onboardingIntro framing.
        static let introBody = onboardingIntro
        /// Intro screen subtext.
        static let introSubtext = "A few minutes, one platform at a time."
        /// Intro screen primary CTA.
        static let beginLabel = "Begin"

        /// Skip button label shown on all audit sub-steps during onboarding.
        static let onboardingSkip = "Skip for now"

        /// Platform selection headline.
        static let selectPlatformsTitle = "Which platforms compete for your attention?"

        /// Platform selection subtitle.
        static let selectPlatformsSubtitle = "Select the ones you use most."

        // Question flow
        // approved

        /// Prefix shown before each question's context explanation.
        static let questionContextPrefix = "How it works: "

        // Commitment review + completion
        // approved

        /// Commitment review headline.
        static let commitmentTitle = "Your commitments"

        /// Commitment review subtitle.
        static let commitmentSubtitle = "Concrete changes you can make. Select the ones that fit."

        /// Interstitial shown after audit completion.
        static let auditComplete = "Noted."

        // History + retake
        // approved

        /// Audit history screen title.
        static let historyTitle = "Audit History"

        /// Retake action label in Settings and check-in view.
        static let retakeAction = "Take the audit again"

        /// Empty state for audit history.
        static let noAuditsYet = "No audits yet."

        // Response options
        // approved

        /// Response option: never.
        static let responseNever = "Never"

        /// Response option: rarely.
        static let responseRarely = "Rarely"

        /// Response option: sometimes.
        static let responseSometimes = "Sometimes"

        /// Response option: often.
        static let responseOften = "Often"

        // Check-in triggers (modal copy)
        // approved

        /// 30-day check-in notification body.
        static let checkInPrompt = "It has been 30 days. Worth checking in."

        /// Check-in header for redirect rate increase.
        static let checkInRedirectHeader = "Your redirect rate is up."

        /// Check-in subtitle for redirect rate increase.
        static let checkInRedirectSubtitle = "You have been breaking focus more often this week. Something may have shifted."

        /// Check-in header for new platform added.
        static let checkInNewPlatformHeader = "New platform on the list."

        /// Check-in subtitle for new platform added.
        static let checkInNewPlatformSubtitle = "You added a new app to your block list. Worth understanding how it works."

        /// Check-in subtitle for 30-day periodic.
        static let checkInPeriodicSubtitle = "Your last audit was a while ago. Platforms change. Your awareness should keep pace."
    }

    // ============================================================
    // MARK: 9. Notifications (subscription category only)
    // ============================================================
    // Inventory: section 9.5 + 9.6. Focus reminders, session summaries,
    // redirect encouragement, and re-engagement live in
    // NotificationService.Copy — they are functionally adjacent to the
    // notification dispatch code and stay there. Only the subscription
    // upsell / post-trial cadence sits here, since those are calendar-
    // scheduled and gated on subscription state (not notification state).

    // MARK: - Starting Schedule
    //
    // Reveal copy is LOCKED (CMO-authored — spec: .planning/features/
    // starting-schedule.md). Intake question/option wording + the Settings entry
    // label are PLACEHOLDERS pending CMO finalization (a CMO involvement point).
    // Naming constraint: never "propose / recommend / suggest" — the app hands the
    // user a draft built from their own answers; it does not advise.
    enum StartingSchedule {
        // Intake — PLACEHOLDER copy (CMO owns final wording)
        static let intakeTitle = "A few questions."
        static let intakeSubtitle = "Your answers become a starting schedule you can change."
        static let intakeContinue = "Build it"
        static let notNow = "Not now"

        static let timingQuestion = "When does your attention slip most?"
        static let amountQuestion = "How much focused time feels right to start?"
        static let daysQuestion = "Which days?"

        static func timingLabel(_ timing: AttentionTiming) -> String {
            switch timing {
            case .morning:   return "Mornings"
            case .workday:   return "During the workday"
            case .evening:   return "Evenings"
            case .lateNight: return "Late at night"
            }
        }

        static func amountLabel(_ amount: FocusAmount) -> String {
            switch amount {
            case .oneShortBlock: return "One short block"
            case .coupleBlocks:  return "A couple of blocks"
            case .structuredDay: return "A more structured day"
            }
        }

        static func daysLabel(_ days: DayChoice) -> String {
            switch days {
            case .everyDay: return "Every day"
            case .weekdays: return "Weekdays"
            case .weekends: return "Weekends"
            }
        }

        // Reveal — LOCKED copy (do not change without CMO)
        static let revealHeadline = "a place to start."
        static let revealSupporting = "this schedule is built from what you told us. it's not a goal. adjust it until it's yours."
        static let revealAccept = "Make it mine"
        static let revealEmpty = "Pick at least one day to build a schedule."

        // Settings entry — PLACEHOLDER label (CMO)
        static let settingsEntry = "Build a starting schedule"
    }

    /// Subscription notification copy. Voice: observational, factual.
    /// Identity-framed, never price-based.
    enum SubscriptionCopy {

        // Day 11–14 trial upsell — identity-framed, never motivational
        // approved

        /// Day 11 of the trial.
        static let upsellDay11 = "Eleven days. The pattern is on the record."

        /// Day 12 of the trial.
        static let upsellDay12 = "Twelve days. This is no longer a trial."

        /// Day 13 of the trial.
        static let upsellDay13 = "Three days left. Your data is here when you decide."

        /// Day 14 of the trial — last day.
        static let upsellDay14 = "Last day. You already know."

        // Post-trial — factual, 1 per week for 30 days
        // approved

        /// Week 1 after trial ends.
        static let postTrialWeek1 = "Your sessions are still on record."

        /// Week 2 after trial ends.
        static let postTrialWeek2 = "The hours you directed are still logged."

        /// Week 3 after trial ends.
        static let postTrialWeek3 = "Your history is here."

        /// Week 4 / 30-day final message.
        static let postTrialFinal = "Your data is still here."
    }

    // ============================================================
    // MARK: Helpers — random selection
    // ============================================================
    // Preserved accessor APIs for rotating pools that are still in use.
    // Note: `randomRedirectPrompt()`, `randomRedirectConfirmation()`, and
    // `randomCharityRedirectPrompt()` were removed in the same commit
    // that restructured this file — their underlying pools had zero
    // callers anywhere in the codebase and used "consecutive days" /
    // pass-fail framing the CMO retracted from the strategy.

    /// Returns a random block-screen greeting. Used by ActiveSessionView
    /// quote rotation and DashboardView quote card.
    static func randomGreeting() -> String {
        blockScreenGreetings.randomElement() ?? blockScreenGreetings[0]
    }

    /// Returns a random session-complete script line. Used by
    /// SessionCompleteView's .completed phase (natural completion only).
    static func randomComplete() -> String {
        sessionComplete.randomElement() ?? sessionComplete[0]
    }

    /// Returns a random dashboard greeting. Reserved for surfaces that
    /// choose to consume the dashboard greeting pool (DashboardView
    /// currently selects via its own logic; this accessor is preserved
    /// for parity with the other random pools).
    static func randomDashboard() -> String {
        dashboardGreetings.randomElement() ?? dashboardGreetings[0]
    }
}
