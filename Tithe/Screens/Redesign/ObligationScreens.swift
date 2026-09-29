import SwiftUI

// MARK: - Phase 7 — Obligation (4 screens)
//
// `_claude_code/screens/07-obligation.md`. Four nodes, all on
// `Tithe Prototype.dc.html`'s own `isNew` shell (`:532-535` list them as
// `'NEW'`); node definitions at `:1429-1483`.
//
// VOICE. Nothing here scolds and nothing here is a fine. `obLapsed` states the
// consequence as a fact (the prototype line "It stays open until you move it. Reclaiming cannot
// start again until it does.") — no eyebrow, no red, no "overdue". `ledger`
// carries status in the WORD, never in colour: lapsed is not red, settled is
// not green, and only PENDING is tinted, because pending is the only status
// still moving. Every string below is byte-identical to the prototype.
//
// BOUNDARY: router-only visual, exactly like Phases 1-6. Nothing in this file
// imports, reads or writes `ObligationService`, `ConsequenceService`,
// `LinkedAccountStore`, Dwolla, Plaid or StoreKit; every action is a fixture
// callback that moves nothing. `obDebtSettle` renders the member's OWN set
// Tithe amount as a fixture value and wires no routing — the FD-6 question
// (whether "Give instead" may route a Future Tithe to a cause) is founder-
// gated and is NOT answered here. Pinned, not asserted, by
// `ObligationScreensPinTests.testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine`.

// MARK: - ObLapsedScreen (`obLapsed`)

/// `Tithe Prototype.dc.html:1447-1455`: `gutter: '24px'`, headline, sub, a
/// skye CTA with espresso ink, and a "View details" quiet link. No `gap` key,
/// no `statement` key, no `back` key.
///
/// STATEMENT BY DERIVATION. The node sets no `statement`, but `:754` computes
/// `stmt = !!d.statement || (dark && !hasBlock && !!d.headline)` and this node
/// carries none of `hasBlock`'s nine blocks — so `stmt` is TRUE. That settles
/// four things at once, none of them guessed: the headline is the 38pt
/// statement rung (`:127`), the head gap is 16 (`headGap: stmt ? '16px' :
/// '11px'`), the content column is bottom-anchored (`contentJustify: stmt ?
/// 'flex-end' : 'flex-start'`), the content gap is 30 (`contentGap: d.gap ||
/// (stmt ? '30px' : '28px')`), and the CTA block takes NO top padding
/// (`ctaPad: stmt ? '0px' : '20px'`). `reference/obLapsed.png` confirms the
/// bottom-anchored block.
struct ObLapsedScreen: View {
    var transferAction: () -> Void = {}
    var detailsAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// `TitheSessionChrome(showBack:)`. The fixture route and every existing
    /// call site keep the chrome's own default (a back control); the mapping
    /// layer sets this false where the flow gives `obLapsed` no back step.
    var showsBack: Bool = true
    /// Obligation plan Task 2 (fix round 1, F2): the Task 0 in-shell inset flag, passed straight
    /// through to `TitheGroundScreen`'s own `respectsBottomInset` below — this screen has no outer
    /// `.ignoresSafeArea()` of its own (unlike `ObPendingScreen`/`RedesignHomeScreen`);
    /// `TitheGroundScreen` is what owns safe-area handling here, and now takes the same flag.
    var respectsBottomInset: Bool = false
    /// Fix plan A Task 2, fix round 1 (row A3, ruling R-W). The one-render obligation notice —
    /// the same caption `RedesignHomeScreen` and `HomeIdleScreen` draw, in the same tokens.
    /// `obLapsed` is one of the states `.actionOutstanding` resolves to, so a withdrawn transfer
    /// or a failed check can land here; before this it landed on a screen with no renderer and
    /// said nothing. Empty (the default) draws nothing, so the `obLapsed` fixture capture does
    /// not move by a byte.
    var notice: String = ""
    /// Fix wave (ruling W-1, 2026-09-16). Called from the caption's own `.onAppear`, inside the
    /// `notice.isEmpty` gate, so it fires when a member can actually see the line and never when
    /// the caption is absent. `HomeView.refresh()` retires a notice only once this has been
    /// reported: retiring on a refresh COUNT meant the fulfill pop's refresh cleared a notice
    /// that had not been drawn. No-op by default, which is every fixture capture.
    var onNoticeShown: () -> Void = {}

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .standard,
                gutter: .dense,
                justify: .bottom,
                respectsBottomInset: respectsBottomInset
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline)
                        .font(TitheTypography.statementHeadline)
                        .tracking(TitheTypography.RedesignTracking.statementHeadline)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk)
                        .titheLineBox(.statementHeadline)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.headGap)

                    Text(Copy.sub)
                        .font(TitheTypography.subLarge)
                        .tracking(TitheTypography.RedesignTracking.subLarge)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(TitheColors.statementInk.opacity(TitheOpacity.statementSub))
                        .titheLineBox(.subLargeStatement)
                        // `:869` — `stmt` derives true (see the type note), so
                        // the sub takes the 30ch branch.
                        .frame(maxWidth: TitheSubMeasure.statement.points, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)

                    // Row A3 (ruling R-W). ONE caption line, `TitheDark.ink62` /
                    // `subtitleSmall` — the same view, the same tokens, as the other two Home
                    // screens' `noticeLine`. Never a modal, never a control.
                    if !notice.isEmpty {
                        Spacer().frame(height: Metrics.headGap)
                        Text(notice)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheDark.ink62)
                            .titheLineBox(.subtitleSmall)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityLabel(notice)
                            // Fix wave (ruling W-1, 2026-09-16). The render half of the latch:
                            // the caption reports its own appearance, and only then may
                            // `HomeView.refresh()` retire the notice. Inside the gate, so an
                            // absent caption reports nothing.
                            .onAppear(perform: onNoticeShown)
                    }

                    Spacer().frame(height: Metrics.gap)

                    // 00-SHELL's CTA block: `align-items:center;gap:8px`, and
                    // `padding-top: ctaPad`, which is 0 on a statement screen.
                    VStack(spacing: Metrics.ctaBlockGap) {
                        // `ctaBg: '#A8C8E6'` + `ctaInk: '#1E1515'` is exactly
                        // `.primary`'s own fill/ink pair on dark — the node
                        // states the default explicitly rather than overriding
                        // it, so no new style is needed here.
                        TithePillButton(Copy.cta, action: transferAction)
                        TitheQuietLink(Copy.secondary, action: detailsAction)
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            TitheSessionChrome(showBack: showsBack, backAction: backAction)
        }
    }

    /// Byte-identical to `:1447-1455`. The headline's apostrophe is the
    /// prototype's own `’` (a typographic right single quote); the CTA's
    /// is the prototype's own straight ASCII `'`. The two differ IN THE
    /// SOURCE and are reproduced as they are, not normalised to each other.
    enum Copy {
        /// Breaks embedded at the reference's own measured wrap points.
        /// `:127` sets the statement headline `text-wrap:pretty`, Chromium's
        /// last-line balancer, which SwiftUI has no equivalent for: inside the
        /// same 354pt column the reference breaks
        /// "The 7 days passed. / The transfer / hasn't moved." while SwiftUI
        /// wraps greedily and produces "The 7 days passed. / The transfer
        /// hasn't / moved." — three lines either way, different words on line
        /// 2, measured on iteration 1's own capture. Same mechanism and the
        /// same precedent as `AuditIntroScreen.Copy.headline`,
        /// `CommitUnlockScreen.Copy.headline` and `FitnessExitScreen`'s card
        /// line. THE WORDS ARE BYTE-IDENTICAL to the prototype; only the
        /// line breaks are placed.
        static let headline = "The 7 days passed.\nThe transfer\nhasn\u{2019}t moved."
        /// P-99 (step 2 rulings, addendum 36; H2b card): "P-99 replaces P-49". Replaces P-49 "It
        /// stays open until you move it or confirm on your word. Reclaiming cannot start again
        /// until it does." (FINAL 2026-09-19, founder "P-b-1", itself superseding the prototype's
        /// `Tithe Prototype.dc.html:1466`). Both ways out stay named; the second sentence now says
        /// what happens, in the refusal notice's own words.
        static let sub = "It stays open until you move it or confirm on your word. Reclaiming starts again once it does."
        static let cta = "I've made the transfer"
        static let secondary = "View details"
    }

    enum Metrics {
        /// `headGap: stmt ? '16px' : '11px'` — stmt derives true.
        static let headGap: CGFloat = 16
        /// `contentGap: d.gap || (stmt ? '30px' : '28px')` — no `gap` key.
        static let gap: CGFloat = 30
        /// 00-SHELL CTA block `gap:8px`.
        static let ctaBlockGap: CGFloat = 8
    }
}

// MARK: - ObDebtSettleScreen (`obDebtSettle`)

/// `Tithe Prototype.dc.html:1429-1445`: `back: true`, `gap: '20px'`, eyebrow
/// "Carried 10 days", headline "Choose how to settle it.", a two-card
/// `swipeCards` deck, CTA "Continue".
///
/// GUTTER 34, NOT 24 — a reported spec/markup divergence.
/// `07-obligation.md` says "All four screens use gutter 24". The node sets NO
/// `gutter` key, so the shell's own default applies (`gutter: d.gutter ||
/// '34px'`, `:855`), and `reference/obDebtSettle.png` agrees: its CTA pill
/// spans x 34.0-367.5pt where the other three screens' pills span
/// 24.0-377.5pt (measured this session on the shipped reference PNGs, not
/// inferred). Ground truth wins per `07-DECISIONS.md` §1; the doc line is
/// reported for correction, not silently followed.
///
/// STATEMENT BY DERIVATION, same as `obLapsed`: `swipeCards` is not one of
/// `:754`'s nine `hasBlock` blocks, so `stmt` is true — 38pt headline, head
/// gap 16, eyebrow ink `rgba(245,241,234,0.62)` (`:860`), CTA block with no
/// top padding. The node IS in `:748`'s `centeredFlow` array, so the head is
/// centred and the content top is 142.
///
/// FD-6 IS NOT ANSWERED HERE. "Give instead" shows the member's own set Tithe
/// ($25, the fixture) because that is what the markup renders. Whether that
/// routing is permitted is founder-gated; this view wires nothing and the
/// deck's selection is local visual state.
struct ObDebtSettleScreen: View {
    /// The deck's two cards, in the deck's own order — same shape plan 5 gave
    /// `FitnessExitScreen.Choice`, so the parent learns which one "Continue"
    /// applies to without this screen naming an engine type.
    enum Choice: Int, CaseIterable {
        case carryForward = 0
        case giveInstead = 1

        init(cardIndex: Int) { self = Choice(rawValue: cardIndex) ?? .carryForward }
    }

    let carryValue: String
    let giveValue: String
    var eyebrow: String = Copy.eyebrow
    var continueAction: (Choice) -> Void = { _ in }
    var backAction: () -> Void = {}

    @State private var selected = 0

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .centered,
                gutter: .standard,
                justify: .fill
            ) {
                VStack(spacing: 0) {
                    VStack(spacing: Metrics.headGap) {
                        TitheMicroLabel(
                            eyebrow,
                            tone: .flat,
                            ink: TitheColors.statementInk.opacity(Metrics.eyebrowOpacity)
                        )
                        Text(Copy.headline)
                            .font(TitheTypography.statementHeadline)
                            .tracking(TitheTypography.RedesignTracking.statementHeadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(TitheColors.statementInk)
                            .titheLineBox(.statementHeadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TitheSwipeDeck(cards: Copy.cards(carry: carryValue, give: giveValue), onSettle: { selected = $0 })
                        .frame(maxHeight: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TithePillButton(Copy.cta, action: { continueAction(Choice(cardIndex: selected)) })
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// Byte-identical to `:1429-1445`.
    enum Copy {
        static let eyebrow = "Carried 10 days"
        static let headline = "Choose how to settle it."
        static let cta = "Continue"

        /// EXACTLY TWO, in the source's own order. The carry card shows NATIVE
        /// UNITS (`this.group(s.target) + ' ' + s.unit`) — a Fitness
        /// obligation never shows dollars. "Give instead" exists ONLY at ten
        /// days carried (`07-obligation.md`'s own acceptance line); it must not
        /// appear on `fitnessExit`, and `FitnessExitScreen.Copy.cards` — the
        /// only other deck in the app — offers "Keep reclaiming" instead,
        /// verified by reading it, not assumed.
        static func cards(carry: String, give: String) -> [TitheSwipeDeck.Card] {
            [
                .init(
                    name: "Carry it forward",
                    value: carry,
                    line: "Stays open. No deadline changes.",
                    icon: .carry
                ),
                .init(
                    name: "Give instead",
                    value: give,
                    line: "Settled now, to a cause of your choosing.",
                    icon: .give
                ),
            ]
        }
    }

    enum Metrics {
        /// `headGap: stmt ? '16px' : '11px'` — stmt derives true.
        static let headGap: CGFloat = 16
        /// The node's own `gap: '20px'`.
        static let gap: CGFloat = 20
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 0
        /// `eyebrowInk: stmt ? 'rgba(245,241,234,0.62)' : inkFaint` (`:860`).
        static let eyebrowOpacity: Double = 0.62
    }
}

// MARK: - FulfillScreen (`fulfill`)

/// `Tithe Prototype.dc.html:1457-1469`: `gutter: '24px'`, `gap: '30px'`,
/// `contentTop: '168px'`, a `figure` block, headline and sub that BOTH branch
/// on `s.linked`, a two-row `moveRows` block that branches with them, a
/// footnote, a CTA and a quiet link.
///
/// NOT a statement screen: `figure` IS one of `:754`'s `hasBlock` blocks, so
/// `stmt` is false — 34pt title headline, head gap 11, sub lead 1.45, content
/// column top-anchored, CTA block padding-top 20. The node IS in
/// `:748`'s `centeredFlow` array, so the head is centred and the sub takes the
/// 28ch measure (the one branch narrow enough to bite a dense column).
///
/// ORDER. `07-obligation.md` states it as "figure -> eyebrow label -> headline
/// -> sub -> rows -> actions -> footnote". The markup's own template order is
/// figure -> head -> rows -> **footnote** -> actions (`:113`, `:126`, `:327`,
/// `:407`, `:412`) and `reference/fulfill.png` shows the footnote ABOVE the
/// pill. Reported divergence; the markup and the shipped reference agree with
/// each other and win. The audit's real point — rows BELOW the sentence, never
/// a top-heavy variant — holds either way.
///
/// TWO AUTO MARGINS. The footnote (`margin-top: footnotePush`, which is
/// `auto` here because the node sets no `footnoteTight`) and the CTA block
/// (`margin-top: ctaPush`, `auto` because `stmt` is false) BOTH carry one, and
/// CSS splits the free space equally between two auto margins. Two SwiftUI
/// `Spacer`s do the same — the identical shape `ConsequenceCarriedScreen`
/// already established, and the reason the ground screen is `justify: .fill`
/// rather than `.top` (a scaffold spacer would compete with these two and the
/// split would be wrong).
///
/// ATTESTED IS NOT VERIFIED. "I've made the transfer" produces a PENDING
/// record (`-> obPending`); "Confirm on my word" produces an attested one
/// (`-> obVerified`) that is never presented as verified. Both are fixture
/// callbacks here and settle nothing.
struct FulfillScreen: View {

    /// `s.linked`. The prototype's own default state is `linked: false`
    /// (`Tithe Prototype.dc.html:609`) and `reference/fulfill.png` is the
    /// NOT-LINKED rendering — verified by reading the reference ("Link the
    /// account you put it into." / "AMOUNT $25" / "INTO Not linked"), not
    /// assumed from the section prose, which leads with the linked copy.
    enum LinkState: Equatable {
        case linked, notLinked
    }

    var linkState: LinkState = .notLinked
    let amount: String
    /// Overrides `Copy.rows(for:amount:)`'s fixture account names with the
    /// member's real ones. `nil` (the fixture route's default) keeps the
    /// existing linked/not-linked fixture rows byte-identical.
    var rows: [TitheMoveRows.Row]? = nil
    var transferAction: () -> Void = {}
    var attestAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// The shipped rule (`HomeView.swift:992`,
    /// `lastCheckCapability.flatMap { $0 == .available ? nil : $0 }`, reading Home's own `@State
    /// lastCheckCapability` — a mirror of `settlementService.lastWitnessCapability`, refreshed
    /// in-process after each check): the quiet "Confirm on my word" link renders only where the
    /// witness cannot operate at all — a capability that IS available never shows it. Defaults
    /// true so every existing (fixture) call site is unchanged; the mapping layer supplies the
    /// real answer via `RedesignObligationMapping.attestVisible`.
    ///
    /// Citation corrected 2026-09-13 (plan 6 final review): this previously cited
    /// `HomeView.swift:924`, which lands inside the unrelated `.repair` hero case.
    var attestVisible: Bool = true
    /// Obligation plan 6 final-review fix (2026-09-13, G6/O5's working state, item 3): non-nil
    /// while `RedesignFulfillFlow` awaits the shipped `settle`/`attestWithLiveCapability` call —
    /// the VoiceOver label the shipped `FulfillSheet` already uses for the same wait
    /// (`Tithe/Screens/LedgerView.swift:740`, `"Checking for your transfer"`), not new copy. `nil`
    /// (the fixture route's default) keeps `Copy.cta` as the label, byte-identical.
    var workingLabel: String? = nil
    /// Hunt #20 (2026-09-20). A charity obligation is not a bank transfer, and this screen said it
    /// was in four places. The three overrides and the two visibility flags below carry the gift's
    /// words in from `RedesignObligationMapping.fulfillCopy`; every one is defaulted to exactly
    /// what the screen drew before, so the fixture route and the Future route are byte-identical.
    /// The gift arm OMITS the sub and the footnote rather than replacing them — no string is
    /// written for this screen.
    var headlineOverride: String? = nil
    var subVisible: Bool = true
    var footnoteVisible: Bool = true
    var ctaOverride: String? = nil
    /// U-12 (UX audit group 3, PROPOSAL 2026-09-20). One line under the amount, from
    /// `RedesignObligationMapping.daysLeftToMoveLabel` over `ObligationPolicy.windowCloses(for:)`
    /// — the deadline was previously disclosed only after it had passed (`obLapsed`'s "The 7
    /// days passed."). `nil` (every existing call site's default) omits the line entirely, not a
    /// blank — Do-NOT #8 — which is also how a Philanthropy or Fitness record reaches this screen
    /// unchanged: `RedesignFulfillFlow` never computes one for `.cause`/`.wellbeing`.
    var windowLabel: String? = nil
    /// Step 2 (rulings addendum 36, B4): the one resolved destination the `.linked` headline
    /// names. Live: `RedesignFulfillFlow` resolves it through `DestinationNaming.destination`.
    /// The default is the name her v2 sheet draws, for the fixture route.
    var destination: String = "Chase Savings"

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .custom(Metrics.contentTop),
                gutter: .dense,
                justify: .fill
            ) {
                VStack(spacing: 0) {
                    // `:114` — `column;align-items:center;gap:10px;
                    // padding-bottom:6px`. `TitheHeroFigure`'s own default
                    // `labelGap` is that 10.
                    TitheHeroFigure(
                        amount,
                        label: Copy.figureLabel,
                        variant: .figure,
                        labelPosition: .below,
                        labelTone: .soft
                    )
                    .padding(.bottom, Metrics.figureBottomPadding)
                    .frame(maxWidth: .infinity)

                    // U-12 (UX audit group 3, PROPOSAL). Directly under the amount, at the same
                    // fine-print rung the footnote below already uses on this screen — no new
                    // token, no re-spacing of anything but this added line.
                    if let windowLabel, !windowLabel.isEmpty {
                        Text(windowLabel)
                            .font(TitheTypography.subtitleSmall)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                            .titheLineBox(.subtitleSmall)
                            .frame(maxWidth: .infinity)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer().frame(height: Metrics.gap)

                    VStack(spacing: Metrics.headGap) {
                        Text(headlineOverride ?? Copy.headline(for: linkState, destination: destination))
                            .font(TitheTypography.headlineBold)
                            .tracking(TitheTypography.RedesignTracking.headlineBold)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(TitheColors.creamInk)
                            .titheLineBox(.headlineBold)
                            .fixedSize(horizontal: false, vertical: true)
                        // Copy test, Task 3 (FD-85, 2026-09-16). A nil sub draws nothing — no
                        // `Text`, and with it no `headGap` rung, since the `VStack` is then
                        // one child. The `.linked` state is the only one that returns nil.
                        if subVisible, let sub = Copy.sub(for: linkState) {
                            Text(sub)
                                .font(TitheTypography.subLarge)
                                .tracking(TitheTypography.RedesignTracking.subLarge)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                                .titheLineBox(.subLarge)
                                // `:869` — `stmt` false and `fulfill` is in the
                                // `centeredFlow` array, so 28ch.
                                .frame(maxWidth: TitheSubMeasure.centered.points, alignment: .center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Spacer().frame(height: Metrics.gap)

                    TitheMoveRows(rows ?? Copy.rows(for: linkState, amount: amount))

                    Spacer(minLength: Metrics.gap)

                    if footnoteVisible {
                        Text(Copy.footnote)
                            .font(TitheTypography.subtitleSmall)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.faint))
                            .titheLineBox(.subtitleSmall)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: Metrics.gap)

                    VStack(spacing: Metrics.ctaBlockGap) {
                        // Ruling A-3's de-duplication: `RedesignFulfillFlow.claim` already
                        // plays `TitheHaptics.action()` on this tap
                        // (`RedesignFulfillFlow.swift:94`), where it sits inside the
                        // double-tap latch — so the member feels the claim exactly once even
                        // while the witness check is in flight. `attestAction` rides a
                        // `TitheQuietLink`, which plays nothing of its own, so
                        // `RedesignFulfillFlow.attest`'s haptic (`:108`) stands alone and is
                        // left where it is. `ObLapsedScreen`'s own pill above keeps the
                        // default: `RedesignHomeFlow`'s `completeTransfer` plays nothing.
                        TithePillButton(ctaOverride ?? Copy.cta, haptic: .none, action: transferAction)
                            // 2026-09-20 (hunt #20): the fallback is the SIGHTED label, which is
                            // now `ctaOverride` wherever one is supplied — without this hop a
                            // member using VoiceOver would hear "I've made the transfer" on a
                            // screen whose button reads "Give now".
                            .accessibilityLabel(workingLabel ?? ctaOverride ?? Copy.cta)
                        if attestVisible {
                            // Fix plan A Task 2 (ruling R-A). `RedesignFulfillFlow.attest`
                            // plays `action()` into this closure (`:108`); the link defers.
                            TitheQuietLink(Copy.secondary, haptic: .none, action: attestAction)
                        }
                    }
                    .padding(.top, Metrics.ctaBlockTopPadding)
                    .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                // H-3 residual (polish round, 2026-09-07). At AX5 the CTA
                // block ran past the bottom frame edge and "Confirm on my
                // word" was unreachable (5,359px measured in the 836..874pt
                // inset). See `TitheAccessibilitySizeFallback` — a no-op at
                // every standard size, so the reference rendering is unchanged
                // by construction.
                .titheAccessibilitySizeFallback()
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// Byte-identical to `:1457-1469`. `figureLabel` is lower-case in the
    /// source and is uppercased at render time by `TitheMicroLabel`'s own
    /// `.textCase(.uppercase)`, exactly as the markup's own
    /// `text-transform:uppercase` does — the DATA is not shouted.
    enum Copy {
        static let figureLabel = "outstanding"
        static let footnote = "Tithe checks once each time you open it. It cannot move the money for you."
        static let cta = "I've made the transfer"
        static let secondary = "Confirm on my word"

        /// B4 (step 2 rulings, addendum 36): "Move it into %@.", the existing headline filled by
        /// `DestinationNaming.destination`. Replaces "Move it into your savings." for `.linked`;
        /// `.notLinked` is Task 8b's (D7) and unchanged here.
        static let linkedHeadlineFormat = "Move it into %@."

        static func headline(for state: LinkState, destination: String) -> String {
            switch state {
            case .linked: return String(format: linkedHeadlineFormat, destination)
            case .notLinked: return "Link the account you put it into."
            }
        }

        /// Copy test, Task 3 (FD-85, 2026-09-16). `.linked` returned "Tithe watches for it to
        /// arrive." and now returns nil — the screen draws no sub in that state. `footnote`,
        /// two blocks below on the same screen, states the same mechanic more precisely AND
        /// partly contradicted it: "watches" reads as continuous monitoring and the footnote
        /// says the check happens only when the member opens the app. Two statements of one
        /// cadence on a money screen left it ambiguous; the stronger one carries it alone.
        /// `.notLinked` is untouched — it states a different fact (why the check cannot run at
        /// all) and it is the state the fixture route draws.
        static func sub(for state: LinkState) -> String? {
            switch state {
            case .linked: return nil
            case .notLinked: return "Tithe cannot see it arrive until the account is linked."
            }
        }

        static func rows(for state: LinkState, amount: String) -> [TitheMoveRows.Row] {
            switch state {
            case .linked:
                return [.init("From", "Chase Checking"), .init("Into", "Chase Savings")]
            case .notLinked:
                return [.init("Amount", amount), .init("Into", "Not linked")]
            }
        }
    }

    enum Metrics {
        /// The node's own `contentTop: '168px'`.
        static let contentTop: CGFloat = 168
        /// The node's own `gap: '30px'`.
        static let gap: CGFloat = 30
        /// `headGap: stmt ? '16px' : '11px'` — `figure` makes `stmt` false.
        static let headGap: CGFloat = 11
        /// `:114`'s `padding-bottom:6px` on the figure block.
        static let figureBottomPadding: CGFloat = 6
        /// 00-SHELL CTA block `gap:8px`.
        static let ctaBlockGap: CGFloat = 8
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 20
    }
}

// MARK: - LedgerScreen (`ledger`)

/// `Tithe Prototype.dc.html:1471-1483`: `gutter: '24px'`, `gap: '20px'`,
/// headline "Every Tithe.", five `rows`, CTA "Done".
///
/// NOT a statement screen (`rows` is a `hasBlock` block): 34pt title headline,
/// head gap 11 — there is no sub here — content top-anchored at 124, CTA block
/// padding-top 20.
///
/// STATUS IS A WORD, NOT A COLOUR. Five distinct statuses render — Pending,
/// Verified, Settled, On your word, Lapsed — and only PENDING is tinted
/// (`tone: '#A8C8E6'`), because pending is the only one still moving. Lapsed
/// is NOT red; settled is NOT green. "On your word" is the attested status and
/// never reads "Verified": they are two different rows in the source and two
/// different words here.
///
/// The `rows` block is `TitheFactCell(style: .tile, emphasis: .label)` — the
/// same primitive `linkComplete`/`startingSchedule` already use for this exact
/// markup (`:353-368`), extended this phase with a `valueInk` parameter for
/// the one tinted row rather than forked.
struct LedgerScreen: View {
    var rows: [RedesignLedgerRow] = RedesignLedgerRow.fixture
    var doneAction: () -> Void = {}
    var backAction: () -> Void = {}
    /// Fix plan A Task 2 (gap-audit row A8). The empty ledger's one line, passed in as DATA:
    /// this file is router-only visual and `ObligationScreensPinTests
    /// .testPhase7NeverTouchesTheMoneyPathOrTheObligationEngine` bans `CopyBank` here, so
    /// `RedesignLedgerFlow` (Integration, where shipped types are allowed) supplies the shipped
    /// `CopyBank.Ledger.empty`. Empty on the fixture route, which has rows and never reads it.
    var emptyLine: String = ""

    var body: some View {
        ZStack {
            TitheGroundScreen(
                ground: .dark,
                contentTop: .standard,
                gutter: .dense,
                justify: .fill
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Copy.headline)
                        .font(TitheTypography.headlineBold)
                        .tracking(TitheTypography.RedesignTracking.headlineBold)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.headlineBold)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer().frame(height: Metrics.gap)

                    // Fix plan A Task 2 (gap-audit row A8). Two defects, one shape.
                    //
                    // 1. The rows sat in a `TitheGroundScreen` with no scroll of its own, so a
                    //    member with more Tithes than fit the column simply could not see the
                    //    rest of their own record — it clipped, silently.
                    // 2. An EMPTY ledger drew the headline over nothing at all, while
                    //    `CopyBank.Ledger.empty` ("Your tithes will appear here.") sat unused on
                    //    the redesign route. Do-NOT #9: the empty state is its own state.
                    //
                    // CORRECTED 2026-09-15 (fix round 1, ruling R-U). The comment that stood here
                    // claimed "no row and no control moved" and read the pair's 3,786 differing
                    // pixels as antialiasing inside a scroll layer. Half of that was false and is
                    // recorded as such: the pair's max channel delta is 207, not 1 — whole glyph
                    // edges appear in one capture and not the other — and the best-fit vertical
                    // shift is −0.45 device px. The rows really did move, sub-pixel.
                    //
                    // MEASURED, twice. Ruling R-U named plan 8's shape (`GeometryReader` →
                    // `ScrollView` → a floor `Layout` reporting `max(natural, regionHeight)`;
                    // `HabitsContentBlocks.swift:1015-1032`). Applied here it changed NOTHING:
                    // the pair still differed in exactly 3,786 px, best-fit dy still 0. That
                    // identifies the cause, and it is not the proposal the column resolves
                    // against — it is the scroll layer itself. A `ScrollView` hosts its content
                    // in its own rasterised layer, and text laid out at a fractional y renders
                    // one sub-pixel differently there than it does drawn straight into the
                    // column. No floor can fix that, because the floor is inside the layer.
                    //
                    // So the scroll is GATED ON OVERFLOW rather than always present.
                    // `ViewThatFits(in: .vertical)` measures the first candidate's ideal height
                    // against the space the column actually has: a record that FITS renders the
                    // shipped shape exactly — the same rows column, the same
                    // `Spacer(minLength: gap)` that reproduced the shell's `flex:1`, no scroll
                    // view anywhere in the tree, `ledger` byte-identical by `cmp` — and a record
                    // that does not fit falls through to plan 8's shape, which is where the floor
                    // earns its keep. One structure, two regimes, and the regime a member with
                    // five Tithes sees is the one the reference PNG holds.
                    if rows.isEmpty {
                        Text(emptyLine)
                            .font(TitheTypography.bodyMedium)
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft))
                            .titheLineBox(.bodyMedium)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: Metrics.gap)
                    } else {
                        ViewThatFits(in: .vertical) {
                            VStack(alignment: .leading, spacing: 0) {
                                rowsColumn
                                // The `rows` container is `flex:1` in the shell (`:354`), so it
                                // eats the free space and the CTA's own `margin-top:auto`
                                // resolves to nothing. ONE flexible spacer reproduces both at
                                // once; its `minLength` is the column's own `gap`. Verbatim the
                                // pre-Task-2 shape, which is why this arm is byte-identical.
                                Spacer(minLength: Metrics.gap)
                            }
                            GeometryReader { proxy in
                                ScrollView(.vertical) {
                                    LedgerScrollFloor(regionHeight: proxy.size.height) { rowsColumn }
                                }
                                .scrollIndicators(.hidden)
                                .scrollBounceBehavior(.basedOnSize)
                            }
                        }
                    }

                    TithePillButton(Copy.cta, action: doneAction)
                        .padding(.top, Metrics.ctaBlockTopPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            TitheSessionChrome(backAction: backAction)
        }
    }

    /// The rows themselves, extracted so the two `ViewThatFits` candidates above render ONE
    /// column rather than two transcriptions of it.
    private var rowsColumn: some View {
        VStack(spacing: Metrics.rowGap) {
            ForEach(rows) { row in
                TitheFactCell(.init(
                    row.label,
                    row.status,
                    note: row.note,
                    style: .tile,
                    emphasis: .label,
                    tone: row.isPending ? .flat : .soft,
                    valueInk: row.isPending ? TitheColors.skye : nil
                ))
            }
        }
    }

    enum Copy {
        static let headline = "Every Tithe."
        static let cta = "Done"
    }

    enum Metrics {
        /// The node's own `gap: '20px'`.
        static let gap: CGFloat = 20
        /// `:354` — the rows column's own `gap:9px`.
        static let rowGap: CGFloat = 9
        /// `ctaPad: stmt ? '0px' : '20px'`.
        static let ctaBlockTopPadding: CGFloat = 20
    }
}

/// **Fix plan A Task 2, fix round 1 (ruling R-U).** The one-subview host between `LedgerScreen`'s
/// scroll view and its rows column, on the OVERFLOWING arm only.
///
/// CORRECTED 2026-09-15 (fix round 2, ruling R-AF). The comment that stood here credited this
/// host with the fixture's byte-identity — "five fixture rows therefore resolve identically to
/// before (`ledger` byte-identical by `cmp`)". That is not what happens and the measurement says
/// so: with this host in place the pair still differed in 3,786 px at max channel delta 207,
/// exactly as it had without it. The five fixture rows FIT, so they take `ViewThatFits`'s FIRST
/// candidate and never reach this host at all — that is what makes `ledger` byte-identical, and
/// this type has nothing to do with it.
///
/// What it does do is keep a record that does NOT fit honest. A `ScrollView` proposes an
/// UNBOUNDED height to its content, so a column inside one is asked "how tall do you want to be?"
/// rather than "here is the region, fit in it". This host proposes the region height and reports
/// whichever is taller — the region, or the height the rows insisted on because they could not
/// fit — so an overflowing column is exactly as tall as its content and scrolls through it.
///
/// A SIBLING of `HabitsScrollFloor` (`HabitsContentBlocks.swift:1015-1032`), not an import of it:
/// `ObligationScreensPinTests` keeps this file clear of the other phases' symbols, and the two
/// hosts are eight lines each. Same shape, same reason, stated twice on purpose.
struct LedgerScrollFloor: Layout {
    let regionHeight: CGFloat

    /// The natural height is measured against an UNBOUNDED height, not against `regionHeight`.
    /// That is the one place this differs from `HabitsScrollFloor`, and it is measured, not a
    /// transcription slip: a ledger row's label WRAPS (`$10 to American Red Cross` is two lines),
    /// and a `VStack` handed a height smaller than its content compresses the compressible
    /// children to fit — so measuring against the region made that row truncate to
    /// `$10 to American Red Cro…` inside the scroll, where it wrapped outside it. Seen in the
    /// 15-row diagnostic capture, fixed here.
    ///
    /// CORRECTED 2026-09-16 (whole-plan fix wave, ruling W-4). This closed with "The Habits
    /// column has no wrapping child and never hit it", which Task 4b then measured and
    /// disproved: its 15-row diagnostic gave the Habits arms wrapping children on every row
    /// (the habit label, the proposal label, the two-line cue) and NOTHING truncated
    /// (`t4b-overflow-diag-habView.png`, `t4b-overflow-diag-habProposal.png`). The reason is
    /// the mechanism, not the absence of wrapping: `HabitsScrollFloor`'s subview is
    /// `HabitsFlexColumn`, which measures every `.content` child with
    /// `ProposedViewSize(width: width, height: nil)` — UNBOUNDED — and places it at exactly that
    /// natural height, so the region height it receives is spent on its own spacer arithmetic
    /// and never reaches a text child. This host's subview is a bare `VStack`, with nothing in
    /// between to do that, which is why the measurement has to be unbounded HERE. Two distinct
    /// scroll idioms, not one idiom with a lucky exception.
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let natural = subviews.first?
            .sizeThatFits(ProposedViewSize(width: width, height: nil)).height ?? 0
        return CGSize(width: width, height: max(natural, regionHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        view.place(at: CGPoint(x: bounds.minX, y: bounds.minY),
                   anchor: .topLeading,
                   proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

/// One ledger row. A plain, non-DEBUG value type — same "must compile in
/// Release" reasoning `RedesignScheduleRow` already established; the fixture
/// VALUES live on `fixture` below, which mirrors the prototype's own literal
/// array rather than reaching into `ScreenFixtures` for numbers the markup
/// states directly.
struct RedesignLedgerRow: Identifiable, Equatable {
    let id = UUID()
    let label: String
    /// The status WORD. Rendered uppercase by `TitheMicroLabel`'s `.value`
    /// rung, matching the markup's own `text-transform:uppercase` — the data
    /// stays sentence case, as the source writes it.
    let status: String
    let note: String
    /// Only pending is tinted. Modelled as a flag rather than a stored colour
    /// so the "one status is still moving" rule lives in one place and a row
    /// cannot be given an arbitrary hue at a call site.
    let isPending: Bool

    static func == (lhs: RedesignLedgerRow, rhs: RedesignLedgerRow) -> Bool {
        lhs.label == rhs.label && lhs.status == rhs.status
            && lhs.note == rhs.note && lhs.isPending == rhs.isPending
    }

    /// `Tithe Prototype.dc.html:1474-1478` verbatim, in the source's own
    /// order. Note the third row is a FITNESS obligation and shows native
    /// units ("1,500 steps"), never a dollar amount — `05-VISUAL-
    /// VERIFICATION.md`'s own checklist line and CLAUDE.md's Do-NOT #12.
    static let fixture: [RedesignLedgerRow] = [
        .init(label: "$25 to savings", status: "Pending", note: "Opened 2 hours ago", isPending: true),
        .init(label: "$25 to savings", status: "Verified", note: "Aug 18", isPending: false),
        .init(label: "1,500 steps", status: "Settled", note: "Aug 14", isPending: false),
        .init(label: "$10 to American Red Cross", status: "On your word", note: "Aug 9", isPending: false),
        .init(label: "$25 to savings", status: "Lapsed", note: "Aug 2", isPending: false),
    ]
}

// `#Preview` is NOT implicitly DEBUG-only — it expands in Release too, so a preview
// that names the `#if DEBUG` `ScreenFixtures` breaks the Release build exactly the way
// a property default did. The previews stay fixture-driven; the fence is what keeps
// them out of Release (integration plan Part 1, Task 1).
#if DEBUG
#Preview("obLapsed") { ObLapsedScreen() }
#Preview("obDebtSettle") {
    ObDebtSettleScreen(carryValue: ScreenFixtures.fitnessStepTargetLabel,
                       giveValue: ScreenFixtures.futureAmountLabel)
}
#Preview("fulfill — not linked") {
    FulfillScreen(linkState: .notLinked, amount: ScreenFixtures.futureAmountLabel)
}
#Preview("fulfill — linked") {
    FulfillScreen(linkState: .linked, amount: ScreenFixtures.futureAmountLabel)
}
#Preview("ledger") { LedgerScreen() }
#endif
