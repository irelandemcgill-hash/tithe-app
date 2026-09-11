import SwiftUI

/// Part 2 plan 2, Task 4 (G15, ruling B5). Thin flow over `CharityPickerScreen`, same shape as
/// `RedesignAmountFlow`: given a catalogue and the member's current selection, it renders the
/// picker's rows and forwards a pick straight back to the container as the matching `Charity`,
/// so the container decides what to do with it (the shipped screen's two writes,
/// `state.selectedCharity = charity; donationService.selectCharity(charity); state.advance()`,
/// `Screen6_Redirect.swift:213-215`) and with Back (`state.goBack()`) — this view owns no
/// onboarding state of its own, matching ruling S1's `init`-only shape.
///
/// Live route: `catalogue` is `Charity.curated`, and a pick resolves to the `Charity` whose
/// `everyOrgSlug` matches the tapped row's id. DEBUG-only override (ruling B5): a
/// `-titheSeedCharityCatalogue spec` launch renders `RedesignCause.allCases.map(\.row)` (the
/// spec's five names) instead of the catalogue's rows, so a seeded capture matches the fixture
/// route's own reference byte-for-byte; a pick there resolves to a placeholder `Charity` built
/// from the tapped row (`everyOrgSlug` = row id, `category` = `""`) rather than a catalogue
/// lookup, since the spec's five slugs are not in `Charity.curated` — this still exercises both
/// shipped writes on the seeded route, just with a placeholder charity instead of a real one.
struct RedesignCharityFlow: View {
    let rows: [CharityPickerRow]
    let initialSelectionID: String?
    let onContinue: (Charity) -> Void
    let onBack: () -> Void
    private let resolve: (String) -> Charity?

    init(
        catalogue: [Charity],
        initialSelection: Charity?,
        onPick: @escaping (Charity) -> Void,
        onBack: @escaping () -> Void
    ) {
        if Self.usesSpecCatalogue() {
            let specRows = RedesignCause.allCases.map(\.row)
            // The spec's five slugs are not in `Charity.curated` (I2 fix), so this branch builds
            // its own placeholder catalogue (`everyOrgSlug` = row id, `category` = `""`) and
            // resolves through the same pure lookup the live branch uses below, rather than a
            // second, untested resolution path.
            let placeholderCatalogue = specRows.map { Charity(name: $0.name, category: "", everyOrgSlug: $0.id) }
            self.rows = specRows
            self.initialSelectionID = specRows.first { $0.id == initialSelection?.everyOrgSlug }?.id
            self.resolve = { rowID in Self.charity(for: rowID, in: placeholderCatalogue) }
        } else {
            let catalogueRows = Self.rows(for: catalogue)
            self.rows = catalogueRows
            self.initialSelectionID = initialSelection?.everyOrgSlug
            self.resolve = { rowID in Self.charity(for: rowID, in: catalogue) }
        }
        self.onContinue = onPick
        self.onBack = onBack
    }

    var body: some View {
        CharityPickerScreen(
            rows: rows,
            initialSelection: initialSelectionID,
            primaryAction: { rowID in
                guard let charity = resolve(rowID) else { return }
                onContinue(charity)
            },
            backAction: onBack
        )
    }

    // MARK: pure

    /// id = `everyOrgSlug`, name = `name`, catalogue order preserved.
    static func rows(for catalogue: [Charity]) -> [CharityPickerRow] {
        catalogue.map { CharityPickerRow(id: $0.everyOrgSlug, name: $0.name) }
    }

    /// The row-to-`Charity` resolution both `resolve` branches above call (final review I2):
    /// finds the catalogue entry whose `everyOrgSlug` matches the tapped row's id, or `nil` on a
    /// miss. Pure and same shape as `rows(for:)` above, so it is directly pinnable without a
    /// view-inspection library.
    static func charity(for rowID: String, in catalogue: [Charity]) -> Charity? {
        catalogue.first { $0.everyOrgSlug == rowID }
    }

    // MARK: DEBUG catalogue seed
    //
    // `-titheSeedCharityCatalogue spec` (`OnboardingSeed.charityCatalogue(arguments:)`).
    // `usesSpecCatalogue()` returns false unconditionally in Release, so `init` above always
    // takes the catalogue-rows branch there.
    private static func usesSpecCatalogue() -> Bool {
        #if DEBUG
        return OnboardingSeed.charityCatalogue(arguments: ProcessInfo.processInfo.arguments)
        #else
        return false
        #endif
    }
}
