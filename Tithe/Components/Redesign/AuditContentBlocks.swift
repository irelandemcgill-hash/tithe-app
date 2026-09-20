import SwiftUI

// MARK: - Audit content blocks
//
// Redesign Phase 2 batch 2 (`_claude_code/screens/02-onboarding.md`: `auditIntro`,
// `auditPlatforms`, `auditRatings`, `auditCommitments`, `auditNoted`). `00-SHELL.md` names
// `choices` (hairline list) and `rateRows` as content-block GRAMMARS — not among Task 3's 9
// named primitives — same promotion-candidate status as `TithePathCell`/`TitheDealCell`/
// `TitheStepsList` (Phase 2 batch 1, `OnboardingContentBlocks.swift`). Shared here across
// `AuditPlatformsScreen`/`AuditCommitmentsScreen` (choices) and `AuditRatingsScreen` (rateRows)
// rather than duplicated, per the coding-style DRY rule.
//
// GROUND TRUTH (looked at first, per the assignment): every one of this batch's 5 reference PNGs
// (`reference/audit{Intro,Platforms,Ratings,Commitments,Noted}.png`) shows an EMPTY selection
// state — no choice row checked, no rating pill picked. `auditNoted.png`'s sub reads literally
// "Nothing is set yet. You set your own Tithe." (the echo-omitted branch), confirming the
// calibration fixture for this whole batch is "nothing chosen yet," not a representative
// pre-filled state (unlike `fork`'s `ScreenFixtures.redesignPath`, which the reference DOES show
// pre-selected). Screens below default their local `@State` to empty for this reason — verified
// against the reference images, not assumed.

// MARK: - TitheQuietTextButton
//
// `00-SHELL.md`'s CTA block "secondary" grammar: "height 44, padding 0 18, transparent, Roman 16,
// line 1.45, ink inkSoft." Promoted here from Phase 1's `GateScreenTimeScreen.swift`
// (`GateQuietTextButton`, private to that file) to a shared component — that file's own doc
// comment already flagged it as "a strong future-primitive candidate" once a second call site
// needed it. `auditIntro`'s "Skip the audit" is that second call site.
struct TitheQuietTextButton: View {
    let title: String
    /// Fix plan A Task 2 (row A9; ruling R-A) — `TitheQuietLink`'s twin shape gets the twin
    /// treatment: `tap()` in the primitive, `.none` the opt-out. See that type's own note.
    enum Haptic { case tap, none }
    var haptic: Haptic = .tap
    let action: () -> Void
    /// D15 (UX audit 2026-09-20): an inward hit-test inset at ONE edge, for two of these
    /// buttons sitting directly adjacent with zero visual gap (`PaywallScreen.legalLinksRow`).
    /// Net-zero idiom, the mirror of `ratingPill`'s ENLARGEMENT below: a NEGATIVE padding
    /// pulls that edge in BEFORE `contentShape` captures it, then the matching POSITIVE
    /// padding restores the original size for layout — the drawn text and its 18pt padding
    /// never move; only the (invisible) tappable region on that one edge shrinks. Zero by
    /// default, so every other call site is unaffected.
    var hitInsetLeading: CGFloat = 0
    var hitInsetTrailing: CGFloat = 0

    /// D12 (UX audit 2026-09-20): a `.disabled(...)` caller (`PaywallScreen`'s "Restore
    /// purchases" / "Try again") drew the exact same ink whether tappable or not.
    @Environment(\.isEnabled) private var isEnabled
    /// D11 (UX audit 2026-09-20): no pressed feedback at all — the pill's own treatment
    /// (`TithePillButton.body`), reused verbatim.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPressed = false

    private func handleTap() {
        if haptic == .tap { TitheHaptics.tap() }
        action()
    }

    var body: some View {
        Button(action: handleTap) {
            label
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in guard isEnabled else { return }; setPressed(true) }
                .onEnded { _ in setPressed(false) }
        )
    }

    // D15/D11 (UX audit 2026-09-20): both the hit-inset chain and the pressed treatment are
    // applied through their OWN small `@ViewBuilder` branch (`hitInset(_:)`, `pressed(_:)`)
    // rather than as an unconditional modifier fed a neutral/zero value — an attached
    // `.contentShape`/`.brightness`/`.offset` modifier forces SwiftUI through an offscreen
    // compositing pass EVEN at a value that should be a no-op, which measurably perturbed
    // this text's anti-aliasing at rest for every call site (found by `cmp` against the
    // `paywall` fixture, a few pixels' worth of channel difference on the glyph edges, on a
    // call site — "Restore purchases" — that sets neither `hitInset*` nor is ever pressed in
    // the capture). Branching keeps the tree IDENTICAL to before D11/D15 whenever both are at
    // their defaults, which is every call site but `legalLinksRow`'s two.
    private var base: some View {
        Text(title)
            .font(TitheTypography.bodySmall) // Roman 16
            // D12: disabled drops one rung, to the existing TitheOpacity.faint — not a
            // new value.
            .foregroundStyle(TitheColors.creamInk.opacity(isEnabled ? TitheOpacity.soft : TitheOpacity.faint))
            .titheLineBox(.bodySmall)
            .frame(height: Metrics.height)
            .padding(.horizontal, Metrics.horizontalPadding)
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func hitInset(_ content: some View) -> some View {
        if hitInsetLeading > 0 || hitInsetTrailing > 0 {
            content
                .padding(.leading, -hitInsetLeading)
                .padding(.trailing, -hitInsetTrailing)
                .contentShape(Rectangle())
                .padding(.leading, hitInsetLeading)
                .padding(.trailing, hitInsetTrailing)
        } else {
            content
        }
    }

    @ViewBuilder
    private func pressed(_ content: some View) -> some View {
        if isPressed {
            content
                .brightness(TitheButtonMotion.pressBrightness - 1)
                .offset(y: TitheButtonMotion.pressSettle)
        } else {
            content
        }
    }

    private var label: some View {
        pressed(hitInset(base))
    }

    private func setPressed(_ pressed: Bool) {
        withAnimation(TitheAnimation.motion(.easeOut(duration: Metrics.pressDuration), reduceMotion: reduceMotion)) {
            isPressed = pressed
        }
    }

    enum Metrics {
        static let height: CGFloat = 44
        static let horizontalPadding: CGFloat = 18
        static let pressDuration: Double = 0.14 // "140ms ease-out", the pill's own value
    }
}

// MARK: - TitheChoiceList / TitheChoiceRow ("choices" — hairline list, multi-select)
//
// `00-SHELL.md`: "VStack gap 2, scrolls. Row: full width, padding 19 / 2, bottom hairline 1pt,
// row gap 14. Name Medium 19, line 1.32, −0.015em. Optional line Roman 16, line 1.45, inkSoft.
// Trailing selector 22×22 circle — on: skye with a espressoDeep check (stroke 2.6); off: 1pt
// hairStrong ring." Used by `auditPlatforms` and `auditCommitments`
// (`screens/02-onboarding.md`'s only two "Hairline choices, multi-select" rows in this batch).
struct TitheChoiceList: View {
    let options: [String]
    @Binding var selection: Set<String>

    var body: some View {
        VStack(spacing: Metrics.rowGap) {
            ForEach(options, id: \.self) { option in
                TitheChoiceRow(name: option, isSelected: selection.contains(option)) {
                    toggle(option)
                }
            }
        }
    }

    /// Fix plan A, Task 1 (A2, ruling A-3). Both directions feel the same: taking an option off
    /// the list is as much an act as putting one on, and neither is judged.
    private func toggle(_ option: String) {
        if selection.contains(option) {
            selection.remove(option)
        } else {
            selection.insert(option)
        }
        TitheHaptics.selection()
    }

    enum Metrics {
        static let rowGap: CGFloat = 2 // "VStack gap 2"
    }
}

// MARK: - TitheSingleChoiceList ("choices" — hairline list, single-select)
//
// Same `00-SHELL.md` grammar and identical `TitheChoiceRow` visual, but radio semantics — the
// prototype's own `choiceList(items, field, single, labels)` helper (`Tithe Prototype.dc.html:
// 979-987`) branches on a `single` flag: `single ? s[field] === it : (s[field]||[]).indexOf(it)
// >= 0` for the "on" test, and `pick` either REPLACES the field (`self.set({[field]: it})`) or
// TOGGLES membership in a set — two genuinely different semantics, not a UI-only difference, so
// this is a sibling type (`Binding<String?>`) rather than overloading `TitheChoiceList`'s
// `Set<String>` binding with single-selection behavior bolted on. Added Phase 3
// (`_claude_code/screens/03-branches.md`: `fitGoal` — `choiceList([...], 'unit', true, [...])`
// — and `charityPicker` — `choiceList(CAUSES, 'cause', true)` — the batch's only two single-select
// hairline lists; `linkChoose` uses the DIFFERENT "weighted blocks" grammar instead, see
// `TitheWeightedChoiceBlock` in `BranchContentBlocks.swift`).
struct TitheSingleChoiceList: View {
    let options: [String]
    @Binding var selection: String?

    var body: some View {
        VStack(spacing: TitheChoiceList.Metrics.rowGap) {
            ForEach(options, id: \.self) { option in
                TitheChoiceRow(name: option, isSelected: selection == option) {
                    // Ruling A-3 names `TitheChoiceList`; this is its single-select sibling over
                    // the SAME `TitheChoiceRow` (see the type note above), and it is what
                    // `fitGoal` and `charityPicker` draw. Leaving it out would have left the
                    // Fitness unit and the charity — two of the 23 onboarding screens F2
                    // counted — silent, which is the finding the ruling exists to close.
                    // REPORTED as an extension of the ruling's four, not a silent one.
                    selection = option
                    TitheHaptics.selection()
                }
            }
        }
    }
}

struct TitheChoiceRow: View {
    let name: String
    var line: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    // 2026-09-03 cross-screen-diagnosis.md Part B: hairline-
                    // to-hairline row height measured 66.0pt (REF) vs 62.0pt
                    // (SHOT), a clean -4.0pt/row deficit on `auditPlatforms`/
                    // `auditCommitments` — spec arithmetic (padding 19+19 +
                    // hairline 1 + list-gap 2 + label line-box 19x1.32=
                    // 25.08) matches REF's 66.08pt. Same missing CSS
                    // line-height compensation as `TitheFactCell`
                    // (`TitheFactCell.swift`'s own dated correction comment,
                    // this session): `.lineSpacing()` measured to be a
                    // no-op on this single-line `Text` there, so this uses
                    // the same verified lever, an explicit frame, rather
                    // than repeating the ineffective one.
                    //
                    // SUPERSEDED 2026-09-03 (line-height round): that lever is
                    // now the house treatment `.titheLineBox(.labelLarge)`,
                    // whose box is the same 19 x 1.32 = 25.08pt derived from
                    // 02-TOKENS §3 rather than transcribed into a local
                    // constant. `Metrics.nameLineHeight` removed with it.
                    Text(name)
                        .font(TitheTypography.labelLarge) // Medium 19
                        .tracking(TitheTypography.RedesignTracking.subLarge) // 19 × -0.015 (same pt value at this size/em, distinct token name)
                        .foregroundStyle(TitheColors.creamInk)
                        .titheLineBox(.labelLarge)
                    if let line {
                        Text(line)
                            .font(TitheTypography.subtitleMedium) // Roman 16
                            .foregroundStyle(TitheColors.creamInk.opacity(TitheOpacity.soft)) // inkSoft
                            .titheLineBox(.bodySmall)
                    }
                }
                Spacer(minLength: Metrics.rowGap)
                selector
            }
            .padding(.vertical, Metrics.verticalPadding)
            .padding(.horizontal, Metrics.horizontalPadding)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(TitheColors.creamInk.opacity(TitheOpacity.hairline))
                    .frame(height: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var selector: some View {
        ZStack {
            Circle()
                .fill(isSelected ? TitheColors.skye : Color.clear)
            Circle()
                .strokeBorder(
                    isSelected ? Color.clear : TitheColors.creamInk.opacity(TitheOpacity.hairlineStrong),
                    lineWidth: Metrics.ringWidth
                )
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(TitheColors.espressoDeep)
            }
        }
        .frame(width: Metrics.selectorSize, height: Metrics.selectorSize)
    }

    enum Metrics {
        // "padding 19 / 2" — vertical 19, horizontal 2 (the screen's own 34pt gutter already
        // provides the side margin; this is the row's own tight inset on top of that).
        //
        // MEASURED MID-COURSE CORRECTION (Phase 2 batch 2's own loop, recorded not hidden —
        // same discipline `batch1-residual-diagnosis.md`'s manifesto-beat-1 correction
        // established): a row-start pixel scan suggested a per-row shortfall accumulating down
        // the list and this was bumped to 21 to compensate. Rebuilding and re-measuring showed
        // NO improvement (`auditPlatforms` 3.79% -> 3.83%, marginally worse) — the row-start
        // scan's crude glyph-stroke-based row detection was not precise enough to isolate a real
        // single-row shortfall from ordinary cross-renderer text-rendering noise. Reverted to the
        // literal spec value. The residual is attributed to that noise floor instead (see the
        // phase report) rather than chased further with an unconfirmed nudge.
        static let verticalPadding: CGFloat = 19
        static let horizontalPadding: CGFloat = 2
        static let rowGap: CGFloat = 14 // "row gap 14" — name block to trailing selector
        static let selectorSize: CGFloat = 22
        static let ringWidth: CGFloat = 1
        // REMOVED 2026-09-03 (line-height round): the ad-hoc line-spacing
        // nudge(s) this Metrics block carried are superseded by the ONE house
        // treatment, `.titheLineBox(_:)` — 02-TOKENS §3's own Line column
        // instead of a hand-tuned constant. Removed, not left as dead code.
    }
}

// MARK: - AuditRatingValue / TitheRateRow / TitheRateRows ("rateRows")
//
// `00-SHELL.md`: "VStack gap 26, scrolls. Name Medium 17, 1.32. Options: row gap 7, each flex:1,
// height 40, radius 999, 1pt border, label Roman 14. Selected: skye fill, espressoDeep ink,
// matching border. Unselected: transparent, inkSoft, border rgba(245,241,234,0.24)." Used only by
// `auditRatings` ("Each row: name Medium 17, then three 40pt pills — Worth it · Not sure ·
// Not worth it").
enum AuditRatingValue: String, CaseIterable, Equatable {
    case worthIt, notSure, notWorthIt

    /// Byte-verbatim, in this order — `screens/02-onboarding.md`'s `auditRatings` row.
    var label: String {
        switch self {
        case .worthIt: return "Worth it"
        case .notSure: return "Not sure"
        case .notWorthIt: return "Not worth it"
        }
    }
}

struct TitheRateRow: View {
    let name: String
    let selection: AuditRatingValue?
    let onSelect: (AuditRatingValue) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.nameToOptionsGap) {
            // 2026-09-03 scoped fix round: `cross-screen-diagnosis.md` Part B
            // flagged this `name` `Text` as sharing `TitheChoiceRow`'s own
            // missing-line-height-compensation bug by code inspection ("Name
            // Medium 17, 1.32" per `00-SHELL.md`, no `.lineSpacing()`/`.frame
            // (minHeight:)` applied) but could not confidently quantify it —
            // that diagnosis's own pixel measurement of this row wasn't clean
            // enough (the pill borders/labels overlap the simple luminance-
            // banding method it used for the hairline-bounded `TitheChoiceRow`
            // rows). Re-attempted this session against
            // `phase2-auditRatings-side-by-side.png`: also inconclusive for
            // the same reason (name-label glyph runs get contaminated by the
            // pill row immediately below in a narrow x-band scan) —
            // independently reproducing, not just citing, the prior
            // diagnosis's own noise finding. Applying the SPEC-derived value
            // instead: 17pt is the exact same font size as `TitheFactCell`'s
            // own `label` `Text` (also "Medium 17, 1.32"), whose 22.44pt
            // line-height (`TitheFactCell.Metrics.labelLineHeight`) is
            // already measured and pinned this same round (spec arithmetic
            // there matched a clean REF measurement exactly, and
            // `TitheChoiceRow`'s own 19pt/25.08pt case did too) — reusing
            // that constant here rather than minting a duplicate `22.44`
            // literal, verified lever (`.frame(minHeight:)`, not
            // `.lineSpacing()`, per this round's own repeated finding on
            // single-line `Text`).
            Text(name)
                // "Name Medium 17" — no named 17pt/Medium token in the central ramp; a direct
                // `.custom` call site is the documented escape hatch (same pattern
                // `TitheDealCell.valueFont`'s `.sentence` case already uses for its own
                // between-tokens size, `OnboardingContentBlocks.swift`).
                .font(Font.custom(TitheTypography.Face.medium, size: 17, relativeTo: .body))
                .foregroundStyle(TitheColors.creamInk)
                // 2026-09-03 (line-height round): was
                // `.frame(minHeight: TitheFactCell.Metrics.labelLineHeight)`.
                // `.bodyMedium` is 02-TOKENS §3's 17 / 1.32 row — the same
                // SIZE and the same Line value this row needs. The face here
                // is Medium, not §3's Roman, which changes the glyphs and not
                // the box, so the box is the right one to borrow (and it is
                // the same 22.44pt the removed constant carried).
                .titheLineBox(.bodyMedium)
            HStack(spacing: Metrics.optionGap) {
                ForEach(AuditRatingValue.allCases, id: \.self) { option in
                    ratingPill(option)
                }
            }
        }
    }

    @ViewBuilder
    private func ratingPill(_ option: AuditRatingValue) -> some View {
        let isSelected = selection == option
        Button {
            onSelect(option)
        } label: {
            Text(option.label)
                .font(TitheTypography.subtitleSmall) // Roman 14
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .foregroundStyle(isSelected ? TitheColors.espressoDeep : TitheColors.creamInk.opacity(TitheOpacity.soft))
                // Inside the pill's fixed `Metrics.pillHeight` (40, 02-TOKENS
                // §4), which dominates this 14 x 1.40 = 19.6pt box. Placed
                // BEFORE the frame deliberately — after it, the box would pad
                // outside the capsule and grow the row. See TithePillButton.
                .titheLineBox(.subtitleSmall)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.pillHeight)
                // Hit area only, score #10 fix round 1 (2026-09-20): the DRAWN pill stays
                // `Metrics.pillHeight` (40) — every modifier below still sees exactly that
                // frame, since the padding cancels to net zero before `.background` applies.
                // A `contentShape` snapshotted OUTSIDE positive padding really does enlarge the
                // hit region by `2 * padding` in SwiftUI; 40 + 2*2 = 44. No pixel moves.
                // CORRECTED 2026-09-20 (whole-plan review F8): the bare `.contentShape(Rectangle())`
                // above defaults to `kind: .interaction` — it enlarged pointer/touch hit-testing
                // but not the ACCESSIBILITY frame VoiceOver/Switch Control read, which still
                // followed the 40pt layout frame the negative padding restores. The second
                // `.contentShape(.accessibility, Rectangle())` below, at the same layer before the
                // negative padding, enlarges that frame too. Neither call draws anything.
                .padding(.vertical, 2)
                .contentShape(Rectangle())
                .contentShape(.accessibility, Rectangle())
                .padding(.vertical, -2)
                .background(isSelected ? TitheColors.skye : Color.clear)
                .overlay(
                    Capsule().stroke(
                        isSelected ? TitheColors.skye : TitheColors.creamInk.opacity(Metrics.unselectedBorderOpacity),
                        lineWidth: 1
                    )
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    enum Metrics {
        static let nameToOptionsGap: CGFloat = 12
        static let optionGap: CGFloat = 7
        static let pillHeight: CGFloat = 40
        /// `rgba(245,241,234,0.24)` — new value, not on the central ladder (nearest rungs
        /// `.light` 0.15 / `.medium` 0.3, neither matches); same "ship the measured literal"
        /// reasoning `TithePathCell.Metrics.unselectedLineOpacity` already established.
        static let unselectedBorderOpacity: Double = 0.24
    }
}

struct TitheRateRows: View {
    struct Row {
        let platform: String
        let selection: AuditRatingValue?
    }

    let rows: [Row]
    let onSelect: (String, AuditRatingValue) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.gap) {
            ForEach(rows, id: \.platform) { row in
                TitheRateRow(name: row.platform, selection: row.selection) { value in
                    // Fix plan A, Task 1 (A2, ruling A-3). Rating a platform is a pick in a set
                    // of five; it ticks like every other pick and says nothing about the answer.
                    TitheHaptics.selection()
                    onSelect(row.platform, value)
                }
            }
        }
    }

    enum Metrics {
        static let gap: CGFloat = 26
    }
}

// MARK: - RedesignAuditPlatform ("Which of these takes the most?" options)

enum RedesignAuditPlatform: String, CaseIterable {
    /// Order pinned — `screens/02-onboarding.md`'s `auditPlatforms` row: "Instagram, TikTok, X,
    /// YouTube, Reddit."
    case instagram, tikTok, x, youTube, reddit

    var label: String {
        switch self {
        case .instagram: return "Instagram"
        case .tikTok: return "TikTok"
        case .x: return "X"
        case .youTube: return "YouTube"
        case .reddit: return "Reddit"
        }
    }
}

// MARK: - AuditCommitmentOption ("What do you want back?" options)

enum AuditCommitmentOption: String, CaseIterable {
    /// Order pinned — `screens/02-onboarding.md`'s `auditCommitments` row: "My mornings,
    /// Evenings at home, Focus at work, Time with people."
    case myMornings, eveningsAtHome, focusAtWork, timeWithPeople

    var label: String {
        switch self {
        case .myMornings: return "My mornings"
        case .eveningsAtHome: return "Evenings at home"
        case .focusAtWork: return "Focus at work"
        case .timeWithPeople: return "Time with people"
        }
    }

    /// The echo phrase this option contributes to `auditNoted`'s composed sentence
    /// (`screens/02-onboarding.md`'s own worked example: "your mornings, your evenings at home,
    /// your focus at work and time with people"). NOT a mechanical "your " + label.lowercased()
    /// transform — the last item in the spec's own example drops "your" ("time with people," not
    /// "your time with people"), so this is a literal per-option lookup table, matching the
    /// example byte-for-byte rather than deriving it.
    var echoPhrase: String {
        switch self {
        case .myMornings: return "your mornings"
        case .eveningsAtHome: return "your evenings at home"
        case .focusAtWork: return "your focus at work"
        case .timeWithPeople: return "time with people"
        }
    }
}

extension AuditCommitmentOption {
    /// Part 2 plan 1, Task 3 (Ruling R5). `AuditCommitmentsScreen.primaryAction` emits a
    /// `Set<String>` of option LABELS, not `AuditCommitmentOption` cases — this is the lookup
    /// `RedesignAuditFlow`'s `auditNoted` step (`AuditNotedScreen(commitments:)`, which wants
    /// `[AuditCommitmentOption]`) and `RedesignAuditMapping.wants(for:)` both need. Returns the
    /// matching cases in `allCases` order (canonical order, never the `Set`'s own order) —
    /// additive, no string changes.
    static func options(forLabels labels: Set<String>) -> [AuditCommitmentOption] {
        allCases.filter { labels.contains($0.label) }
    }
}

// MARK: - AuditEcho — the `auditNoted` sub-sentence composer
//
// Pure — no SwiftUI dependency — so it is pinnable without instantiating a view, per house test
// convention (`DebugScreenRouter.resolve`, `Resolution` are the precedent this mirrors).
enum AuditEcho {
    /// "List joining is comma-separated with 'and' before the last item."
    /// `[] -> ""`, `["a"] -> "a"`, `["a","b"] -> "a and b"`, `["a","b","c"] -> "a, b and c"`.
    static func join(_ phrases: [String]) -> String {
        guard !phrases.isEmpty else { return "" }
        guard phrases.count > 1 else { return phrases[0] }
        let allButLast = phrases.dropLast().joined(separator: ", ")
        return "\(allButLast) and \(phrases.last!)"
    }

    /// "You want {…} back. Nothing is set yet. You set your own Tithe." — "If nothing was chosen
    /// the echo clause is omitted entirely — the sub is then just 'Nothing is set yet. You set
    /// your own Tithe.' Never render an empty echo or a placeholder."
    static func sub(for commitments: [AuditCommitmentOption]) -> String {
        let clause = join(commitments.map(\.echoPhrase))
        guard !clause.isEmpty else {
            return "Nothing is set yet. You set your own Tithe."
        }
        return "You want \(clause) back. Nothing is set yet. You set your own Tithe."
    }
}

#Preview("Choice list") {
    TitheGroundScreen(ground: .dark) {
        TitheChoiceList(options: RedesignAuditPlatform.allCases.map(\.label), selection: .constant(["Instagram"]))
    }
}

#Preview("Rate rows") {
    TitheGroundScreen(ground: .dark) {
        TitheRateRows(
            rows: [
                .init(platform: "Instagram", selection: .worthIt),
                .init(platform: "TikTok", selection: nil),
                .init(platform: "X", selection: .notWorthIt),
            ],
            onSelect: { _, _ in }
        )
    }
}
