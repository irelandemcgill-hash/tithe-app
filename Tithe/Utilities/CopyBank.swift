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
//   - `// deferred` — locked design but not yet shipped
//
// Test for every string: "Would a considered person find this patronizing?"

enum CopyBank {

    // ============================================================
    // MARK: 0. Manifesto (first-run five-beat sequence)
    // ============================================================
    // Founder-authored, transcribed EXACTLY from the flow board comp
    // ("Tithe Manifesto.dc.html", 2026-08-12 intake) — the beat copy is not
    // editable prose, it is the manifesto. The closer is the D3 founder
    // ruling (2026-08-12), which supersedes the comp's typo'd fallback
    // ("You already know what its worth, now reclaim it."). "Set the terms"
    // is allowed here per D5 — R5 ("Take Your Tithe") is scoped to the
    // idle-Home action only.
    // pending review

    enum Manifesto {
        /// Beat 1 — one sentence, medium.
        static let beat1Line1 = "For those who know what their attention is worth."

        /// Beat 2 — indictment, medium then roman.
        static let beat2Line1 = "The apps on your phone were not built for you."
        static let beat2Line2 = "They were built on you."

        /// Beat 3 — the value claim.
        static let beat3Line1 = "Your attention was never free."
        static let beat3Line2 = "It has always created value."
        static let beat3Line3 = "Just rarely for you."

        /// Beat 4 — the turn.
        static let beat4Line1 = "Tithe changes that."
        static let beat4Line2 = "You name the price."
        static let beat4Line3 = "You decide where the value goes."

        /// Beat 5 — the three paths, in the R3 method order (Future →
        /// Fitness → Philanthropy): these three lines ARE that order on this
        /// surface, so reordering them is a rulings violation, not a style
        /// choice. Pinned by ManifestoTests.
        static let beat5Line1 = "Your future."
        static let beat5Line2 = "Your fitness."
        static let beat5Line3 = "A cause you believe in."

        /// Beat 5's sentence-case closer — the D3 RULED text, exactly.
        static let closer = "You already know what it's worth. Now reclaim it."

        /// Chrome.
        static let skip = "Skip"
        static let ctaContinue = "Continue"
        /// Final beat's filled CTA (D5 clears this wording for this surface).
        static let ctaFinal = "Continue"   // R-V2-1 (v2 prototype, founder 2026-08-30); supersedes D15's "Begin"
    }

    // ============================================================
    // MARK: 1. Sign In
    // ============================================================
    // Members never see raw error plumbing. Register: states the
    // condition and the path back; never apologizes, never alarms.
    // pending review

    enum SignIn {
        /// ASAuthorizationError.unknown — the device has no Apple Account.
        static let errorNoAppleAccount = "Signing in needs an Apple Account on this device. Add one in Settings, then try again."

        /// Any other non-cancel sign-in failure.
        static let errorGeneric = "Sign in did not complete. Try again."

        /// Apple's authorization succeeded but the credential Tithe received
        /// back was incomplete (found on-device: the guard at AuthService's
        /// success delegate can fail even when Apple reports success). States
        /// the condition and the path back — no plumbing, no alarm. // pending review
        static let errorInvalidCredential = "Apple didn't send back what sign-in needs. Try again."

        // ── Threshold (comp `Tithe Sign In.dc.html`, flow board 02·Threshold) ──
        // The two routes onto the panel, the panel's Apple labels, and the
        // about panel the info dot opens. Email/password copy is deliberately
        // ABSENT: ruling A8 holds that path as proposed, not shipped (see
        // `SignInThreshold.shippedAuthRoutes`).

        /// Threshold outline pill; doubles as the create-panel kicker. // pending review
        static let createAccount = "Create an account"

        /// Threshold text action; doubles as the sign-in-panel kicker. // pending review
        static let signInAction = "Sign in"

        /// Apple button label when the panel was opened to create. // pending review
        static let createWithApple = "Create with Apple"

        /// Apple button label when the panel was opened to sign in.
        /// Carried over from the previous surface — Apple-approved wording,
        /// founder ruling F5. // approved
        static let continueWithApple = "Continue with Apple"

        /// Apple button label for a member who is already signed in — the
        /// pre-restyle Continue path, preserved. // approved (pre-existing)
        static let continueSignedIn = "Continue"

        /// Returns a panel to the threshold. // pending review
        static let back = "Back"

        /// About panel headline (comp default, founder-authored). // pending review
        static let aboutHeadline = "The world profits from your attention. It is time you did too."

        /// About panel body — the trial terms. Ruling D10 RULED: pricing
        /// CONFIRMED as written; must match the live StoreKit config before
        /// shipping. Pinned verbatim in SignInThresholdTests. // pending review
        static let aboutBody = "Fourteen days, then $9.99 a month or $79.99 a year. All are invited. Not all will stay."

        /// VoiceOver label for the threshold's info dot (the flow board:
        /// "The info dot carries the trial terms."). // pending review
        static let aboutAccessibilityLabel = "About Tithe"
    }

    /// The blocking re-authorization gate (ReAuthorizationModalView) and the
    /// session-setup permission alert. Member-facing name for the permission is
    /// "Screen Time" — never "Family Controls" (Apple's internal framework name).
    enum ScreenTimeGate {
        static let headline = "Focus requires Screen Time access."
        static let body = "Tithe needs Screen Time permission to block apps during your focus sessions."
        static let revokedNotice = "Your membership was suspended. Re-enable access and complete your tithe to continue."
        static let enableCTA = "Enable Access"

        /// Shown when the system request fails or the member declines Apple's sheet.
        /// Retained as the `.cancelled` short line (see `ScreenTimeFailure.line`),
        /// which is the case it was written for.
        static let errorLine = "Access did not complete. You can also turn it on in Settings."
        static let openSettingsCTA = "Open Settings"
    }

    /// Family Controls authorization FAILURES, bucketed by what the member can do
    /// next (`FocusAuthorizationFailure`). One mapping lives in the service; these
    /// are the words each bucket wears on all three surfaces that request access:
    /// the priming recovery screen (07b), the blocking re-authorization gate, and
    /// the session-setup alert.
    ///
    /// Register follows `SignIn` above: members never see raw error plumbing, the
    /// string states the condition and the path back, and it never assigns fault.
    /// "Screen Time declined the request", never "you denied access" — SPEC §4.6.
    ///
    /// `.cancelled` carries 07b's face. Its body is three fragments because 07b
    /// renders the middle one in oxblood; `body(for:)` joins them, and a test pins
    /// the join so the two forms cannot drift apart.
    ///
    /// The shipped copy — headline "Without access, there's nothing to hold.",
    /// lead "Tithe needs Screen Time permission to run. Without it, the app can't
    /// do what you came here for." — was preserved byte-identical under a
    /// compliance flag. UI spec §6 (2026-08-11) SUPERSEDES that preservation:
    /// "hold" is retired product language, and the spec names the replacement
    /// direction outright. The lead moved with the headline because the headline
    /// now states the need; a lead that restated it was the duplicated meaning
    /// §12 warns about, one screen over. The oxblood accent and its tail survive
    /// unchanged — they are the honest-terms half of the screen, not the "hold"
    /// half.
    // pending review
    enum ScreenTimeFailure {

        // .cancelled — 07b, realigned to UI spec §6 (2026-08-11).
        //
        // REALIGNED AGAIN 2026-08-29 (core-loop rebuild Task 11, spec §5
        // vocabulary completion): "window" was one of the last two
        // member-facing uses of the retired word in the app. ¹Controller
        // draft; founder may reword at the pre-merge gate — pin updated then.
        static let cancelledHeadline = "Tithe needs Screen Time access to protect your time." // pending review¹
        static let cancelledBodyLead = "Screen Time permission is what lets Tithe shield the apps you choose while a session runs. "
        static let cancelledBodyAccent = "No access, no commitment"
        static let cancelledBodyTail = ", and nothing charged."

        static func headline(for failure: FocusAuthorizationFailure) -> String {
            switch failure {
            case .cancelled:
                return cancelledHeadline
            case .restricted:
                return "Screen Time access is restricted on this device."
            case .accountOrNetwork:
                return "Screen Time couldn't complete the request."
            case .generic:
                return "Screen Time couldn't grant access."
            }
        }

        static func body(for failure: FocusAuthorizationFailure) -> String {
            switch failure {
            case .cancelled:
                return cancelledBodyLead + cancelledBodyAccent + cancelledBodyTail
            case .restricted:
                return "A restriction on this device is blocking Screen Time access. If you manage this device, it can be lifted in Content & Privacy Restrictions."
            case .accountOrNetwork:
                return "Screen Time needs an Apple Account and a connection to grant access. Sign in to your Apple Account in Settings, check your connection, then try again."
            case .generic:
                return "The request didn't complete. You can try again, or turn access on in Settings."
            }
        }

        /// The Settings path that actually addresses this bucket. Pointing every
        /// failure at Screen Time was the defect: it is the wrong instruction for
        /// a member who is simply not signed in.
        static func settingsHint(for failure: FocusAuthorizationFailure) -> String {
            switch failure {
            case .cancelled, .generic:
                return "Settings → Screen Time → Tithe → Allow"
            case .restricted:
                return "Settings → Screen Time → Content & Privacy Restrictions"
            case .accountOrNetwork:
                return "Settings → Apple Account"
            }
        }

        /// One-line form, for surfaces with no room for a headline and body:
        /// the re-authorization gate and the session-setup alert.
        static func line(for failure: FocusAuthorizationFailure) -> String {
            switch failure {
            case .cancelled:
                return ScreenTimeGate.errorLine
            case .restricted:
                return "A restriction on this device is blocking Screen Time access. If you manage this device, it can be lifted in Content & Privacy Restrictions."
            case .accountOrNetwork:
                return "Screen Time needs an Apple Account and a connection. Sign in, check your connection, then try again."
            case .generic:
                return "Screen Time couldn't grant access. You can try again, or turn it on in Settings."
            }
        }

        /// Session-setup alert message. Before any attempt has failed there is
        /// nothing to report, so it states why the permission is needed;
        /// afterwards it states what happened and what to do about it.
        static func alertMessage(for prompt: FocusAuthorizationPrompt) -> String {
            switch prompt {
            case .explain:
                return ScreenTimeGate.body
            case .failed(let failure):
                return line(for: failure)
            }
        }
    }


    // ============================================================
    // MARK: 2. Dashboard
    // ============================================================
    // Inventory: section 2 (DashboardView.swift)

    /// Dashboard reclaimed hero — the §4.5 unified reclaimed surface.
    ///
    /// Rebuilt 2026-08-09 (founder ruling R4). The card's own figures now come
    /// from `LedgerNarrative`, and its produced sentences live in
    /// `LedgerNarrative.Copy` beside the rest of the narrative layer; what lives
    /// here is the card's CHROME — the labels that frame those figures.
    ///
    /// What this card used to say, and no longer does: a LIFETIME focus total
    /// printed under the label "this month"; that same lifetime total claimed a
    /// second time as "+N vs last month"; and a progress bar toward a "60-hour
    /// standard" that no setting, no onboarding step, and no member ever chose.
    // pending review
    enum Reclaimed {
        /// Frames the anchor figure. Placeholder: the narrative's own period
        /// word, lowercased ("this month"), so the label cannot drift from the
        /// window the figure was actually computed over.
        static let anchorLabel = "Focused %@"

        /// Kicker over the lifetime line. Rendered uppercase via `textCase`, not
        /// `.uppercased()`, so VoiceOver reads the words rather than the letters.
        static let allTimeKicker = "Reclaimed, all time"

        /// Shown before there is any history at all — no sessions, no redirects.
        /// The card states the condition and stops; it does not render a row of
        /// zeros dressed as an accounting.
        static let emptyLine = "Your first session starts the count."

        /// Legacy caption from the original designer board. No consumer since
        /// the R4 rebuild; retained per the bank's do-not-delete convention.
        static let caption = "hours reclaimed"
    }

    /// The member's monthly reclaimed-hours standard — Settings chrome only
    /// (Tithe Configuration row + its editor sheet). Founder ruling R7,
    /// 2026-08-12.
    ///
    /// The COMPUTED lines — "42 / 60 hours", "18h remaining", the met and over
    /// forms — live in `LedgerNarrative.Copy` beside the rest of the narrative
    /// layer, the same split the R4 hero rebuild established: figures produced
    /// from a member's data live with the computation, chrome that frames them
    /// lives here.
    ///
    /// Register (§2.2 / §3): a standard is the member's own bar and the app has
    /// no standing to have a view about it. Nothing here recommends a number,
    /// characterises a number as ambitious or modest, or implies the member
    /// ought to have one. §3's avoid-list rules out the whole goal-app
    /// vocabulary — streaks, discipline, failure, winning, guilt — so the copy
    /// states what the setting is, whose it is, and how to remove it.
    // pending review
    enum MonthlyStandard {
        /// Settings row label, Tithe Configuration section (spec §16).
        static let rowLabel = "Monthly standard"

        /// Row value when the member has never set one. The same words the
        /// Method row uses for its unset state, so the section reads
        /// consistently. Not "None" and not "0 hours": a zero would be a
        /// standard, and the member does not have one.
        static let rowValueUnset = "Not set"

        /// Row value when set. Placeholders: whole hours, the hour noun.
        static let rowValueFormat = "%@ %@"

        /// Editor headline. Matches `FitnessGoalEditorSheet`'s
        /// "Your fitness goal." — same surface, same shape.
        static let editorTitle = "Your monthly standard."

        /// Editor lead. States what the number measures and whose it is.
        /// "Yours to set" is the fitness editor's own closing clause, kept for
        /// register consistency and because it is the load-bearing fact: the
        /// app did not pick this and will not.
        static let editorBody = "Hours you mean to reclaim in a month. Yours to set."

        /// Under the dial. Placeholders: the hour noun, floor, cap. Renders
        /// "hours per month, 1 to 300".
        static let editorRangeFormat = "%@ per month, %@ to %@"

        /// Shown in place of the figure before the member has touched the dial
        /// on a first visit, so an untouched editor never displays a number
        /// that looks like a standing recommendation.
        static let editorUnsetValue = "Not set"

        static let editorSave = "Save"

        /// Removal returns the member to unset, and the Home module to absent.
        /// Named for what it does to the standard, not to the member.
        static let editorRemove = "Remove standard"

        static let removeConfirmTitle = "Remove your monthly standard?"
        static let removeConfirmBody = "Your reclaimed hours keep counting. There will just be no bar beside them."
        static let removeConfirmAction = "Remove"
        static let removeConfirmCancel = "Cancel"
    }

    /// Tithe History (LedgerView) and the dashboard's unsettled standing line.
    ///
    /// `empty` and `unreadable` are two DIFFERENT facts and must never be
    /// collapsed: a corrupt store decodes to zero records, so a screen that only
    /// knows "empty" tells a member they have no obligations while real ones sit
    /// on disk. Both surfaces read these constants so they cannot drift apart.
    // approved
    enum Ledger {
        /// No tithes yet — the true first-run state.
        static let empty = "Your tithes will appear here."

        /// The persisted ledger exists but will not decode. States the condition
        /// and stops; no apology, no alarm, no invented balance.
        ///
        /// CORRECTED 2026-09-02 (Tabs & Surfaces Task 11, S-tier homeUnreadable
        /// parity check): was "tithe" (lowercase) — the OLD prototype authority
        /// for this exact sentence (`Tithe Tabs.dc.html` isHome `hsUnreadable`,
        /// dc-tpl 216) capitalizes it as the brand name, "Tithe history", and
        /// `CommunityFeedView.swift`'s own comments already cite this string
        /// capitalized as the grammar to match. One-character fix, byte-verbatim
        /// now.
        static let unreadable = "We can't read your Tithe history right now."
    }

    /// Clarity tab home (Task 13, K.1 v1 analytics foundation). The old
    /// prototype authority's `clarNormal`/`clarEmpty`/`clarUnread` nodes
    /// (`Tithe Tabs.dc.html`, `isClarity` branch) — verbatim except where
    /// noted.
    // approved
    enum Clarity {
        /// `clarEmpty` headline. Verbatim node text.
        static let emptyHeadline = "Your first session starts the record."
        /// `clarEmpty` body. Verbatim node text.
        static let emptyBody = "What you reclaim, and where it goes, will show here."

        /// `clarUnread` headline. Byte-identical to `Ledger.unreadable` — same
        /// sentence, same underlying fact (a corrupt store), one copy source.
        static let unreadable = Ledger.unreadable
        /// `clarUnread` body. Verbatim node text.
        static let unreadableBody = "Nothing is lost. It just can't be shown yet."

        static let scopeMonth = "This month"
        static let scopeAllTime = "All time"
        static let viewRecord = "The record"
        static let viewDays = "Days"

        static let whereItWentHeading = "Where it went"
        static let historyHeading = "History"
        static let viewAllHistory = "View all"
        static let auditCardTitle = "The Audit"
        static let auditRetakeCTA = "Retake"
        static let auditTakenPrefix = "Taken "
        static let auditMostVulnerableLabel = "Most vulnerable"
        static let auditWhereItGoesLabel = "Where it goes"
        static let auditWhatMattersLabel = "What matters"
        /// Shown in the Audit card when no audit has been saved yet — states
        /// the condition, offers the one true next step (§2.3: absence over
        /// false completeness).
        static let auditNotYetTaken = "Not taken yet."

        static let daysCaption = "days with time reclaimed"
    }

    /// Home tab (Slice B) — the §8.22 component set, extracted from the
    /// founder's comp ("Tithe Tabs.dc.html", `homeState` branches). Every
    /// string below is the comp's verbatim unless a ruling supersedes it:
    ///
    ///   • `primaryCTA` is founder ruling R5 ("Take Your Tithe" supersedes
    ///     UI spec §8.3's "Set the terms"); the comp already carries it.
    ///   • the pending note was the comp's "We'll mark this settled once it's
    ///     verified." — the comp supersedes UI spec §8.9's "We'll update this
    ///     once it's verified." (extraction procedure: the comp is the design
    ///     source of record).
    ///   • The shield-failure (Repair) headline/body are NOT here — the plan
    ///     reuses `CopyBank.ScreenTimeFailure`'s buckets for those; only the
    ///     Home hero's CTA ("Restore access") is new.
    ///   • The unreadable headline reuses `Ledger.unreadable`; the empty count
    ///     line reuses `Reclaimed.emptyLine`; the standard module's label
    ///     reuses `MonthlyStandard.rowLabel` — one copy source per sentence.
    ///
    /// Eyebrow-tier strings (`pendingEyebrow`, `redirectsHeading`,
    /// `carriedLabel`, `settledLabel`) are stored sentence-case and rendered
    /// uppercase via `textCase`, the bank's convention, so VoiceOver reads
    /// words rather than letters. No middle dots (§8.2; `MiddleDotBanTests`
    /// sweeps).
    // pending review
    enum Home {
        // Idle (comp `hsIdle`, spec §8.3) — the default session entry.
        static let idleHeadline = "Your time is still yours."
        /// R5. The idle AND empty heroes' primary action; opens Session Setup.
        static let primaryCTA = "Take Your Tithe"

        // Empty (comp `hsEmpty`, spec §8.18).
        static let emptyHeadline = "Start with what your attention is worth."

        // Active session (comp `hsActive`, spec §8.5).
        static let remainingCaption = "remaining"
        static let viewTermsCTA = "View terms"
        static let endEarlyCTA = "End early"

        // Starting soon (comp `hsSoon`).
        static let untilBeginsCaption = "until it begins"
        static let startNowCTA = "Start now"

        // Just reclaimed (comp `hsReclaimed`, spec §8.11 vocabulary).
        static let reclaimedCaption = "reclaimed"
        static let doneCTA = "Done"
        static let protectMoreCTA = "Protect more time"

        // Transfer pending (comp `hsPending`, spec §8.9 — the one eyebrow
        // that earns its space).
        static let pendingEyebrow = "Transfer pending"
        static let viewDetailsCTA = "View details"

        /// hsPending's own sub-line, verbatim (`Tithe Tabs.dc.html` isHome
        /// dc-tpl 176: "We'll mark this settled once it's verified."). ADDED
        /// 2026-09-02 (Task 11 Step 1): the live wiring's good-path note had
        /// been reading `Obligation.watchingLine` ("Tithe is watching for
        /// it.") instead — that string is `ConseqConfirm`'s own node text
        /// (Task 7's doc comment on that reuse: "both already match the
        /// conseqConfirm node's eyebrow/sub verbatim" — a true claim about
        /// THAT screen, never a claim about hsPending's). Home's authority
        /// for this state is unchanged by the corrections drop (the OLD
        /// prototype), so this restores its own line; `watchingLine` and
        /// `ConseqConfirm` are untouched — still correct for their own
        /// screen.
        static let pendingWatchingLine = "We\u{2019}ll mark this settled once it\u{2019}s verified."

        // Transfer settled (comp `hsSettled`, spec §8.10 — recedes, no
        // celebration).
        static let settledLabel = "Settled"

        // Shield failure (comp `hsFailure`, §8.22 Repair). CORRECTED
        // 2026-09-02 (Task 11 Step 3): Task B3 originally wired this hero's
        // eyebrow/headline/body through `ScreenTimeFailure`'s four
        // per-failure-type buckets — checked against the comp, not assumed:
        // none of the four match `hsFailure`'s literal pair (closest,
        // `.generic`, reads "Screen Time couldn't grant access." / "The
        // request didn't complete..."). The comp's `hsFailure` block carries
        // NO template variable for eyebrow/headline/body — one fixed
        // sentence regardless of failure type — so this adopts it verbatim
        // for Home's ambient signal. `ScreenTimeFailure`'s bucket detail
        // stays exactly right for Screen7's priming flow (untouched, still
        // the only other caller) and is not deleted here.
        static let failureEyebrow = "Nothing is shielded"
        static let failureHeadline = "Screen Time access is off."
        static let failureBody = "Tithe can\u{2019}t shield anything without it."
        static let repairCTA = "Restore access"

        // Unreadable record (comp `hsUnreadable`, spec §8.19). Headline is
        // `Ledger.unreadable`, unchanged.
        static let tryAgainCTA = "Try again"

        // Terms component (spec §8.22 Terms / §8.4–8.5). Placeholder: the
        // session's shielded-app count ("14").
        static let termsAppsFormat = "%@ apps"
        static let shieldedCaption = "shielded"
        static let stakeCaption = "Future if ended early"

        // Metric component (spec §8.11). Placeholder: the narrative's own
        // period word, lowercased ("this month") — same construction as
        // `Reclaimed.anchorLabel`, so the label cannot drift from the window
        // the figure was computed over.
        static let metricCaptionFormat = "reclaimed %@"

        // Standing component (spec §8.7, ruling R2 — "Carried", never a red
        // "Owed"; a state, not a judgment).
        static let deliveredCaption = "delivered"
        static let carriedLabel = "Carried"

        // Destinations (spec §8.14–8.15).
        static let redirectsHeading = "Where it redirects"

        // Contextual upcoming session (comp Act III, spec §8.4).
        static let upcomingStakeCaption = "Future"
        static let viewScheduleCTA = "View schedule"

        // ── Task B3 wiring strings (2026-08-12) ─────────────────────────────
        // The comp's per-state heroes carry member-state sentences its template
        // fills by hand ({{ activeHeadline }}, {{ recLine }}); no generator for
        // those sentences exists in code, so the wiring renders only what it
        // can compute. Everything below is a frame around a computed figure.

        /// Active hero headline (spec §8.5). The comp's example is "Your
        /// morning is protected until 11." — a generated witness sentence no
        /// code can produce yet. This states the same fact from the session's
        /// own clock. Placeholder: the scheduled end, short time style.
        // pending review
        static let activeHeadlineFormat = "Protected until %@."

        /// Carried standing figures (spec §8.7). Placeholders: today's
        /// delivered count, then the daily obligation WITH its unit — the
        /// unit comes through `LedgerNarrative.movementPhrase`, the one unit
        /// source, so "1,100 of 1,500 steps".
        // pending review
        static let carriedProgressFormat = "%@ of %@"

        /// "2 days remaining" / "1 day remaining". Placeholders: count, noun.
        // pending review
        static let carriedWindowFormat = "%@ %@ remaining"
        // pending review
        static let windowDayNoun = "day"
        // pending review
        static let windowDaysNoun = "days"

        // ── Task 1 wiring strings (2026-08-31, spec §3 L-tier obDayTen) ─────
        // The Day-10 escalation card (`HomeStanding.alert`). Comp's literal
        // example is "carried 10 days" — the preview's default state, not a
        // ceiling. A debt is no longer deleted at day 2 (Task 1 supersedes
        // the build-24/audit-P1 auto-delete), so it can be carried well past
        // 10 days before settlement; this generalizes the comp's grammar to
        // any N rather than hardcoding "10".

        /// "carried {{ N }} days" / "carried {{ N }} day" (comp verbatim
        /// grammar, generalized past the comp's literal "10").
        static func carriedDaysLabel(_ days: Int) -> String {
            "carried \(days) \(days == 1 ? windowDayNoun : windowDaysNoun)"
        }

        /// The alert card's chevron row (comp verbatim). K.12 keeps "Lapsed"
        /// and the compound technical term "debt-settle" (the `obDebtSettle`
        /// node name) internal only — it does not ban the plain verb
        /// "settle", which the comp's own member-facing copy uses here.
        static let alertSettleCaption = "Keep it open, or settle it another way"

        /// Destination cards' timeframe line (spec §8.14 allows "all time /
        /// this month" — the label must match the window, and the figures are
        /// the LIFETIME per-currency totals from `LedgerNarrative.reclaimed`).
        // pending review
        static let destinationTimeframe = "all time"

        /// Unsettled standing line — locked CMO copy, moved VERBATIM from
        /// DashboardView's inline construction at retirement (Task B3; Ruling
        /// A: not a badge, not a banner, not red — the standing visibility IS
        /// the accountability). Placeholders: formatted amount; amount+count.
        // approved (locked CMO copy, relocated unchanged)
        static let unsettledFormat = "%@ unsettled"
        // approved (locked CMO copy, relocated unchanged)
        static let unsettledAcrossFormat = "%@ unsettled across %@ sessions"

        /// Contextual upcoming session's relative-day words (spec §8.4).
        /// Days beyond tomorrow render the weekday name from the calendar
        /// (data, not copy).
        // pending review
        static let upcomingToday = "Today"
        // pending review
        static let upcomingTomorrow = "Tomorrow"

        // ── Task B4 insight strings (2026-08-13, spec §8.16) ────────────────
        // The ONE Home insight. The comp's `insight`/`insightSub` defaults,
        // verbatim (the comp supersedes §8.16's own example headline "Your
        // strongest hours are before noon." — extraction procedure: the comp
        // is the design source of record). The headline is a fact about the
        // member's pattern, never a judgment (§2.2); the sub-line's figure is
        // COMPUTED by `LedgerNarrative` — these strings render at all only
        // when the §8.16 honesty bars are met, and the module is otherwise
        // absent (no placeholder).

        /// The before-noon insight headline.
        // pending review
        static let insightBeforeNoonHeadline = "Your attention is clearest before noon."

        /// The insight sub-line. Placeholder: the computed before-noon
        /// duration ("18h 34m") via `LedgerNarrative.formatDuration`. The
        /// sentence hardcodes "this month" because the computation is
        /// month-window-only (the §8.13 module's own period gate).
        // pending review
        static let insightBeforeNoonDetailFormat = "%@ reclaimed before noon this month."

        /// The insight's quiet route into Clarity (§8.16: "Tap routes to
        /// Clarity"). Comp: a text button with a trailing arrow.
        // pending review
        static let insightSeePatternsCTA = "See patterns"
    }

    // `dashboardGreetings` + `randomDashboard()` deleted 2026-08-13 (home
    // rebuild closeout): their one consumer was DashboardView's quote card,
    // and B3 retired the dashboard. The pool lives in git history if a Home
    // surface ever wants a greeting again.

    // ============================================================
    // MARK: 3. Active Session (block screen)
    // ============================================================
    // CORRECTED 2026-08-02 (audit, Area 4): the previous comment claimed a
    // 45s Combine rotation in ActiveSessionView and consumption by the
    // DashboardView quote card. NEITHER is true in current code —
    // ActiveSessionView has no timer/rotation, and the Dashboard quote card
    // read `dashboardGreetings` (since deleted with the dashboard — see the
    // note above), not this pool. CORRECTED 2026-08-30: the shield no longer
    // reads any quote pool either — Task 12 of the core-loop rebuild (spec §4.9)
    // moved it to fixed copy in ShieldCopy.swift, and the SessionService write
    // of Redesign.Shield.quotePool was removed. `blockScreenGreetings` currently has ZERO
    // live consumers — retained per the bank's do-not-delete convention.
    // (.planning/copy/inventory.md §3.2/§298 repeats the stale claims; the
    // code, and this note, are the record.)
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
    //
    // RETIRED from `.completed`'s own rendering (2026-08-29, core-loop
    // rebuild Task 11, spec §4.8): the natural-completion screen's sub line
    // is now the spec-locked verbatim "Finished on its own. Nothing is due."
    // (`CopyBank.SessionComplete.sub`, near `ExitConfirm` below), not a
    // random pick from this pool. `randomComplete()` has ZERO callers as of
    // this task — retained anyway per the bank's do-not-delete convention
    // (see `blockScreenGreetings`'s note above for the same posture on a
    // zero-consumer pool). Fitness terminal states still do not use this
    // pool; their detail lines live inline.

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

    /// Pre-session framing from the on-device intelligence layer. Voice:
    /// observational, event-attributed, zero advice — "the app notices;
    /// it does not advise."
    enum PredictiveFriction {
        /// Shown on the begin-focus card only at the .elevated risk band
        /// (PatternsEngine stays silent below 10 total / 3 in-context
        /// sessions; the surface stays silent below .elevated). New copy
        /// for this surface — pending CMO.
        static let elevatedRiskLine = "This hour has been hard to hold."
    }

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

        /// Label for active members stat. RETIRED by Decision #18
        /// (practicingLabel replaced it); kept per the bank's do-not-delete
        /// convention. No live references.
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

        // Community light V1 feed (Decision #17) + aggregate reposition
        // (Decision #18). Piece titles/bodies are NOT here — they are locked
        // CMO content, shipped in Firestore `communityPosts` + the bundled
        // community-seed.json, byte-identical to
        // .planning/COMMUNITY-V1-CONTENT-DRAFT.md.
        // pending review

        /// Aggregate-presence label per Decision #18 (drop streak/return
        /// framing for presence/practice framing). Reads the server's
        /// practicingThisWeek field (Decision #28 rollup — the window IS a
        /// trailing week, confirming the copy's "week"). Rendered at launch
        /// as the quiet presence line in CommunityFeedView; also the
        /// deferred AggregateStatsView card label for the module's return.
        static let practicingLabel = "Practicing This Week"

        /// VoiceOver label for the aggregate presence line — reads as a
        /// natural sentence ("Forty-two people practicing this week"), never
        /// as a bare figure + label pair. Count is spelled out so VoiceOver
        /// gives it sentence weight, not stat weight; singular takes
        /// "person". Presence is a state, not a metric (spec §2.1).
        /// pending review
        static func practicingAccessibilityLabel(count: Int) -> String {
            let formatter = NumberFormatter()
            formatter.numberStyle = .spellOut
            formatter.locale = Locale(identifier: "en_US")
            let spelled = formatter.string(from: NSNumber(value: count)) ?? "\(count)"
            let capitalized = spelled.prefix(1).uppercased() + spelled.dropFirst()
            let noun = count == 1 ? "person" : "people"
            return "\(capitalized) \(noun) practicing this week"
        }

        /// Quiet inline notice when the remote feed fetch fails and the
        /// bundled pieces are showing instead. Paired with retryLabel —
        /// visible failure, never a dead surface.
        static let feedUnreachableNotice = "The feed could not be reached. These pieces are kept on this device."

        /// Honest empty state: remote returned nothing and no bundled pieces
        /// could be loaded. States a fact, promises nothing.
        static let feedEmptyLine = "Nothing published yet."

        /// VoiceOver label for the share affordance on a feed card.
        static let sharePieceLabel = "Share this piece"

        /// Per-card VoiceOver share label: rotor users hear which piece each
        /// share button belongs to instead of eight identical buttons
        /// (build-16 sweep, copywriter aside).
        static func sharePieceLabel(title: String) -> String {
            "Share \u{201C}\(title)\u{201D}"
        }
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
    // MARK: 8.5 Permissions sequence (flow board "Tithe Permissions")
    // ============================================================
    // The onboarding permissions sequence: Screen Time, then Notifications,
    // then Health (only when the redirect is Fitness), then the connected
    // checklist. Comp: "Tithe Permissions.dc.html" (founder flow board,
    // 2026-08-12 intake). Copy authority, in order of precedence:
    //
    //   1. Founder D-rulings (2026-08-12): D6 fixes the Notifications step to
    //      the comp's PROPS-DEFAULT register (reminders promised; the
    //      STEPS-fallback "no reminders / no streaks" register is dead for
    //      this surface). D8 fixes the Health footnote verbatim and requires
    //      it to stay in sync with the HealthKit read set
    //      (HealthKitService.readTypes: steps, active minutes, calories,
    //      workouts). B2 retires the word "hold" as product language.
    //   2. The comp's props defaults (the founder-facing editor values —
    //      the same authority D6 leaned on).
    //   3. The comp's STEPS fallbacks, only where neither of the above
    //      speaks and the line survives B2 (the Health denied line does;
    //      the Screen Time and Notifications denied lines do not — the
    //      Screen Time one reuses `ScreenTimeFailure.line(for:)`, ONE copy
    //      source with the FC error-surface work, and the Notifications one
    //      is redrafted in the D6 register because the fallback line both
    //      contradicts D6 and says "holds").
    //
    // Voice notes, stated rather than hidden: the D8 footnote carries an em
    // dash by founder ruling (ruling verbatim outranks the house em-dash
    // ban); the Screen Time sub ends without a period (props verbatim);
    // "profile" in the done footnote is the comp's word (the tab is named
    // Settings) — flagged for founder, shipped verbatim.
    //
    // PROMISE-BACKING RECORD (D6's report-don't-ship-aspiration clause).
    // The Notifications sub originally made three promises; verified in code:
    //   1. "remind you when a session is coming up" — BACKED
    //      (NotificationService.scheduleScheduleReminder, wired at
    //      ScheduleService.register). Timing belongs to the session-reminders
    //      lane (D16: 10-minute, both session types) — this copy states no
    //      interval on purpose.
    //   2. "keep you on track" — WAS UNBACKED (no mid-session or on-track
    //      notification exists; the 2026-07 audit removed the nudges
    //      deliberately). D15 RULED (founder, 2026-08-13): the on-track
    //      notification is DROPPED, so the phrase was CUT from the sub —
    //      never shipped as aspiration.
    //   3. "let you know when your time has paid off" — BACKED
    //      (fireSessionComplete on both completion paths).
    // pending review
    enum Permissions {

        /// Top-right skip affordance, steps 2+ only (comp `laterLabel`).
        static let later = "Later"

        enum ScreenTime {
            /// D18: not rendered (founder ruled kickers out, 2026-08-13);
            /// retained as the register record.
            static let kicker = "The one requirement"
            static let headline = "Protect the time you set aside."
            static let sub = "Tithe uses Screen Time access to shield the apps you choose during a session."  // period added: every sibling line on the flow is punctuated; comp's omission read as a slip (reviewer + founder-announced correction)
            static let cta = "Allow Screen Time Access"
            static let footnote = "Your information is confidential and protected by Apple. All of your information will stay on your iPhone."
            // Denied: no string here on purpose — the step reads
            // `CopyBank.ScreenTimeFailure.line(for:)` so the permissions
            // sequence, the re-auth gate, and the session-setup alert keep
            // ONE copy source per failure bucket. The comp's own denied line
            // ("A session cannot hold without this. Open Settings, then
            // Screen Time, and turn on access for Tithe.") duplicates that
            // meaning and says "hold" (retired, B2).

            /// The step-1 escape, revealed ONLY once a denial is recorded
            /// (C1, 2026-08-13 review): a `.restricted`/`.accountOrNetwork`
            /// member on a supervised device can never grant, and a step with
            /// no exit is a lockout. Same words as the sibling steps' Not now
            /// — no new register. Does not pre-empt B10 (founder-open): the
            /// happy path still shows no skip anywhere on step 1.
            static let deniedNotNow = "Not now"
        }

        enum Notifications {
            /// D18: not rendered.
            static let kicker = "The shield"
            static let headline = "Don\u{2019}t leave it to willpower."
            /// D15 (founder, 2026-08-13): "keep you on track" CUT — the
            /// on-track notification was dropped, and D6's clause forbids
            /// shipping aspiration. Both remaining promises are backed; no
            /// interval is stated because the reminder timing is the
            /// session-reminders lane's (D16).
            static let sub = "Allow notifications so Tithe can remind you when a session is coming up and let you know when your time has paid off."
            static let cta = "Turn On Notifications"
            static let notNow = "Not now"
            /// Redrafted for D6 (see the section note): states the condition
            /// and the path back in the reminders register. The comp's
            /// fallback line ("Without notifications the shield still holds,
            /// but it will only appear once you open the app.") belongs to
            /// the register D6 killed, and says "holds".
            static let denied = "Notifications are off, so Tithe can't remind you before a session or tell you when your time has paid off. You can turn them on anytime in iPhone Settings."
        }

        enum Health {
            /// D18: not rendered.
            static let kicker = "Fitness redirect"
            static let headline = "Time spent moving is time well spent."
            static let sub = "Connect Apple Health so Tithe can recognize your workouts and give you credit for showing up offline."
            static let cta = "Connect Apple Health"
            static let notNow = "Not now"
            /// D8 RULED, verbatim — the code-true read set. Must stay in sync
            /// with `HealthKitService.readTypes` (steps, active minutes,
            /// calories, workouts) and the HealthKit entitlement; pinned by
            /// PermissionsSequenceTests.
            static let footnote = "Tithe reads steps, active minutes, calories, and workouts \u{2014} only what verifies your goal. Nothing else."
            /// Comp STEPS line, kept: true in code (an unverified read
            /// verdict keeps `chooseFitnessEarnBack` from arming the lock)
            /// and it survives B2.
            static let denied = "Fitness stays unavailable as a redirect. Future and Philanthropy still work."
        }

        enum Done {
            /// Comp DCLogic done-branch kicker. D18: not rendered (founder
            /// ruled kickers out of all four states, 2026-08-13); retained
            /// as the register record.
            static let kicker = "Ready"
            static let headline = "That is everything Tithe needs."
            static let sub = "Set your session. Set your redirect. Begin."
            static let cta = "Set the terms"
            static let footnote = "You can change any of this later in Settings."  // A6: the tab is named Settings; comp said "profile" (founder-announced correction)

            static let rowScreenTime = "Screen Time"
            static let rowNotifications = "Notifications"
            static let rowHealth = "Apple Health"
            /// Row states are the GRANT FACTS, not the comp's mock values —
            /// the comp's "Shield only" state belongs to the register D6
            /// killed, and a checklist that says On over a denial is a lie.
            static let stateOn = "On"
            static let stateOff = "Off"
        }

        /// Member-visible copy inside the device vignettes (comp verbatim,
        /// moved from view literals — 2026-08-13 review, M4). The notification
        /// mock's body is the shield quote pool's closing clause
        /// (`Redesign.Shield.quotePool[0]`), so the mock depicts a line the
        /// app can actually send.
        enum Vignette {
            static let notificationTitle = "Evening Wind Down Routine Starting Soon"
            static let notificationBody = "This is the hour it profits you."
            static let healthCaption = "930 steps recorded.\nThe feed opens at 1,500."
        }
    }

    // ============================================================
    // MARK: 9. Notifications
    // ============================================================
    // Inventory: section 9.5 + 9.6. Session summaries live in
    // NotificationService.Copy — they are functionally adjacent to the
    // notification dispatch code and stay there. The subscription
    // upsell / post-trial cadence sits here, since those are calendar-
    // scheduled and gated on subscription state (not notification state).
    // The schedule-reminder and weekly-summary bodies below were moved
    // here from inline strings in NotificationService (2026-07 voice
    // audit) so they sit under bank review like everything else.

    /// Recurring reminder and summary notification bodies. Voice:
    /// observational, factual. The app states what is happening; it
    /// does not coach.
    // pending review
    enum Notifications {
        /// Session reminder — ONE body for BOTH reminder paths (recurring
        /// schedules and calendar-triggered sessions), fired
        /// `NotificationService.sessionReminderLeadMinutes` before the start
        /// (10 — founder ruling D16, which also retired the previous 5).
        /// `leadMinutes` is a parameter so the interval has one source; both
        /// call sites pass the constant. States the fact; no coaching line.
        /// (The dormant calendar-alert body this replaces — "Focus session
        /// starting for '…' in 5 minutes. You chose this." — carried a
        /// coaching tail the notifications register forbids; it never shipped
        /// to a member and is retired unfired.)
        static func sessionReminderBody(timeString: String, leadMinutes: Int) -> String {
            "Your \(timeString) focus session starts in \(leadMinutes) minutes."
        }

        /// Weekly summary — fires Sunday 7pm. States the fact and points
        /// to the record.
        static let weeklySummaryBody = "Another week is on the record. Your session history has the details."
    }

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

    // MARK: - Calendar Sync
    //
    // Settings CALENDAR section + calendar-sourced session history line.
    // Named `CalendarSync` (not `Calendar`) so Foundation.Calendar is never
    // shadowed inside this namespace.
    enum CalendarSync {

        // Settings rows — labels were already live inline in SettingsView;
        // centralized here unchanged.
        // approved

        /// Settings toggle label for calendar-triggered sessions.
        static let syncToggleLabel = "Sync with Calendar"

        /// Settings nav row to the calendar chooser.
        static let chooseCalendars = "Choose Calendars"

        /// Shown under the connected Google row when the phone's calendar
        /// accounts include no Google source (build-14 QA finding #2): the
        /// connection is server-side, but Choose Calendars lists the phone's
        /// accounts — states the path without apologizing for the
        /// architecture. "iPhone Settings" not "Settings" — the member is
        /// already inside a screen named Settings.
        static let googleSourceHint = "Your Google calendars appear in Choose Calendars once your Google account is added in iPhone Settings → Calendar."

        // Denied-permission recovery sheet — shown when the member turns the
        // toggle on but calendar access is denied at the OS level. States the
        // condition and the path back; never pleads.
        // pending review

        /// Denied sheet title.
        static let deniedTitle = "Calendar access is off."

        /// Denied sheet body. "Events on the calendars you choose" — not
        /// "confirmed events": personal events with no invitees carry no
        /// confirmed status, and they trigger sessions too.
        static let deniedBody = "Tithe starts sessions from events on the calendars you choose. Allow calendar access in Settings to turn this on."

        /// Denied sheet primary action — deep-links to Settings.app.
        static let deniedPrimary = "Open Settings"

        /// Denied sheet quiet dismiss.
        static let deniedDismiss = "Not now"

        // Schedule tab permission TAKEOVER (task 12, J.3 — 2026-09-02). The
        // SAME condition as the denied sheet above (sync is on, OS-level
        // access has since been revoked), stated for the tab surface.
        //
        // SUPERSEDED RULING, kept for the record rather than deleted: this
        // was previously a BANNER over the working board, not a takeover,
        // per a reviewer ruling that the tab renders SwiftData schedules
        // (not calendar events) and calendar access governs a different
        // feature, so blocking the board denied a fact-check the member did
        // not need. J.3 is the plan's explicit, later authority for this
        // task and overrides that ruling for PRESENTATION (banner →
        // full-screen takeover matching the comp's calBlocked markup); it
        // does not relitigate the reviewer's underlying data point, which
        // is still true post-rebuild (the week grid below is still
        // FocusSchedule-derived, not EventKit-derived) — see task-12-report
        // for the disclosed tension. ONE copy source either way: the
        // takeover's title is `deniedTitle` and its action is
        // `deniedPrimary`, shared with the sheet; only this body line is
        // tab-specific. The comp (Tithe Tabs.dc.html, calBlocked) says
        // "Tithe needs calendar access to shield your events." — our
        // mechanic starts sessions from events rather than shielding the
        // events themselves, so the line states what actually stops (this
        // divergence from the comp's literal wording is unchanged by J.3 —
        // J.3 governs the takeover/banner choice, not this accuracy fix).
        // pending review

        /// Schedule tab permission-takeover body — condition, then BOTH
        /// paths out: allow access again, or turn the sync off if the
        /// revocation was deliberate (the member who revoked on purpose
        /// gets a stated exit, not a dead end). Never blaming, never
        /// pleading. "Sync with Calendar" is `syncToggleLabel` verbatim;
        /// "Tithe's Settings" because "iPhone Settings" is already claimed
        /// earlier in the sentence. Also the primary way this full-screen
        /// surface avoids being a trap: `deniedPrimary` opens Settings.app
        /// for real, and this line spells out the second exit in words —
        /// see ScheduleMonthView.permissionTakeover's own note on why the
        /// surface cannot trap a member who declines forever.
        ///
        /// FIX (task 12 review, 2026-09-02): this line carried an em dash
        /// before the "or turn off" clause — a pre-existing violation of
        /// the house no-em-dashes brand rule that the takeover promoted
        /// from a secondary banner line to a full-screen surface's SOLE
        /// content, raising its severity to MEDIUM. Reworded to the exact
        /// comma-"or" construction this file already uses for the identical
        /// "try again, or turn X on" shape (see `ScreenTimeFailure` above,
        /// `body(for:)`'s `.generic` case, "You can try again, or turn
        /// access on in Settings." and `line(for:)`'s `.generic` case, "You
        /// can try again, or turn it on in Settings."). Meaning and register
        /// unchanged, house pattern followed rather than invented.
        /// Pin retargeted in `ScheduleStateCopyTests.
        /// testPermissionTakeoverSharesTheSettingsCopySource`; the sweep
        /// this same test file gained (`testScheduleTabCopyNeverCarriesAnEmDashOrExclamation`)
        /// now fails RED on any future em dash across this Schedule-tab copy
        /// surface, not just this one string.
        static let scheduleTabDeniedBody = "Calendar sync is on, but calendar access is off in iPhone Settings. Sessions from your calendar can't start until it's allowed again, or turn off Sync with Calendar in Tithe's Settings."

        // Session history — witness register, no celebration.
        // pending review

        /// One-line source attribution in the expanded session detail for
        /// sessions with source == .calendar.
        static let historySourceLine = "Started from your calendar."
    }

    // MARK: - Schedule Tab States
    //
    // ScheduleMonthView's three-state register (UI spec §19: unreadable >
    // empty > normal; the comp's fourth state, permission-needed, is a
    // full-screen takeover as of task 12 (J.3) — copy in `CalendarSync`
    // above. Was a banner over the working board per an earlier reviewer
    // ruling; J.3 is the plan's later, explicit authority and reverses the
    // PRESENTATION only — see the dated note on `CalendarSync` above and
    // task-12-report for the disclosed tension this reversal reopens).
    // `empty` and `unreadable` are two DIFFERENT
    // facts and must never be collapsed — the same law `Ledger` above
    // legislates for tithe history:
    // an unreadable store decodes to zero schedules, so a screen that only
    // knows "empty" tells a member they protect nothing when the truth is
    // we could not read it. The empty register itself stays in
    // ScheduleBoardCopy (live board strings, already shipped); this enum
    // carries only the new states.
    enum ScheduleStates {

        // Unreadable — ledger-unreadable register: states the condition and
        // stops. No apology, no alarm, no invented grid.
        // pending review

        /// The schedule store exists but could not be opened. NOT the empty
        /// sentence — having no schedules and not knowing are different facts.
        /// Comp divergence (calUnreadable, comp ~325/327): the comp's register
        /// says "calendar"/"events" — shipped says "schedules", correct
        /// because this tab reads the SwiftData schedule store, not EventKit.
        static let unreadable = "We can't read your schedules right now."

        /// Second line under the unreadable sentence. True in the failure it
        /// describes: DeviceActivity monitoring registered earlier keeps
        /// firing from AppGroup config even when the SwiftData store will
        /// not open, so protection is unchanged; only the display is.
        static let unreadableBody = "Your schedules aren't shown. Nothing is changed."

        // Rule card — comp `ruleLine` register.
        // pending review

        /// Tag on the dashed rule card (comp: "Rules").
        static let rulesTag = "Rules"

        /// "Monday morning, Wednesday afternoon and Friday evening are
        /// shielded automatically, every week." — assembled from the
        /// member's real enabled schedules only; returns nil for no names
        /// (absence over false completeness, §2.3). No Oxford comma — the
        /// comp's exact register is "Morning routine, Deep work and Gym are
        /// shielded automatically, every week."
        static func ruleLine(names: [String]) -> String? {
            guard let last = names.last else { return nil }
            let verb = names.count == 1 ? "is" : "are"
            let subject = names.count == 1
                ? last
                : names.dropLast().joined(separator: ", ") + " and " + last
            return "\(subject) \(verb) shielded automatically, every week."
        }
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
    // MARK: 10. Bright Studios Redesign (2026-07-01 brief) — DEFERRED
    // ============================================================
    // Locked copy from the Bright Studios / Daniel design brief, staged
    // ahead of the screens that will consume it (Track B, roadmap
    // .planning/COMPREHENSIVE-ROADMAP-CHECKLIST.md). None of this is wired
    // into a shipping screen yet — the 5-tab IA, Clarity tab, unlock flow,
    // and 10-screen onboarding are all pending the redesign build. Every
    // block below is `// deferred` until its screen lands. Do not delete
    // the current sections above when wiring these in — they describe the
    // still-live 20-screen/current-IA app until the cutover happens.
    //
    // Path-aware copy takes `TitheMethod` directly (.future/.cause/
    // .wellbeing) rather than the brief's "Future/Philanthropy/Fitness"
    // wording — display labels differ from the frozen enum, see
    // Redesign.Onboarding.redirectLabel(for:) for the brief's exact labels.
    enum Redesign {

        // MARK: Navigation — 5-tab IA (order + names locked)
        //
        // Names relabelled per UI spec §5 Gate 4 (2026-08-11): "Dashboard" → Home,
        // "Profile" → Settings. Schedule / Clarity / Community are unchanged. The
        // SYMBOLS keep their old names on purpose — `dashboardTab` still points at
        // DashboardView, and the spec says so itself: "Internally, Home corresponds
        // to the current Dashboard." Renaming the surfaces is the Home rebuild
        // lane's work, not this one's.
        // deferred
        enum Navigation {
            static let dashboardTab = "Home"
            static let scheduleTab = "Schedule"
            static let clarityTab = "Clarity"
            static let communityTab = "Community"
            static let profileTab = "Settings"

            /// Community ships as a visible (not hidden) coming-soon state in V1.
            static let communityComingSoonHeadline = "Coming soon."
            static let communityComingSoonBody = "The community layer is on its way. Your history and habits are building toward it."
        }

        // MARK: Shield quote pool
        // CORRECTED 2026-08-30: this pool no longer feeds the OS shield. Task 12
        // of the core-loop rebuild (spec §4.9) restyled ShieldConfigurationProvider
        // to fixed copy from `ShieldCopy.swift`, and the SessionService write of
        // `tithe.shield.quote` was removed with it (nothing read it anymore).
        // quotePool's live consumer is now CommunityFeedView.weeklyQuote — the
        // deterministic week-of-year quote on the Community surface. Distinct pool
        // from `blockScreenGreetings` above (a different, currently unconsumed
        // feature — see the corrected note there). The staged `stayButton` /
        // `unlockOptionsButton` constants that lived here were never wired
        // anywhere and were deleted the same day (the shield's primary action is
        // `ShieldCopy.primaryButtonLabel`, "Stay focused").
        enum Shield {
            static let quotePool = [
                "The world profits from your attention every day. This is the hour it profits you.",
                "You set this up before the urge arrived. That version of you knew something.",
                "Every minute here is a minute that belongs to you. Spend it accordingly.",
                "The apps you blocked are not waiting. Your attention is.",
                "What you do in the next hour will outlast how you feel right now.",
                "You decided what your attention was worth before this moment. Hold that.",
            ]
        }

        // MARK: Unlock flow — 2 screens per path, shown after "Unlock Options"
        // deferred
        // Wellbeing strings revised 2026-07-06 (founder ruling): the "earn it
        // back" exchange-rate frame is retired app-wide as punishment-coded /
        // ED-adjacent (research: CONSUMER-BEHAVIOR §2.7, Implication 8) in
        // favor of the return frame ("Return to yourself."). Same revision
        // applies in Dashboard and Onboarding below.
        enum UnlockFlow {

            // Screen 1 — Redirect Confirmation (slide-to-confirm; Deep Espresso #271b1b full bleed)
            static let confirmationHeading = "Your attention is about to redirect."
            static let confirmationStayFocused = "Stay Focused"

            static func confirmationSubtext(for method: TitheMethod, causeName: String? = nil) -> String {
                switch method {
                case .future: return "Your rate moves from checking to savings."
                case .cause: return "Your rate goes to \(causeName ?? "your cause")."
                case .wellbeing: return "Your apps unlock when you return."
                }
            }

            // Screen 2 — Consequence Activating (no CTA; resolves on callback)
            static func activatingHeading(for method: TitheMethod) -> String {
                switch method {
                case .future: return "It moved."
                case .cause: return "It went somewhere worthy."
                case .wellbeing: return "Return to yourself."
                }
            }

            /// Future body — "is moving" not "transferred": ACH settles in 1-3 days
            /// but unlock fires immediately on confirmation. Never imply instant settlement.
            static func activatingBodyFuture(amount: String) -> String {
                "Your attention redirected. \(amount) is moving to savings."
            }

            static func activatingBodyCause(causeName: String) -> String {
                "Your rate is on its way to \(causeName)."
            }

            /// Fitness body — live circular HealthKit progress ring, poll every 30-60s
            /// via HKObserverQuery; apps unlock automatically at threshold (task #88).
            static func activatingBodyFitness(threshold: String, metric: String) -> String {
                "Your apps unlock when you hit \(threshold) \(metric)."
            }
        }

        // MARK: Dashboard additions — accumulation + projection engine (task #83)
        // deferred — was scoped to supplement the since-deleted dashboardGreetings pool.
        enum Dashboard {

            static func activeDefault(for method: TitheMethod) -> String {
                switch method {
                case .future: return "Building something that compounds."
                case .cause: return "Giving your attention somewhere worthy."
                case .wellbeing: return "Returning to yourself."
                }
            }

            /// "Why" input prompt (task #84) — optional, ~30 char max, fresh per session.
            static let whyInputPrompt = "What is this time for?"

            static func idleSecondary(for method: TitheMethod, value: String) -> String {
                switch method {
                case .future: return "Plus \(value) moved to savings."
                case .cause: return "Plus \(value) given."
                case .wellbeing: return "Plus \(value) toward yourself."
                }
            }

            // Founder decision (task #95): no streak counter, in any form.
            // The brief's "[N] days of worthy attention" consecutive-day copy
            // does not ship. Removed rather than kept dormant — the codebase
            // already retired this exact mechanic once (see SessionStore.streak's
            // doc comment); a second, unused copy of it invites a future
            // re-introduction by accident.

            /// Quick Focus primary CTA (idle state).
            static let quickFocusCTA = "Lock In"

            // Incomplete-setup card — H1 (visibility of system status): surfaces
            // when a redirect method is chosen but setup isn't complete yet.
            static func incompleteSetupPrompt(for method: TitheMethod) -> String {
                switch method {
                case .future: return "Connect your accounts to activate Future sessions."
                case .cause: return "Choose your cause to activate Philanthropy sessions."
                case .wellbeing: return "Connect Apple Health to activate Fitness sessions."
                }
            }

            static func incompleteSetupCTA(for method: TitheMethod) -> String {
                switch method {
                case .future: return "Connect"
                case .cause: return "Choose"
                case .wellbeing: return "Connect"
                }
            }

            /// Projection copy — the primary retention mechanic (Hook Model variable
            /// reward). Priority for pre-submission revision per the brief:
            /// under5h/at5h/at10h are `[REVISION]` — locked for build, founder revisits
            /// before App Store submission. at25h through at500h are locked as-is.
            enum Projection {
                // [REVISION] — locked for build, revisit before submission
                static let under5h = "Your attention is beginning to go somewhere worthy."
                static let at5h = "Five hours of attention, reclaimed. The apps you blocked made nothing from it. You did."
                static let at10h = "Ten hours back. Most people give this away without asking what they got in return. You asked."
                // locked
                static let at25h = "Twenty-five hours of attention, redirected. This is what compounding looks like before anyone notices."
                static let at50h = "Fifty hours reclaimed. Somewhere in here, something started that will outlast your phone."
                static let at100h = "One hundred hours. Your attention went somewhere worthy every single time. That is not nothing. That is everything."
                static let at250h = "Two hundred and fifty hours of attention, yours again. The platforms built something with less."
                static let at500h = "Five hundred hours back. What you chose to fund instead has already changed the return."

                /// Returns the correct threshold copy for a cumulative-hours value.
                /// Picks the highest threshold reached, falling back to `under5h`.
                static func copy(forHours hours: Double) -> String {
                    switch hours {
                    case 500...: return at500h
                    case 250..<500: return at250h
                    case 100..<250: return at100h
                    case 50..<100: return at50h
                    case 25..<50: return at25h
                    case 10..<25: return at10h
                    case 5..<10: return at5h
                    default: return under5h
                    }
                }
            }
        }

        // MARK: Schedule tab
        // deferred
        enum Schedule {
            static let emptyHeading = "Your attention has no protected time yet."
            static let emptySubline = "Add a schedule to change that."
            static let addScheduleCTA = "Add a schedule."

            /// Step 1 of the 4-step creation flow — feeds the dashboard "why" subline.
            static let step1NamePrompt = "What is this time for?"

            static let pausedLabel = "Paused"
            static let activeLabel = "Active."
            static let confirmCTA = "Protect this time."
        }

        // MARK: Clarity tab — Algorithm Audit entry + Goals + Patterns
        // deferred — Goals (task #85) and Patterns (task #86) are net-new
        // sections; the audit question flow itself already exists (A1-A5).
        enum Clarity {
            static let entryHeading = "Where are you spending your attention?"
            static let entrySubheading = "Six questions. Your answers change what happens next."
            static let auditCTA = "Begin the Audit."

            static let beat1Diagnosis = "What are you spending your attention on now?"
            static let beat2Evaluation = "Is this where you want your attention to be?"
            static let beat3Redirection = "If not, where?"

            static let auditCardHeading = "Your attention audit."
            static let retakePrompt = "Thirty days have passed. Your patterns may have shifted. Revisit your audit."
            static let retakeCTA = "Revisit."

            // Goals — surfaces after first session
            static let goalsHeading = "What are you building towards?"
            static let addGoalCTA = "Add something you are building towards."
            static let goalsEmptyState = "Goals surface after your first session. Name what you are building towards."

            // Patterns — surfaces after 7 days; observational register, no coaching
            static let patternsHeading = "When your attention moves."
            static let patternsEmptyState = "Patterns surface after a week of sessions. Come back then."

            // pending review — the brief gives these as illustrative EXAMPLES
            // ("Your attention tends to move in the late afternoon...") inside
            // its body text, not as exact strings in its Locked Copy Reference
            // table. Drafted here in the brief's register so PatternsEngine has
            // real copy to return; treat as a draft needing a CMO pass, same
            // status as the audit intro copy above — not brand-final.
            static func timingPattern(moves: AttentionTiming, strongest: AttentionTiming) -> String {
                "Your attention tends to move in the \(timingPhrase(moves)). Your \(timingPhrase(strongest)) are your strongest hours."
            }

            static func weekdayPattern(weekdayName: String) -> String {
                "\(weekdayName)s are your most focused day."
            }

            // pending review — card 2 (trigger apps, #96). Same status as the
            // two builders above: drafted in the brief's observational
            // register ("the app notices, it does not advise"), no number
            // shown, no scold. Needs a CMO pass before Clarity ships.
            static func triggerAppsPattern(appName: String) -> String {
                "\(appName) is where your attention goes mid-session."
            }

            private static func timingPhrase(_ timing: AttentionTiming) -> String {
                switch timing {
                case .morning:   return "mornings"
                case .workday:   return "afternoons"
                case .evening:   return "evenings"
                case .lateNight: return "late nights"
                }
            }
        }

        // MARK: The Annual Account (C1 — STAGED prototype strings)

        // pending review — every line here is a DRAFT for the staged
        // Annual Account page (AnnualAccountEngine/PageView, no live
        // surface). Register: states, never celebrates, never shames —
        // consequences attributed to events, not the self. CMO pass
        // required before any of it ships.
        enum AnnualAccount {
            static func title(year: Int) -> String { "The account of \(year)" }
            static let hoursLine = "hours, reclaimed"
            static func sessionsLine(kept: Int, total: Int) -> String {
                "\(kept) of \(total) sessions kept."
            }
            static func consequencesLine(count: Int) -> String {
                count == 1
                    ? "Once, the price you set was paid."
                    : "\(count) times, the price you set was paid."
            }
            static let intentionsHeading = "What you said mattered"
        }

        // MARK: Profile tab — single scroll, 6 sections
        // deferred — reorganizes/supersedes the current SettingsView structure
        enum Profile {
            static func memberSince(monthYear: String) -> String {
                "Member since \(monthYear)."
            }

            static let redirectSectionTitle = "Your redirect."
            static let appsSectionTitle = "Your apps."

            static func appsRow(count: Int, exampleNames: String, remaining: Int) -> String {
                "\(count) apps blocked: \(exampleNames), and \(remaining) more."
            }

            static let appearanceSectionTitle = "Appearance"
            static let subscriptionSectionTitle = "Your subscription."

            static func subscriptionActive(plan: String, renewsDate: String) -> String {
                "Tithe \(plan). Renews \(renewsDate)."
            }

            static func subscriptionTrial(daysRemaining: Int) -> String {
                "Free trial. \(daysRemaining) days remaining."
            }

            static let subscriptionLapsed = "Your trial has ended."
            static let subscriptionLapsedCTA = "Restart my subscription."
            static let manageInAppStore = "Manage in App Store."

            static let accountSectionTitle = "Account."
            static let signOut = "Sign out."
            static let signOutConfirm = "Sign out of Tithe?"

            /// Delete-account confirmation is intentionally plain — no softening,
            /// no confirm-shaming. Brand-correct and legally prudent (brief, p.13).
            static let deleteMyAccount = "Delete my account."
            static let deleteConfirm = "This will permanently delete your session history, redirect settings, and account. This cannot be undone."

            static let support = "Get help."
        }

        // MARK: Paywall — day 12-13 upsell + day 15+ hard wall
        // deferred — UI copy for the specific push/modal/hard-wall screens;
        // supplements the existing day-11-14 notification cadence in SubscriptionCopy above.
        enum Paywall {
            static func day12PushNotification(hoursReclaimed: String) -> String {
                "In your trial, you've reclaimed \(hoursReclaimed) hours. Commit for the year. Get 4 months free."
            }

            static let day12ModalHeadline = "Commit for the year. Get 4 months free."

            static func day12DynamicStat(hoursReclaimed: String) -> String {
                "In your trial, you reclaimed \(hoursReclaimed) hours of attention. Imagine a year of that."
            }

            static let day12StatFallback = "In your trial, you built something worth keeping."
            static let day12PrimaryCTA = "Switch to Annual"
            static let day12SecondaryCTA = "Keep Monthly"

            /// Hard wall — Deep Espresso full bleed, same register as the shield.
            /// Not apologetic; both plans always shown; history stays viewable.
            static let day15Headline = "Your attention is still worth something."
            static let day15Body = "Your trial has ended. Your history is yours. Start a subscription to keep going."
            static let day15PrimaryCTA = "Start My Subscription"
            static let day15HistoryLink = "View my history"
        }

        // MARK: Onboarding — locked 10-screen structure (task #81, ON HOLD)
        // deferred — the state machine + gating rebuild is intentionally held
        // until Daniel's onboarding screens progress (see roadmap §4). Copy is
        // staged now since it's locked regardless of build timing.
        enum Onboarding {

            // Screens 1-5 — induction sequence. No CTA, dissolve on tap,
            // Deep Espresso #271b1b full bleed, Neue Haas Display, opacity-only fade.
            static let screen1Welcome = "For those who know what their attention is worth."
            static let screen2Line1 = "The apps on your phone were not built for you."
            static let screen2Line2 = "They were built on you."
            static let screen3Line1 = "Your attention has always been worth something."
            static let screen3Line2 = "Now you get to set the price."
            static let screen4Line1 = "Attention is your strongest currency."
            static let screen4Line2 = "Most people never ask what they have been funding."
            static let screen5Line1 = "You already know what your attention is worth."
            static let screen5Line2 = "This is where it starts proving it."

            // Screen 6 — App selection
            static let screen6Heading = "Choose the apps."
            static let screen6CTA = "Set my apps"
            static let changeableInSettingsCallout = "changeable in Settings"

            // Screen 7 — Redirect destination (the fork; no pre-selection — H5 error prevention)
            static let screen7Heading = "Where does your attention go when you step away?"

            /// The brief's display labels — "Philanthropy"/"Fitness" — differ from the
            /// frozen `TitheMethod` enum cases (.cause/.wellbeing). Use this for display
            /// text once the redesign ships; do not rename the enum cases.
            static func redirectLabel(for method: TitheMethod) -> String {
                switch method {
                case .future: return "Future"
                case .cause: return "Philanthropy"
                case .wellbeing: return "Fitness"
                }
            }

            static func redirectSublabel(for method: TitheMethod) -> String {
                switch method {
                case .future: return "Your attention goes somewhere it compounds."
                case .cause: return "Your attention goes somewhere that outlasts the moment."
                case .wellbeing: return "Your attention goes into the body you're building."
                }
            }

            static let screen7CTA = "Continue"

            // Screen 8 — path-specific setup
            static let screen8RateHeading = "Set your rate."
            static let screen8FutureBody = "Every session holds at this rate. Step away, and it moves."
            static let screen8PhilanthropyBody = "Every session holds at this rate. Step away, and it goes somewhere worthy."
            static let screen8RateCTA = "Set my rate"

            static let screen8CStandardHeading = "Set your standard."
            static let screen8CBody = "Step away, and you return."
            static let screen8CCTA = "Set my standard"
            static let screen8CStandHoursCallout = "requires Apple Watch"

            // Screen 9 — deferred-setup confirmation (no accounts/permissions during onboarding)
            static let screen9AHeading = "Before your first session, connect your accounts."
            static let screen9ABody = "Tithe moves your rate from checking to savings when your attention redirects. You'll connect both before your first Future session."

            /// Plaid connection copy — FINAL, drafted by tithe-copywriter and
            /// verified by tithe-legal-compliance (2026-07-01), replacing the
            /// brief's direction-only placeholders. The compliance pass traced
            /// the actual data path (PlaidLinkView -> exchangePublicToken ->
            /// Identity Match -> plaidWebhook -> createDwollaFundingSource) and
            /// confirmed no credential-adjacent data reaches Tithe at any hop —
            /// but flagged the ORIGINAL draft's wording ("Tithe never sees your
            /// login") as slightly overclaiming: "login" is ambiguous (Tithe
            /// does receive account metadata — institution, mask, type), and an
            /// absolute "never" asserts a permanent guarantee about a third
            /// party's (Plaid's) system Tithe doesn't control. The security
            /// note below uses compliance's recommended present-tense, scoped
            /// phrasing instead.
            ///
            /// COUNSEL-GATED, not yet fully cleared: whether Tithe's actual
            /// executed Plaid partner agreement (not just public policy pages)
            /// restricts how Tithe may characterize Plaid's security model in
            /// end-user copy. Route to real counsel + Tithe's Plaid account
            /// contact before this ships — see the compliance agent's full
            /// findings for what still needs checking.
            static let plaidFraming = "Your money moves. It doesn't disappear. You can see it, and where it went, at any time."
            static let plaidSecurityNote = "Bank connections run through Plaid. Tithe does not receive your bank login credentials."

            static let screen9BHeading = "Before your first session, choose your cause."
            static let screen9BBody = "When your attention redirects, your rate goes there. You'll select your cause before your first Philanthropy session."
            static let screen9BCauseCallout = "Your cause, changeable in Settings."

            static let screen9CHeading = "Before your first session, connect Apple Health."
            /// "during redirect windows" → "when your attention redirects"
            /// (2026-08-29, core-loop rebuild Task 11, spec §5 vocabulary
            /// completion sweep): this whole `Onboarding` block is DEFERRED
            /// (unwired to any shipping screen — see the file header above),
            /// so nothing member-facing carried this word today, but the
            /// spec's own purge is stated as complete, not "complete except
            /// what nobody has built yet" — matched to `screen9BBody`'s own
            /// "When your attention redirects, …" structure immediately above.
            static let screen9CBody = "When your attention redirects, Tithe reads your activity to unlock your apps. You'll connect Health before your first Fitness session."

            static let screen9GotItCTA = "Got it"

            // Screen 10 — Paywall/Trial (shared, all paths)
            static let screen10Headline = "14 days. Full access. No commitment."
            static let screen10CTA = "Start My Free Trial"
        }
    }

    // ============================================================
    // MARK: 11. Store Recovery
    // ============================================================
    // Surfaced only when the local SwiftData store fails to open at launch
    // (`ModelContainerLoader`). Two states, two different weights:
    //
    //   - recovered: the old store was quarantined and a fresh one created.
    //     The app works. A one-time notice, shown once and never again.
    //   - ephemeral: no store could be opened or created. Nothing persists,
    //     so the member is blocked out of the app entirely.
    //
    // Register: CLEAR, not warm. This is adjacent to the money rail (the
    // reason for blocking is that a consequence could fire against a record
    // Tithe cannot keep), so it states the condition and the path back with
    // no apology-spiral, no blame, and no alarm.
    //
    // Honesty constraints checked against the code, not assumed:
    //   - "Your account is safe" is TRUE. The account, subscription and
    //     money-rail records are Firebase/Firestore-side and untouched by a
    //     local store failure.
    //   - The recovered notice names the four things SwiftData actually
    //     holds and a fresh store therefore loses: session history detail,
    //     schedules, habits, and the audit. It does NOT claim the reclaimed-
    //     hours total or consequence records are gone (those are App Group
    //     UserDefaults and usually survive), and it does NOT claim they are
    //     safe either, because a container-level failure could plausibly
    //     have taken those too.
    //   - Nothing here asserts anything about what a member does or does not
    //     owe. Settlement state is not something this code can verify at launch.
    // pending review

    /// Shown when a session could not be resumed with app blocking intact. The
    /// session is ended and NO consequence is charged — Tithe does not hold a
    /// member to a stake for a session it failed to protect. Copy names what
    /// happened and what it cost them (nothing), without blaming the member or
    /// performing alarm.
    enum ShieldRestore {
        static let failedTitle = "The shield didn't come back."
        static let failedBody = "Your session ended because the apps could not be locked again. Nothing was charged, and nothing is owed. You can start a new session whenever you're ready."
        static let failedDismiss = "Continue"
    }

    enum StoreRecovery {

        /// One-time notice after a quarantine-and-recover launch. Presented as
        /// a system alert, so title and body are read together.
        static let recoveredTitle = "Some history didn't open."
        static let recoveredBody = "Your account is safe. Sessions, schedules, habits, and your audit saved on this phone may be missing."
        static let recoveredDismiss = "Continue"

        /// The blocking screen shown when no store could be opened or created.
        static let ephemeralEyebrow = "Local storage"
        static let ephemeralTitle = "Tithe can't store anything on this phone."
        static let ephemeralBody = "Local storage would not open, so a session and its outcome could not be recorded. Tithe will not start one until that is fixed."
        static let ephemeralAction = "Close Tithe completely, then open it again."
        static let ephemeralFallback = "If it keeps happening, reinstalling will clear what is saved on this phone. Your account and subscription are not affected."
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


    // ============================================================
    // MARK: 12. Witness Consent (Slice 2, Task 4)
    // ============================================================
    // Founder-authored 2026-08-16, transcribed EXACTLY — D2 (revised) in
    // .planning/DECISIONS-2026-08-16-witness-slice-2.md. A paraphrase is a
    // rulings violation, not a style choice; WitnessConsentCopyTests pins
    // every line verbatim. Each sentence is a promise the code keeps:
    // "30 days" because days_requested is pinned at 30 (linkTokenRequest.js);
    // "cannot move your money" because no transfer callable exists, ever
    // (Ruling H); "discard the rest" binds Slice 3's match-and-discard.
    // approved

    enum WitnessConsent {
        /// The headline of the consent moment.
        static let headline = "Tithe looks. It never touches."

        /// What access is being granted.
        static let access = "Tithe gets read-only access to the financial account you link."

        /// The window and the two refusals.
        static let window = "We look back 30 days to verify your transfer. We cannot move your money, and we do not keep your transaction history."

        /// What is kept.
        static let retention = "Once the transfer is matched, we keep that match and discard the rest."

        /// The action. Sentence case per the active-UI-label convention.
        static let cta = "Link savings or brokerage account"
    }

    // ============================================================
    // MARK: 13. The Commitment (Slice 4, S4-2)
    // ============================================================
    // Replaces the ACH debit authorization. First person — the member's
    // promise, which the session gate later holds them to. The number is
    // WitnessRule.windowDays so the sentence can never drift from the code.
    // FOUNDER GATE: draft of record until the founder rules the wording;
    // counsel sees the final. CommitmentCopyTests pins it verbatim.
    // pending review

    enum Commitment {
        /// Prototype-locked (design handoff 2026-08-28, supersedes the 08-23
        /// draft): universal — no amount, destination, or deadline inside the
        /// pledge. The 7-day fact lives on the lapsed surface; the watch/refusal
        /// facts live in `watchLine`. Parameters kept for call-site stability.
        static func statement(amount: Int, destination: String) -> String {
            _ = (amount, destination)
            return "I will move the money myself when a Tithe is due."
        }

        /// Shown with the commitment: what Tithe does, and cannot do.
        static let watchLine = "Tithe watches for the transfer and records it when it arrives. It cannot move money on your behalf."

        /// The completion screen's one-line restatement — same verb, the member is the mover.
        static func moves(amount: Int, destination: String) -> String {
            "When focus breaks, you put $\(amount) from checking into \(destination)."
        }
    }

    // MARK: 14. Obligation surfaces (Slice 5, spec §5)
    //
    // The lifecycle's member-facing lines. First person or second person,
    // the member is always the mover; the window number always comes from
    // WitnessRule. Pinned verbatim in ObligationCopyTests.
    enum Obligation {
        static func putInstruction(amount: Int, destination: String) -> String {
            "Put $\(amount) from checking into your \(destination)."
        }
        static func giveInstruction(amount: Int, cause: String) -> String {
            "Give $\(amount) to \(cause) within \(WitnessRule.windowDays) days."
        }
        static let linkInstruction = "Link the account you put it into, so Tithe can see it arrive."
        static var lapsedLine: String { "The \(WitnessRule.windowDays) days passed. The transfer hasn\u{2019}t moved." }
        /// obLapsed's full-screen sub-line (Tabs & Surfaces Task 8, All-Flows
        /// authority `node-obLapsed.html` dc-tpl 81, verbatim). PLAN
        /// CORRECTION (dated 2026-09-02): the Task 8 plan text claimed this
        /// screen's copy was "already locked per recon — no new copy to
        /// author." `grep -rn "stays open until you move it. Reclaiming"`
        /// returned zero matches at task-start — only `withdrawnNotice`
        /// below shares its opening clause. This line did not exist in
        /// CopyBank before this task; it is authored here, sourced directly
        /// from the node's own literal text, not invented.
        static let lapsedSub = "It stays open until you move it. Reclaiming cannot start again until it does."
        static let withdrawnNotice = "Your bank reversed the transfer. It stays open until you move it."
        static let checkFailedNotice = "Couldn\u{2019}t check just now."
        static let watchingLine = "Tithe is watching for it."
        static let refusalNotice = "Your Tithe is due. Reclaiming starts again once you move it."
        static let claimCTA = "I\u{2019}ve made the transfer"
        static let linkCTA = "Link account"
        static let giveCTA = "Give now"
        static let attestCTA = "Confirm on my word"
        static let attestedCaption = "on your word"

        /// Why the witness cannot look, in the member's terms — shown on the
        /// pending card only when a check just returned a non-available
        /// capability. `.available` deliberately renders nothing: the witness
        /// works, there is nothing to explain and nothing to attest.
        static func capabilityLine(_ capability: WitnessCapability) -> String {
            switch capability {
            case .available: return ""
            case .notConsented: return "Tithe isn\u{2019}t allowed to look yet."
            case .refreshUnsupported: return "Your bank doesn\u{2019}t let Tithe look right away."
            case .noDestination: return "No account to watch."
            case .itemDisconnected: return "Your bank disconnected."
            }
        }
        static func reachedCaption(destination: String) -> String { "reached \(destination)" }
        static func andMore(_ n: Int) -> String { "and \(n) more" }

        /// ExitConfirmView's settlement line for savings — replaces the false
        /// Dwolla-era "Settles in 1 to 3 business days" (the comment there
        /// said to write this line with the screen; this is the screen's slice).
        static func breakMomentLine(destination: String) -> String {
            "Into your \(destination), moved by you. Carried until you deliver it."
        }

        // ------------------------------------------------------------
        // fulfill (Tabs & Surfaces Task 9, All-Flows authority
        // `node-fulfill.html`) — the full-screen surface FulfillSheet
        // rebuilds against. The node depicts exactly ONE state: a `.future`
        // record with no savings account linked (`Into` reads "Not linked").
        // These four lines are that state's copy, byte-verbatim from the
        // node. They are NOT `linkInstruction` above — that line is
        // HomeView's own inline-card note (a different screen, a different
        // sentence) and is untouched by this task.
        // ------------------------------------------------------------

        /// node dc-tpl 79, verbatim.
        static let fulfillUnlinkedHeadline = "Link the account you put it into."
        /// node dc-tpl 81, verbatim. Reworded from `linkInstruction`'s
        /// clause (same fact — Tithe can't see an unlinked transfer arrive
        /// — different sentence; this screen's own line).
        static let fulfillUnlinkedSub = "Tithe cannot see it arrive until the account is linked."
        /// node dc-tpl 258, verbatim.
        static let fulfillFootnote = "Tithe checks once each time you open it. It cannot move the money for you."
        /// node dc-tpl 74, verbatim — the "Into" row's value when unlinked.
        static let fulfillNotLinkedValue = "Not linked"
        /// node dc-tpl 214 (both rows), verbatim.
        static let fulfillAmountRowLabel = "Amount"
        static let fulfillIntoRowLabel = "Into"
    }

    // ============================================================
    // MARK: 15. Link Failure (Screen9B_LinkAccounts — the silent-failure fix)
    // ============================================================
    // Before this section, a `.error` PlaidLinkState reaching Screen9B's
    // onChange handlers matched nothing — the member tapped Connect, the
    // spinner stopped, and nothing else happened. These lines are what
    // `BankConnectionService.memberLine(for:purpose:)` returns instead.
    //
    // D10 register: new failure copy speaks ONLY about the connection — never
    // verification, watching, or the transfer (that is a different surface's
    // vocabulary). Banned outright: failure, fail, winning, losing, punishment,
    // fine(s), streak, discipline, guilt, owed, window, verify(ied), watch(ing),
    // transfer. Pinned + swept in LinkFailureCopyTests.
    // pending review

    enum LinkFailure {
        /// `.tokenFetchFailed` while linking the checking (source) account.
        static let tokenFetchSource = "The connection to your checking account didn't go through. Try again in a moment."

        /// `.tokenFetchFailed` while linking the savings/investment (destination) account.
        static let tokenFetchDestination = "The connection to your destination account didn't go through. Try again in a moment."

        /// `.linkError` — the public-token exchange failed after Plaid Link itself
        /// succeeded. Same line regardless of purpose: by this point the member
        /// has already picked an account, so this is a "come back and finish"
        /// line, not an account-selection one.
        static let exchangeFailed = "The connection couldn't be completed. Try again, or choose a different bank."
    }

    // ============================================================
    // MARK: 16. SetTerms (sessionSetup rebuild — SetTermsADark, core-loop Task 6)
    // ============================================================
    // Verbatim-locked against spec §4.1 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`) — pins enforce every string below in
    // `CoreLoopCopyTests`. Two lines are TEMPLATES rather than fixed strings
    // (the dollar amount / path name, and the fitness unit noun, are live
    // session data — never the prototype's mock "$25"/"steps"); the pin on
    // those checks the template's exact wording around the substitution, not a
    // literal output.
    //
    // D10 register applies here too: banned outright — failure, fail,
    // winning, losing, punishment, fine(s), streak, discipline, guilt, owed,
    // window. Swept in `CoreLoopCopyTests`.
    // pending review

    enum SetTerms {
        /// Hero body line under the stake figure / fitness value — spec §4.1,
        /// verbatim from the prototype's own `valueNote` (the one line that
        /// carries across both the money and fitness cases unchanged).
        static let heroBodyLine = "What's your attention worth?"

        /// Slider end labels for the money case ($10 floor / $200 cap, CL-9).
        static let rangeLowMoney = "$10"
        static let rangeHighMoney = "$200"

        /// "Time to reclaim" section — eyebrow + its four row labels.
        static let timeToReclaimEyebrow = "Time to reclaim"
        static let dateRowLabel = "Date"
        static let startsRowLabel = "Starts"
        static let endsRowLabel = "Ends"
        static let lengthRowLabel = "Length"

        /// Calendar suggestion block — eyebrow, CTA. The body itself is
        /// composed from the live `CalendarEventProxy` at the call site
        /// (SessionSetupView), never a fixed string here — the prototype's
        /// own mock ("Deep Work is on your calendar, 9:00 AM to 11:30 AM.")
        /// is exactly the kind of string §8 refuses to ship.
        static let calendarSuggestionEyebrow = "From your calendar"
        static let useThisTimeCTA = "Use this time"

        /// "Shielded" section — eyebrow. The row's own value ("N apps") is
        /// live data, composed at the call site.
        static let shieldedEyebrow = "Shielded"
        static let shieldDuringCalendarEvents = "Shield during calendar events"

        /// "Recurring" section — eyebrow + its one row, both states. No
        /// recurring-session feature exists yet this slice (a future task's
        /// scope) — the row always reads `doesNotRepeat`, which is simply
        /// true today rather than a placeholder standing in for a mock.
        static let recurringEyebrow = "Recurring"
        static let repeatsRowLabel = "Repeats"
        static let doesNotRepeat = "Does not repeat"

        /// The pinned CTA — spec §4.1, 56px, bottom-fade-pinned.
        static let ctaLabel = "Start reclaiming"

        /// Money consequence line — TEMPLATE pin (spec §4.1): "End early and
        /// $X redirects to your {path}." `path` is the short redirect label
        /// (`CopyBank.Redesign.Onboarding.redirectLabel(for:)` — "Future" /
        /// "Philanthropy"), never a mock destination string.
        static func moneyConsequenceLine(amount: Int, path: String) -> String {
            "End early and $\(amount) redirects to your \(path)."
        }

        /// Fitness consequence line — TEMPLATE pin (spec §4.1): "End early
        /// and the remaining {unit} carry forward." `unit` is the live
        /// fitness noun ("steps" / "calories" / "active minutes" /
        /// "workouts") the same switch `SessionSetupView.coverConsequence`
        /// already used.
        static func fitnessConsequenceLine(unit: String) -> String {
            "End early and the remaining \(unit) carry forward."
        }

        /// Fitness 4-up unit row labels — spec §4.1 order (Steps / Calories /
        /// Minutes / Workouts).
        static let unitSteps = "Steps"
        static let unitCalories = "Calories"
        static let unitMinutes = "Minutes"
        static let unitWorkouts = "Workouts"
    }

    // ============================================================
    // Verbatim-locked against spec §4.2 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 7) — "Choose the path". Band labels
    // (FUTURE/FITNESS/PHILANTHROPY) are deliberately NOT duplicated here: they
    // come from `CopyBank.Redesign.Onboarding.redirectLabel(for:)`, the same
    // source `SessionSetupView`'s own path pill uses, so a rename there can't
    // silently drift from this screen's band titles. D10 register applies
    // (see `SetTerms`'s header above). Swept in `CoreLoopCopyTests`.
    // pending review
    enum CommitPaths {
        /// The sole eyebrow — spec §4.2.
        static let eyebrow = "Where it redirects"
    }

    // ============================================================
    // Verbatim-locked against spec §4.3 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 7, CL-7) — the "Your Tithe" triplet, replacing
    // the built prototype's own "Two hours. Reclaim them." per the founder
    // ruling. The FactCell eyebrows are stored ALL CAPS (unlike `SetTerms`'s
    // Title Case eyebrows) because the spec's own markdown writes them that
    // way for this screen specifically — `FactCell.uppercased()` is a no-op
    // on an already-uppercase string, so this is a storage choice, not a
    // rendering one. D10 register applies. Swept in `CoreLoopCopyTests`.
    // pending review
    enum CommitReview {
        static let headline = "Your Tithe"

        /// FactCell triplet — spec §4.3, verbatim. `setValueMoney(amount:)`
        /// is a TEMPLATE (spec §4.3's `$25` is live stake data, never a fixed
        /// string) — the fitness case renders its own unit-target string at
        /// the call site instead, the same money/fitness split
        /// `SetTerms.moneyConsequenceLine`/`fitnessConsequenceLine` draw.
        static let factSetValueEyebrow = "YOU SET THE VALUE"
        static func setValueMoney(amount: Int) -> String { "$\(amount)" }

        static let factMoveEyebrow = "YOU MOVE IT"
        static let factMoveValue = "only if you end early"

        static let factVerifyEyebrow = "TITHE VERIFIES"
        static let factVerifyValue = "and never touches your money"

        /// The honesty line above the control.
        static let honestyLine = "Nothing moves unless you end early."

        /// `SlideToCommit` labels — spec §4.3.
        static let slideLabel = "Slide to commit"
        static let slideReleaseLabel = "Release to commit"
    }

    // ============================================================
    // Verbatim-locked against spec §4.4 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 8, CL-5/CL-8) — the shield (active session). The
    // `tithe.session.timerStyle` comparison toggle is retired in this same
    // task (CL-5: "the dial is the only style now"). D10 register applies
    // (see `SetTerms`'s header above). Swept in `CoreLoopCopyTests`.
    enum Shield {
        /// Fallback session-name eyebrow. No per-session name is threaded
        /// through `SessionService` yet — the pre-rebuild `ActiveSessionView`
        /// documented the exact same gap ("Ad-hoc sessions carry no name yet
        /// [...]; a neutral eyebrow stands in for the mock's title") and used
        /// this same string. Every session reads this default until session
        /// naming is wired end to end (a separate lane — plumbing a name
        /// through every `startSession` call site, presets, schedules, and
        /// calendar triggers is not this task's scope).
        static let defaultSessionName = "In session"

        /// TEMPLATE pin (spec §4.4, comp verbatim: "Redirecting to
        /// {{ pathName }}", no trailing period) — `path` is live destination
        /// data (the member's named account / chosen charity / fitness
        /// label), never a fixed mock string (spec §8).
        static func redirectingTo(path: String) -> String {
            "Redirecting to \(path)"
        }

        /// `CountdownDial`'s caption (spec §4.4).
        static let dialSubtitle = "left to reclaim"

        /// Filled primary control — no-op affirm + soft haptic (spec §4.4).
        static let stayFocused = "Stay focused"

        /// Quiet secondary control — routes to `requestUnlockOptions()`
        /// (spec §4.4/§4.5).
        static let unlockOptions = "Unlock options"
    }

    // ============================================================
    // Verbatim-locked against spec §4.5 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 9, CL-3/CL-4) — commitUnlock ("Ending it
    // early"), the exit chain's new leading gate (`.earlyExitUnlock`). D10
    // register applies (see `SetTerms`'s header above). Swept in
    // `CoreLoopCopyTests`.
    //
    // ABSOLUTE, spec §8: no currency figure of any kind may ever render on
    // this screen — the cost only appears after the member has decided to
    // leave, later in the chain (exitConfirm, §4.7). `CoreLoopCopyTests`
    // carries a DEDICATED tripwire for this block (a string-inventory sweep
    // plus a source-scan of `CommitUnlockView.swift`), separate from and in
    // addition to the D10 banned-vocabulary sweep every other block gets.
    // pending review
    enum CommitUnlock {
        /// Eyebrow under the hero elapsed figure — spec §4.5.
        static let reclaimedSoFarEyebrow = "Reclaimed so far"

        /// The screen's one headline — spec §4.5, verbatim.
        static let headline = "This is what keeping it up looks like."

        /// The two projection tiles' eyebrows — spec §4.5. Their FIGURES
        /// (the elapsed reclaimed time projected across 4 and 52 weeks) are
        /// live session data rendered through `TitheType.fmtDur`, never a
        /// fixed string — see `CommitUnlockView`'s own doc comment for the
        /// exact arithmetic.
        static let monthTileEyebrow = "A month of this"
        static let yearTileEyebrow = "A year of this"

        /// TEMPLATE pin (spec §4.5, comp verbatim) — `year` is the SAME live
        /// figure the year tile renders (the elapsed reclaimed time × 52
        /// weeks, through `TitheType.fmtDur`), never a fixed example string.
        static func yearLine(year: String) -> String {
            "\(year) a year is a language begun, an instrument learnt, a body retrained. One evening a week does that."
        }

        /// Filled primary control — spec §4.5/CL-4 — routes to
        /// `SessionService.keepReclaiming()`.
        static let keepReclaimingCTA = "Keep reclaiming"

        /// Quiet secondary control — spec §4.5/CL-4 — routes to
        /// `SessionService.endNow()`.
        static let endNowCTA = "End now"
    }

    // ============================================================
    // Verbatim-locked against spec §4.6 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 10) — exitPending, gate 2 of the exit chain
    // (`EarlyExitDecisionView`, `SessionService.phase == .earlyExitPending`).
    // D10 register applies (see `SetTerms`'s header above). Swept in
    // `CoreLoopCopyTests`.
    // pending review
    enum ExitPending {
        /// Eyebrow under the time-left hero figure — spec §4.6, verbatim.
        /// Stored lowercase deliberately: the view caps-renders it with
        /// `.textCase(.uppercase)` rather than `.uppercased()`, so VoiceOver
        /// reads the words themselves rather than a spelled-out all-caps
        /// string — this pin therefore checks the STORED sentence-case
        /// value, not the rendered glyphs.
        static let stillYoursEyebrow = "still yours"

        /// The screen's one headline — spec §4.6, verbatim.
        static let headline = "What will you spend it on?"

        /// Filled primary control — spec §4.6 — routes to
        /// `SessionService.reapplyShields()`.
        static let keepGoingCTA = "Keep going"

        /// `HoldToConfirm`'s label, sentence case (spec §4.6) — a 900ms hold
        /// fires `SessionService.confirmEarlyExit()`, which itself already
        /// branches wellbeing to `.fitnessExitDecision` vs. everything else
        /// to `.earlyExitConfirm` (unchanged this task — `SessionService`
        /// owns that routing, not this screen).
        static let holdToStepAwayLabel = "Hold to step away"
    }

    // ============================================================
    // Verbatim-locked against spec §4.7 (Task 10) — exitConfirm, the exit
    // chain's money gate (`ExitConfirmView`,
    // `SessionService.phase == .earlyExitConfirm`). Wellbeing never reaches
    // this screen — `confirmEarlyExit()` routes it to `.fitnessExitDecision`
    // before `.earlyExitConfirm` is ever set (re-asserted in
    // `SessionServiceTests`, unchanged by this task) — so every string below
    // is a MONEY-path line; there is no fitness variant to author here. D10
    // register applies. Swept in `CoreLoopCopyTests`.
    // pending review
    enum ExitConfirm {
        /// Eyebrow above the amount hero figure — spec §4.7, verbatim. Same
        /// caps-via-`.textCase` convention as `ExitPending.stillYoursEyebrow`
        /// above (see that constant's doc comment) — stored sentence case.
        static let dueEyebrow = "Your Tithe is due"

        /// Future-path headline, TEMPLATE pin (spec §4.7's own example is the
        /// `.savings` case, "Into your savings, moved by you."). `destination`
        /// is `OnboardingState.destinationType.label` ("savings" /
        /// "investments") — the SAME differentiation
        /// `CopyBank.Obligation.breakMomentLine(destination:)` already draws
        /// on this exact property elsewhere in the app, kept here rather than
        /// hardcoding the spec's literal "savings" example. Both cases are
        /// pinned in `CoreLoopCopyTests`.
        static func futureHeadline(destination: String) -> String {
            "Into your \(destination), moved by you."
        }

        /// Cause-path headline, TEMPLATE pin (spec §4.7, verbatim) — `cause`
        /// is the member's own live chosen charity name, never a fixed mock
        /// string (spec §8).
        static func causeHeadline(cause: String) -> String {
            "To \(cause), given by you."
        }

        /// Filled primary control — spec §4.7 — fires
        /// `TitheHaptics.moneyConfirm()` then
        /// `SessionService.confirmTitheAndExit()`, the point of no return:
        /// the EXISTING `ConsequenceService` `.owed` recording path,
        /// unchanged (spec §8 — the witness engine is untouchable).
        static let moveAndStepAwayCTA = "Move it and step away"

        /// Quiet secondary control — spec §4.7 — routes to
        /// `SessionService.reapplyShields()`.
        static let goBackCTA = "Go back"
    }

    // ============================================================
    // FitnessExitDecisionView's escape control. Aug 30 audit lock.
    enum FitnessExit {
        /// Safety escape from the fitness consequence decision, back into the
        /// live session — routes to `SessionService.reapplyShields()`, same as
        /// `ExitConfirm.goBackCTA`'s call site.
        ///
        /// 2026-08-31 founder: "Keep reclaiming" reserved for the two-card deck
        /// redesign (Tabs & Surfaces slice); label reverts until that screen is
        /// rebuilt. On the (then) current single-card screen it collided with
        /// the "Carry it forward" option's vocabulary. Reverted to the prior
        /// view-literal "Continue session" — the CopyBank routing itself stays
        /// (good hygiene), only the string reverts.
        ///
        /// 2026-09-01 UPDATE: the deck redesign shipped (Tabs & Surfaces
        /// Task 6) — see `keepReclaimingCardLabel` below, which claims the
        /// reservation this comment describes. This escape control stays
        /// exactly as it was: the deck replaced the two option cards, not
        /// this route, and "Continue session" no longer collides with
        /// anything ("Carry it forward" is now a swipe-deck card title, not
        /// an option-card label competing for the same word).
        ///
        /// 2026-09-01 §L.1: the All-Flows authority node for this screen
        /// (`node-fitnessExit.html`) does not draw this control at all —
        /// see the dated comment at `FitnessExitDecisionView.goBackButton`
        /// for the founder-pending disposition. The route and label stay
        /// exactly as shipped; nothing here changed.
        static let goBackLabel = "Continue session"

        /// The second `TitheSwipeDeck` card's title on the DECISION state
        /// (`FitnessExitDecisionView.optionCards`) — the EXISTING
        /// `.earnBack` mechanic (shields stay up, the earn-back polling
        /// loop starts via `SessionService.chooseFitnessEarnBack()`),
        /// relabeled. Claims the reservation `goBackLabel`'s 2026-08-31
        /// comment named. 2026-09-01, Tabs & Surfaces Task 6.
        static let keepReclaimingCardLabel = "Keep reclaiming"

        /// The first `TitheSwipeDeck` card's title — the `.carryForward`
        /// mechanic (`SessionService.chooseFitnessDebt()`).
        ///
        /// 2026-09-01 §L.1 CORRECTION: the Task 6 build shipped this card
        /// titled "Carry the gap forward" — a drift from BOTH the founder's
        /// own quoted ruling (`.planning/TABS-SURFACES-RECON-2026-08-31.md`:
        /// "Adopt Carry it forward / Keep reclaiming") and the All-Flows
        /// authority node (`node-fitnessExit.html` dc-tpl 167, the
        /// selected-card caption below the deck). Corrected to the exact
        /// ruling wording, visibly, per the engineering method's
        /// doc-vs-code rule — this is not a silent edit.
        static let carryItForwardCardLabel = "Carry it forward"

        /// The DECISION state's headline (`FitnessExitDecisionView
        /// .headerSection`) — the All-Flows authority node's own copy
        /// (`node-fitnessExit.html` dc-tpl 77, 38px statement weight).
        ///
        /// 2026-09-01 §L.1 CORRECTION: the Task 6 build shipped
        /// "Your session ended early." here — a raw, unpinned literal that
        /// never matched this node (the delta analysis in
        /// `scratchpad/all-flows-delta-sessionloop.md` found the node's
        /// headline "does not appear anywhere in this file"). Applies to
        /// the DECISION state only — the DISCHARGED state (founder ruling
        /// R1, a member with nothing outstanding) is a different screen the
        /// node does not depict, and keeps its prior headline unchanged.
        static let decisionHeadline = "How do you want to settle it?"

        /// The DECISION state's single filled CTA — the node's static
        /// "Continue" (`node-fitnessExit.html` dc-tpl 261), one label
        /// regardless of which card is selected.
        ///
        /// 2026-09-01 §L.1 CORRECTION: the Task 6 build shipped a DYNAMIC
        /// label ("Select an option" / "Carry it forward" / "Return to
        /// yourself") the node does not show — the node's button text never
        /// changes with selection. The DISABLED-until-selected safety
        /// invariant (`confirmButton.disabled(selectedOption == nil)`) is
        /// untouched by this correction: only the button's TEXT is now
        /// static, not whether it can be tapped.
        static let continueCTA = "Continue"
    }

    // ============================================================
    // conseqConfirm rebuild + the conseq* trio (Tabs & Surfaces Task 7,
    // register §L.1). Copy transcribed verbatim from the All-Flows
    // authority nodes (`node-conseqConfirm.html`, `node-conseqActive.html`,
    // `node-conseqCompleted.html`, `node-conseqExpired.html`), which
    // supersede the old prototype for these four screens per register §L.
    // `pendingEyebrow` ("Transfer pending", `Home` block above) and
    // `Obligation.watchingLine` ("Tithe is watching for it.") are reused
    // here rather than duplicated — both already match the conseqConfirm
    // node's eyebrow/sub verbatim.
    enum ConseqConfirm {
        /// TEMPLATE pin (`node-conseqConfirm.html` dc-tpl 77 — "$25 to
        /// American Red Cross." for defaults). `cause` is the member's own
        /// live selected charity name, never a fixed mock string (house §8
        /// rule, already enforced elsewhere in `ConsequenceConfirmationView`
        /// for `isCharityMethod`).
        static func headline(amount: Int, cause: String) -> String {
            "$\(amount) to \(cause)."
        }
    }

    /// The conseqActive/conseqCompleted/conseqExpired trio — one shared
    /// statement-screen grammar (Tabs & Surfaces Task 7 §L.1), Home's
    /// dedicated destination for a carried/settled fitness standing. Every
    /// value below is verbatim from its node; the figure/progress/window
    /// strings are NOT re-derived here — the destination screen receives
    /// them already computed, the exact same values `HomeStandingCard`
    /// shows on the summary card (`HomeView.carriedStanding`), so the two
    /// surfaces can never disagree about the same debt.
    enum ConseqStanding {
        /// Eyebrow shared by conseqActive/conseqExpired (`node-conseqActive
        /// .html`/`node-conseqExpired.html` dc-tpl 73) — same string
        /// `Home.carriedLabel` already pins for the summary card's corner
        /// tag; reused, not duplicated.
        static let carriedEyebrow = Home.carriedLabel

        /// conseqActive's headline, verbatim, non-templated — the node
        /// carries the same fixed sentence regardless of goal type or
        /// figures (`node-conseqActive.html` dc-tpl 79).
        static let activeHeadline = "The movement is open."

        /// conseqActive's sub-footnote, verbatim (`node-conseqActive.html`
        /// dc-tpl 258).
        static let activeFootnote = "Tithe reads this from Apple Health. Nothing is settled until the target is reached."

        /// conseqExpired's headline, verbatim, non-templated
        /// (`node-conseqExpired.html` dc-tpl 79).
        static let expiredHeadline = "The two days passed."

        /// conseqExpired's window label — replaces "N days remaining" once
        /// the carry-forward window has closed (`node-conseqExpired.html`
        /// dc-tpl 240, verbatim "Closed").
        static let expiredWindowClosed = "Closed"

        /// conseqExpired's footnote — TEMPLATE pin (`node-conseqExpired
        /// .html` dc-tpl 258, the recon's own worked example: "400 steps
        /// was not delivered. It stays on the record." for a 1,500-step
        /// goal broken at 1,100). This exact shape exists nowhere in
        /// shipped source before this task (delta analysis, `scratchpad/
        /// all-flows-delta-sessionloop.md`'s conseqExpired section) — new
        /// entry, not a reuse. "was" (not "were") is the node's own
        /// grammar, both OLD and NEW authority agree, and is kept verbatim
        /// rather than corrected — a paraphrase is a rulings violation, not
        /// a style choice, same discipline `WitnessConsent` holds.
        static func expiredFootnote(amount: String, unit: String) -> String {
            "\(amount) \(unit) was not delivered. It stays on the record."
        }

        /// conseqCompleted's headline — TEMPLATE pin (`node-conseqCompleted
        /// .html` dc-tpl 77, "1,500 steps delivered." for defaults). Same
        /// shape `HomeStanding.settled(line:)`'s own doc comment already
        /// names as its example value — this screen and that (currently
        /// unconstructed-in-production) card case share one vocabulary.
        static func completedHeadline(amount: String, unit: String) -> String {
            "\(amount) \(unit) delivered."
        }

        /// conseqCompleted's sub, verbatim, non-templated
        /// (`node-conseqCompleted.html` dc-tpl 81).
        static let completedSub = "Settled. Nothing is carried."

        /// The trio's one shared CTA (`node-conseqActive.html`/
        /// `node-conseqCompleted.html`/`node-conseqExpired.html` dc-tpl 261,
        /// all three "Done", byte-identical style strings).
        static let doneCTA = "Done"
    }

    // ============================================================
    // DebtSettleView (Tabs & Surfaces Task 4, spec §3 L-tier obDayTen). The
    // Day-10 destination — every settle path (Home's alert card + mini
    // settle-sheet, Settings' "Fitness balance… Settle" row) converges on
    // this screen. Copy transcribed verbatim from the authority node
    // (`node-obDebtSettle.html`, supersedes the old prototype node for this
    // screen per register §L). Kept as its OWN namespace rather than
    // reusing `FitnessExit`'s constants of the same shape — the two nodes
    // are independently authored, and sharing a constant would make an
    // obDebtSettle-only copy edit silently ripple into fitnessExit.
    enum DebtSettle {
        /// Headline (comp verbatim, `node-obDebtSettle.html` dc-tpl 77).
        static let headline = "Choose how to settle it."

        /// Card 0's title/caption (dc-tpl 167 selected-name caption,
        /// dc-tpl 165 first card). Value is NOT a constant — it is the
        /// live per-day carried figure (`DebtSettleView.carryForwardValue`).
        static let carryItForwardCardTitle = "Carry it forward"
        static let carryItForwardCardCaption = "Stays open. No deadline changes."

        /// Card 1's title/caption (dc-tpl 165 second card). J.1 relocates
        /// "Give instead" here from fitnessExit (Task 5's recon: it was
        /// never reachable on fitnessExit in the shipped app — build-23
        /// removed it before this task existed — so this is a NEW
        /// capability, not a moved one).
        static let giveInsteadCardTitle = "Give instead"
        static let giveInsteadCardCaption = "Settled now, to a cause of your choosing."

        /// The single filled CTA (dc-tpl 261, comp verbatim) — one label
        /// regardless of which card is selected, same disabled-until-
        /// selected invariant `FitnessExit.continueCTA`'s screen uses.
        static let continueCTA = "Continue"

        /// 2026-09-01, Task 4. "Give instead" cannot execute a real
        /// settlement yet: Task 5 (the J.1 charity re-route diff) is
        /// FOUNDER-APPROVAL-GATED and not wired — no code path converts a
        /// `FitnessDebt` into a money `ConsequenceRecord` anywhere in this
        /// codebase (Task 5's recon), and the dollar FIGURE itself is an
        /// OPEN founder question there (a fixed reused stake vs a
        /// steps-to-dollars rate — neither chosen). This notice states
        /// exactly what is true — a feature is incomplete — makes no
        /// money-movement promise, and hands back a working alternative in
        /// the same breath (J.1's exact instruction: no dead end while
        /// Task 5 sits unapproved).
        static let giveInsteadInterimNotice = "Settling this by giving to a cause is being finalized. Carry it forward keeps it open with no deadline change."

        /// The interim notice's own way back — same effect as picking
        /// "Carry it forward" on the deck (`DebtSettleView.performCarryForward`):
        /// no mutation, dismiss.
        static let carryItForwardFromNoticeCTA = "Carry it forward"

        // ── Mini settle-sheet (comp: `settleSheetOpen`, `Tithe Tabs.dc.html`
        // dc-tpl 951-971) ─────────────────────────────────────────────────
        // A SINGLE `settle` handler in the comp opens this SAME sheet from
        // BOTH the Home alert card's tap AND Settings' "Fitness balance…
        // Settle" row — verified at `Tithe Tabs.dc.html:1393`
        // (`settle: () => this.setState({ settleOpen: true })`, bound to
        // both onClick sites). Only "Settle another way" proceeds to this
        // screen's full deck; "Keep it accruing" dismisses with no state
        // change, per that button's own comp caption below.

        /// "{{ carriedRemaining }} is open." (dc-tpl 958, comp verbatim
        /// template). `remaining` is the SAME movement phrase
        /// `DebtSettleView.carryForwardValue`/`HomeStanding.alert` use.
        static func miniSheetHeadline(remaining: String) -> String {
            "\(remaining) is open."
        }

        static let keepAccruingTitle = "Keep it accruing"
        static let keepAccruingCaption = "Nothing changes. It stays open."
        static let settleAnotherWayTitle = "Settle another way"
        static let settleAnotherWayCaption = "Choose how, settled now."
    }

    // ============================================================
    // Verbatim-locked against spec §4.8 (`.planning/specs/2026-08-29-core-loop-
    // rebuild-design.md`, Task 11) — sessionComplete ("Reclaimed in full"),
    // `SessionCompleteView.body` for `SessionService.phase == .completed`.
    // D10 register applies (see `SetTerms`'s header above) — "window" doubly
    // so: this task's own vocabulary-completion pass (spec §5) purges the
    // last two member-facing uses of that word, and `expiredFallback` below
    // is one of the two. Swept in `CoreLoopCopyTests`.
    //
    // `headline(duration:)` and `sub` lock ONLY the `.completed` variant —
    // the other three terminals this same screen renders (`.earlyExit` /
    // `.fitnessConsequenceCompleted` / `.fitnessConsequenceExpired`) keep
    // their existing, already-reviewed copy authored inline in
    // `SessionCompleteView`'s own switches (`Cleared.` / `Carried.` /
    // `Your tithe\nis due.` and their detail lines) — unchanged by this task,
    // per the brief's "body replaced, file reused... service wiring kept."
    //
    // `expiredFallback` and the Screen Time permission line
    // (`CopyBank.ScreenTimeFailure.cancelledHeadline`, above) are the LAST
    // two member-facing "window" strings (spec §5) — both controller drafts;
    // founder may reword at the pre-merge gate, pins updated then.
    // pending review
    enum SessionComplete {
        /// TEMPLATE pin (spec §4.8, verbatim) — `duration` is the session's
        /// own `TitheType.fmtDur`-formatted elapsed time, never a fixed
        /// example string (spec §8).
        static func headline(duration: String) -> String {
            "\(duration) reclaimed."
        }

        /// The screen's one sub line (spec §4.8, verbatim) — `.completed` only.
        static let sub = "Finished on its own. Nothing is due."

        /// CTA (spec §4.8) — routes to `SessionService.returnToIdle()`, the
        /// same dismiss path the prior "Return" button called.
        static let doneCTA = "Done"

        /// The `.fitnessConsequenceExpired` no-debt fallback (spec §5
        /// vocabulary completion) — replaces "The window closed. The gap
        /// carries forward." ¹Controller draft; founder may reword at the
        /// pre-merge gate — pin updated then.
        static let expiredFallback = "The time closed. The gap carries forward." // pending review¹
    }

}
