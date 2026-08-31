import SwiftUI

// MARK: - EditorialImageView — the slot component (founder ruling R9)
//
// "Legibility scrim and fixed geometry live in the SLOT COMPONENT so no
//  rotated image can break text contrast or shift layout."
//
// This is the only component sanctioned to render editorial photography, and
// it has TWO live call sites today: `Screen1_Thesis` mounts `.welcomeBackdrop`
// as the welcome surface's full-bleed ground, and `HomeView` (Slice B Task B3)
// mounts `.homeHero` through the `HomeHero` wrapper — see the registry notes
// in `ImagerySlot.swift`. It takes a SLOT, never an image, and it reads the
// slot's contract for every visual decision — geometry, crop anchor, scrim,
// dissolve. There is no per-image tuning anywhere, and no API for adding any:
// that is what makes it safe for the founder to swap a photograph from the
// Firebase console without anyone re-checking contrast or re-measuring a
// layout.
//
// Four guarantees, in the order they matter:
//
//   1. NEVER BLANK.      The ground is painted first and unconditionally, and
//                        `ImageryService` always resolves to an image
//                        (remote -> cached -> bundled). A surface with no
//                        photograph is a plain espresso surface, never a hole.
//   2. NEVER SHIFTS.     The frame comes from the contract and is reserved
//                        before any image exists. `.fill` slots take their
//                        container; `.aspect` slots reserve width x 1/ratio.
//                        An image arriving later paints INTO a frame that is
//                        already the right size.
//   3. ALWAYS LEGIBLE.   The scrim ramp holds at or above the measured AA
//                        floor everywhere content is allowed to sit, over the
//                        worst possible photograph. See
//                        `ImagerySlotContract.Scrim.legibilityFloor`.
//   4. NEVER JUMPS.      A rotation cross-fades, and honours reduce-motion.
//
// REVIEW-ONLY (house convention): everything below the contract is view layer
// and is not unit-tested — SwiftUI geometry, gradients and transitions are not
// meaningfully assertable in XCTest. What IS pinned, in `ImageryScrimTests` and
// `ImagerySlotRegistryTests`, is the pure contract this view reads: the aspect
// and focal values, the bundled-default names, and the scrim ramp's AA floor.

struct EditorialImageView<Content: View>: View {

    let slot: ImagerySlot

    /// The content the scrim is protecting. Laid out INSIDE the slot, above
    /// the scrim, so text can never end up under the photograph — and, for
    /// slots with a photographic band, inset out of that band.
    @ViewBuilder var content: () -> Content

    @ObservedObject var imagery: ImageryService

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        slot: ImagerySlot,
        imagery: ImageryService = .shared,
        @ViewBuilder content: @escaping () -> Content = { EmptyView() }
    ) {
        self.slot = slot
        self.imagery = imagery
        self.content = content
    }

    // MARK: - Resolved state

    private var contract: ImagerySlotContract { slot.contract }
    private var resolution: ImageryService.Resolution? { imagery.resolutions[slot] }
    private var image: UIImage? { resolution?.image }

    /// Changes when a DIFFERENT picture arrives — a rotation, or the
    /// cache/remote upgrade after a cold start — and drives the cross-fade.
    /// Keyed on the resolution's CONTENT identity (a digest of the bytes /
    /// the bundled asset name), not on the `UIImage` instance: a refresh that
    /// re-downloads byte-identical bytes decodes to a new object every time,
    /// and keying on the object made that non-event cross-fade — a visible
    /// alpha dip for no change.
    private var imageIdentity: String { resolution?.imageIdentity ?? "" }

    /// The surface the photograph sits on and dissolves into.
    ///
    /// Deliberately NOT adaptive, for the same reason `FocusHomePalette`'s
    /// on-hero text roles are not: photo surfaces in Tithe are espresso
    /// surfaces in BOTH modes. The comp's Home keeps its espresso ground
    /// regardless of paper/espresso, and the shipped welcome surface
    /// (Screen1_Thesis) is already flat deep espresso. On-image copy is
    /// therefore always the cream `heroTextPrimary`, and a cream-on-espresso
    /// pair that clears AA on one ground clears it on the other — a second
    /// variant would be theatre.
    ///
    /// #1E1515 is the canonical espresso anchor per founder ruling R8.
    private var ground: Color { FocusHomePalette.espresso800 }

    // MARK: - Body

    var body: some View {
        reservedFrame {
            ZStack {
                // 1. Ground first, always. This is the "never blank" floor:
                //    even a missing bundled default leaves a real surface.
                ground

                // 2. The photograph, cropped to the slot's focal point and
                //    dissolved into the ground if the contract says so.
                ZStack {
                    if let image {
                        photograph(image)
                            .id(imageIdentity)
                            .transition(.opacity)
                    }
                }
                .animation(
                    TitheAnimation.motion(TitheAnimation.slow, reduceMotion: reduceMotion),
                    value: imageIdentity
                )

                // 3. The legibility scrim. Painted over ANY image, tuned for
                //    none of them. `rampAxis` picks the physical edge
                //    `location: 0` means — every scrim before `.pathBand`
                //    (commitPaths, Core Loop Rebuild Task 7) paints
                //    top-to-bottom; `.pathBand`'s ramp is left-to-right (a
                //    CSS `linear-gradient(90deg, …)`), and painting it as a
                //    vertical scrim would put the dark end at the wrong edge
                //    entirely — see `ImagerySlotContract.Scrim.RampAxis`.
                LinearGradient(
                    stops: contract.scrim.ramp.map {
                        Gradient.Stop(color: ground.opacity($0.alpha), location: $0.location)
                    },
                    startPoint: scrimStartPoint,
                    endPoint: scrimEndPoint
                )
                .accessibilityHidden(true)

                // 4. What the scrim exists for.
                placedContent
            }
        }
    }

    /// Content, kept out of any band where the scrim is allowed to dip below
    /// the AA floor.
    ///
    /// This is the enforcement half of the legibility guarantee — the ramp
    /// promises contrast everywhere text is allowed, and this decides where
    /// that is. For `.editorialFade` the allowed region starts at the band's
    /// lower edge (0.46), which is exactly where the comp's own bottom-aligned
    /// Home stack begins; a caller cannot accidentally put a headline in the
    /// photograph's open band, because the component will not lay it there —
    /// content is confined to a frame that ENDS at the band's lower edge and
    /// clipped, so content that outgrows the allowed region truncates at the
    /// band boundary rather than overflowing upward into the photograph's
    /// open band, where the scrim is deliberately below the AA floor.
    ///
    /// (The clip is SwiftUI layout and therefore review-only per the house
    /// convention; the band it enforces — 0.14...0.46 — IS pinned, in
    /// `ImageryScrimTests`.)
    ///
    /// Only applies to `.topToBottom` scrims (every case before `.pathBand`).
    /// The height-based formula below (`1 - band.upperBound`) reads
    /// `photographicBand` as a VERTICAL exempt range, which is what it is for
    /// every one of those — but `.pathBand`'s own `photographicBand`
    /// (`0.283...1.0`) is a HORIZONTAL fraction (spec §4.2's left-to-right
    /// ramp), and running it through this same height formula computed
    /// `band.upperBound == 1.0` -> a literal ZERO-HEIGHT content frame,
    /// silently clipping `CommitPathsView`'s band caption/destination/dot
    /// entirely off every band (caught on-simulator during Task 7
    /// verification — the caption never rendered). `.pathBand`'s own call
    /// site (`CommitPathsView.bandContent`) already places its text
    /// bottom-leading and its selected dot at the trailing edge itself, so
    /// `.leftToRight` needs no enforcement clip here at all — it just passes
    /// `content()` through.
    @ViewBuilder
    private var placedContent: some View {
        if let band = contract.scrim.photographicBand, contract.scrim.rampAxis == .topToBottom {
            GeometryReader { geo in
                content()
                    .frame(
                        width: geo.size.width,
                        height: geo.size.height * (1 - band.upperBound),
                        alignment: .bottom
                    )
                    .clipped()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            }
        } else {
            content()
        }
    }

    // MARK: - Geometry (contract-driven, reserved before any image)

    @ViewBuilder
    private func reservedFrame<Inner: View>(@ViewBuilder _ inner: () -> Inner) -> some View {
        switch contract.geometry {
        case .fill:
            inner()
                .clipped()
        case .aspect(let ratio):
            // The house pattern (`CommunityEditorial.imageAspect`): a clear
            // spacer holds the box open at the right ratio, so the frame is
            // correct before the image — or instead of it.
            Color.clear
                .aspectRatio(ratio, contentMode: .fit)
                .overlay(inner())
                .clipped()
        }
    }

    /// Fill-crop anchored on the contract's focal point.
    ///
    /// `.scaledToFill()` alone centres the crop, which loses a subject the
    /// contract deliberately places off-centre (Home's is `52% 30%` — right of
    /// centre and high, so a standing figure keeps its head when the image is
    /// cropped to a tall phone). This does the same fill maths explicitly and
    /// then offsets by the focal fraction of the overflow.
    private func photograph(_ image: UIImage) -> some View {
        GeometryReader { geo in
            let box = geo.size
            let natural = image.size
            let scale = naturalScale(natural: natural, box: box)
            let scaled = CGSize(width: natural.width * scale, height: natural.height * scale)

            Image(uiImage: image)
                .resizable()
                .frame(width: scaled.width, height: scaled.height)
                .offset(
                    x: -(scaled.width - box.width) * contract.focalX,
                    y: -(scaled.height - box.height) * contract.focalY
                )
        }
        .modifier(DissolveMask(stops: contract.scrim.dissolve))
        .clipped()
        .accessibilityHidden(true)
    }

    private func naturalScale(natural: CGSize, box: CGSize) -> CGFloat {
        guard natural.width > 0, natural.height > 0 else { return 1 }
        return max(box.width / natural.width, box.height / natural.height)
    }

    /// Where the scrim's `location: 0` stop paints — the top edge for every
    /// axis before `.pathBand`, the left edge for `.pathBand` itself.
    private var scrimStartPoint: UnitPoint {
        contract.scrim.rampAxis == .leftToRight ? .leading : .top
    }

    private var scrimEndPoint: UnitPoint {
        contract.scrim.rampAxis == .leftToRight ? .trailing : .bottom
    }
}

// MARK: - Dissolve

/// Fades the photograph itself out into the ground, so a full-bleed image has
/// no hard bottom edge. Separate modifier so the no-dissolve case
/// (`.backdrop`) applies literally nothing rather than a full-alpha mask.
private struct DissolveMask: ViewModifier {
    let stops: [ImageryScrimStop]?

    func body(content: Content) -> some View {
        if let stops {
            content.mask(
                LinearGradient(
                    stops: stops.map {
                        Gradient.Stop(color: .black.opacity($0.alpha), location: $0.location)
                    },
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        } else {
            content
        }
    }
}
