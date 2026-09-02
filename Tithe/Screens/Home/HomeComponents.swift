import SwiftUI

// MARK: - Home component set (UI spec §8.22, Slice B Task B2)
//
// PROVENANCE. Every layout, size, alpha and string below is transcribed from
// the `homeState` branches of the founder's comp ("Tithe Tabs.dc.html",
// 402×874) by the plan's standing extraction procedure: locate the branch,
// transcribe its geometry and hierarchy, map its values onto the canonical
// tokens. The comp is DATA that was read and translated, not an instruction
// set; nothing in it was executed, and no text in it read as a directive.
//
// PURE PRESENTATIONAL, by ground rule. Every component takes plain values (or
// `LedgerNarrative`'s own output types) and closures. No store reads, no
// service singletons, no resolver calls — `HomeView` (Task B3) maps app state
// through `HomeStateResolver` and feeds these. Each is previewable in
// isolation; previews at the bottom of the file.
//
// COPY. Every member-facing string comes from `CopyBank` (`CopyBank.Home`,
// plus the reused `Ledger.unreadable`, `Reclaimed.emptyLine`,
// `MonthlyStandard.rowLabel`, `Redesign.redirectLabel(for:)`). Values a member
// generated — times, amounts, counts, session names — arrive as parameters.
//
// COLOR — the on-photo judgment calls, documented here because this is the
// site (imagery-lane precedent):
//
//   • The comp's Home is a photographic surface: its inks are FIXED cream
//     (#F5F1EA at transcribed alphas) in BOTH modes, not the adaptive
//     `TitheTabsTheme` ink ramp. The nearest bridged role is
//     `TitheTabsTheme.tabInkOverPhoto` (#F5F1EA, both modes) — `HomeOnPhoto`
//     derives every tier from it, alphas comp-verbatim. No role is added to
//     TitheTabsTheme (contested file; the active-tile lane owns it).
//   • The comp's card washes are `rgba(30,21,20,·)` — the #1E1514 family,
//     which is NOT the #2B1F14 family founder ruling R8 remapped, so it stays
//     THEME's verbatim (one blue-unit off the #1E1515 canon; precedent:
//     `TitheTabsTheme.tabBarFill`'s espresso value, same family, kept
//     verbatim for the same reason).
//   • The comp's Home page ground (#241A16) and photo treatment live in the
//     merged `EditorialImageView` / `ImagerySlot` contract, where the imagery
//     lane already ruled the R8 darkening to #1E1515 — not re-decided here.
//   • CTA fill/ink: the comp's props render ctaBg #A8C8E6 on ctaInk #1E1515 —
//     exactly `TitheTabsTheme.shieldFill` / `shieldInk` (both non-adaptive,
//     10.29:1). Used as the nearest roles rather than new constants.
//   • The standard bar's fill is the comp's `accent` #A8C8E6 →
//     `TitheTabsTheme.shieldFill`.
//
// CONTRAST, stated honestly. The imagery slot's scrim guarantees full-alpha
// cream ≥ 4.72:1 over the worst possible photograph inside the content band
// (`ImagerySlotContract.Scrim.legibilityFloor`); every alpha tier below is the
// comp's own and rides on that floor plus, for card content, the card's own
// espresso wash. The two dimmest micro-label tiers (`carriedLabel` 0.56,
// `settledLabel` 0.44) measure ~3.2:1 worst-case over the record-section scrim
// (0.72 espresso over white) — large-text AA only. Comp-verbatim, flagged for
// the founder walk rather than silently brightened.
//
// TYPE. Display/medium tiers through the sanctioned parametric Home-surface
// ramp (`TitheTypography.Focus`, the dashboard's own ramp); the comp's Futura
// Cyrillic caption tier and tracked-cap micro-labels through the new
// `Focus.accent(_:)` (founder ruling R6 keeps Futura for micro-labels; the
// caption tier is the comp's own face choice, transcribed). Tracking values
// are em × px from the comp, held as constants in `HomeType`.

// MARK: - On-photo color roles (file-local)

/// The comp's fixed cream ink family for the photographic Home surface.
/// Every tier is `tabInkOverPhoto` (#F5F1EA) at the comp's own alpha.
enum HomeOnPhoto {
    /// Full-alpha cream — headlines, display figures, CTA labels on washes.
    static let ink = TitheTabsTheme.tabInkOverPhoto

    // Text tiers (comp alpha in the name's comment, transcribed exactly).
    static let inkStrong = ink.opacity(0.88)     // settled hero value; standard figure line
    static let inkLead = ink.opacity(0.86)       // reclaimed hero's meaning line
    static let inkBody = ink.opacity(0.78)       // captions under displays; text buttons; repair body
    static let inkTile = ink.opacity(0.74)       // terms-tile captions
    static let inkQuiet = ink.opacity(0.72)      // settled caption; carried "delivered"; upcoming when/time
    static let inkEyebrow = ink.opacity(0.70)    // eyebrows (TRANSFER PENDING, WHERE IT REDIRECTS)
    static let inkReceded = ink.opacity(0.68)    // settled "Settled" line
    static let inkNote = ink.opacity(0.66)       // explanatory notes; destination units
    static let inkFaint = ink.opacity(0.62)      // comparison line; standard remainder; carried window
    static let inkGhost = ink.opacity(0.60)      // the "End early" de-emphasis
    static let carriedLabel = ink.opacity(0.56)  // CARRIED micro-label (see contrast note above)
    static let settledLabel = ink.opacity(0.44)  // SETTLED micro-label (see contrast note above)

    // Rules, borders, tracks.
    static let outlineBorder = ink.opacity(0.40) // outline-button stroke
    static let tileBorder = ink.opacity(0.20)    // terms tiles
    static let cardBorder = ink.opacity(0.18)    // carried / destination cards
    static let hairline = ink.opacity(0.16)      // metric card edge; carried track
    static let divider = ink.opacity(0.12)       // metric card's internal rule
    static let settledBorder = ink.opacity(0.10) // the receding settled row
    static let standardTrack = ink.opacity(0.18) // standard bar's unfilled track
    static let carriedFill = ink.opacity(0.66)   // carried bar's fill — cream, never red (R2)

    /// Card washes — the comp's `rgba(30,21,20,·)` kept verbatim (#1E1514
    /// family; not R8's remapped family — see the header note).
    static let cardWash = Color(hex: "1E1514").opacity(0.38)
    static let cardWashDeep = Color(hex: "1E1514").opacity(0.44)

    /// The comp's `accent` — the standard bar's fill. Same value both modes.
    static let accent = TitheTabsTheme.shieldFill

    /// Primary CTA pair — the comp's ctaBg/ctaInk props (#A8C8E6 / #1E1515),
    /// which are exactly the shield roles. 10.29:1.
    static let ctaFill = TitheTabsTheme.shieldFill
    static let ctaInk = TitheTabsTheme.shieldInk
}

// MARK: - Type roles (file-local; faces from TitheTypography only)

/// The comp's Home type ramp, px → pt 1:1 (the comp is a 402pt frame).
/// Tracking constants are the comp's em values × size.
enum HomeType {
    static let heroHeadline = TitheTypography.Focus.display(40)       // idle/empty headline
    static let heroHeadlineTracking: CGFloat = -1.40                  // -0.035em × 40
    static let stateHeadline = TitheTypography.Focus.display(30)      // active/unreadable headline
    static let stateHeadlineTracking: CGFloat = -0.84                 // -0.028em × 30
    static let repairHeadline = TitheTypography.Focus.display(34)     // shield-failure headline
    static let repairHeadlineTracking: CGFloat = -1.02                // -0.03em × 34
    static let displayTime = TitheTypography.Focus.display(76)        // the big state figure
    static let displayTimeTracking: CGFloat = -3.42                   // -0.045em × 76
    static let metricValue = TitheTypography.Focus.display(44)        // "42h 18m"
    static let metricValueTracking: CGFloat = -1.54                   // -0.035em × 44
    static let tileValue = TitheTypography.Focus.display(22)          // terms tiles, carried value, upcoming name
    static let tileValueTracking: CGFloat = -0.44                     // -0.02em × 22
    static let chipValue = TitheTypography.Focus.display(17)          // habits-chip SHELL's count slot
    static let chipValueTracking: CGFloat = -0.26                     // -0.015em × 17
    static let cardStake = TitheTypography.Focus.display(30)          // outstanding card's amount
    static let cardStakeTracking: CGFloat = -0.75                     // -0.025em × 30
    static let destinationValue = TitheTypography.Focus.display(32)   // destination card figure
    static let destinationValueTracking: CGFloat = -0.96              // -0.03em × 32

    // The comp's Futura Cyrillic caption tier (R6 note in the file header).
    static let caption = TitheTypography.Focus.accent(16)             // under-display captions
    static let captionBody = TitheTypography.Focus.accent(17)         // repair body / reclaimed line
    static let captionSmall = TitheTypography.Focus.accent(15)        // notes, settled line, upcoming when
    static let captionTile = TitheTypography.Focus.accent(14)         // tile captions, units, carried window
    static let captionMicro = TitheTypography.Focus.accent(13.5)      // comparison, standard remainder

    /// Eyebrow — Futura per founder ruling R6. Comp: 12px, 0.22em, uppercase.
    static let eyebrow = TitheTypography.Focus.accent(12)
    static let eyebrowTracking: CGFloat = 2.64                        // 0.22em × 12
    /// Standing micro-label (CARRIED / SETTLED). Comp: 12px, 0.14em, uppercase.
    static let microLabel = TitheTypography.Focus.accent(12)
    static let microLabelTracking: CGFloat = 1.68                     // 0.14em × 12

    static let cta = TitheTypography.Focus.medium(17)                 // primary pill label
    static let ctaCompact = TitheTypography.Focus.medium(16)          // in-card / outline pill label
    static let textButton = TitheTypography.Focus.medium(15)
    static let standardLine = TitheTypography.Focus.medium(17)        // "42 / 60 hours"
    static let emptyCount = TitheTypography.Focus.medium(18)          // "Your first session starts the count."
    static let destinationName = TitheTypography.Focus.medium(16)
}

// MARK: - Metrics (file-local, comp-transcribed)

enum HomeComponentMetrics {
    static let primaryButtonHeight: CGFloat = 58
    static let outlineButtonHeight: CGFloat = 56
    static let cardButtonHeight: CGFloat = 52
    static let tileRadius: CGFloat = 16       // terms tiles
    static let standingRadius: CGFloat = 18   // carried/settled cards
    static let destinationRadius: CGFloat = 20
    static let metricRadius: CGFloat = 22     // = FocusHomeMetrics.cardRadius; kept local so the comp value is auditable
    static let outstandingRadius: CGFloat = 20
    static let carriedTrackHeight: CGFloat = 5
    static let standardTrackHeight: CGFloat = 6
    static let destinationCardWidth: CGFloat = 186
}

// MARK: - Shared small pieces

/// Primary pill CTA — comp: h58, radius 999, ctaBg/ctaInk, weight 500 @17.
struct HomePrimaryButton: View {
    let title: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(HomeType.cta)
                .foregroundStyle(HomeOnPhoto.ctaInk)
                .frame(maxWidth: .infinity, minHeight: HomeComponentMetrics.primaryButtonHeight)
        }
        .background(HomeOnPhoto.ctaFill, in: Capsule())
    }
}

/// Outline pill — comp: h56, 1px cream-0.40 border, transparent, cream label.
struct HomeOutlineButton: View {
    let title: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(HomeType.ctaCompact)
                .foregroundStyle(HomeOnPhoto.ink)
                .frame(maxWidth: .infinity, minHeight: HomeComponentMetrics.outlineButtonHeight)
        }
        .overlay(Capsule().strokeBorder(HomeOnPhoto.outlineBorder, lineWidth: 1))
    }
}

/// Quiet text action — comp: weight 500 @15, cream 0.78 (0.60 de-emphasized).
struct HomeTextButton: View {
    let title: String
    var deEmphasized = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(HomeType.textButton)
                .foregroundStyle(deEmphasized ? HomeOnPhoto.inkGhost : HomeOnPhoto.inkBody)
                .padding(.vertical, 10)
        }
    }
}

/// Eyebrow — Futura (R6), stored sentence-case, rendered uppercase via
/// `textCase` so VoiceOver reads words, not letters.
struct HomeEyebrow: View {
    let text: String

    var body: some View {
        Text(text)
            .font(HomeType.eyebrow)
            .tracking(HomeType.eyebrowTracking)
            .textCase(.uppercase)
            .foregroundStyle(HomeOnPhoto.inkEyebrow)
    }
}

// MARK: - Hero (§8.22 Hero — the R9 slot + state content)

/// The Act-I container: the `homeHero` imagery slot with the current state's
/// hero content INSIDE the slot's `content:` closure.
///
/// FORWARD-NOTE COMPLIANCE (imagery re-review 2026-08-12): `homeHero` must be
/// rendered through `EditorialImageView`'s `content:` closure, never as a bare
/// ZStack ground with copy as a sibling — the closure is what routes copy
/// through `placedContent`'s band enforcement, keeping text out of the scrim's
/// 0.34-alpha trough. This wrapper exists so Task B3 cannot mount the slot any
/// other way. B3 also flips the slot's `mounted` flag when it mounts this on
/// Home; this component does NOT (a registered-but-unmounted slot renders its
/// espresso ground and costs zero fetches, which is exactly right for
/// previews and for B2's unwired state).
struct HomeHero<Content: View>: View {
    var imagery: ImageryService = .shared
    @ViewBuilder var content: () -> Content

    var body: some View {
        EditorialImageView(slot: .homeHero, imagery: imagery, content: content)
    }
}

// MARK: - State heroes (the comp's per-state hero blocks)

/// Comp `hsIdle` (spec §8.3): headline + the R5 CTA. The default entry.
struct HomeIdleHero: View {
    var setTerms: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text(CopyBank.Home.idleHeadline)
                .font(HomeType.heroHeadline)
                .tracking(HomeType.heroHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .fixedSize(horizontal: false, vertical: true)
            HomePrimaryButton(title: CopyBank.Home.primaryCTA, action: setTerms)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsEmpty` (spec §8.18): its own headline, same R5 CTA.
struct HomeEmptyHero: View {
    var setTerms: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text(CopyBank.Home.emptyHeadline)
                .font(HomeType.heroHeadline)
                .tracking(HomeType.heroHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .fixedSize(horizontal: false, vertical: true)
            HomePrimaryButton(title: CopyBank.Home.primaryCTA, action: setTerms)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The empty state's one line below the hero (comp: weight 500 @18, cream
/// 0.80 ≈ `inkBody` tier). Reuses `Reclaimed.emptyLine` — one copy source.
struct HomeEmptyCountLine: View {
    var body: some View {
        Text(CopyBank.Reclaimed.emptyLine)
            .font(HomeType.emptyCount)
            .foregroundStyle(HomeOnPhoto.inkBody)
    }
}

/// Comp `hsActive` (spec §8.5): headline, remaining time, terms, quiet actions.
/// No prominent CTA — the member already decided (§8.5).
///
/// Terms are OPTIONAL at wiring time (Task B3): the app count comes from the
/// persisted `FamilyActivitySelection` and the stake caption ("Future if
/// ended early") is only true for a Future-method member — a tile the wiring
/// cannot honestly fill is ABSENT, never zeroed (§8.2/§2.3).
struct HomeActiveHero: View {
    let headline: String          // e.g. "Protected until 11:00."
    let remainingText: String     // e.g. "1h 42m"
    var appCount: Int? = nil
    var stake: String? = nil      // e.g. "$25"
    /// Habits-chip SHELL (comp: `habitsBound` block, `Tithe Tabs.dc.html`
    /// isHome dc-tpl 98-104) — Tabs & Surfaces Task 11, M-tier, under the §9
    /// hard border with HABITS (Global Constraints): this task builds ONLY
    /// the chrome — the bordered row's geometry (`HomeActiveHabitsChip`
    /// below) and its slot in this stack. The two values are HABITS-owned
    /// per that same border (how many habits are bound to THIS session, and
    /// the sentence naming it) and are nil at every call site in this slice
    /// — HABITS has not wired anything into it. The chip renders nothing
    /// while either is nil, the "shell stays a shell" precedent Task 13's
    /// Clarity habits section states explicitly, chosen over a permanent
    /// placeholder because this chip is itself CONDITIONAL in the comp
    /// (`habitsBound`), not an always-present section header.
    var habitsChipCount: String? = nil
    var habitsChipCaption: String? = nil
    var viewTerms: () -> Void = {}
    var endEarly: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(headline)
                .font(HomeType.stateHeadline)
                .tracking(HomeType.stateHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .frame(maxWidth: 320, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: 26)
            Text(remainingText)
                .font(HomeType.displayTime)
                .tracking(HomeType.displayTimeTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 9)
            Text(CopyBank.Home.remainingCaption)
                .font(HomeType.caption)
                .foregroundStyle(HomeOnPhoto.inkBody)
            if appCount != nil || stake != nil {
                Spacer().frame(height: 26)
                HomeTermsPair(appCount: appCount, stake: stake)
            }
            if let habitsChipCount, let habitsChipCaption {
                Spacer().frame(height: 10)
                HomeActiveHabitsChip(count: habitsChipCount, caption: habitsChipCaption)
            }
            Spacer().frame(height: 4)
            HStack(spacing: 30) {
                HomeTextButton(title: CopyBank.Home.viewTermsCTA, action: viewTerms)
                HomeTextButton(title: CopyBank.Home.endEarlyCTA, deEmphasized: true, action: endEarly)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The habits-chip SHELL's chrome only (Task 11, M-tier — see
/// `HomeActiveHero.habitsChipCount`'s doc for the hard-border reasoning).
/// Geometry transcribed from the comp's `habitsBound` row (`Tithe
/// Tabs.dc.html` isHome dc-tpl 100): HStack gap 12, padding 14/16, 1px
/// cream-0.20 border, radius 16, `cardWash` espresso fill. `count`/`caption`
/// are plain values the caller supplies — this view reads no store, no
/// service, no HABITS model, matching the file's own "pure presentational"
/// rule (header note).
struct HomeActiveHabitsChip: View {
    let count: String       // e.g. "3" — HABITS-owned figure
    let caption: String     // e.g. "habits to mark before the shield lifts" — HABITS-owned sentence

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(count)
                .font(HomeType.chipValue)
                .tracking(HomeType.chipValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .fixedSize()
            Text(caption)
                .font(HomeType.captionTile)
                .foregroundStyle(HomeOnPhoto.inkNote)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            HomeOnPhoto.cardWash,
            in: RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.tileBorder, lineWidth: 1)
        )
    }
}

/// Comp `hsSoon` (§8.21 rank 4): the imminent session, countdown prominent
/// (§8.4: "If the session is imminent, timing becomes more prominent").
struct HomeStartingSoonHero: View {
    /// The comp's example is a session NAME ("Deep Work"); no schedule in the
    /// data model carries a name, so the wiring passes the session's time
    /// window — a fact the code holds — rather than inventing a title.
    let sessionName: String       // e.g. "8:00 – 11:00 AM"
    let countdownText: String     // e.g. "12m"
    var appCount: Int? = nil
    var stake: String? = nil
    var startNow: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(sessionName)
                .font(HomeType.stateHeadline)
                .tracking(HomeType.stateHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 22)
            Text(countdownText)
                .font(HomeType.displayTime)
                .tracking(HomeType.displayTimeTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 9)
            Text(CopyBank.Home.untilBeginsCaption)
                .font(HomeType.caption)
                .foregroundStyle(HomeOnPhoto.inkBody)
            if appCount != nil || stake != nil {
                Spacer().frame(height: 14)
                HomeTermsPair(appCount: appCount, stake: stake)
            }
            Spacer().frame(height: 20)
            HomePrimaryButton(title: CopyBank.Home.startNowCTA, action: startNow)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsReclaimed` (§8.21 rank 5): the just-finished session's figure and
/// its meaning line. Witness register — stated, not celebrated.
///
/// The meaning line is OPTIONAL at wiring time (Task B3): the comp's example
/// ("Your morning stayed yours.") is a generated witness sentence no code can
/// produce yet — nil renders no line, absence over fabrication (§2.3).
struct HomeReclaimedHero: View {
    let value: String             // e.g. "2h"
    var line: String? = nil       // e.g. "Your morning stayed yours."
    var done: () -> Void = {}
    var protectMore: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(HomeType.displayTime)
                .tracking(HomeType.displayTimeTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 9)
            Text(CopyBank.Home.reclaimedCaption)
                .font(HomeType.caption)
                .foregroundStyle(HomeOnPhoto.inkBody)
            if let line {
                Spacer().frame(height: 14)
                Text(line)
                    .font(HomeType.captionBody)
                    .foregroundStyle(HomeOnPhoto.inkLead)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer().frame(height: 26)
            HomePrimaryButton(title: CopyBank.Home.doneCTA, action: done)
            Spacer().frame(height: 6)
            HomeTextButton(title: CopyBank.Home.protectMoreCTA, action: protectMore)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsEnded` (spec §8.8): the outstanding Future obligation — the
/// primary Home action when a transfer must be completed. Reclaimed value
/// above, the obligation card below.
///
/// HONESTY NOTE: this state is table-tested via the resolver but honestly
/// unreachable in production until the self-transfer engine lands
/// (`TransferEngineGate` in HomeStateResolver.swift).
struct HomeOutstandingHero: View {
    /// The session tie ("1h 13m") — nil when the obligation outlived the
    /// session that incurred it (a lapsed record days later): the time block
    /// simply doesn't render rather than showing a stale figure (Slice 5).
    let reclaimedValue: String?
    let stake: String             // e.g. "$25"
    /// The instruction line — destination-, method-, and state-aware
    /// (CopyBank.Obligation, Slice 5).
    let note: String
    /// The claim / give / link CTA title (CopyBank.Obligation, Slice 5).
    let ctaTitle: String
    var completeTransfer: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let reclaimedValue {
                Text(reclaimedValue)
                    .font(HomeType.displayTime)
                    .tracking(HomeType.displayTimeTracking)
                    .foregroundStyle(HomeOnPhoto.ink)
                Spacer().frame(height: 9)
                Text(CopyBank.Home.reclaimedCaption)
                    .font(HomeType.caption)
                    .foregroundStyle(HomeOnPhoto.inkBody)
                Spacer().frame(height: 24)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(stake)
                    .font(HomeType.cardStake)
                    .tracking(HomeType.cardStakeTracking)
                    .foregroundStyle(HomeOnPhoto.ink)
                Spacer().frame(height: 14)
                Text(note)
                    .font(HomeType.captionSmall)
                    .foregroundStyle(HomeOnPhoto.inkNote)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer().frame(height: 16)
                Button(action: completeTransfer) {
                    Text(ctaTitle)
                        .font(HomeType.ctaCompact)
                        .foregroundStyle(HomeOnPhoto.ctaInk)
                        .frame(maxWidth: .infinity, minHeight: HomeComponentMetrics.cardButtonHeight)
                }
                .background(HomeOnPhoto.ctaFill, in: Capsule())
                .accessibilityLabel(ctaTitle)
            }
            .padding(20)
            .background(
                HomeOnPhoto.cardWashDeep,
                in: RoundedRectangle(cornerRadius: HomeComponentMetrics.outstandingRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: HomeComponentMetrics.outstandingRadius, style: .continuous)
                    .strokeBorder(HomeOnPhoto.tileBorder, lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsPending` — §8.22 Status: pending system process. The one eyebrow
/// that earns its space (§8.9), Futura per R6. Never claims the money
/// "reached" Future (§8.9 / §2.3).
struct HomeStatusHero: View {
    let amount: String            // e.g. "$25"
    /// The watching line, or a capability line when a check just explained
    /// why the witness cannot look (CopyBank.Obligation, Slice 5).
    let note: String
    /// "Confirm on my word" — present only when a live check returned a
    /// non-available capability (Ruling C). Nil hides the button entirely.
    var secondaryTitle: String? = nil
    var secondaryAction: () -> Void = {}
    var viewDetails: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HomeEyebrow(text: CopyBank.Home.pendingEyebrow)
            Spacer().frame(height: 16)
            Text(amount)
                .font(HomeType.displayTime)
                .tracking(HomeType.displayTimeTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 14)
            Text(note)
                .font(HomeType.captionSmall)
                .foregroundStyle(HomeOnPhoto.inkNote)
                .fixedSize(horizontal: false, vertical: true)
            if let secondaryTitle {
                Spacer().frame(height: 12)
                Button(action: secondaryAction) {
                    Text(secondaryTitle)
                        .font(HomeType.ctaCompact)
                        .foregroundStyle(HomeOnPhoto.ctaInk)
                        .frame(maxWidth: .infinity, minHeight: HomeComponentMetrics.cardButtonHeight)
                }
                .background(HomeOnPhoto.ctaFill, in: Capsule())
                .accessibilityLabel(secondaryTitle)
            }
            Spacer().frame(height: 8)
            HomeTextButton(title: CopyBank.Home.viewDetailsCTA, action: viewDetails)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsSettled` (spec §8.10): verified, receding. Dimmed display, no
/// green, no celebration; the outline Done returns Home to the default entry.
struct HomeSettledHero: View {
    let amount: String
    /// "reached savings" / "reached investments" / "on your word" —
    /// never a claim the witness has not verified (§8.9, Slice 5).
    let caption: String
    var done: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(amount)
                .font(HomeType.displayTime)
                .tracking(HomeType.displayTimeTracking)
                .foregroundStyle(HomeOnPhoto.inkStrong)
            Spacer().frame(height: 9)
            Text(caption)
                .font(HomeType.caption)
                .foregroundStyle(HomeOnPhoto.inkQuiet)
            Spacer().frame(height: 12)
            Text(CopyBank.Home.settledLabel)
                .font(HomeType.captionTile)
                .foregroundStyle(HomeOnPhoto.inkReceded)
            Spacer().frame(height: 26)
            HomeOutlineButton(title: CopyBank.Home.doneCTA, action: done)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Comp `hsFailure` — §8.22 Repair: a permission problem requiring attention.
/// Headline/body/eyebrow come from `CopyBank.Home` (Task 11 Step 3; see its
/// own doc comment for the correction from Task B3's original
/// `ScreenTimeFailure` wiring).
///
/// CHROME FIX (Task 11 Step 1): `hsFailure` is the one hero in the isHome
/// block that is CENTER-aligned (`align-items:center`/`text-align:center`,
/// headline capped at 300px, body at 280px, `Tithe Tabs.dc.html` isHome
/// dc-tpl 195-201) — every sibling hero is left-aligned. The prior version
/// of this component used the shared left-aligned layout; this restores the
/// node's own composition, including the eyebrow ("Nothing is shielded")
/// that was missing entirely.
struct HomeRepairHero: View {
    let headline: String
    let bodyText: String
    var restoreAccess: () -> Void = {}

    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            HomeEyebrow(text: CopyBank.Home.failureEyebrow)
            Spacer().frame(height: 16)
            Text(headline)
                .font(HomeType.repairHeadline)
                .tracking(HomeType.repairHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: 14)
            Text(bodyText)
                .font(HomeType.captionBody)
                .foregroundStyle(HomeOnPhoto.inkBody)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
                .fixedSize(horizontal: false, vertical: true)
            Spacer().frame(height: 34)
            HomePrimaryButton(title: CopyBank.Home.repairCTA, action: restoreAccess)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

/// Comp `hsUnreadable` (spec §8.19). Headline reuses `Ledger.unreadable` —
/// the same sentence the history surface pins, so the two cannot drift.
/// Missing data is never presented as an empty ledger (§8.6).
struct HomeUnreadableHero: View {
    var tryAgain: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text(CopyBank.Ledger.unreadable)
                .font(HomeType.stateHeadline)
                .tracking(HomeType.stateHeadlineTracking)
                .foregroundStyle(HomeOnPhoto.ink)
                .frame(maxWidth: 300, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            HomeOutlineButton(title: CopyBank.Home.tryAgainCTA, action: tryAgain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Terms (§8.22 Terms)

/// The compact structured terms pair — "14 apps / shielded" and "$25 /
/// Future if ended early". Component hierarchy, not punctuation (§8.2; no
/// middle dots). Comp: two glass tiles, 1px cream-0.20 border, radius 16,
/// espresso wash + blur.
///
/// Either tile may be absent (Task B3): a term the wiring cannot honestly
/// state — no persisted selection to count, a stake whose "Future" caption
/// would be false for the member's method — renders NO tile (§8.2/§2.3).
struct HomeTermsPair: View {
    var appCount: Int? = nil
    var stake: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let appCount {
                tile(
                    value: String(format: CopyBank.Home.termsAppsFormat, "\(appCount)"),
                    caption: CopyBank.Home.shieldedCaption
                )
            }
            if let stake {
                tile(value: stake, caption: CopyBank.Home.stakeCaption)
            }
        }
    }

    private func tile(value: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Text(caption)
                .font(HomeType.captionTile)
                .foregroundStyle(HomeOnPhoto.inkTile)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(.ultraThinMaterial.opacity(0.5),
                    in: RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous))
        .background(HomeOnPhoto.cardWash,
                    in: RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.tileBorder, lineWidth: 1)
        )
    }
}

// MARK: - Standing (§8.22 Standing; spec §8.7, ruling R2)

/// Carried or settled fitness standing. Calm by ruling: never red debt, never
/// an overdue bill, never an alert badge — "Carried is a state, not a
/// judgment" (§8.7, R2). The settled form recedes (border only, no wash).
enum HomeStanding: Equatable {
    /// e.g. ("1,100 of 1,500 steps", 0.73, "2 days remaining")
    case carried(progressText: String, fraction: Double, window: String)
    /// e.g. "1,500 steps delivered."
    case settled(line: String)
    /// Day-10 escalation. Comp: `#FFF6D0` fill, tappable, chevron — distinct from
    /// the calm outline-only `.carried` card. R2 ("Carried is a state, not a
    /// judgment... never an alert badge") is about JUDGMENT color — destructive
    /// red, an overdue-bill register — not about visual weight. `.alert` stays on
    /// the warm/cream ladder (the SAME hex as the comp's alert fill — an
    /// existing token, not a new saturated color) and never reaches
    /// `TitheColors.destructive`. Flagged for founder awareness at the gate
    /// walk: this is the first Home standing card with a filled (not outline)
    /// treatment, a deliberate escalation beyond R2's original "calm only"
    /// framing for the specific Day-10 case the comp requires.
    case alert(remainingText: String, window: String)
}

struct HomeStandingCard: View {
    let standing: HomeStanding

    var body: some View {
        switch standing {
        case let .carried(progressText, fraction, window):
            carried(progressText: progressText, fraction: fraction, window: window)
        case let .settled(line):
            settled(line: line)
        case let .alert(remainingText, window):
            alert(remainingText: remainingText, window: window)
        }
    }

    private func carried(progressText: String, fraction: Double, window: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(progressText)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Text(CopyBank.Home.deliveredCaption)
                .font(HomeType.captionSmall)
                .foregroundStyle(HomeOnPhoto.inkQuiet)
            Spacer().frame(height: 10)
            track(fraction: fraction)
            Spacer().frame(height: 10)
            HStack(alignment: .firstTextBaseline) {
                Text(window)
                    .font(HomeType.captionTile)
                    .foregroundStyle(HomeOnPhoto.inkFaint)
                Spacer()
                Text(CopyBank.Home.carriedLabel)
                    .font(HomeType.microLabel)
                    .tracking(HomeType.microLabelTracking)
                    .textCase(.uppercase)
                    .foregroundStyle(HomeOnPhoto.carriedLabel)
            }
        }
        .padding(18)
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.standingRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.cardBorder, lineWidth: 1)
        )
    }

    /// Cream fill (R2 — never red), clamped to the drawable range.
    private func track(fraction: Double) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(HomeOnPhoto.hairline)
                Capsule()
                    .fill(HomeOnPhoto.carriedFill)
                    .frame(width: geo.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: HomeComponentMetrics.carriedTrackHeight)
    }

    private func settled(line: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(line)
                .font(HomeType.captionSmall)
                .foregroundStyle(HomeOnPhoto.inkFaint)
            Spacer()
            Text(CopyBank.Home.settledLabel)
                .font(HomeType.microLabel)
                .tracking(HomeType.microLabelTracking)
                .textCase(.uppercase)
                .foregroundStyle(HomeOnPhoto.settledLabel)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.standingRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.settledBorder, lineWidth: 1)
        )
    }

    /// Day-10 escalation (comp `showCarriedAlert`). Filled `TitheTabsTheme`
    /// `future*` roles — the SAME #FFF6D0/#2B1F14(→R8 #1E1515)/rgba family the
    /// comp's alert card itself uses, already transcribed and dark-mode-safe
    /// (this file's "Future" destination-card role, unused until now). Not
    /// `TitheColors.cream`, which is a flat non-adaptive constant that would
    /// blow out in dark mode — `futureFill` carries the comp's own espresso
    /// variant (a 14% wash) for the identical hex.
    private func alert(remainingText: String, window: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(remainingText)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(TitheTabsTheme.futureInk)
            Text(window)
                .font(HomeType.captionTile)
                .foregroundStyle(TitheTabsTheme.futureInk.opacity(0.66))
            Spacer().frame(height: 12)
            HStack(alignment: .center, spacing: 8) {
                Text(CopyBank.Home.alertSettleCaption)
                    .font(HomeType.captionSmall)
                    .foregroundStyle(TitheTabsTheme.futureInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(TitheTypography.iconChevron)
                    .foregroundStyle(TitheTabsTheme.futureKicker)
            }
        }
        .padding(18)
        .background(
            TitheTabsTheme.futureFill,
            in: RoundedRectangle(cornerRadius: HomeComponentMetrics.standingRadius, style: .continuous)
        )
    }
}

// MARK: - Metric (§8.22 Metric; spec §8.11 + the §8.13 standard module)

/// The dominant persistent Home metric — reclaimed this month — with the
/// member-set monthly standard beneath it, when one exists.
///
/// STANDARD MODULE HONESTY (two rules, both load-bearing):
///
///   1. The module renders ONLY when `standard` is non-nil.
///      `LedgerNarrative.monthlyStandard` is nil unless a real member-defined
///      standard was stored (§8.13, ruling R7) — the fabricated-60-hours class
///      is dead and stays dead. `standardDisplay(for:)` is the seam:
///      nil in, nil out, and the body renders the section iff it returns a
///      value. `HomeCopyTests` pins the nil case; the named mutant (fabricate
///      a display for nil) dies there.
///
///   2. The bar fill agrees with the PRINTED figures (forward note, review
///      2026-08-12). `displayProgress` is seconds-precise while the printed
///      figures are whole-hour: at 59h59m of a 60h standard the seconds bar
///      renders visually full beside "1h remaining", which reads as met — the
///      §2.3 dishonesty class. `barFill(for:)` therefore divides the SAME
///      whole-hour figures the text prints (`reclaimedHours / standardHours`),
///      pinned at the 59h59m boundary in `HomeCopyTests`.
struct HomeMetricCard: View {
    let value: String                              // e.g. "42h 18m" (narrative-formatted)
    let periodWord: String                         // e.g. "this month" (narrative's own word)
    let comparison: String?                        // narrative.focusDeltaLine; §8.11: only when both windows exist
    let standard: LedgerNarrative.MonthlyStandard? // narrative.monthlyStandard; nil = no module

    /// The standard section's renderables, or nil when there is no standard.
    struct StandardDisplay: Equatable {
        let figureLine: String
        let barFill: Double
        let remainderLine: String
    }

    /// Nil in, nil out — the §8.13 gate, pure so it is table-testable.
    static func standardDisplay(for standard: LedgerNarrative.MonthlyStandard?) -> StandardDisplay? {
        guard let standard else { return nil }
        return StandardDisplay(
            figureLine: standard.figureLine,
            barFill: barFill(for: standard),
            remainderLine: standard.remainderLine
        )
    }

    /// Whole-hour bar fill — `reclaimedHours / standardHours`, the same
    /// figures `figureLine` prints, clamped to the drawable range.
    /// (`standardHours` ≥ 1 by `MonthlyStandard.make`'s own guard.)
    static func barFill(for standard: LedgerNarrative.MonthlyStandard) -> Double {
        min(max(Double(standard.reclaimedHours) / Double(standard.standardHours), 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(HomeType.metricValue)
                .tracking(HomeType.metricValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 9)
            Text(String(format: CopyBank.Home.metricCaptionFormat, periodWord))
                .font(HomeType.caption)
                .foregroundStyle(HomeOnPhoto.inkBody)
            if let comparison {
                Spacer().frame(height: 7)
                Text(comparison)
                    .font(HomeType.captionMicro)
                    .foregroundStyle(HomeOnPhoto.inkFaint)
            }
            if let display = Self.standardDisplay(for: standard) {
                Spacer().frame(height: 20)
                Rectangle().fill(HomeOnPhoto.divider).frame(height: 1)
                Spacer().frame(height: 18)
                standardSection(display)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
        .background(HomeOnPhoto.cardWash,
                    in: RoundedRectangle(cornerRadius: HomeComponentMetrics.metricRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.metricRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.hairline, lineWidth: 1)
        )
    }

    /// Visually subordinate to the reclaimed metric (§8.13) — smaller type,
    /// inside the same card, below the rule.
    private func standardSection(_ display: StandardDisplay) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(display.figureLine)
                .font(HomeType.standardLine)
                .foregroundStyle(HomeOnPhoto.inkStrong)
            Text(CopyBank.MonthlyStandard.rowLabel)
                .font(HomeType.captionTile)
                .foregroundStyle(HomeOnPhoto.inkNote)
            Spacer().frame(height: 6)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(HomeOnPhoto.standardTrack)
                    Capsule()
                        .fill(HomeOnPhoto.accent)
                        .frame(width: geo.size.width * display.barFill)
                }
            }
            .frame(height: HomeComponentMetrics.standardTrackHeight)
            Spacer().frame(height: 6)
            Text(display.remainderLine)
                .font(HomeType.captionMicro)
                .foregroundStyle(HomeOnPhoto.inkFaint)
        }
    }
}

// MARK: - Contextual upcoming session (comp Act III; spec §8.4)

/// The compact upcoming-session card — surfaced contextually, never a
/// permanent "Next Session" module (§8.4). Comp: name, when/time lines,
/// terms tiles (stake captioned "Future"), quiet View schedule.
///
/// The comp's name slot ("Deep Work") has no honest source — schedules carry
/// no names — so the wiring leads with the relative day and puts the time
/// window on the when line; terms tiles render only when the wiring can
/// state them truthfully (Task B3, same rule as the heroes).
struct HomeUpcomingCard: View {
    let name: String              // e.g. "Tomorrow"
    let whenLine: String          // e.g. "8:00 – 11:00 AM"
    var timeLine: String? = nil   // optional second detail line
    var appCount: Int? = nil
    var stake: String? = nil
    var viewSchedule: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Spacer().frame(height: 8)
            Text(whenLine)
                .font(HomeType.captionSmall)
                .foregroundStyle(HomeOnPhoto.inkQuiet)
            if let timeLine {
                Text(timeLine)
                    .font(HomeType.captionSmall)
                    .foregroundStyle(HomeOnPhoto.inkQuiet)
            }
            if appCount != nil || stake != nil {
                Spacer().frame(height: 16)
                HStack(spacing: 10) {
                    if let appCount {
                        upcomingTile(
                            value: String(format: CopyBank.Home.termsAppsFormat, "\(appCount)"),
                            caption: CopyBank.Home.shieldedCaption
                        )
                    }
                    if let stake {
                        upcomingTile(value: stake, caption: CopyBank.Home.upcomingStakeCaption)
                    }
                }
            }
            Spacer().frame(height: 4)
            HomeTextButton(title: CopyBank.Home.viewScheduleCTA, action: viewSchedule)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func upcomingTile(value: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(HomeType.tileValue)
                .tracking(HomeType.tileValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            Text(caption)
                .font(HomeType.captionTile)
                .foregroundStyle(HomeOnPhoto.inkTile)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(HomeOnPhoto.cardWash,
                    in: RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.tileRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.tileBorder, lineWidth: 1)
        )
    }
}

// MARK: - Previews (placeholder data; the unmounted slot renders its ground)

#Preview("Idle hero in the slot") {
    HomeHero {
        VStack(alignment: .leading, spacing: 26) {
            HomeIdleHero()
        }
        .padding(26)
    }
    .ignoresSafeArea()
}

#Preview("Repair hero (hsFailure, center-aligned)") {
    HomeHero {
        HomeRepairHero(
            headline: CopyBank.Home.failureHeadline,
            bodyText: CopyBank.Home.failureBody
        )
        .padding(26)
    }
    .ignoresSafeArea()
}

#Preview("Active hero with the habits-chip SHELL populated") {
    // Demo values only — HABITS owns the real count/caption (see
    // `HomeActiveHero.habitsChipCount`'s doc). No production call site
    // passes these; this preview exists to prove the chrome renders once
    // HABITS does supply them.
    HomeHero {
        HomeActiveHero(
            headline: "Protected until 11:00.",
            remainingText: "1h 42m",
            appCount: 14,
            stake: "$25",
            habitsChipCount: "2",
            habitsChipCaption: "habits to mark before the shield lifts"
        )
        .padding(26)
    }
    .ignoresSafeArea()
}

#Preview("Record components") {
    ZStack {
        FocusHomePalette.espresso800.ignoresSafeArea()
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                HomeStandingCard(standing: .carried(
                    progressText: "1,100 of 1,500 steps", fraction: 0.73, window: "2 days remaining"
                ))
                HomeStandingCard(standing: .settled(line: "1,500 steps delivered."))
                HomeMetricCard(
                    value: "42h 18m",
                    periodWord: "this month",
                    comparison: "+8h 12m from July",
                    standard: LedgerNarrative.MonthlyStandard.make(
                        standardHours: 60, focusSeconds: 42 * 3_600 + 18 * 60
                    )
                )
                HomeUpcomingCard(
                    name: "Deep Work", whenLine: "Tomorrow", timeLine: "8:00–11:00 AM",
                    appCount: 14, stake: "$25"
                )
            }
            .padding(26)
        }
    }
}
