import SwiftUI

// MARK: - Write your own (habCustom, WORTHY_HABITS.md §5.08 / `Tithe Habits.dc.html` "custom")
//
// worthy-habits plan Task 8. Reached by tapping the bordered "Write your
// own" row inside `AddHabitSheet` (habAdd) — a pushed `NavigationLink`
// destination inside that sheet's own `NavigationStack`, not a separate
// modal, so the default system back button already satisfies the nav map's
// "Back from habCustom returns to the library sheet" (`WORTHY_HABITS.md`
// §7). No custom top bar is drawn here for the same reason `AddHabitSheet`
// draws none: the mockup's status-bar/logo/back-button chrome (node lines
// 27-45) is simulated device frame, not real screen content — every other
// shipped Habits screen already treats it that way.
//
// THE HARDEST INVARIANT IN THIS FEATURE (spec §3): custom text bypasses the
// brand vocabulary sweep, so it is shown ONLY to its author — never
// Community, never an aggregate, never an analytics event, never the v1
// support-fulfilled export path. This screen is where that text is first
// WRITTEN; `HabitsIsolationTests` is where the guarantee is enforced by a
// source scan. This view itself holds no part of that guarantee beyond not
// inventing a new leak: it calls `HabitsService.createCustomHabit`, the same
// value-type-boundary pattern every other Habits screen already holds (see
// `HabitsView.swift`'s and `AddHabitSheet.swift`'s own header notes) — no
// `@Query`/`ModelContext` here, no Firestore call of any kind from this file.
//
// Voice: permissive, not configurational — the field states what it is and
// gets out of the way (§5.08's own "Small enough to do today. Worded
// however you'd say it.").
struct HabitCustomView: View {
    @EnvironmentObject private var habitsService: HabitsService
    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""
    @State private var category: HabitCategory = .healthAndMovement
    @FocusState private var fieldFocused: Bool

    /// `WORTHY_HABITS.md` §5.08: "60 character maximum." Enforced here at
    /// entry (`onChange` clamp below) AND independently by
    /// `HabitsService.makeCustomRecord` — defense in depth, same pattern the
    /// service already uses for other invariants (see that method's header).
    static let characterLimit = 60

    // AX5 fix (Task 11 gate walk, second round): this body was a plain
    // top-anchored VStack with no ScrollView, inside AddHabitSheet's now-
    // adaptive-detent presentation (see that file's own fix). Even at
    // `.large`, AX5 (accessibility-XXXL) content — headline, wrapped sub,
    // the field (itself now multi-line via `axis: .vertical`), counter,
    // seven category chips, CTA — can still exceed the sheet's height; a
    // plain VStack neither scrolls nor shrinks to compensate, so it clips
    // silently (the exact failure class `ExitGateBody`'s own header
    // comment documents for the 2026-07-06 QA finding). Scrollable content
    // + a footer pinned outside the scroll mirrors `AddHabitSheet`'s own
    // `libraryScroll` + `footer` split one screen up in the SAME sheet —
    // consistent within this feature, not just with the house `ScrollView`
    // convention generally.
    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    eyebrow
                    Spacer().frame(height: 14)
                    headline
                    Spacer().frame(height: 12)
                    sub
                    Spacer().frame(height: 30)
                    field
                    Spacer().frame(height: 10)
                    counterRow
                    Spacer().frame(height: 34)
                    categoryEyebrow
                    Spacer().frame(height: 14)
                    categoryChips
                }
                .padding(.horizontal, TitheSpacing.xxl)
                .padding(.top, 24)
                // 100pt, not 20pt: the pinned ctaButton footer below sits
                // immediately outside this ScrollView with no shared layout
                // guide between them, so a small bottom pad left the last
                // category chip(s) scrolled only flush against the footer's
                // own top edge rather than fully clear of it — confirmed
                // on-device at AX5 (chips visibly crowded the CTA even at
                // maximum scroll). 100pt clears the footer's own height
                // (56pt button + 30pt bottom padding + margin) at every
                // content size.
                .padding(.bottom, 100)
            }

            ctaButton
                .padding(.horizontal, TitheSpacing.xxl)
                .padding(.bottom, 30)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(TitheColors.Habits.ground.ignoresSafeArea())
        .onChange(of: text) { _, newValue in
            if newValue.count > Self.characterLimit {
                text = String(newValue.prefix(Self.characterLimit))
            }
        }
    }

    // MARK: - Eyebrow (§5.08, verbatim: "Your own words")

    private var eyebrow: some View {
        Text(CopyBank.HabitsCustom.eyebrow)
            .font(TitheTypography.captionLarge)
            .tracking(2)
            .textCase(.uppercase)
            .foregroundColor(TitheColors.Habits.inkFaintest)
    }

    // MARK: - Headline + sub (§5.08, verbatim)

    private var headline: some View {
        Text(CopyBank.HabitsCustom.headline)
            .font(TitheTypography.headlineLarge)
            .foregroundColor(TitheColors.Habits.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var sub: some View {
        Text(CopyBank.HabitsCustom.sub)
            .font(TitheTypography.bodySmall)
            .foregroundColor(TitheColors.Habits.inkFaint)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Field (§5.08: "Single-line field: no box, 1px rail bottom border")

    private var field: some View {
        // AX5 fix (Task 11 gate walk finding): a plain single-line TextField
        // scrolls horizontally at accessibility-XXXL, hiding the START of
        // long typed input behind the cursor (observed: "Stretch my legs"
        // displayed as "retch my legs"). `axis: .vertical` (iOS 16+) lets
        // the field grow downward and wrap instead — no house precedent
        // existed for this yet (grepped: zero `axis: .vertical` usages
        // anywhere under Tithe/), so this is the first. The 60-char cap
        // (onChange clamp below + HabitsService.makeCustomRecord) already
        // bounds how tall it can grow.
        TextField(
            "",
            text: $text,
            prompt: Text(CopyBank.HabitsCustom.fieldPlaceholder)
                .foregroundColor(TitheColors.Habits.inkQuiet),
            axis: .vertical
        )
        .lineLimit(1...4)
        .focused($fieldFocused)
        .font(TitheTypography.headlineSmall)
        .foregroundColor(TitheColors.Habits.ink)
        .padding(.vertical, 14)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(TitheColors.Habits.rail),
            alignment: .bottom
        )
        .accessibilityLabel(CopyBank.HabitsCustom.fieldAccessibilityLabel)
        .accessibilityHint(CopyBank.HabitsCustom.fieldAccessibilityHint)
    }

    // MARK: - Split row (§5.08: hold-footnote left, live remaining count right)

    // AX5 fix (Task 11 gate walk finding): the node's own row
    // (`Tithe Habits.dc.html:254-256`) is `display:flex;flex-direction:row`
    // with no `align-items` override — CSS's default `stretch`, which for
    // two text nodes reads as top-of-line, not vertically centered.
    // SwiftUI's `HStack` defaults to `.center`, which at accessibility-XXXL
    // (the footnote wraps to 3 lines) put the counter floating mid-paragraph
    // against the wrapped middle line instead of anchored at the top —
    // observed as "Tithe can hold this, but never [45 left] check it."
    // `alignment: .top` matches the node's actual spacing intent.
    private var counterRow: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(CopyBank.HabitsCustom.holdFootnote)
                .font(TitheTypography.labelXSmall)
                .foregroundColor(TitheColors.Habits.inkQuiet)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(Self.remainingLabel(text: text))
                .font(TitheTypography.labelXSmall)
                .foregroundColor(TitheColors.Habits.inkQuiet)
                .monospacedDigit()
                .fixedSize()
                .accessibilityLabel(Self.remainingAccessibilityLabel(text: text))
        }
    }

    // MARK: - Category eyebrow + chips (§5.08: "Where it belongs", single-select)

    private var categoryEyebrow: some View {
        Text(CopyBank.HabitsCustom.categoryEyebrow)
            .font(TitheTypography.captionLarge)
            .tracking(2)
            .textCase(.uppercase)
            .foregroundColor(TitheColors.Habits.inkQuiet)
    }

    private var categoryChips: some View {
        FlowLayout(spacing: 8) {
            ForEach(HabitCategory.allCases, id: \.self) { candidate in
                categoryChip(candidate)
            }
        }
    }

    private func categoryChip(_ candidate: HabitCategory) -> some View {
        let selected = candidate == category

        return Button {
            TitheHaptics.tap()
            category = candidate
        } label: {
            Text(candidate.displayName)
                .font(TitheTypography.labelSmall)
                .foregroundColor(selected ? TitheColors.Habits.accentInk : TitheColors.Habits.ink)
                .padding(.horizontal, 15)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(selected ? TitheColors.Habits.accent : TitheColors.Habits.cellBg)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(candidate.displayName)
        .accessibilityAddTraits(selected ? [.isSelected] : [])
        .accessibilityHint(selected ? "" : "Double tap to select this category")
    }

    // MARK: - CTA (§5.08: inert until non-whitespace content)

    private var ctaButton: some View {
        let canSubmit = Self.canSubmit(text: text)

        return Button {
            TitheHaptics.tap()
            habitsService.createCustomHabit(name: text.trimmingCharacters(in: .whitespacesAndNewlines), category: category)
            dismiss()
        } label: {
            Text(CopyBank.HabitsCustom.ctaTitle)
                .font(TitheTypography.labelLarge)
                .foregroundColor(canSubmit ? TitheColors.Habits.accentInk : TitheColors.Habits.inkQuiet)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Capsule().fill(canSubmit ? TitheColors.Habits.accent : TitheColors.Habits.cellBgAlt))
        }
        .buttonStyle(.plain)
        .disabled(!canSubmit)
        .accessibilityLabel(CopyBank.HabitsCustom.ctaTitle)
        .accessibilityHint(canSubmit ? "" : "Write a habit before adding it")
    }

    // MARK: - Pure helpers (Screen Interrogation pins, no SwiftUI host needed —
    // same convention as `HabitsView.todayCountText`)

    /// The node's own `customOk` gate (`Tithe Habits.dc.html`:446):
    /// non-whitespace content required, independent of the 60-char cap.
    static func canSubmit(text: String) -> Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Raw (untrimmed) length against the cap — matches the node's own
    /// `customLeft` derivation (`Tithe Habits.dc.html`:488, `60 -
    /// text.length`), which counts whitespace too since the field's hard
    /// `maxLength` is a raw character count, not a trimmed one.
    static func remainingCount(text: String) -> Int {
        characterLimit - text.count
    }

    private static func remainingLabel(text: String) -> String {
        "\(remainingCount(text: text)) \(CopyBank.HabitsCustom.remainingSuffix)"
    }

    private static func remainingAccessibilityLabel(text: String) -> String {
        let remaining = remainingCount(text: text)
        return "\(remaining) \(remaining == 1 ? "character" : "characters") remaining"
    }
}

// MARK: - FlowLayout (minimal wrap container, §5.08: "flex-wrap:wrap;gap:8px")
//
// No wrapping-grid component exists elsewhere in the app (verified: zero
// `Layout`-conforming flow containers under `Tithe/`), so this is a small,
// file-scoped one rather than a shared component — the category-chip row is
// the only place this feature needs wrapping and nothing else in Habits
// does.
private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var measuredWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth > 0, rowWidth + spacing + size.width > maxWidth {
                totalHeight += rowHeight + spacing
                measuredWidth = max(measuredWidth, rowWidth)
                rowWidth = 0
                rowHeight = 0
            }
            rowWidth += (rowWidth > 0 ? spacing : 0) + size.width
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        measuredWidth = max(measuredWidth, rowWidth)

        return CGSize(width: maxWidth.isFinite ? maxWidth : measuredWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
