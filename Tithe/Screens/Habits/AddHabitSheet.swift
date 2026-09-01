import SwiftUI

// MARK: - Add Habit Sheet (habAdd, WORTHY_HABITS.md §5.07 / `Tithe Habits.dc.html` "add library")
//
// worthy-habits plan Task 7. Rebuilt to the node's single-scroll grammar —
// the shipped `AddHabitTab` enum / `tabPicker` is REMOVED, along with the
// inline `customForm` tab it switched between. WORTHY_HABITS.md's own nav
// map (§7): `habView ─ Add a habit ──► habAdd (sheet) ─ Write your own ─►
// habCustom` — "Write your own" is its OWN screen reached by tapping a
// bordered row inside this sheet, never a tab within it.
//
// Routes entirely through `HabitsService` (Task 2's value-type register) —
// no `@Query`/`ModelContext` here, the same boundary every other Habits
// screen already holds (see `HabitsView.swift`'s header note). Adding calls
// `HabitsService.toggleLibraryMembership(_:)` (new in this task), which
// holds the only SwiftData code this feature needs for library membership.
//
// Tapping "Add"/"Added" TOGGLES membership immediately (§5.07: "Tapping
// toggles membership immediately" — the node's own `libAdded` toggle,
// `Tithe Habits.dc.html` line 553). This is a deliberate parity choice with
// the design authority over the previously-shipped behavior, which disabled
// re-tap on an already-added row instead of letting it be removed.
//
// `HabitCustomAddPlaceholder` at the bottom of this file is a WIRING-FLAG,
// not an invention: the ROUTE to `habCustom` is real (the "Write your own"
// row is a live `NavigationLink`), but the real destination
// (`HabitCustomView`) does not exist until Task 8. Task 8's own Step 5
// replaces this placeholder with the real screen and deletes this stub —
// see `AddHabitSheetTests.test_writeYourOwnRoutesToOwnScreen`, the
// `XCTExpectFailure`-wrapped pin that tracks the handoff.
//
// Voice: calm, permissive — the library states what it is and stops.

struct AddHabitSheet: View {
    @EnvironmentObject private var habitsService: HabitsService
    @Environment(\.dismiss) private var dismiss

    /// Bumped after every toggle to force `body` to re-fetch
    /// `habitsService.activeHabits()` — same pull-based re-render mechanism
    /// `HabitsView.completionTick` already uses (`HabitsService` keeps no
    /// `@Published` cache of its register, by design).
    @State private var membershipTick = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                grabHandle
                header
                libraryScroll
                footer
            }
            .background(TitheColors.Habits.sheetBg.ignoresSafeArea())
        }
        .presentationDetents([.fraction(0.74)])
        .presentationCornerRadius(28)
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Grab handle (§5.07: "36 × 4px grab handle")

    private var grabHandle: some View {
        RoundedRectangle(cornerRadius: 99)
            .fill(TitheColors.Habits.rail)
            .frame(width: 36, height: 4)
            .padding(.top, 12)
            .accessibilityHidden(true)
    }

    // MARK: - Header (§5.07, verbatim)

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(CopyBank.HabitsAdd.header)
                .font(TitheTypography.headlineSmall)
                .foregroundColor(TitheColors.Habits.ink)

            Text(CopyBank.HabitsAdd.subheader)
                .font(TitheTypography.bodyXSmall)
                .foregroundColor(TitheColors.Habits.inkFaintest)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.top, 18)
    }

    // MARK: - Library scroll (§5.07: "Write your own" row + seven category groups)

    private var libraryScroll: some View {
        let activeCuratedIDs = Set(habitsService.activeHabits().compactMap(\.curatedID))

        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                writeYourOwnRow

                ForEach(HabitCategory.allCases, id: \.self) { category in
                    let habits = CuratedHabit.libraryByCategory[category] ?? []
                    if !habits.isEmpty {
                        categoryGroup(category: category, habits: habits, activeCuratedIDs: activeCuratedIDs)
                    }
                }
            }
            .padding(.horizontal, TitheSpacing.xxl)
            .padding(.top, 20)
            .padding(.bottom, 8)
        }
    }

    // MARK: - "Write your own" row (§5.07: bordered, routes to habCustom)

    private var writeYourOwnRow: some View {
        NavigationLink {
            HabitCustomAddPlaceholder()
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(CopyBank.HabitsAdd.writeYourOwnTitle)
                        .font(TitheTypography.labelMedium)
                        .foregroundColor(TitheColors.Habits.ink)

                    Text(CopyBank.HabitsAdd.writeYourOwnSub)
                        .font(TitheTypography.labelXSmall)
                        .foregroundColor(TitheColors.Habits.inkQuiet)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(TitheColors.Habits.inkFaintest)
            }
            .padding(.horizontal, TitheSpacing.lg)
            .padding(.vertical, 16)
            .overlay(
                RoundedRectangle(cornerRadius: TitheRadius.card)
                    .strokeBorder(TitheColors.Habits.rail, lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: TitheRadius.card))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens a screen to write your own habit")
    }

    // MARK: - Category group (§5.07: sub-eyebrow + rows, 26px between groups)

    private func categoryGroup(
        category: HabitCategory,
        habits: [CuratedHabit],
        activeCuratedIDs: Set<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(category.displayName)
                .font(TitheTypography.captionLarge)
                .tracking(2)
                .textCase(.uppercase)
                .foregroundColor(TitheColors.Habits.inkQuiet)
                .padding(.bottom, 4)
                .accessibilityHidden(true)

            ForEach(habits) { curated in
                libraryRow(curated, added: activeCuratedIDs.contains(curated.id))
            }
        }
    }

    // MARK: - Library row (§5.07: label + "Add"/"Added" pill, toggles immediately)

    private func libraryRow(_ curated: CuratedHabit, added: Bool) -> some View {
        Button {
            TitheHaptics.tap()
            habitsService.toggleLibraryMembership(curated)
            membershipTick += 1
        } label: {
            HStack(spacing: 14) {
                Text(curated.name)
                    .font(TitheTypography.bodyMedium)
                    .foregroundColor(added ? TitheColors.Habits.inkFaintest : TitheColors.Habits.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(added ? CopyBank.HabitsAdd.addedPillLabel : CopyBank.HabitsAdd.addPillLabel)
                    .font(TitheTypography.labelSmall)
                    .foregroundColor(added ? TitheColors.Habits.inkFaintest : TitheColors.Habits.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule().fill(added ? TitheColors.Habits.cellBgAlt : Color.clear)
                    )
                    .overlay(
                        Capsule().strokeBorder(added ? Color.clear : TitheColors.Habits.rail, lineWidth: 1)
                    )
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(curated.name)
        .accessibilityValue(added ? CopyBank.HabitsAdd.addedPillLabel : CopyBank.HabitsAdd.addPillLabel)
        .accessibilityHint(added ? "Double tap to remove from your habits" : "Double tap to add to your habits")
    }

    // MARK: - Footer CTA (§5.07, verbatim)

    private var footer: some View {
        Button {
            dismiss()
        } label: {
            Text(CopyBank.HabitsAdd.doneCTA)
                .font(TitheTypography.labelLarge)
                .foregroundColor(TitheColors.Habits.accentInk)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Capsule().fill(TitheColors.Habits.accent))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, TitheSpacing.xxl)
        .padding(.top, 14)
        .padding(.bottom, 30)
    }
}

// MARK: - habCustom wiring flag (Task 7 → Task 8 handoff)
//
// NOT the design authority's `habCustom` screen — a compile-time stand-in so
// "Write your own" has somewhere real to route TODAY, while the real
// destination is built in Task 8. Task 8 deletes this type entirely and
// points the `NavigationLink` above at the real `HabitCustomView` (its own
// Step 5, worthy-habits plan). Carries zero design or behavior on purpose:
// any polish spent here is effort spent on a screen with a one-task
// lifetime.
private struct HabitCustomAddPlaceholder: View {
    var body: some View {
        TitheColors.Habits.ground.ignoresSafeArea()
    }
}
