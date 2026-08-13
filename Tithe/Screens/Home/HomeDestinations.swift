import SwiftUI

// MARK: - WHERE IT REDIRECTS (UI spec §8.14–8.15, Slice B Task B2)
//
// Extracted from the comp's destinations row (the `sc-for destinations`
// block): an eyebrow heading, then horizontally scrolling cards — value,
// unit, path name — 186pt wide at radius 20, espresso wash + hairline.
//
// Three product laws are load-bearing here:
//
//   §8.14 — "Only render paths the member has actually used." The input is
//   the used paths; the SECTION disappears when the list is empty (§8.2:
//   empty modules disappear; never zeros for symmetry).
//
//   R3 / §2.1 — Future → Fitness → Philanthropy, on EVERY surface. The order
//   is not trusted from the caller: `HomeDestinationOrder.ordered(_:)` sorts
//   by `TitheMethod.allCases`' declaration order — the ONE source
//   `RedirectOrderTests` pins — so a caller that assembles the array in any
//   order still renders the ruling. Pinned in `HomeCopyTests`.
//
//   §8.15 — horizontal scroll lets the next card visibly enter the viewport
//   (fixed card width < content width does this by construction); three
//   cards are never crammed into one cramped row.
//
// Fitness stays in its native unit (§8.14) — the unit arrives as data
// ("steps", "active calories", …) and is never converted to dollars or
// summed into an invented number by anything in this file.

/// One used path's accumulated figure. Values arrive formatted from the
/// narrative layer (B3); the display name comes from the one label source
/// (`CopyBank.Redesign.Onboarding.redirectLabel(for:)` — "Future" /
/// "Fitness" / "Philanthropy"), so this type cannot carry a drifted name.
struct HomeDestination: Equatable, Identifiable {
    let method: TitheMethod
    let value: String     // e.g. "$225" / "8,000" / "$90"
    let unit: String?     // e.g. "this month" / "steps"; nil renders no unit line

    var id: String { method.rawValue }
    var name: String { CopyBank.Redesign.Onboarding.redirectLabel(for: method) }
}

enum HomeDestinationOrder {
    /// R3, as a pure function: sorts by `TitheMethod`'s declaration order and
    /// drops nothing. Mutation target: remove the sort and the shuffled-input
    /// pin in `HomeCopyTests` dies.
    static func ordered(_ destinations: [HomeDestination]) -> [HomeDestination] {
        destinations.sorted { rank($0.method) < rank($1.method) }
    }

    private static func rank(_ method: TitheMethod) -> Int {
        TitheMethod.allCases.firstIndex(of: method) ?? .max
    }
}

struct HomeDestinationsSection: View {
    let destinations: [HomeDestination]

    var body: some View {
        // §8.14/§8.2: no used paths → no section, not a row of zeros.
        if !destinations.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                HomeEyebrow(text: CopyBank.Home.redirectsHeading)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(HomeDestinationOrder.ordered(destinations)) { destination in
                            card(destination)
                        }
                    }
                }
            }
        }
    }

    private func card(_ destination: HomeDestination) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(destination.value)
                .font(HomeType.destinationValue)
                .tracking(HomeType.destinationValueTracking)
                .foregroundStyle(HomeOnPhoto.ink)
            if let unit = destination.unit {
                Text(unit)
                    .font(HomeType.captionTile)
                    .foregroundStyle(HomeOnPhoto.inkNote)
            }
            Text(destination.name)
                .font(HomeType.destinationName)
                .foregroundStyle(HomeOnPhoto.ink)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        // Comp: width 186 with box-sizing border-box — 186 is the OUTER width.
        .frame(width: HomeComponentMetrics.destinationCardWidth)
        .background(HomeOnPhoto.cardWash,
                    in: RoundedRectangle(cornerRadius: HomeComponentMetrics.destinationRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: HomeComponentMetrics.destinationRadius, style: .continuous)
                .strokeBorder(HomeOnPhoto.cardBorder, lineWidth: 1)
        )
    }
}

#Preview("Destinations") {
    ZStack {
        FocusHomePalette.espresso800.ignoresSafeArea()
        HomeDestinationsSection(destinations: [
            // Deliberately shuffled — the section restores the R3 order.
            HomeDestination(method: .cause, value: "$90", unit: "this month"),
            HomeDestination(method: .future, value: "$225", unit: "this month"),
            HomeDestination(method: .wellbeing, value: "8,000", unit: "steps"),
        ])
        .padding(.leading, 26)
    }
}
