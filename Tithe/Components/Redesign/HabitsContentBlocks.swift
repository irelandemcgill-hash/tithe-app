import SwiftUI

// MARK: - Worthy Habits content blocks (Phase 9)
//
// Ground truth `Tithe Habits.dc.html` — ONE component whose `screen` prop
// switches between the twelve habit surfaces, which is why these blocks are
// one file rather than one per screen. Line references below are that file's
// unless another is named.
//
// The section's spec doc is `WORTHY_HABITS.md`; `screens/09-worthy-habits.md`
// resolves it against the rest of the package. Where the doc's prose and the
// markup disagree the markup wins (07-DECISIONS §1) and the divergence is
// REPORTED, never resolved here — every such case is annotated `DIVERGENCE`.
//
// BOUNDARY: router-only visual. Nothing here reads `HabitsService`, the
// recommendation engine, or any persisted habit; every value is a fixture read
// off the markup's own constant tables.

// MARK: - Fixture data (`:341-388`, verbatim)

/// The prototype's own constant tables. Names and order are the source's;
/// every string is copy and is byte-identical to it.
enum HabitsFixture {

    /// `:341-349` — the seven categories, in the source's order.
    static let categories: [String] = [
        "Health & Movement",
        "Social & Connection",
        "Learning & Growth",
        "Life Admin",
        "Creative Expression",
        "Finances",
        "Spiritual & Reflective",
    ]

    /// `:351-354` — the seven stress sources.
    static let weighs: [String] = [
        "Work", "Relationships", "Health", "Money", "Time", "Sleep", "Purpose",
    ]

    /// `:410-411`'s initial `sel` — `{ health: true, creative: true }`, i.e.
    /// categories 0 and 4.
    static let selectedCategories: Set<Int> = [0, 4]
    /// `:411`'s initial `weighs` — `{ money: true, time: true }`, i.e. 3 and 4.
    static let selectedWeighs: Set<Int> = [3, 4]

    struct Pace {
        let name: String
        let sub: String
        let count: String
    }

    /// `:356-360`. `:412`'s initial `pace` is `moderate`.
    static let paces: [Pace] = [
        .init(name: "Gentle", sub: "A few small things.", count: "4 habits"),
        .init(name: "Moderate", sub: "A steady rhythm.", count: "5 habits"),
        .init(name: "Ambitious", sub: "A full practice.", count: "6 habits"),
    ]
    static let selectedPace = 1

    struct Proposal {
        let category: String
        /// `:528` renders `alts[(swapIdx[i] || 0) % alts.length]`; `:413`'s
        /// initial `swapIdx` is empty, so every row shows its FIRST alternate.
        let label: String
    }

    /// `:362-368`, first alternate of each row.
    static let proposals: [Proposal] = [
        .init(category: "Health & Movement", label: "Take a 10-minute walk"),
        .init(category: "Creative Expression", label: "Write something. Anything."),
        .init(category: "Finances", label: "Review one recurring expense"),
        .init(category: "Social & Connection", label: "Text a friend you haven't talked to"),
        .init(category: "Spiritual & Reflective", label: "Sit in silence for 5 minutes"),
    ]

    struct Habit {
        let id: String
        let label: String
        let days: String
    }

    /// `:370-376`.
    static let habits: [Habit] = [
        .init(id: "walk", label: "Take a 10-minute walk", days: "12 days"),
        .init(id: "write", label: "Write something. Anything.", days: "26 days"),
        .init(id: "expense", label: "Review one recurring expense", days: "3 days"),
        .init(id: "text", label: "Text a friend you haven't talked to", days: "5 days"),
        .init(id: "silence", label: "Sit in silence for 5 minutes", days: "8 days"),
    ]

    /// `:415`'s initial `done` — `{ walk: true, write: true }`.
    static let markedHabits: Set<String> = ["walk", "write"]

    struct LibraryGroup {
        let name: String
        let rows: [String]
    }

    /// `:378-386` — 22 habits in seven groups, which is the number
    /// `RedesignHabitsScreen.Copy.librarySub` states.
    /// Library copy is brand-owned (`WORTHY_HABITS.md` §5.07) and is
    /// transcribed, never edited.
    ///
    /// ⚠️ CORRECTED 2026-09-16 (copy test / FD-85). This comment quoted the sheet's sub as
    /// "written small on purpose"; that clause was cut from `librarySub` the same day, so
    /// the quotation named a string the app no longer carries.
    static let library: [LibraryGroup] = [
        .init(name: "Health & Movement", rows: [
            "Take a 10-minute walk", "Stretch for five minutes",
            "Take the stairs today", "Drink water before coffee",
        ]),
        .init(name: "Social & Connection", rows: [
            "Text a friend you haven't talked to", "Call someone older than you",
            "Eat one meal with someone",
        ]),
        .init(name: "Learning & Growth", rows: [
            "Read ten pages", "Learn one word in another language",
            "Watch nothing. Read instead.",
        ]),
        .init(name: "Life Admin", rows: [
            "Clear one surface", "Answer the email you've been avoiding",
            "Make tomorrow's list",
        ]),
        .init(name: "Creative Expression", rows: [
            "Write something. Anything.", "Take one photograph, on purpose",
            "Hum, play, or sing something",
        ]),
        .init(name: "Finances", rows: [
            "Review one recurring expense", "Check your balance without flinching",
            "Move a little to savings",
        ]),
        .init(name: "Spiritual & Reflective", rows: [
            "Sit in silence for 5 minutes", "Write down one thing you're grateful for",
            "Step outside before your phone",
        ]),
    ]

    /// `:388` / `:416` — `libAdded` starts as the five CHOSEN habit labels, so
    /// exactly those five read "Added" in the library.
    static let addedLibraryLabels: Set<String> = Set(habits.map(\.label))

    /// `:210`'s own count, stated in the header copy rather than derived, so a
    /// library edit cannot silently disagree with the sentence beside it.
    static var libraryRowCount: Int { library.reduce(0) { $0 + $1.rows.count } }
}

// MARK: - HabitsTheme (`Tithe Habits.dc.html:389-406`)
//
// `THEME` is a two-key object and every Habits surface reads its colours out of
// whichever key `mode` selects (`:429` — `THEME[p.mode === 'paper' ? 'paper' :
// 'espresso']`). `habViewLight` is the one node that passes `paper`
// (`Tithe Prototype.dc.html:801`), and `09-worthy-habits.md`'s screen table
// files it under **States**, not under the flow — so it is a STATE of `habView`
// and not a second screen, exactly as the two grounds are one theme object and
// not two components.
//
// Threaded through the Environment rather than passed down every block's
// initialiser: the blocks below are the same views on both grounds, and a
// parameter on each would be eleven parameters that must never disagree.
// `.espresso` is the default, so every screen built before this one renders
// byte-for-byte what it rendered before.
//
// Two rungs are the same on both grounds and are properties here anyway, so a
// block never reaches past the theme for a colour: `accent` (`#A8C8E6`) and
// `inkOnAccent` (`#1E1515`), which `:397`'s comment calls out as shared.
struct HabitsTheme: Equatable {
    let ground: Color
    let sheet: Color
    let ink: Color
    let inkFaint: Color
    let inkFaintest: Color
    let inkQuiet: Color
    let rail: Color
    let hair: Color
    let cellBg: Color
    let cellBgAlt: Color
    let scrimBase: Color
    let scrimAlpha: Double
    /// The `<input>` placeholder, which the markup leaves to the browser's UA
    /// default on both grounds — see `TitheDark.fieldPlaceholder`'s own note.
    let fieldPlaceholder: Color
    /// The outline-pill style this ground's "Add a habit" / "Try again" uses.
    let outlinePill: TithePillButton.Style
    /// Which `TitheGroundScreen.Ground` the shell should paint. A flag rather
    /// than the case itself: `Ground` is nested inside the generic
    /// `TitheGroundScreen<Content>`, so it is not nameable outside a
    /// specialisation, and the shell resolves it where it already has one.
    let isPaper: Bool

    /// Shared across both grounds (`:397`, and `WORTHY_HABITS.md §4`: "Accent
    /// `#A8C8E6` and its ink `#1E1515` are the same in both grounds").
    var accent: Color { TitheDark.blue }
    var inkOnAccent: Color { TitheDark.inkOnBlue }

    static let espresso = HabitsTheme(
        ground: TitheDark.ground,
        sheet: TitheDark.tile,
        ink: TitheDark.ink,
        inkFaint: TitheDark.ink70,
        inkFaintest: TitheDark.ink62,
        inkQuiet: TitheDark.ink55,
        rail: TitheDark.plainRail,
        hair: TitheDark.hairline,
        cellBg: TitheDark.habitCell,
        cellBgAlt: TitheDark.habitCellAlt,
        scrimBase: TitheDark.habitScrimBase,
        scrimAlpha: 0.58,
        fieldPlaceholder: TitheDark.fieldPlaceholder,
        outlinePill: .outlineHabits,
        isPaper: false
    )

    static let paper = HabitsTheme(
        ground: TitheDark.paperGround,
        sheet: TitheDark.paperSheet,
        ink: TitheDark.paperInk,
        inkFaint: TitheDark.paperInk68,
        inkFaintest: TitheDark.paperInk62,
        inkQuiet: TitheDark.paperInk55,
        rail: TitheDark.paperRail,
        hair: TitheDark.paperHairline,
        cellBg: TitheDark.paperCell,
        cellBgAlt: TitheDark.paperCellAlt,
        scrimBase: TitheDark.paperScrimBase,
        scrimAlpha: TitheDark.paperScrimAlpha,
        fieldPlaceholder: TitheDark.fieldPlaceholder,
        outlinePill: .outlineHabitsPaper,
        isPaper: true
    )
}

private struct HabitsThemeKey: EnvironmentKey {
    static let defaultValue = HabitsTheme.espresso
}

extension EnvironmentValues {
    var habitsTheme: HabitsTheme {
        get { self[HabitsThemeKey.self] }
        set { self[HabitsThemeKey.self] = newValue }
    }
}

// MARK: - Shared metrics

/// Every number the Habits surfaces share. One place, so a gutter or a content
/// top cannot drift between the eleven screens that use it.
enum HabitsMetrics {
    /// `:50` — `top:142px;bottom:38px;padding:0 32px`.
    static let contentTop: CGFloat = TitheLayout.contentTopCentered   // 142
    static let gutter: CGFloat = 32
    /// `:36-38` — the mark, centred, `top:70px`, `42 x 26px`, `markInk` =
    /// ink @ 0.92.
    static let markTop: CGFloat = 70
    static let markHeight: CGFloat = 26
    static let markOpacity: Double = 0.92
    /// `:40-42` — `left:16px;top:64px`, a 48pt hit target around a 20pt glyph
    /// at stroke 1.7.
    static let backLeading: CGFloat = 16
    static let backTop: CGFloat = 64
    static let backTapTarget: CGFloat = 48
    static let backGlyph: CGFloat = 20
    static let backStroke: CGFloat = 1.7
    /// `:45-46` — `left:32px;right:32px;top:112px;height:2px`.
    static let railInset: CGFloat = 32
    static let railTop: CGFloat = 112
    static let railHeight: CGFloat = 2

    /// `:293` — the shared CTA block, `margin-top:auto;padding-top:20px`.
    static let ctaBlockTop: CGFloat = 20
    /// `:296` — the footnote under a CTA, `padding-top:14px`, centred.
    static let ctaFootnoteTop: CGFloat = 14

    // Head block
    /// `:57` — the 18pt spacer under the quiz eyebrow row.
    static let quizEyebrowGap: CGFloat = 18
    /// `:104`, `:173`, `:247` — the 14pt spacer under a non-quiz eyebrow.
    static let eyebrowGap: CGFloat = 14
    /// `:62`, `:74`, `:86`, `:106` — headline to sub.
    static let headGap: CGFloat = 12
    /// `:64`, `:76`, `:88` — sub to the quiz's own block.
    static let quizBlockGap: CGFloat = 34
    /// `:108` — sub to the proposal rows.
    static let proposalBlockGap: CGFloat = 28

    // Cells
    /// `:111`, `:144`, `:215` — habit and proposal rows.
    static let cellRadius: CGFloat = 16
    static let cellGap: CGFloat = 10
    /// `:144` — `padding:15px 16px` on a habit row.
    static let habitRowPadV: CGFloat = 15
    static let habitRowPadH: CGFloat = 16
    /// `:111` — `padding:15px 18px` on a proposal row.
    static let proposalRowPadV: CGFloat = 15
    static let proposalRowPadH: CGFloat = 18
    /// `:144` / `:111` — the flex row gap inside a cell.
    static let cellRowGap: CGFloat = 14
    /// `:145` — the 28pt mark circle, 1.5pt rail ring when unmarked.
    static let circleSize: CGFloat = 28
    static let circleStroke: CGFloat = 1.5
    /// `:146` — the 14pt check glyph at stroke 2.4.
    static let checkGlyph: CGFloat = 14
    static let checkStroke: CGFloat = 2.4
    /// `:112` — the proposal row's own column gap between category and label.
    static let proposalTextGap: CGFloat = 5
    /// `:116` — the Swap button's `padding:8px 0`.
    static let swapPadV: CGFloat = 8

    // Chips
    /// `:67` / `:79` — `padding:15px 18px;border-radius:16px`, gap 10.
    static let chipPadV: CGFloat = 15
    static let chipPadH: CGFloat = 18
    static let chipRadius: CGFloat = 16
    static let chipGap: CGFloat = 10
    /// `:263` — the custom screen's own smaller chips,
    /// `padding:11px 15px;border-radius:14px`, gap 8.
    static let customChipPadV: CGFloat = 11
    static let customChipPadH: CGFloat = 15
    static let customChipRadius: CGFloat = 14
    static let customChipGap: CGFloat = 8

    // Pace rows (`:91-97`)
    static let paceRadius: CGFloat = 18
    static let pacePadV: CGFloat = 18
    static let pacePadH: CGFloat = 20
    static let paceGap: CGFloat = 10
    static let paceRowGap: CGFloat = 14
    static let paceTextGap: CGFloat = 4

    /// `:63`, `:75`, `:87` — the quiz subs' `max-width:30ch`, resolved against
    /// the sub's OWN face and size (Roman 16, `:63`) the way `TitheSubMeasure`
    /// already resolves the shell's 19pt one. A `ch` is not transcribable.
    static var subMeasure30: CGFloat {
        TitheMeasure.ch(30, face: TitheTypography.Face.roman, size: 16)
    }
    /// `:107`, `:176`, `:250` — the proposal / bind / custom subs' `32ch`.
    static var subMeasure32: CGFloat {
        TitheMeasure.ch(32, face: TitheTypography.Face.roman, size: 16)
    }

    // Fonts §3 does not carry a row for, taken through the table's own escape
    // hatch and REPORTED. Each is a literal in the markup, cited.
    /// Medium 16 / 1.45 — a habit row's label (`:148`), a proposal row's
    /// label (`:114`). §3's 16pt row is ROMAN; the box is identical because
    /// both faces measure 1.000 em (see `LineBox.naturalEm`), so this borrows
    /// `.bodySmall`'s box, the same pairing `RedesignClarityScreen.Metrics
    /// .mediumBody` already ships.
    static let mediumBody16 = Font.custom(TitheTypography.Face.medium, size: 16, relativeTo: .subheadline)
    /// Medium 15 / 1.45 — chips (`:67`), the pace sub (`:94`), the library
    /// rows (`:325`), every 15pt row. Box `.bodyMedium15`.
    static let mediumBody15 = Font.custom(TitheTypography.Face.medium, size: 15, relativeTo: .subheadline)
    /// Roman 15 — `Tithe Habits.dc.html:180`'s bind state line, which sets no
    /// `font-weight` and therefore inherits the root Roman where the title one
    /// line above it is Bold. 02-TOKENS §3 has no Roman-15 rung (its 15 is
    /// `bodyMedium15`'s line box only) — REPORTED table gap, cited not rounded.
    static let romanBody15 = Font.custom(TitheTypography.Face.roman, size: 15, relativeTo: .subheadline)
    /// Bold 17 / 1.32 / −0.015em — a pace row's name (`:93`) and the bind
    /// toggle's title (`:180`). §3's 17pt Bold row is `ctaLabel` at 1.20;
    /// this is 1.32, which is `bodyMedium`'s box on the Roman rung — borrowed
    /// for the same 1.000-em reason above.
    static let boldTitle17 = Font.custom(TitheTypography.Face.bold, size: 17, relativeTo: .headline)
    static let boldTitle17Tracking: CGFloat = -0.255 // 17 × -0.015
    /// Medium 14 / 1.40 — the Swap button (`:116`) and the Change link
    /// (`:138`).
    static let mediumCaption14 = Font.custom(TitheTypography.Face.medium, size: 14, relativeTo: .footnote)
    /// Medium 13 / 1.40 — the library's Add / Added pill (`:326`). Box
    /// `.caption13`.
    static let mediumCaption13 = Font.custom(TitheTypography.Face.medium, size: 13, relativeTo: .caption)
    /// Medium 22 / 1.24 / −0.02em — the custom field's own text (`:252`).
    /// §3's 22pt row is Bold `blockTitle` at the same 1.24, whose box this
    /// borrows.
    static let mediumField22 = Font.custom(TitheTypography.Face.medium, size: 22, relativeTo: .title2)
    /// R-1 (FD-57, copy P-16) — a habit's own cue, drawn as a sub-line under
    /// the label at 13.5pt. Roman, because every other quiet supporting line in
    /// this file is Roman (`HabitsBorderedRow`'s line, the footnotes) and the
    /// label above it is the Medium. 02-TOKENS §3 has no 13.5 rung — REPORTED
    /// table gap; the box it borrows is `.caption13` (13 × 1.40 = 18.2), the
    /// nearest rung and the same Roman face, which floors the line rather than
    /// fixing it.
    static let romanCue135 = Font.custom(TitheTypography.Face.roman, size: 13.5, relativeTo: .caption)
    /// The gap between a habit row's label and its cue. The same 4pt rung the
    /// file's other two-line cells use (`paceTextGap`, `bindToggleTextGap`).
    static let cueGap: CGFloat = 4
}

// MARK: - Glyphs
//
// Lucide paths, transcribed from the markup's own `<path d="…">` rather than
// approximated with SF Symbols: the reference draws an ARROW (a bar with a
// head), and `chevron.left`/`arrow.right` differ visibly in weight and length
// at these sizes.

/// `:41` — `M19 12H5M11 18l-6-6 6-6` on a 24-unit viewBox.
struct HabitsBackArrow: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        var p = Path()
        p.move(to: CGPoint(x: 19 * s, y: 12 * s))
        p.addLine(to: CGPoint(x: 5 * s, y: 12 * s))
        p.move(to: CGPoint(x: 11 * s, y: 18 * s))
        p.addLine(to: CGPoint(x: 5 * s, y: 12 * s))
        p.addLine(to: CGPoint(x: 11 * s, y: 6 * s))
        return p
    }
}

/// `:160`, `:318` — `M5 12h14M13 6l6 6-6 6` on a 24-unit viewBox.
struct HabitsForwardArrow: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        var p = Path()
        p.move(to: CGPoint(x: 5 * s, y: 12 * s))
        p.addLine(to: CGPoint(x: 19 * s, y: 12 * s))
        p.move(to: CGPoint(x: 13 * s, y: 6 * s))
        p.addLine(to: CGPoint(x: 19 * s, y: 12 * s))
        p.addLine(to: CGPoint(x: 13 * s, y: 18 * s))
        return p
    }
}

/// `:146` — `M20 6L9 17l-5-5` on a 24-unit viewBox.
struct HabitsCheck: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        var p = Path()
        p.move(to: CGPoint(x: 20 * s, y: 6 * s))
        p.addLine(to: CGPoint(x: 9 * s, y: 17 * s))
        p.addLine(to: CGPoint(x: 4 * s, y: 12 * s))
        return p
    }
}

// MARK: - TitheHabitsChrome
//
// `:29-48` — the mark, the back target, and the quiz progress rail. The mark
// is `markInk` = ink @ 0.92 (`:392`), i.e. CREAM, where the onboarding spine's
// own chrome draws it in `skye`; the two sheets genuinely differ and the
// reference PNGs show it, so this is a separate chrome rather than a parameter
// on `TitheOnboardingSpineChrome` (which also draws a 16-step progress track
// this section has no use for).
struct TitheHabitsChrome: View {
    @Environment(\.habitsTheme) private var theme
    /// `nil` hides the quiz rail. `:46` — `width:{{ quizPct }}`, which `:503`
    /// resolves to 33% / 66% / 100%.
    var quizProgress: CGFloat? = nil
    var showBack: Bool = true
    var backAction: () -> Void = {}

    var body: some View {
        ZStack {
            // A11y-corpus round, 2026-09-07: was `.accessibilityHidden(true)`.
            // `Tithe Habits.dc.html:36` is `role="img" aria-label="Tithe"`.
            Monogram(color: theme.ink.opacity(HabitsMetrics.markOpacity),
                     height: HabitsMetrics.markHeight)
                .padding(.top, HabitsMetrics.markTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .titheMarkAccessibility()

            if showBack {
                Button(action: backAction) {
                    HabitsBackArrow()
                        .stroke(theme.ink,
                                style: StrokeStyle(lineWidth: HabitsMetrics.backStroke,
                                                   lineCap: .round, lineJoin: .round))
                        .frame(width: HabitsMetrics.backGlyph, height: HabitsMetrics.backGlyph)
                        .frame(width: HabitsMetrics.backTapTarget, height: HabitsMetrics.backTapTarget)
                }
                .padding(.leading, HabitsMetrics.backLeading)
                .padding(.top, HabitsMetrics.backTop)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .accessibilityLabel("Back")
            }

            if let quizProgress {
                GeometryReader { geo in
                    let width = geo.size.width - HabitsMetrics.railInset * 2
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(theme.hair)
                            .frame(height: HabitsMetrics.railHeight)
                        Rectangle()
                            .fill(theme.accent)
                            .frame(width: width * quizProgress, height: HabitsMetrics.railHeight)
                    }
                    .frame(width: width)
                    .padding(.leading, HabitsMetrics.railInset)
                    .padding(.top, HabitsMetrics.railTop)
                }
                .accessibilityHidden(true)
            }
        }
        // Same safe-area rule `TitheOnboardingSpineChrome` documents: without
        // this every `.padding(.top:)` above lands a status bar lower.
        .ignoresSafeArea()
    }
}

// MARK: - TitheHabitsShell
//
// `:27` (the ground) + `:50` (the content column). The one scaffold every
// Habits screen sits in.
struct TitheHabitsShell<Content: View>: View {
    /// `:429` — the ground and every ink rung come from `THEME[mode]`. The
    /// shell is where the choice is made and published, so no block below it
    /// carries the mode as a parameter.
    var theme: HabitsTheme = .espresso
    var quizProgress: CGFloat? = nil
    var showBack: Bool = true
    /// **Task 2 fix round 1 (C1).** The habits column is a FIXED flex column: at five rows plus
    /// P-18's tenure hero the rest-day control was clipped by the screen edge, at six rows
    /// "Retake the values quiz" went with it, and at seven the "Add a habit" pill did too —
    /// leaving a member with no forward action at all, on a screen that did not scroll.
    ///
    /// A bare `ScrollView` is NOT the fix and was not used: `HabitsFlexColumn.sizeThatFits`
    /// needs a DEFINITE height to resolve its spacers against, and an unbounded proposal breaks
    /// the reference match (plan 7 hit the same wall — `TabSurfaceBlocks.swift:69-72`).
    ///
    /// **Corrected 2026-09-15 (plan 8 Task 3, R-27).** The shape described here before was a
    /// `.frame(minHeight: proxy.size.height)` on the column inside the scroll view. That shape
    /// was MEASURED and REJECTED in Task 2's fix round: a `minHeight` frame does not PROPOSE
    /// the region height, so the spacers resolved against the column's own natural height and
    /// seven arms came back with their spacers sprung open. The landed shape is
    /// `HabitsScrollFloor(regionHeight: proxy.size.height)` — a `Layout` that proposes the
    /// region height to the column, exactly as the fixed column was proposed it before, and
    /// reports `max(natural, regionHeight)`. A column that FITS therefore resolves against
    /// exactly the height it resolved against before (every capture unchanged, proved by `cmp`
    /// on all 22 nodes) while a column that OVERFLOWS is taller than the viewport and scrolls.
    /// Its other half is `HabitsFlexColumn.sizeThatFits` returning `max(..., contentFloor)`,
    /// without which an overflowing column would claim the viewport and overflow INSIDE the
    /// scroll view. See `HabitsScrollFloor` (`:1003`) for the four measured attempts.
    ///
    /// Off by default, so the `.loading` shell and every non-overflowing arm are untouched.
    var scrolls: Bool = false
    var backAction: () -> Void = {}
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack(alignment: .top) {
            TitheGroundScreen(
                ground: theme.isPaper ? .paper : .habits,
                contentTop: .centered,                       // 142 (`:50`)
                gutter: .custom(HabitsMetrics.gutter),       // 32  (`:50`)
                justify: .fill
            ) {
                if scrolls {
                    GeometryReader { proxy in
                        ScrollView(.vertical) {
                            HabitsScrollFloor(regionHeight: proxy.size.height) { content() }
                        }
                        .scrollIndicators(.hidden)
                        .scrollBounceBehavior(.basedOnSize)
                    }
                } else {
                    content()
                }
            }
            TitheHabitsChrome(quizProgress: quizProgress, showBack: showBack, backAction: backAction)
        }
        .environment(\.habitsTheme, theme)
    }
}

// MARK: - HabitsFlowRow
//
// `:65` / `:77` / `:261` — `display:flex;flex-wrap:wrap;gap:N`. A real flow
// layout rather than hand-grouped rows: the wrap points are then CoreText's
// own decision about the same strings at the same size, which is what the
// browser did.
struct HabitsFlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + spacing + size.width > maxWidth {
                widest = max(widest, x)
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += (x > 0 ? spacing : 0) + size.width
            rowHeight = max(rowHeight, size.height)
        }
        widest = max(widest, x)
        return CGSize(width: min(widest, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + spacing + size.width > maxWidth {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            if x > 0 { x += spacing }
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY + y),
                       proposal: ProposedViewSize(size))
            x += size.width
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - HabitsChip
//
// `:67` / `:79` / `:263` — selected is the accent fill with `#1E1515` ink,
// unselected is `cellBg` with full ink. No border in either state.
struct HabitsChip: View {
    @Environment(\.habitsTheme) private var theme
    let label: String
    var selected: Bool
    /// `habCustom`'s chips are the smaller rung (`:263`).
    var compact: Bool = false
    var action: () -> Void = {}

    var body: some View {
        // Fix plan A, Task 1 (A2, ruling A-3). The quiz chips and `habCustom`'s category chips
        // are picks in a set, so they tick. The duplicate this replaces lived in
        // `RedesignHabitsFlow.toggleChip` and covered only the quiz half — `selectCustomCategory`
        // was silent. Plan 8's mark rows keep PC-9's own `.tap`; nothing here doubles them.
        Button(action: { TitheHaptics.selection(); action() }) {
            Text(label)
                .font(HabitsMetrics.mediumBody15)
                .foregroundStyle(selected ? theme.inkOnAccent : theme.ink)
                .titheLineBox(.bodyMedium15)
                .padding(.vertical, compact ? HabitsMetrics.customChipPadV : HabitsMetrics.chipPadV)
                .padding(.horizontal, compact ? HabitsMetrics.customChipPadH : HabitsMetrics.chipPadH)
                .background(
                    RoundedRectangle(cornerRadius: compact ? HabitsMetrics.customChipRadius
                                                           : HabitsMetrics.chipRadius)
                        .fill(selected ? theme.accent : theme.cellBg)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - HabitsMarkCircle
//
// `:145-147` — 28pt (26pt on the Clarity card, `Tithe Tabs.dc.html:576`).
// Marked: accent fill, no border, an `inkOnBlue` check. Unmarked: transparent
// with a 1.5pt `rail` ring. NEVER a red or warning treatment — the section's
// second law ("no negative state").
struct HabitsMarkCircle: View {
    @Environment(\.habitsTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var marked: Bool
    var size: CGFloat = HabitsMetrics.circleSize
    var glyph: CGFloat = HabitsMetrics.checkGlyph

    var body: some View {
        ZStack {
            Circle()
                .fill(marked ? theme.accent : Color.clear)
            if !marked {
                Circle()
                    .strokeBorder(theme.rail, lineWidth: HabitsMetrics.circleStroke)
            }
            if marked {
                HabitsCheck()
                    .stroke(theme.inkOnAccent,
                            style: StrokeStyle(lineWidth: HabitsMetrics.checkStroke,
                                               lineCap: .round, lineJoin: .round))
                    .frame(width: glyph, height: glyph)
            }
        }
        .frame(width: size, height: size)
        // R-5 (ecosystem pass 1, S8 (v)) — the mark's colour transition, 200ms ease. The
        // ruling asks for 200ms and `TitheAnimation` has no 200ms EASE-OUT rung, so this is
        // `TitheAnimation.default` (`easeInOut`, `durationDefault` = 0.20) — the exact
        // duration, the nearest curve, REPORTED rather than a new constant minted here. Wrapped
        // in `TitheAnimation.motion(_:reduceMotion:)`, so Reduce Motion makes it instant.
        .animation(TitheAnimation.motion(TitheAnimation.default, reduceMotion: reduceMotion),
                   value: marked)
    }
}

// MARK: - HabitsHabitRow
//
// `:144-150` — the habits view's own row. `:214-220` is the same row without
// the tenure column (the hold screen); `showsTenure` is that parameter.
struct HabitsHabitRow: View {
    @Environment(\.habitsTheme) private var theme
    let label: String
    /// R-1 (FD-57, copy P-16) — the habit's own cue, drawn as a sub-line under the
    /// label. EMPTY draws nothing at all, which is why every fixture row is
    /// unchanged.
    var cue: String = ""
    let days: String
    var marked: Bool
    var showsTenure: Bool = true
    var action: () -> Void = {}
    /// R-10 (FD-57) — the cue chooser for THIS row. Offered through the gesture the row
    /// already affords (a long press) rather than a new drawn control: the habits view is
    /// deliberately calm, and every one of the twenty-two captures stays byte-identical
    /// because a gesture costs no pixels.
    var cueAction: (() -> Void)? = nil

    /// C-1 — what a screen reader says for this row. `.accessibilityLabel` on the Button
    /// OVERRIDES its children, so a cue drawn as a sub-line is silent unless it is folded in
    /// here (Task 0 concern 1). Static so the Clarity card's row can announce the same two
    /// facts the same way rather than composing its own sentence.
    static func announcement(label: String, cue: String) -> String {
        cue.isEmpty ? label : "\(label), \(cue)"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: HabitsMetrics.cellRowGap) {
                HabitsMarkCircle(marked: marked)
                VStack(alignment: .leading, spacing: HabitsMetrics.cueGap) {
                    Text(label)
                        .font(HabitsMetrics.mediumBody16)
                        .multilineTextAlignment(.leading)
                        // `:148` — a marked label RECEDES to `inkFaintest`. It
                        // does not gain a colour, a strike, or a badge.
                        .foregroundStyle(marked ? theme.inkFaintest : theme.ink)
                        .titheLineBox(.bodySmall)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if !cue.isEmpty {
                        Text(cue)
                            .font(HabitsMetrics.romanCue135)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(theme.inkQuiet)
                            .titheLineBox(.caption13)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if showsTenure {
                    Text(days)
                        .font(TitheTypography.subtitleSmall13)
                        .monospacedDigit()
                        .foregroundStyle(theme.inkQuiet)
                        .titheLineBox(.caption13)
                        .fixedSize()
                }
            }
            .padding(.vertical, HabitsMetrics.habitRowPadV)
            .padding(.horizontal, HabitsMetrics.habitRowPadH)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: HabitsMetrics.cellRadius)
                    .fill(theme.cellBg)
            )
        }
        .buttonStyle(.plain)
        // R-10: the cue chooser, on the gesture the row already affords. A long press adds
        // no control and no pixel; `nil` leaves the row exactly as it was.
        .modifier(HabitsCueGesture(action: cueAction))
        // R-5 (ecosystem pass 1, S8 (v)). The row announces as its habit, with its marked
        // state as the VALUE and the selected trait — the shipped card's own treatment
        // (`DashboardHabitCard.swift:106-108`), whose value strings are reused VERBATIM so
        // the two habit surfaces read the same to a screen reader. These are
        // system-register strings, not member copy: "Marked"/"Not marked" would be the
        // member's vocabulary and would make the two surfaces disagree.
        //
        // C-1: the LABEL carries the cue with the habit, because this modifier overrides the
        // children and the drawn sub-line would otherwise be silent.
        .accessibilityLabel(Self.announcement(label: label, cue: cue))
        .accessibilityValue(marked ? "Completed" : "Not completed")
        .accessibilityAddTraits(marked ? .isSelected : [])
    }
}

/// A long press that is genuinely ABSENT when there is nothing to open — attaching
/// `.onLongPressGesture { }` unconditionally would still claim the gesture and delay the
/// row's own tap.
private struct HabitsCueGesture: ViewModifier {
    let action: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let action {
            content
                .onLongPressGesture(perform: action)
                .accessibilityAction(named: RedesignHabitsScreen.Copy.cuePrompt, action)
        } else {
            content
        }
    }
}

// MARK: - HabitsBorderedRow
//
// The bordered invitation row (`:155-161`) and the library's custom entry
// (`:313-319`) are the same shape: a 1pt hairline border, 16pt radius, a
// two-line text column and a trailing 16pt forward arrow. One view, two call
// sites, per 03-PRIMITIVES' "add the parameter" rule.
struct HabitsBorderedRow: View {
    @Environment(\.habitsTheme) private var theme
    let title: String
    let line: String
    /// `:158` draws the invitation's line at `inkQuiet`; `:316` draws the
    /// library entry's at the same rung. Both 14 / 1.40.
    var padV: CGFloat = 15
    var padH: CGFloat = 18
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            HStack(spacing: HabitsMetrics.cellRowGap) {
                VStack(alignment: .leading, spacing: HabitsMetrics.paceTextGap) {
                    Text(title)
                        .font(HabitsMetrics.mediumBody15)
                        .foregroundStyle(theme.ink)
                        .titheLineBox(.bodyMedium15)
                    Text(line)
                        .font(TitheTypography.subtitleSmall)
                        .foregroundStyle(theme.inkQuiet)
                        .titheLineBox(.subtitleSmall)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                HabitsForwardArrow()
                    .stroke(theme.inkFaintest, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                    .frame(width: 16, height: 16)
            }
            .padding(.vertical, padV)
            .padding(.horizontal, padH)
            .frame(maxWidth: .infinity, alignment: .leading)
            // `:155` and `:313` both carry `border:1px solid …`. `box-sizing:
            // border-box` is set on both, but box-sizing only reinterprets a
            // SPECIFIED width/height — these rows are auto-height, so the
            // border still ADDS 2pt to the row and pushes everything below it
            // down. A SwiftUI `.strokeBorder` does not, so the border's own
            // box is spelled out here. Measured on `habAdd`: the library's
            // rows below "Write your own" sat 2pt high without it.
            .padding(1)
            .background(
                RoundedRectangle(cornerRadius: HabitsMetrics.cellRadius)
                    .strokeBorder(theme.hair, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - HabitsHead pieces
//
// The head block's headline, its gap and its sub are THREE flex items of the
// content column (`:123-125`), not one group — the gap between them is a
// `height:Npx` spacer div and shrinks with the rest when the column overflows
// (see `HabitsFlexColumn`). They are therefore separate views, composed by
// each screen directly into its own column.

struct HabitsEyebrowRow: View {
    @Environment(\.habitsTheme) private var theme
    let eyebrow: String
    /// The quiz screens put a right-aligned step count on the same baseline
    /// (`:53-56`); the proposal and custom screens carry the eyebrow alone.
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            TitheMicroLabel(eyebrow, tone: .surfaceFaintest, ink: theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let trailing {
                Text(trailing)
                    .font(TitheTypography.subtitleSmall)
                    .monospacedDigit()
                    .foregroundStyle(theme.inkFaintest)
                    .titheLineBox(.subtitleSmall)
            }
        }
    }
}

struct HabitsHeadline: View {
    @Environment(\.habitsTheme) private var theme
    let text: String
    var box: TitheTypography.LineBox = .headlineBold
    var font: Font = TitheTypography.headlineBold
    var tracking: CGFloat = TitheTypography.RedesignTracking.headlineBold

    var body: some View {
        Text(text)
            .font(font)
            .tracking(tracking)
            .foregroundStyle(theme.ink)
            .titheLineBox(box)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct HabitsSub: View {
    @Environment(\.habitsTheme) private var theme
    let text: String
    /// `.infinity` where the source sets no `max-width` (`:125` is the only
    /// sub in the file without one).
    var measure: CGFloat

    var body: some View {
        Text(text)
            .font(TitheTypography.bodySmall)
            .foregroundStyle(theme.inkFaint)
            .titheLineBox(.bodySmall)
            .frame(maxWidth: measure, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - HabitsCTABlock
//
// `:292-299` — `margin-top:auto;padding-top:20px`, the pill, then an optional
// centred footnote at `padding-top:14px`.
struct HabitsCTABlock: View {
    @Environment(\.habitsTheme) private var theme
    let label: String
    /// `:499-501` — a gated CTA is `cellBgAlt` / `inkQuiet` / `cursor:default`.
    var gated: Bool = false
    var footnote: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            TithePillButton(label, style: gated ? .gated : .primary, enabled: !gated, action: action)
            if let footnote {
                Spacer().frame(height: HabitsMetrics.ctaFootnoteTop)
                Text(footnote)
                    .font(TitheTypography.subtitleSmall)
                    .foregroundStyle(theme.inkQuiet)
                    .titheLineBox(.subtitleSmall)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, HabitsMetrics.ctaBlockTop)
    }
}

// MARK: - HabitsFlexColumn
//
// THE MECHANISM THIS SECTION TURNS ON, measured not assumed.
//
// `:50` makes the Habits content column `display:flex;flex-direction:column`
// inside a region fixed at `top:142px;bottom:38px` — 694pt. The habits view's
// own content is TALLER than that, and in CSS an overflowing flex column does
// not simply overflow: every item with `flex-shrink:1` (the default) and a
// resolvable `min-height:0` gives space back proportionally. The `height:Npx`
// divs the file uses as spacers are exactly those items — empty, so their
// min-content height is 0 — while the text blocks and cells keep
// `min-height:auto` and do not shrink below their content.
//
// So the reference is drawn with SHRUNK spacers, and a build that lays the
// declared spacer values out verbatim is too tall by the whole overflow.
// Measured on `reference/habView.png` against the first build of this screen:
//
//   | gap                 | declared | reference | build |
//   |---|---|---|---|
//   | headline -> sub     | 10 (`:124`) | 2.5  | 10 |
//   | sub -> count        | 26 (`:126`) | 5.0  | 26 |
//   | count -> list       | 20 (`:141`) | 5.0  | 20 |
//   | list -> invitation  | 16 (`:154`) | 4.0  | 16 |
//   | invitation -> note  | 14 (`:163`) | 5.0  | 14 |
//   | note -> "Add a habit" | 20 (`:165` padding) | 20 | 20 |
//
// The five SPACER divs shrank from 86pt to ≈21.5; the `padding-top:20` on the
// pinned bottom group did NOT, because padding is not a flex item. The habit
// rows' own pitch (68pt, and 86pt for the two-line row) is IDENTICAL in both,
// which is the control: content did not shrink, spacers did.
//
// This layout is that rule, and nothing more. With free space it behaves
// exactly like `VStack { … Spacer() … }` — the `.auto` item takes the slack,
// which is CSS `margin-top:auto`.
enum HabitsFlexRole: Equatable {
    /// A block that keeps its natural height (`min-height:auto`).
    case content
    /// A `height:Npx` spacer div — shrinks proportionally on overflow.
    case spacer(CGFloat)
    /// `margin-top:auto` — takes ALL positive free space, and none when the
    /// column overflows.
    case auto
}

struct HabitsFlexRoleKey: LayoutValueKey {
    static let defaultValue: HabitsFlexRole = .content
}

extension View {
    func habitsFlexRole(_ role: HabitsFlexRole) -> some View {
        layoutValue(key: HabitsFlexRoleKey.self, value: role)
    }
}

/// A `height:Npx` spacer div, tagged so `HabitsFlexColumn` can shrink it.
struct HabitsFlexSpacer: View {
    let height: CGFloat
    init(_ height: CGFloat) { self.height = height }
    var body: some View {
        Color.clear
            .frame(height: height)
            .habitsFlexRole(.spacer(height))
    }
}

/// **Task 2 fix round 1 (C1).** The one-subview host that stands between the scroll view and
/// `HabitsFlexColumn`, and the piece the first two attempts were missing.
///
/// A `ScrollView` proposes an UNBOUNDED height to its content, so a column inside one is asked
/// "how tall do you want to be?" rather than "here is the region, fit in it" — and
/// `HabitsFlexColumn` answered with its unshrunk natural total. `.frame(minHeight:)` cannot fix
/// that: a minimum floors the child, it does not propose to it. Measured, not guessed: with the
/// bare `minHeight` shape, every arm that scrolls (`habView`, `habNone`, `habAll`, `habAdd`,
/// `habProposal`, `habViewLight`, `habViewBound`) came back with its spacers sprung open.
///
/// So this host PROPOSES the region height to the column, exactly as the fixed column was
/// proposed it before, and then reports whichever is taller — the region, or the height the
/// column insisted on because even fully-collapsed spacers could not make its content fit. A
/// column that fits therefore resolves identically to before (all 22 captures byte-identical)
/// and a column that cannot fit is the height the scroll view scrolls through.
struct HabitsScrollFloor: Layout {
    let regionHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let natural = subviews.first?
            .sizeThatFits(ProposedViewSize(width: width, height: regionHeight)).height ?? 0
        return CGSize(width: width, height: max(natural, regionHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        view.place(at: CGPoint(x: bounds.minX, y: bounds.minY),
                   anchor: .topLeading,
                   proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

struct HabitsFlexColumn: Layout {
    private func natural(_ view: LayoutSubview, width: CGFloat) -> CGFloat {
        switch view[HabitsFlexRoleKey.self] {
        case .spacer(let base): return base
        case .auto: return 0
        case .content: return view.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
    }

    /// The height below which this column CANNOT be squeezed: the content items' own natural
    /// heights, with every spacer at its floor of 0 and every `auto` at 0. It is the same
    /// asymmetry `resolvedHeights` is built on — spacers shrink, content never does — read as a
    /// number instead of applied as a rule.
    private func contentFloor(_ subviews: Subviews, width: CGFloat) -> CGFloat {
        subviews.reduce(0) { sum, view in
            if case .content = view[HabitsFlexRoleKey.self] { return sum + natural(view, width: width) }
            return sum
        }
    }

    /// **Task 2 fix round 1 (C1).** `max(proposal.height ?? total, contentFloor)`.
    ///
    /// The old form was `proposal.height ?? total`: the column claimed the PROPOSED height
    /// whatever its content measured, which is what a `flex` column does inside a fixed
    /// viewport — and inside `TitheHabitsShell`'s new scroll view it would claim the viewport
    /// and overflow INSIDE it, so the column still would not scroll.
    ///
    /// The floor is `contentFloor`, **not** the natural total. Measured, not guessed: a first
    /// attempt used `max(proposal.height ?? 0, total)` and moved TEN of the twenty-two captures,
    /// because the fixture column is ALREADY taller than its region and the reference match
    /// depends on its spacers shrinking to fit (this file's own header: "five spacers 86pt ->
    /// ≈21.5"). Returning `total` handed `placeSubviews` a container as tall as the unshrunk
    /// column, free space went to zero, and every spacer sprang back to full size.
    ///
    /// So: while the column can still absorb the overflow by shrinking its spacers it keeps
    /// claiming exactly the region height, and every capture resolves as it always did. Only
    /// when even fully-collapsed spacers cannot make the CONTENT fit does it grow — and that
    /// height is what the scroll view scrolls through.
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let total = subviews.reduce(0) { $0 + natural($1, width: width) }
        return CGSize(width: width, height: max(proposal.height ?? total, contentFloor(subviews, width: width)))
    }

    /// The whole resolution rule, as a pure function of the roles, each item's
    /// own natural height and the container's height — so it can be pinned
    /// without a view tree (`Layout.Subviews` is not constructible in a test).
    /// `placeSubviews` does nothing but call this and walk the result.
    ///
    /// CSS: positive free space goes to the `margin-top:auto` item(s); negative
    /// free space is taken back from the shrinkable spacers in proportion to
    /// their base size, floored at 0. CONTENT NEVER SHRINKS — that asymmetry is
    /// the whole mechanism, and it is what `HabitsFlexColumn`'s header measured
    /// off `reference/habView.png` (five spacers 86pt -> ≈21.5, habit-row pitch
    /// unchanged at 68pt).
    static func resolvedHeights(roles: [HabitsFlexRole],
                                natural: [CGFloat],
                                containerHeight: CGFloat) -> [CGFloat] {
        let total = natural.reduce(0, +)
        let free = containerHeight - total
        let autoCount = roles.filter { $0 == .auto }.count
        let spacerBase = roles.reduce(CGFloat(0)) { sum, role in
            if case .spacer(let base) = role { return sum + base }
            return sum
        }
        let shrinkScale: CGFloat = (free < 0 && spacerBase > 0)
            ? max(0, 1 + free / spacerBase)
            : 1
        let autoShare: CGFloat = (free > 0 && autoCount > 0)
            ? free / CGFloat(autoCount)
            : 0

        return roles.indices.map { index in
            switch roles[index] {
            case .spacer(let base): return base * shrinkScale
            case .auto: return autoShare
            case .content: return natural[index]
            }
        }
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let width = bounds.width
        let roles = subviews.map { $0[HabitsFlexRoleKey.self] }
        let heights = Self.resolvedHeights(
            roles: roles,
            natural: subviews.map { natural($0, width: width) },
            containerHeight: bounds.height
        )

        var y = bounds.minY
        for index in subviews.indices {
            subviews[index].place(at: CGPoint(x: bounds.minX, y: y),
                                  proposal: ProposedViewSize(width: width, height: heights[index]))
            y += heights[index]
        }
    }
}
