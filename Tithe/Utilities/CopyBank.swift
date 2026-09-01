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

        /// Onboarding Redesign Task 8 — the re-authorization GATE's own
        /// headline/sub, transcribed verbatim from the 'gateScreenTime' node
        /// (`Tithe Prototype.dc.html`: `headline: 'Screen Time access was
        /// turned off.', sub: 'Tithe needs Screen Time access to shield your
        /// time. Nothing is shielded until it is back on.'`).
        ///
        /// Deliberately NOT folded into `headline`/`body` above: those two
        /// also back `ScreenTimeFailure.alertMessage(for: .explain)`, which
        /// `SessionSetupView` renders as its OWN permission alert before a
        /// session starts (`FocusAuthorizationFailureSeamTests.
        /// testAlertMessageStatesTheNeedBeforeAnyAttempt` pins that exact
        /// reuse). That is a different moment ("why Tithe needs this before
        /// you begin") from this gate's ("access was turned off, nothing is
        /// shielded right now") — reusing the shared pair would have quietly
        /// reworded SessionSetupView's alert as a side effect of this task's
        /// restyle, a surface this task's brief does not name. A second pair
        /// keeps the two apart; `ReAuthorizationModalView` reads these, not
        /// `headline`/`body`.
        static let reauthorizeHeadline = "Screen Time access was turned off."
        static let reauthorizeSub = "Tithe needs Screen Time access to shield your time. Nothing is shielded until it is back on."

        /// WIRING-FLAG (task-8-report.md carries the full note): the node's
        /// own CTA for this gate is "Open Settings" and it offers a
        /// `secondaryLabel: 'Not now'` escape. Neither is adopted here.
        /// "Open Settings" is not used as this gate's PRIMARY label because
        /// the primary button's actual wiring calls
        /// `focusAuthService.requestAuthorization()` — a system
        /// re-authorization prompt, not Settings — and reusing the node's
        /// label on that action would mislabel it; `enableCTA` above
        /// ("Enable Access") stays the primary label, `openSettingsCTA`
        /// stays reserved for the failure-path button that genuinely opens
        /// Settings. "Not now" is not implemented at all: this gate is a
        /// documented BLOCKING modal (`ReAuthorizationModalView`'s own file
        /// header, `.interactiveDismissDisabled()` at its `fullScreenCover`
        /// call site in `TitheApp.swift`) guarding the 3-strike membership-
        /// revocation system — wiring a dismiss affordance would be new
        /// behavior, not a restyle, and is out of this task's scope.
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
        static let unreadable = "We can't read your tithe history right now."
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

        static let outstandingInstruction = "Complete the transfer you set."

        // Transfer pending (comp `hsPending`, spec §8.9 — the one eyebrow
        // that earns its space).
        static let pendingEyebrow = "Transfer pending"
        static let viewDetailsCTA = "View details"

        // Transfer settled (comp `hsSettled`, spec §8.10 — recedes, no
        // celebration).
        static let settledLabel = "Settled"

        // Shield failure (comp `hsFailure`, §8.22 Repair). Headline/body come
        // from `ScreenTimeFailure` at wiring time; this is the hero's CTA.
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

        // Reveal — RESOLVED, Onboarding Redesign Task 11 (OB-1's three-way
        // reveal-copy note: spec §2 "Reveal copy: founder/CMO/designer
        // three-way reconciliation happens AT PLAN REVIEW of this slice —
        // both existing locks are on the table"). Three readings sat on the
        // table at this task's start:
        //   1. The node itself (`Tithe Prototype.dc.html`, case
        //      'startingSchedule'): headline "Your schedule.", sub "A
        //      draft, based on what you told us. Change anything now or
        //      later.", CTAs "Looks right" / "Start from nothing".
        //   2. The shipped CMO lock (`.planning/features/starting-
        //      schedule.md` "Locked reveal copy"): headline "a place to
        //      start.", sub "this schedule is built from what you told us.
        //      it's not a goal. adjust it until it's yours.", CTA "Make it
        //      mine".
        //   3. That same CMO ruling's own "stripped alternative" sub:
        //      "built from your answers. edit freely." (headline/CTA
        //      unspecified for this reading — it only ever named an
        //      alternate SUB line).
        // RESOLUTION (this task, reading 1 wins): OB-1's own ruling
        // sentence already names "the REVEAL re-skinned to the node's
        // grammar (fact rows, CTAs 'Looks right' / 'Start from nothing')"
        // as settled, non-negotiable brief language — the CTAs are the
        // node's, verbatim, not up for reconciliation. Splicing a
        // CMO-authored headline/sub (reading 2 or 3) onto node-authored
        // CTAs would leave the one screen speaking in two different
        // registers depending on which line the eye lands on first; the
        // node's headline/sub adopt cleanly instead, keeping the whole
        // reveal beat one voice. Readings 2/3 are not discarded framing —
        // the CMO rulings they sit under (self-report only, never
        // "recommend/suggest", "considered starting point" — this file's
        // own header, `.planning/features/starting-schedule.md`) are
        // untouched; only the LITERAL strings move to the node's wording.
        // Controller reviews this call at task review (task-11-report.md).
        static let revealHeadline = "Your schedule."
        static let revealSupporting = "A draft, based on what you told us. Change anything now or later."
        static let revealAccept = "Looks right"
        static let revealSecondary = "Start from nothing"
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

        // Schedule tab permission banner (UI spec §19.3) — the SAME
        // condition as the denied sheet above (sync is on, OS-level access
        // has since been revoked), stated for the tab surface. A BANNER
        // above the working board, not a takeover (reviewer ruling: the tab
        // renders SwiftData schedules, and calendar access governs a
        // different feature). ONE copy source: the banner's title is
        // `deniedTitle` and its action is `deniedPrimary`, shared with the
        // sheet; only this body line is tab-specific. The comp (Tithe
        // Tabs.dc.html, calBlocked) says "Tithe needs calendar access to
        // shield your events." — our mechanic starts sessions from events
        // rather than shielding the events themselves, so the line states
        // what actually stops.
        // pending review

        /// Schedule tab permission-banner body — condition, then BOTH paths
        /// out: allow access again, or turn the sync off if the revocation
        /// was deliberate (the member who revoked on purpose needs a stated
        /// exit, not a permanent banner). Never blaming, never pleading.
        /// "Sync with Calendar" is `syncToggleLabel` verbatim; "Tithe's
        /// Settings" because "iPhone Settings" is already claimed earlier in
        /// the sentence.
        static let scheduleTabDeniedBody = "Calendar sync is on, but calendar access is off in iPhone Settings. Sessions from your calendar can't start until it's allowed again — or turn off Sync with Calendar in Tithe's Settings."

        // Session history — witness register, no celebration.
        // pending review

        /// One-line source attribution in the expanded session detail for
        /// sessions with source == .calendar.
        static let historySourceLine = "Started from your calendar."
    }

    // MARK: - Schedule Tab States
    //
    // ScheduleMonthView's three-state register (UI spec §19: unreadable >
    // empty > normal; the comp's fourth state, permission-needed, demoted
    // to a banner over the working board — reviewer ruling, copy in
    // `CalendarSync` above). `empty` and `unreadable` are two DIFFERENT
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
        /// rebuilt. On the current single-card screen it collided with the
        /// "Carry it forward" option's vocabulary. Reverted to the prior
        /// view-literal "Continue session" — the CopyBank routing itself stays
        /// (good hygiene), only the string reverts.
        static let goBackLabel = "Continue session"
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

    // ============================================================
    // Screen6C_YourTithe's headline (Onboarding Redesign, Task 1 — the
    // recorded miss). The shipped headline was the pre-redesign "Here's the
    // deal.", never routed through CopyBank; feedback.md's locked vocabulary
    // model (Aug 28) replaces it with "Your Tithe." — the review-screen
    // headline for the chosen value (design-law.md "Vocabulary (canonical)":
    // "'Your tithe' for the chosen value / review screens"), spec §3 quotes
    // the capitalized member-facing form. Verbatim per spec §3 (locked copy
    // adoption) — pinned in OnboardingRedesignCopyTests.
    // pending review
    enum YourTithe {
        static let headline = "Your Tithe."
    }

    // ============================================================
    // Onboarding Redesign, Task 4 — the thesis/problem/tagline statement
    // trio (spec §3 "Locked copy adoption", verbatim from
    // `Tithe Prototype.dc.html`'s `thesis`/`problem`/`tagline` node objects,
    // cross-checked against the recon doc's "Key per-screen locked copy").
    // All three share the node family's own CTA, "Continue".
    //
    // thesis DROPS the shipped screen's extra sub ("For once, you get to
    // set it.") and eyebrow ("No account needed yet.") — neither exists on
    // the node, which carries only a headline and a CTA (spec §3: "thesis
    // drops the shipped extra sub/eyebrow"). The shipped CTA "Begin" is
    // also replaced — the node's own thesis CTA is "Continue", matching
    // problem/tagline and the shared statement grammar.
    //
    // problem GAINS a true sub line. The shipped screen ran two
    // headline-register lines with no distinct sub at all
    // ("Every app on your phone was designed by someone" / "who knows
    // exactly what your attention is worth."); the node instead carries
    // ONE headline plus a separate sub-register line (spec §3: "problem
    // gains its sub line").
    //
    // tagline's headline was already verbatim-correct on the shipped
    // screen (spec §3: "tagline headline already matches") — only the
    // CTA/structure move onto the shared scaffold, the string itself is
    // unchanged.
    // pending review
    enum Thesis {
        static let headline = "Your attention has a price."
        static let cta = "Continue"
    }

    enum Problem {
        static let headline = "Every app was designed by someone who profits when you stay."
        static let sub = "They set the price. You have been paying it."
        static let cta = "Continue"
    }

    enum Tagline {
        static let headline = "With Tithe, you get to set the price."
        static let cta = "Continue"
    }

    // ============================================================
    // Onboarding Redesign, Task 5 — howItWorks / pathConcrete / theDeal
    // (spec §3/§4, verbatim from `Tithe Prototype.dc.html`'s 'howItWorks' /
    // 'pathConcrete' / 'theDeal' node objects).
    //
    // howItWorks is PATH-AGNOSTIC by design (spec §7 refusal: "no screen
    // teaches path names before the fork" — `.redirect` runs AFTER this
    // screen in the sequence table, `OnboardingState.swift`). The shipped
    // screen violated this (its three SilverCard rows named Save/Move/Give,
    // one per `TitheMethod`) — replaced here with the node's own three
    // numbered, path-agnostic steps. Pinned by
    // `HowItWorksPathConcreteYourTitheCopyTests.testHowItWorksNeverNamesAPath`.
    enum HowItWorks {
        static let headline = "How it works."
        static let step1 = "You choose the time you want back, and which apps it shields."
        static let step2 = "Step away early and your Tithe moves."
        static let step3 = "It goes where you decided, not back to the feed."
        static let cta = "Continue"
    }

    // pathConcrete: ONE fixed headline plus a method-aware sub — replaces
    // the shipped screen's four-line, per-method body-copy block. A pure
    // function (same posture as `CopyBank.CommitReview.setValueMoney(amount:)`)
    // so all three paths are unit-testable without a render pass. `.none` is
    // defensive only: `state.selectedMethod` is set on `.redirect` (the
    // fork, immediately before this screen), whose own Continue CTA stays
    // disabled until a method is chosen (`Screen6_Redirect.swift`:
    // `isEnabled: state.selectedMethod != nil`) — this screen never actually
    // renders the nil branch in the shipped flow.
    enum PathConcrete {
        static let headline = "Nothing is lost."
        static let cta = "Continue"

        static func sub(for method: TitheMethod?) -> String {
            switch method {
            case .future:
                return "Twenty-five dollars leaves the feed and lands in your savings."
            case .wellbeing:
                return "Step away early and the time is repaid in movement."
            case .cause:
                return "Twenty-five dollars goes to the cause you name."
            case .none:
                return sub(for: .future)
            }
        }
    }

    // ============================================================
    // Onboarding Redesign, Task 6 — the fork (spec §2 OB-3, §3; verbatim
    // from `Tithe Prototype.dc.html`'s 'fork' node object and the recon
    // doc's own locked-copy line, "fork: ... over woman-lamb-ledge").
    //
    // OB-3: cells OVER photograph — NOT the shared `StatementScreen`
    // scaffold (that file's own file-header refusal: "a screen with a
    // genuinely different grammar... does NOT force itself through this
    // type"). The node's own `stmt` derivation still applies to the
    // headline/sub pair (`dark && !hasBlock && !!d.headline`, `pathCells`
    // does not count toward `hasBlock`), so `headline`/`sub` render through
    // the SAME `StatementHeadline`/`StatementSub` every sibling statement
    // screen uses — only the three `pathCells` beneath them, and the
    // content's own anchor (`contentTop: '300px'`, not the shared
    // `Thirds.lower`/583px — more content above the CTA than any sibling
    // statement screen carries), are genuinely this screen's own.
    //
    // Cell NAMES reuse `CopyBank.Redesign.Onboarding.redirectLabel(for:)` —
    // the SAME "Future"/"Fitness"/"Philanthropy" vocabulary
    // `CommitPathsView`/`MethodSwitcherSheet` already use — rather than a
    // fourth hand-authored copy of the same three words. Cell LINES are
    // this node's own locked copy, used nowhere else, so they get their own
    // home here.
    //
    // Order: Future -> Fitness -> Philanthropy — R3 (`RedirectOrderTests`),
    // the same ruling every other surface carrying this triplet follows.
    enum Fork {
        static let headline = "What do you value?"
        static let sub = "This sets where your Tithe goes. You can change it later."
        static let cta = "Continue"

        static func line(for method: TitheMethod) -> String {
            switch method {
            case .future:
                return "Your Tithe invests into your own financial future."
            case .wellbeing:
                return "Your Tithe is repaid in movement."
            case .cause:
                return "Your Tithe goes to a worthy cause."
            }
        }
    }

    // ============================================================
    // Onboarding Redesign, Task 7 — the audit flow restyle + the WANTS
    // question (spec §2 items 2/(carried), §3, §4 item 2). Node verbatim
    // (`Tithe Prototype.dc.html`, cases 'auditIntro'/'auditPlatforms'/
    // 'auditRatings'/'auditCommitments'/'auditNoted').
    //
    // RATE_OPTS RULING (this task's step (a) recon — see task-7-report.md
    // for the full evidence): the node's `auditRatings` case carries a
    // GENUINELY DIFFERENT rating model than the shipped one — RATE_OPTS
    // (`[['worth','Worth it'],['unsure','Not sure'],['no','Not worth it']]`)
    // is a single 3-option pick PER PLATFORM, replacing the shipped 4
    // statements each rated on a 4-option Never/Rarely/Sometimes/Often
    // scale (`AuditContent.statements`/`.ratingOptions`, `AuditResult.
    // ratings: [String: [Int]]`). RULING: KEEP the shipped ratings ENGINE
    // unchanged this task — adopt only the node's locked HEADLINE ("What
    // did it give back?") for the restyle. Reasons: (1) this task's own
    // brief authorizes exactly ONE additive model change — `AuditResult.
    // wants: [String]` — and does not extend that authorization to
    // `ratings`; (2) swapping the per-statement array model for a
    // per-platform single pick is a data-model rewrite of a persisted
    // field, the same "engine change, not restyle" shape the Fitness rail
    // got its own dedicated reconnaissance task for (spec §2 OB-2) rather
    // than folding into a restyle task. Deferred to a future task, not
    // silently adopted and not silently dropped from the record.
    //
    // CORRECTION (2026-08-31, Task 13, register K.5): that future task
    // arrived. The ratings STEP now renders the node's single-pick capsule
    // UI (`verdictWorthIt`/`verdictNotSure`/`verdictNotWorthIt` below,
    // persisted additively as `AuditResult.platformVerdicts`) — the
    // shipped 4-statement ENGINE this comment describes (`AuditContent.
    // statements`/`.ratingOptions`, `AuditDarkSegmentedRating`, `AuditResult
    // .ratings`) is RETAINED exactly as written above, unrendered by any
    // step in this file, reserved for a future Clarity diagnostic per the
    // task's own spec line ("moves to a future Clarity diagnostic —
    // retained in the model, nothing deleted"). See `AuditFlowView.swift`'s
    // `ratingsStep` doc comment for the wiring.
    enum Audit {
        static let introHeadline = "Before you set your Tithe, an audit."
        static let introSub = "Four questions about where your attention already goes."
        static let introCTA = "Begin"
        static let introSkip = "Skip the audit"

        static let platformsHeadline = "Which of these takes the most?"
        static let platformsSub = "All that apply."

        /// RATE_OPTS ruling above — headline only, engine unchanged.
        static let ratingsHeadline = "What did it give back?"

        /// Ratings capsule labels (Task 13, register K.5) — node verbatim,
        /// the RATE_OPTS constant's own label half (`Tithe Prototype.
        /// dc.html`: `[['worth','Worth it'],['unsure','Not sure'],
        /// ['no','Not worth it']]`). The internal codes `AuditFlowView`
        /// persists (`AuditVerdict.worthIt`/`.notSure`/`.notWorthIt`) are
        /// this task's OWN encoding, chosen for clarity in `AuditResult.
        /// platformVerdicts` — never the node's own 'worth'/'unsure'/'no'
        /// codes, which stay inside the prototype and never reach this app.
        static let verdictWorthIt = "Worth it"
        static let verdictNotSure = "Not sure"
        static let verdictNotWorthIt = "Not worth it"

        static let wantsHeadline = "What do you want back?"
        static let wantsSub = "All that apply."

        static let notedHeadline = "Noted."
        /// The tail every noted sub carries, with or without an echo
        /// prefix — `AuditFlowView.notedEchoLine(for:)` prepends the echo
        /// only when `wants` is non-empty (spec §3: "neutral line on skip").
        static let notedNeutralSub = "Nothing is set yet. You set your own Tithe."

        static let cta = "Continue"
        static let skip = "Skip for now"
    }

    // ============================================================
    // Onboarding Redesign, Task 8 — appSelection copy + chrome to node
    // (spec §2 "(carried)": "appSelection keeps the real FamilyActivityPicker
    // (platform-correct divergence)"; spec §3: "appSelection: 'What gets
    // shielded.' + 'These apps close while you reclaim.'"). Node verbatim
    // (`Tithe Prototype.dc.html`, case 'appSelection').
    //
    // The node's own `choices`/`footnote` grammar (a curated in-app
    // checklist of named apps — 'Instagram','TikTok','X', etc., APPS
    // constant) is NOT adopted: `Screen8_AppSelection.swift`'s file header
    // and this task's brief both carry the prior ruling that the real
    // system `FamilyActivityPicker` stands as the enforcement surface (a
    // custom grid cannot block apps). Only the headline/sub are locked
    // copy; the picker's own CTA ("Choose apps"), "Edit selection", and the
    // post-picker "Set." confirmation beat stay screen-local literals — the
    // "Set." beat is explicitly flagged CMO copy, not node-sourced.
    enum AppSelection {
        static let askHeadline = "What gets shielded."
        static let askSub = "These apps close while you reclaim."
    }

    // ============================================================
    // Onboarding Redesign, Task 9 — Future + Philanthropy rails to node
    // grammar (spec §3: "Future rail: 'Set your Tithe.' / 'Where does your
    // Tithe go?' / 'Which account does it leave from?'" and "Philanthropy:
    // 'Which cause?'").
    //
    // AMOUNT SCREEN — DATED CORRECTION, Task 17 §L.1(a), 2026-09-01: the
    // paragraph immediately below (Task 9, 2026-08-31) recorded that
    // `Screen9_Amount.swift` carried a dated, reasoned founder ruling
    // (2026-07-31, in the screen's own file header) replacing spec §3's
    // "Set your Tithe." with "What's it worth?" for this beat, and that the
    // question of whether Task 9's own restyle-only hard constraint
    // reopened that ruling was left for founder review rather than
    // silently decided. The register's 2026-09-01 corrections drop
    // (§L.1's own interpretation ruling) re-confirms `node-amountFuture
    // .html`/`node-amountCause.html` with no carve-out for this screen —
    // closing that open loop in favor of the node's headline/sub pair.
    // Screen9_Amount.swift now renders `OnboardingRedesignAmount.headline`/
    // `.sub` (below) instead of the 2026-07-31 literals; that screen's own
    // file header carries the matching dated correction. FOUNDER VETO
    // WINDOW OPEN on this exact point (same posture as
    // `OnboardingRedesignPaywall.startTrialCTA`'s veto-pending note below):
    // the pin that guarded the 2026-07-31 ruling (`FuturePhilanthropyRails
    // CopyTests.testAmountScreenHeadlineIsUnchangedByTheRestyle`) is
    // retargeted, not deleted, to guard THIS pair instead, so a veto is a
    // one-string swap back, not an archaeology exercise. The original
    // paragraph is left below, unedited, as the record of the ruling this
    // correction supersedes.
    //
    // AMOUNT SCREEN, DELIBERATELY NOT HERE (original Task 9 record, now
    // superseded — see the dated correction immediately above): spec §3's
    // "Set your Tithe." is the node's own label for the money-moment beat,
    // but `Screen9_Amount.swift` carries a dated, reasoned founder ruling
    // (2026-07-31, in the screen's own file header) that replaced exactly
    // that line with "What's it worth?" and explains — twice — why it does
    // not belong on this screen or on `Screen9B_LinkAccounts.swift` either.
    // This task's own hard constraint reads "Screen9_Amount gets the 'Set
    // your Tithe.' visual treatment ONLY" (restyle scope, not a copy
    // instruction): resolved in favor of the code's standing ruling —
    // Screen9_Amount is restyled onto the suede token family below, its
    // headline/sub text is untouched, and a regression pin protects the
    // ruling from a future silent overwrite. Flagged for founder review in
    // the task report rather than silently decided either way.
    //
    // The two remaining Future rail headlines map onto Screen9B_LinkAccounts'
    // first two steps in on-screen order: `destinationHeadline` is the
    // `.chooseDestination` step (was "Where does your tithe go?" — a
    // capitalization violation on top of being a pre-redesign literal);
    // `sourceHeadline` is the `.linkChecking` step (was "Link your checking
    // account.", now the node's own question). `sourceSub`/
    // `destinationLinkSub` are NOT node-sourced (no bundle access this task
    // — see task-9-report.md) — they keep their shipped content and only
    // fix the capitalization-law violation ("Tithe" the value noun,
    // spec §6) each already carried.
    enum FutureRail {
        static let destinationHeadline = "Where does your Tithe go?"
        static let destinationSub = "Choose where your money redirects when focus breaks."

        static let sourceHeadline = "Which account does it leave from?"

        /// Task 17 §L.1(c), 2026-09-01 — retargeted to `node-linkChecking
        /// .html`'s (`data-dc-tpl="81"`) verbatim credentials-reassurance
        /// line, superseding the shipped "This is where your Tithe is
        /// drawn from when you break focus early." (a Task 9 placeholder —
        /// that task's own header comment above notes `sourceSub` was "NOT
        /// node-sourced (no bundle access this task)"; the node is now
        /// available and this is a straight string swap). String-only —
        /// the real Plaid Link flow (money-path, hard gate) on
        /// `Screen9B_LinkAccounts.swift:189-211` is untouched.
        static let sourceSub = "You will sign in with your bank. Tithe never sees your credentials."

        static let destinationLinkSub = "This is where your Tithe lands when you break focus early."
    }

    // ============================================================
    // Onboarding Redesign, Task 17 §L.1(a), 2026-09-01 — Screen9_Amount's
    // headline/sub, moved off raw literals into a named CopyBank surface
    // (matching every sibling screen's convention) as part of retargeting
    // the 2026-07-31 founder ruling. Verbatim `node-amountFuture.html` /
    // `node-amountCause.html` (byte-identical, `data-dc-tpl="79"`/`"81"`).
    // See the dated correction in the `FutureRail` header comment above for
    // the full ruling history — founder veto window open on this exact
    // point.
    enum OnboardingRedesignAmount {
        static let headline = "Set your Tithe."
        static let sub = "What is this time worth to you? Choose the amount that moves if you end early."
    }

    // ============================================================
    // Onboarding Redesign, Task 9 — Philanthropy rail (spec §3: "Which
    // cause?"). Screen9C_CharityPicker (Screen6_Redirect.swift) — the
    // headline replaces the shipped "Choose your cause."; the sub keeps its
    // shipped content and fixes the same capitalization-law violation as
    // FutureRail's subs. `MethodSwitcherSheet`'s own copy in the same file
    // is a DIFFERENT screen (Settings' method row, not the onboarding
    // charity picker this task's brief names) and carries its own
    // lowercase-"tithe" instance, left unfixed here — out of this task's
    // file scope, flagged in task-9-report.md rather than patched inline.
    enum Philanthropy {
        static let headline = "Which cause?"
        static let sub = "When focus breaks, this is who your Tithe goes to. You can change it anytime in Settings."
    }

    // ============================================================
    // Onboarding Redesign, Task 10 — fitness rail single-unit model (OB-2).
    // `Screen11_FitnessConfig` splits into two internally-navigated steps
    // (controller ruling R-T10-2: one `OnboardingScreen` case, no routing-
    // spine change — task-10-recon.md §5) — fitGoal "How do you want it
    // measured?" (single-select of steps/calories/minutes/workouts) then
    // fitTarget "How much?" (unit-appropriate range, `FitnessGoalPolicy
    // .range(for:)`). Node-sourced per spec OB-2. Per-unit button labels
    // reuse `CopyBank.SetTerms.unitSteps`/`unitCalories`/`unitMinutes`/
    // `unitWorkouts` (already pinned by `CoreLoopCopyTests`) rather than
    // duplicating them here.
    enum FitnessConfig {
        static let goalHeadline = "How do you want it measured?"
        static let goalSub = "Pick the one your body already tracks."
        static let targetHeadline = "How much?"

        /// Task 17 §L.1(b), 2026-09-01 — `node-fitTarget.html`
        /// (`data-dc-tpl="81"`), verbatim. Renders ALONGSIDE
        /// `changeableNote` below, not in place of it: this line covers the
        /// consequence fact (what moves if the member steps away early);
        /// `changeableNote` covers a different, real fact (the target is
        /// editable later) that this line does not state and that renders
        /// nowhere else on this screen. The node's sub text rendered
        /// nowhere on this screen before this task — an oversight per the
        /// delta report, no prior dated ruling covered it.
        static let targetSub = "This is what is carried if you step away early."

        static let changeableNote = "Changeable in Settings."
    }

    // ============================================================
    // Onboarding Redesign, Task 11 — celebration statement (OB-1's dynamic
    // hour, OB-4's brand-reserved-line removal; spec §2, §3, §4 item 4).
    //
    // celebration is one of the eight photo-statement nodes (spec §4 item
    // 1) — rebuilt on the shared `StatementScreen` scaffold via
    // `celebrationBackdrop`, replacing the shipped sky-ground "Welcome." +
    // method-aware stake summary + "Everything is set. Take your Tithe." +
    // "Begin" layout entirely. Node verbatim (`Tithe Prototype.dc.html`,
    // case 'celebration'): headline "Your time is your own again.", dynamic
    // sub "You start reclaiming tomorrow at {hour}." derived from the
    // accepted starting-schedule draft's earliest block
    // (`StartingScheduleBuilder.earliestStartHour(in:)`), CTA "Enter Tithe".
    //
    // OB-4: the shipped "Everything is set. Take your Tithe." line is
    // REMOVED — "Take your Tithe" is a brand-reserved phrase held for a
    // different surface (feedback.md:171; spec OB-4: "celebration's 'Take
    // your Tithe.' line is REPLACED... the line above the CTA drops or uses
    // the node's own copy"). The node carries no line above the CTA besides
    // the dynamic reclaim sub — nothing textual replaces it; the line
    // drops, it is not substituted with new invented copy.
    enum Celebration {
        static let headline = "Your time is your own again."
        static let cta = "Enter Tithe"

        /// The dynamic reclaim line — PURE (Task 11's named mutant target:
        /// hardcoding this to always read "at 7" must die against a
        /// non-7 derived hour). `startHour24` is the accepted
        /// starting-schedule draft's earliest block's 24-hour start hour
        /// (`StartingScheduleBuilder.earliestStartHour(in:)`), or `nil`
        /// when the member chose "Start from nothing" at the reveal — no
        /// draft was ever accepted, so there is no real time to report.
        /// Returns `nil` in that case rather than fabricate one; the
        /// caller (`Screen14_Celebration`) omits the sub line entirely —
        /// the same "never suggest/recommend, state only what's true"
        /// discipline the starting-schedule feature's CMO rulings hold
        /// throughout (`.planning/features/starting-schedule.md`).
        ///
        /// Formats to a bare 12-hour number, no minutes, no AM/PM suffix —
        /// the node's own literal ("at 7") carries neither.
        static func reclaimLine(startHour24: Int?) -> String? {
            guard let startHour24 else { return nil }
            let hour12 = startHour24 % 12 == 0 ? 12 : startHour24 % 12
            return "You start reclaiming tomorrow at \(hour12)."
        }
    }

    // ============================================================
    // Onboarding Redesign, Task 16 — paywall to node's two-card grammar
    // (§L.1, `node-paywall.html`). NOT `CopyBank.Paywall` above (line 1637)
    // — that block belongs to the separate, unshipped "Bright Studios
    // Redesign — DEFERRED" section (this file's own MARK at line ~1308) and
    // is out of this task's scope.
    //
    // Headline and card copy below are node-verbatim
    // (`Screen13_Paywall.swift`'s own `planCard(...)` calls read
    // `annualProduct?.displayPrice ?? SubscriptionService.fallbackAnnualPrice`
    // for the actual price text — the node's own card-price numerals are the
    // export tool's own placeholder text, never adopted as a literal here or
    // at the call site; live StoreKit pricing is the only source of a price
    // string on this screen).
    //
    // The node's own short footnote ("Nothing is charged for fourteen days.
    // Cancel any time before then.") is DELIBERATELY NOT a constant here —
    // OB-4 separately protects the shipped dynamic compliance disclosure
    // (`Screen13_Paywall.finePrintText`, timing/amount/cancellation-path)
    // as a standing ruling, and the node's own line states neither the
    // price nor the recurring period, reading as placeholder/editorial
    // copy rather than a considered compliance substitution. Judgment call,
    // documented here (2026-09-01, §L.1): the dynamic `finePrintText`
    // renders unchanged; this enum carries no `footnote` constant to adopt
    // instead.
    enum OnboardingRedesignPaywall {
        static let headline = "Fourteen days, then you decide."

        static let annualTitle = "Annual"
        static let annualDetail = "$6.67 a month, billed yearly"
        static let monthlyTitle = "Monthly"
        static let monthlyDetail = "Billed every month"

        /// FOUNDER VETO PENDING (register §L.1, dated 2026-09-01) —
        /// `node-paywall.html` (`data-dc-tpl="261"`) renders "Start the
        /// trial". OB-4 (register, 2026-08-31) separately ruled the shipped
        /// "begin the practice" STANDS as a documented exception; §L.1's
        /// 2026-09-01 corrections drop re-confirms this exact node with no
        /// carve-out, which reads as superseding that exception. Built to
        /// the node per §L.1's own instruction ("ensure only those designs
        /// are used") — NOT a silently-settled call. A founder veto on this
        /// exact point reverts this ONE line to "begin the practice"; it
        /// does not require re-touching any other part of this task.
        static let startTrialCTA = "Start the trial"
    }

}

// ============================================================
// Onboarding Redesign, Task 5 — theDeal's fact-cell triplet (spec §3/§4,
// commitReview row-cell precedent — `CommitReviewView.swift`'s
// `factCellCard`/`FactCell`, `Tithe/Components/CoreLoopControls.swift`).
// Extends `CopyBank.YourTithe` (Task 1's headline pin, UNTOUCHED above)
// rather than editing that block, so the recorded-miss fix stays exactly as
// it shipped. Node verbatim (`Tithe Prototype.dc.html`, case 'theDeal'):
// method-aware, three cells per path. `.none` defensive-only, same
// rationale as `CopyBank.PathConcrete.sub(for:)` above (the fork's Continue
// CTA gates on a non-nil method before this screen is ever reached).
//
// The "$25" figure is the node's own ILLUSTRATIVE example, not the member's
// live `titheAmount` — unlike `CommitReviewView` (which renders during an
// actual session, after the member has set their real amount), theDeal sits
// BEFORE the `.amount` screen in the sequence table (`OnboardingState.swift`),
// so there is no real member value to show yet.
extension CopyBank.YourTithe {

    static let cta = "Continue"

    struct FactCellCopy: Equatable {
        let eyebrow: String
        let value: String
    }

    static func cells(for method: TitheMethod?) -> [FactCellCopy] {
        switch method {
        case .future:
            return [
                FactCellCopy(eyebrow: "You set the value", value: "$25"),
                FactCellCopy(eyebrow: "You move it", value: "Only if you end early"),
                FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
            ]
        case .wellbeing:
            return [
                FactCellCopy(eyebrow: "You name the movement", value: "Before you start reclaiming"),
                FactCellCopy(eyebrow: "It is carried", value: "If you step away early"),
                FactCellCopy(eyebrow: "You deliver it", value: "On your own word"),
            ]
        case .cause:
            return [
                FactCellCopy(eyebrow: "You set the value", value: "$25"),
                FactCellCopy(eyebrow: "You give it yourself", value: "Only if you end early"),
                FactCellCopy(eyebrow: "Tithe verifies", value: "And never touches your money"),
            ]
        case .none:
            return cells(for: .future)
        }
    }
}
