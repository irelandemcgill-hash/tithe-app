import CoreGraphics
import Foundation

// MARK: - ImagerySlot (founder ruling R9, 2026-08-12)
//
// "No hardcoded image references on any surface. Named slots (home-hero,
//  welcome-backdrop, ...) rendered by one component; a Firestore manifest maps
//  slot -> current image, rotatable from the console without a release;
//  bundled defaults as permanent fallbacks; disk cache between. Truth order:
//  fresh remote -> last cached -> bundled. Legibility scrim and fixed geometry
//  live in the SLOT COMPONENT so no rotated image can break text contrast or
//  shift layout."
//
// This file is the REGISTRY: the slot names, and the geometry/scrim/default
// contract each one declares. It is deliberately Foundation + CoreGraphics
// only — no SwiftUI, no UIKit, no Firestore — so the contract is a pure value
// that unit tests can pin without a render pass or a network. `UnitPoint` is
// reconstructed from `focalX`/`focalY` at the view boundary for the same
// reason `CommunityModels` stays Foundation-only.
//
// ── Slot inventory: what is REAL, and what was deliberately NOT added ───────
//
// R9's own text names "home-hero, welcome-backdrop, ...". The comp
// (`Tithe Tabs.dc.html`) is the evidence for what else carries imagery, and
// it carries LESS than the lane brief assumed. Every candidate, judged:
//
//   homeHero        LIVE (mounted by Slice B Task B3). The comp's one
//                   full-bleed editorial surface (`homeImage`, a six-option
//                   rotation — the founder was already rotating this by hand
//                   in the design tool, which is the whole argument for R9).
//                   `HomeView` renders it through `HomeHero` →
//                   `EditorialImageView`'s `content:` closure.
//   signinBackdrop  LIVE. The sign-in threshold's full-bleed ground (founder
//                   ruling D12: "Sign In full-bleed (woman-lamb-ledge) …
//                   become[s an] R9 slot; scrim/geometry in the slot
//                   component"). Mounted by Screen3_SignIn through
//                   `EditorialImageView` in the flow-signin lane. Its scrim is
//                   the comp's own two-layer threshold treatment — see
//                   `.signinThreshold` below.
//   welcomeBackdrop LIVE. Named verbatim in R9, and mounted: Screen1_Thesis
//                   renders it through `EditorialImageView` as the welcome
//                   surface's full-bleed ground — the system's first live
//                   call site, and the surface on which R9's "rotatable
//                   without a release" is true today. The intent was already
//                   on disk before this lane: a dead `TithePhotoBackdrop`
//                   component plus four orphaned photo imagesets
//                   (SignInPhoto / ProblemPhoto / IntentPhoto / AuditPhoto)
//                   that nothing references.
//
//   manifestoBeat1–5  LIVE (flow-manifesto lane, D12 ruling). The manifesto's
//                   five beat images from the founder's flow board — each a
//                   named slot so the founder can rotate any beat's photograph
//                   from the console without a release. Mounted on
//                   ManifestoView, which stacks all five through
//                   `EditorialImageView` and cross-fades between them.
//
//   commitPathFuture        LIVE (Core Loop Rebuild Task 7). `CommitPathsView`
//   commitPathFitness       mounts all three through `EditorialImageView`,
//   commitPathPhilanthropy  one per redirection path — spec §4.2, CL-6's
//                   sanctioned exception to the swipe-deck rule: three
//                   full-bleed photo bands, tap-a-band selects. Scrim is
//                   `.pathBand` (shared by all three, same as the five
//                   manifesto beats share `.manifestoWash`) — see that case
//                   below for the derivation of the LEFT-TO-RIGHT ramp axis
//                   this treatment needed.
//
//   commitReviewGround  LIVE (Core Loop Rebuild Task 7). `CommitReviewView`
//                   mounts it (spec §4.3, CL-7 — the "Your Tithe" triplet)
//                   behind the bottom 340pt photo band under the FactCells
//                   and SlideToCommit. Scrim `.reviewMaskFade` carries no
//                   color wash at all (see that case below) — the comp's own
//                   treatment is a bare alpha mask plus a flat 0.85 render
//                   opacity, folded into one dissolve ramp.
//
//   sessionCompleteGround  LIVE (Core Loop Rebuild Task 11). `SessionCompleteView`
//                   mounts it (spec §4.8 — "{duration} reclaimed.") as the
//                   full-bleed ground behind the editorial-statement layout
//                   — content rendered as a sibling overlay (same posture as
//                   `commitReviewGround`/`CommitReviewView`), not through
//                   this slot's `content:` closure, since the layout anchors
//                   the headline's TOP edge at `Thirds.lower` rather than
//                   relying on the automatic bottom-aligned band clip.
//                   Scrim `.bottomUpFade`.
//
//   shieldPhotoGround  LIVE (Core Loop Rebuild Task 8). `ActiveSessionView`
//                   mounts it (spec §4.4, CL-5/CL-8) as a pure ground layer —
//                   NO content closure, since `EditorialImageView`'s content
//                   path clips to this slot's `photographicBand`
//                   (`0.7024...1.0`), which would crop the shield's header/
//                   dial column down to just the bottom button stack — behind
//                   the `sessionGround` Settings toggle, the comp's
//                   `isEspresso`/`isPhoto` toggle; the espresso radial stays
//                   the default. Scrim `.shieldPhoto`, the 5-stop ramp from
//                   `Tithe Commit Flow.dc.html`'s embedded `isShield` branch
//                   (the design bundle's source-of-truth triad — P/CF/STD;
//                   see that case below for why the standalone `Tithe
//                   Shield.dc.html` file's slightly different alphas are
//                   NOT what this pins).
//
//   splashBackdrop  NOT ADDED — there is no splash surface to hold it.
//                   The app uses Xcode's generated launch screen
//                   (INFOPLIST_KEY_UILaunchScreen_Generation = YES); there
//                   is no boot view between launch and Gate 0.
//   clarityHero     NOT ADDED — the comp's Clarity tab carries no imagery at
//                   all (verified: zero background-image/<img> nodes in that
//                   branch). Adding it would be speculation, not a contract.
//   communityHero   NOT ADDED — the comp's Community tab has no tab-level
//                   hero. Community imagery is PER-PIECE art keyed by post
//                   slug (`CommunityEditorial.imageName(for:)`), which is a
//                   content axis, not a named slot: the right fix there is an
//                   image field on the `communityPosts` document, and it is
//                   its own lane.
//
// Adding a slot later is one enum case plus one contract entry; guessing at
// one now would put an untestable, unrendered promise in the registry.

enum ImagerySlot: String, CaseIterable {

    /// The full-bleed editorial photograph behind Home. The comp's largest
    /// single visual decision and the only rotating image in the design.
    case homeHero

    /// The full-bleed ground behind the first onboarding surface.
    case welcomeBackdrop

    /// The five full-bleed grounds behind the manifesto's beats (flow board
    /// "Tithe Manifesto", 03 cell — D12 ruling: each beat image becomes an R9
    /// slot). One is visible at a time; the surface cross-fades between them
    /// as the member advances. Intended defaults, in beat order, from the
    /// comp: poolside-towel, convertible-cream, journaling-blue-sofa,
    /// whiskey-cash, lamb-velvet (interim blue-suede in place — see the
    /// INTERIM PLACEHOLDER box below).
    case manifestoBeat1
    case manifestoBeat2
    case manifestoBeat3
    case manifestoBeat4
    case manifestoBeat5

    /// The full-bleed editorial photograph behind the sign-in threshold
    /// (comp `Tithe Sign In.dc.html`; flow board 02·Threshold; ruling D12).
    /// Appended after the beats (merge-union order); the mount-inventory pin
    /// mirrors this declaration order.
    case signinBackdrop

    /// The three full-bleed photo bands on `commitPaths` (comp `Tithe Commit
    /// Flow.dc.html`, `isPaths` branch; spec §4.2, CL-6's sanctioned exception
    /// to the swipe-deck rule). Comp defaults, by `pathData`: Future ->
    /// whiskey-cash (pos 50% 46%), Fitness -> tennis-court (pos 50% 52%),
    /// Philanthropy -> woman-lamb-ledge (pos 52% 34%). Appended after
    /// `signinBackdrop` (Core Loop Rebuild Task 5, this slice); the mount-
    /// inventory pin and the order pin both mirror this declaration order.
    case commitPathFuture
    case commitPathFitness
    case commitPathPhilanthropy

    /// The bottom 340pt photo band on `commitReview` ("Your Tithe" triplet,
    /// CL-7, spec §4.3). Comp default: poolside-towel (pos 50% 72%,
    /// `Tithe Commit Flow.dc.html`'s `isReview` branch).
    case commitReviewGround

    /// The full-bleed ground behind `sessionComplete` ("{duration}
    /// reclaimed.", spec §4.8). Comp default: tennis-court — the SAME image
    /// `commitPathFitness` defaults to; that is the prototype's own choice
    /// (`Tithe Prototype.dc.html`'s `sessionComplete` node literal), not a
    /// placeholder-shortage substitution.
    case sessionCompleteGround

    /// The full-bleed photograph behind the active-session dial when the
    /// photo-ground setting is on (spec §4.4, CL-5/CL-8; the comp's
    /// `isEspresso`/`isPhoto` toggle — espresso radial is the default,
    /// this slot is "behind the setting"). Comp default: journaling-blue-sofa
    /// (pos 50% 40%).
    case shieldPhotoGround

    /// The eight full-bleed grounds behind the Onboarding Redesign's photo-
    /// statement screens (spec `.planning/specs/2026-08-31-onboarding-
    /// redesign-design.md` §5; `Tithe Prototype.dc.html`'s `problem` /
    /// `tagline` / `howItWorks` / `fork` / `pathConcrete` / `theDeal` /
    /// `auditNoted` / `celebration` nodes). Appended after `shieldPhotoGround`
    /// (merge-union order, same discipline every prior batch followed); the
    /// order pin mirrors this declaration order. All eight are `statement:
    /// true` nodes sharing the comp's ONE `hasPhoto` block — see `.bottomUpFade`
    /// below for why they reuse that scrim rather than adding eight
    /// near-duplicate cases. `mounted: false` for all eight at registration
    /// (Task 2) — the StatementScreen scaffold and the screens that consume
    /// it (plan Tasks 3-7) mount each in the same change that puts a
    /// surface behind it, the same discipline `commitPathFuture` etc. held
    /// between Task 5 (registry) and Task 7 (mount). UPDATED Task 4:
    /// `problemBackdrop`/`taglineBackdrop` flip to `mounted: true` —
    /// `Screen2_Problem`/`Screen4_Tagline` render them through
    /// `StatementScreen`. UPDATED Onboarding Redesign Task 5:
    /// `howItWorksBackdrop`/`pathConcreteBackdrop`/`theDealBackdrop` flip to
    /// `mounted: true` — `Screen5B_HowItWorks`/`Screen6B_PathConcrete`/
    /// `Screen6C_YourTithe` render them through `StatementScreen`. The
    /// remaining three (`forkBackdrop`/`auditNotedBackdrop`/
    /// `celebrationBackdrop`) stay `false` until their own tasks land.
    /// UPDATED Onboarding Redesign Task 6: `forkBackdrop` flips to `mounted:
    /// true` (`Screen6_Redirect`, directly through `EditorialImageView`,
    /// OB-3). UPDATED Task 7: `auditNotedBackdrop` flips to `mounted: true`
    /// (`AuditFlowView`'s notedStep, through `StatementScreen`). UPDATED
    /// Task 11: `celebrationBackdrop` flips to `mounted: true`
    /// (`Screen14_Celebration`, through `StatementScreen`) — every one of
    /// the eight is now mounted.
    case problemBackdrop
    case taglineBackdrop
    case howItWorksBackdrop
    case forkBackdrop
    case pathConcreteBackdrop
    case theDealBackdrop
    case auditNotedBackdrop
    case celebrationBackdrop

    /// The manifest field name the founder edits in the Firebase console.
    /// Deliberately the same string as the case name so the console shows
    /// `homeHero`, not an opaque code.
    var manifestField: String { rawValue }

    /// True when a surface actually renders this slot today — see
    /// `ImagerySlotContract.mounted` for what hangs on it.
    var isMounted: Bool { contract.mounted }

    var contract: ImagerySlotContract { ImagerySlotContract.registry[self]! }
}

// MARK: - Slot contract

/// The geometry + legibility guarantee a slot declares, independent of WHICH
/// image is currently in it. This is the mechanism that makes remote rotation
/// safe: the component reads the contract, not the image, so an image the
/// founder drops in from the console tomorrow cannot shift layout or wash out
/// the text sitting on it.
struct ImagerySlotContract: Equatable {

    /// How the slot occupies space.
    ///
    /// Both current slots are `.fill` — full-bleed grounds that take the frame
    /// they are given, which makes layout shift structurally impossible.
    /// `.aspect` exists because the app already has a slot-shaped image that
    /// reserves its box by ratio (`CommunityEditorial.imageAspect`, 3:2), and
    /// the next slot added is as likely to be that shape as this one.
    enum Geometry: Equatable {
        /// Fills the frame handed to it by its container.
        case fill
        /// Reserves `width x (width / ratio)` BEFORE any image exists.
        case aspect(CGFloat)
    }

    /// Which legibility treatment the component paints over the image.
    enum Scrim: String, Equatable {
        /// The comp's Home treatment: a weighted top-to-bottom scrim, plus a
        /// dissolve that fades the photograph itself into the surface ground
        /// so the image has no hard bottom edge.
        case editorialFade
        /// A general-purpose full-height scrim for a backdrop that carries
        /// text anywhere on it. No dissolve — the image runs to the frame.
        case backdrop
        /// The manifesto's beat treatment (flow board "Tithe Manifesto"): a
        /// FLAT espresso wash at 0.56 over the whole photograph, deepening
        /// toward the bottom where the CTA and progress dots sit. See the
        /// ramp for the three judgments this value carries (board override,
        /// R8-spirit recolor, the folded bottom gradient) and for why its
        /// legibility guarantee is AA LARGE, not the 0.62 AA-normal floor
        /// the other scrims hold.
        case manifestoWash
        /// The sign-in threshold's treatment, from the comp
        /// (`Tithe Sign In.dc.html`): a flat wash over the whole photograph
        /// plus a 300pt bottom gradient under the action stack. Encoded as
        /// ONE ramp — see the `.signinThreshold` case of `ramp` for the
        /// derivation, and for the R8-spirit recolor judgment.
        case signinThreshold

        /// `commitPaths`'s three photo bands (spec §4.2): a horizontal
        /// scrim, 0.84 -> 0.16 LEFT-TO-RIGHT, shared by all three slots the
        /// same way `.manifestoWash` is shared by the five beats. Every scrim
        /// declared before this one paints top-to-bottom; see `rampAxis`
        /// below for the one-property extension this needed rather than
        /// forcing a horizontal gradient through a vertical-only ramp.
        case pathBand

        /// `commitReviewGround`'s bottom-photo treatment (spec §4.3, CL-7):
        /// no color wash at all — the comp's own markup is a bare CSS
        /// `mask-image` on the photo layer plus a flat `opacity:0.85` on that
        /// same layer, nothing composited on top of it. See `dissolve` for
        /// how the two fold into one ramp, and `photographicBand` for why
        /// this case declares NO legibility guarantee (there is no wash to
        /// guarantee anything with — text on this band leans on its own
        /// FactCell surfaces, a component-level concern, not this slot's).
        case reviewMaskFade

        /// `sessionCompleteGround`'s treatment (spec §4.8): a bottom-up wash,
        /// heaviest (0.95) where the statement headline sits low on the
        /// frame, opening to 0.34 at the top so the photograph is visible
        /// there. See `ramp` for the CSS `linear-gradient(to top, …)` ->
        /// top-based-location conversion.
        ///
        /// SHARED, as of the Onboarding Redesign (Task 2, spec §5): every one
        /// of the eight new statement slots — `problemBackdrop`,
        /// `taglineBackdrop`, `howItWorksBackdrop`, `forkBackdrop`,
        /// `pathConcreteBackdrop`, `theDealBackdrop`, `auditNotedBackdrop`,
        /// `celebrationBackdrop` — reuses THIS case rather than adding eight
        /// near-duplicates. Verified against `Tithe Prototype.dc.html`: every
        /// `statement: true` node (`sessionComplete` included) is rendered by
        /// the SAME markup block — one `hasPhoto` `<image-slot>` plus one
        /// fixed-CSS scrim div, with no per-node background-position or
        /// per-node gradient anywhere in that block. `sessionCompleteGround`
        /// was simply the first of this family to land a slot (Core Loop
        /// Rebuild, a separate spec) — the case name is a historical accident
        /// of build order, not a signal that the treatment is
        /// sessionComplete-specific. Same discipline `.manifestoWash` (five
        /// slots) and `.pathBand` (three slots) already established for a
        /// scrim shared across a family of nodes.
        case bottomUpFade

        /// The active session's photo-ground treatment (spec §4.4, CL-5/CL-8)
        /// when the photo setting is on. See `ramp` for the R8-spirit recolor
        /// and for WHICH of the two comps' slightly different 5-stop alphas
        /// this pins, and `photographicBand` for the honest statement about
        /// what is and is not yet legibility-verified here.
        case shieldPhoto

        /// The axis a scrim's `ramp` is painted along. Every case before
        /// `.pathBand` (Core Loop Rebuild Task 5) painted top-to-bottom, so
        /// `alpha(at:)`'s `location` parameter was always a vertical
        /// fraction. `.pathBand` is CSS `linear-gradient(90deg, …)` —
        /// literally left-to-right — and rather than approximate it as a
        /// vertical scrim (which would put the dark end at the wrong edge
        /// and light-wash the actual text corner), this ONE property lets
        /// the existing `ImageryScrimStop`/`alpha(at:)` machinery stay
        /// exactly what it is — a pure `0...1 -> Double` sampler — while
        /// telling the component which physical edge `location: 0` means.
        enum RampAxis: Equatable {
            /// `location: 0` is the top of the slot's frame, `1` the bottom.
            case topToBottom
            /// `location: 0` is the left edge of the slot's frame, `1` the
            /// right.
            case leftToRight
        }
    }

    let geometry: Geometry

    /// Crop anchor, in unit coordinates. Reconstructed as a `UnitPoint` at the
    /// view boundary. The comp's Home photo is anchored `52% 30%` — slightly
    /// right of centre and high, so a standing subject keeps its head in frame
    /// when the image is cropped to a tall phone.
    let focalX: CGFloat
    let focalY: CGFloat

    /// The asset-catalog name of the permanent bundled fallback. This image
    /// ships in the binary and is the floor of the truth order — the reason
    /// there is ALWAYS an image.
    ///
    /// ┌───────────────────────────────────────────────────────────────────┐
    /// │  INTERIM PLACEHOLDER — final imagery pending                       │
    /// │                                                                   │
    /// │  `homeHero-default` and `welcomeBackdrop-default` carry the        │
    /// │  founder's interim blue-suede photograph (2026-08-12; canonical    │
    /// │  source .planning/imagery/interim-placeholder-blue-suede.jpg,      │
    /// │  1000x1500 JPEG). The founder's own words: "this is not the        │
    /// │  final image." Builds MAY ship with it — the do-not-ship rule      │
    /// │  that applied to the solid-espresso rectangles is retired.         │
    /// │                                                                   │
    /// │  The five `manifestoBeatN-default` imagesets carry the SAME        │
    /// │  interim blue-suede photograph (one image in all five so each      │
    /// │  beat stays independently rotatable). Intended finals, in beat     │
    /// │  order (comp, D12): poolside-towel, convertible-cream,             │
    /// │  journaling-blue-sofa, whiskey-cash, lamb-velvet.                  │
    /// │  `signinBackdrop-default` carries the same interim photograph;     │
    /// │  the comp intends woman-lamb-ledge (D12). Final art must be        │
    /// │  ≥ 1206×2622 px for full-bleed slots or it ships visibly soft.     │
    /// │                                                                   │
    /// │  To land the final art: drop the editorial PNG/JPG into            │
    /// │    Tithe/Assets.xcassets/<name>.imageset/                          │
    /// │  and point that imageset's Contents.json `filename` at it — the    │
    /// │  registry, service and component stay exactly as they are. Final   │
    /// │  art can ALSO land remotely via the imagery/current manifest       │
    /// │  without a release (the bundled default only shows before first    │
    /// │  successful fetch or offline).                                     │
    /// │                                                                   │
    /// │  Each imageset folder carries an INTERIM-PLACEHOLDER.md marker;    │
    /// │  delete it when the final art lands. Tracked as task #46 and in    │
    /// │  .planning/PRE-SHIP-CHECKLIST.md (Family 5).                       │
    /// │                                                                   │
    /// │  The SIX Core Loop Rebuild slots (`commitPathFuture` through       │
    /// │  `shieldPhotoGround`, Task 5, 2026-08-29) are a DIFFERENT case:     │
    /// │  their bundled defaults are the actual prototype images (whiskey-  │
    /// │  cash, tennis-court, woman-lamb-ledge, poolside-towel, journaling- │
    /// │  blue-sofa — extracted from the design handoff bundle's own        │
    /// │  `assets/img/`, not the founder's blue-suede placeholder), so they │
    /// │  carry NO INTERIM-PLACEHOLDER.md marker. They are still not        │
    /// │  guaranteed final art — spec §6 tracks the real pipeline           │
    /// │  candidates due at the submission build (~Sept 12–18) as a         │
    /// │  dashboard gate — but "prototype dev default" and "founder said    │
    /// │  this specific photo is a stand-in" are different claims, and only │
    /// │  the second gets the marker file.                                  │
    /// └───────────────────────────────────────────────────────────────────┘
    let defaultAssetName: String

    let scrim: Scrim

    /// Whether any surface actually renders this slot TODAY. The service
    /// resolves (manifest URL download, cache read, resolution publish) ONLY
    /// mounted slots, so a registered-but-unmounted slot costs zero Firestore
    /// reads and zero downloads — the app must not spend the member's data on
    /// an image no surface displays. Slice B flips `homeHero` to true in the
    /// same change that mounts it on Home. Pinned by
    /// `testExactlyTheWelcomeSlotIsMountedToday` and, on the cost side, by
    /// `testAnUnmountedSlotCostsZeroFetches`.
    let mounted: Bool

    // MARK: - The registry

    static let registry: [ImagerySlot: ImagerySlotContract] = [
        .homeHero: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 52% 30%
            focalX: 0.52,
            focalY: 0.30,
            defaultAssetName: "homeHero-default",
            scrim: .editorialFade,
            // MOUNTED as of Slice B Task B3: `HomeView.body` renders this slot
            // through `HomeHero` → `EditorialImageView(slot: .homeHero,
            // content:)` — copy inside the `content:` closure, never as a
            // sibling over a bare ground, so `placedContent`'s band
            // enforcement holds. NOTE: this flag is a HAND-MAINTAINED CLAIM
            // about that SwiftUI call site — nothing compiles the two
            // together. If HomeView ever unmounts the slot, flip this back in
            // the same change, or the service spends fetches on an image no
            // surface displays; reviewers must grep-verify the call site.
            mounted: true
        ),
        .welcomeBackdrop: ImagerySlotContract(
            geometry: .fill,
            focalX: 0.50,
            focalY: 0.40,
            defaultAssetName: "welcomeBackdrop-default",
            scrim: .backdrop,
            mounted: true    // Screen1_Thesis, via EditorialImageView.
        ),
        // The five manifesto beats (D12 — registered MOUNTED: ManifestoView
        // renders all five through EditorialImageView, one visible at a time).
        // The comp's <image-slot> nodes carry no background-position, so the
        // crop anchor is plain center; full-bleed fill per the comp's inset:0.
        .manifestoBeat1: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "manifestoBeat1-default",
            scrim: .manifestoWash, mounted: true
        ),
        .manifestoBeat2: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "manifestoBeat2-default",
            scrim: .manifestoWash, mounted: true
        ),
        .manifestoBeat3: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "manifestoBeat3-default",
            scrim: .manifestoWash, mounted: true
        ),
        .manifestoBeat4: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "manifestoBeat4-default",
            scrim: .manifestoWash, mounted: true
        ),
        .manifestoBeat5: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "manifestoBeat5-default",
            scrim: .manifestoWash, mounted: true
        ),
        .signinBackdrop: ImagerySlotContract(
            geometry: .fill,
            // The comp's image-slot declares no background-position for this
            // surface, so the crop anchor is the slot default — dead centre.
            focalX: 0.50,
            focalY: 0.50,
            defaultAssetName: "signinBackdrop-default",
            scrim: .signinThreshold,
            mounted: true    // Screen3_SignIn, via EditorialImageView.
        ),
        // The three commitPaths bands (Core Loop Rebuild Task 5, spec §4.2).
        // `mounted: false` — Task 7 mounts these on CommitPathsView; flipping
        // the flag before that call site exists would spend a fetch on an
        // image no surface displays (same discipline homeHero held pre-
        // Slice-B). Focal points are the comp's own `pathData` positions.
        .commitPathFuture: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 50% 46% (pathData.Future.pos)
            focalX: 0.50, focalY: 0.46,
            defaultAssetName: "commitPathFuture-default",
            scrim: .pathBand,
            mounted: true    // CommitPathsView, via EditorialImageView (Task 7).
        ),
        .commitPathFitness: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 50% 52% (pathData.Fitness.pos)
            focalX: 0.50, focalY: 0.52,
            defaultAssetName: "commitPathFitness-default",
            scrim: .pathBand,
            mounted: true    // CommitPathsView, via EditorialImageView (Task 7).
        ),
        .commitPathPhilanthropy: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 52% 34% (pathData.Philanthropy.pos)
            focalX: 0.52, focalY: 0.34,
            defaultAssetName: "commitPathPhilanthropy-default",
            scrim: .pathBand,
            mounted: true    // CommitPathsView, via EditorialImageView (Task 7).
        ),
        .commitReviewGround: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 50% 72% (isReview's bottom photo)
            focalX: 0.50, focalY: 0.72,
            defaultAssetName: "commitReviewGround-default",
            scrim: .reviewMaskFade,
            mounted: true    // CommitReviewView, via EditorialImageView (Task 7).
        ),
        .sessionCompleteGround: ImagerySlotContract(
            geometry: .fill,
            // The comp's sessionComplete node passes no crop position to its
            // <image-slot> — plain centre, same default the beats and the
            // sign-in threshold use when the comp is silent on this.
            focalX: 0.50, focalY: 0.50,
            defaultAssetName: "sessionCompleteGround-default",
            scrim: .bottomUpFade,
            mounted: true    // SessionCompleteView, via EditorialImageView (Task 11).
        ),
        .shieldPhotoGround: ImagerySlotContract(
            geometry: .fill,
            // comp: background-position: 50% 40% (Tithe Commit Flow.dc.html's
            // isShield branch and the standalone Tithe Shield.dc.html agree
            // on this position even where their scrim alphas diverge).
            focalX: 0.50, focalY: 0.40,
            defaultAssetName: "shieldPhotoGround-default",
            scrim: .shieldPhoto,
            mounted: true    // ActiveSessionView, via EditorialImageView (Task 8).
        ),
        // The eight Onboarding Redesign slots (Task 2, spec §5). None of the
        // eight nodes passes a crop position to its `<image-slot>` in the
        // comp, so focal stays the slot default — dead centre, same as
        // `signinBackdrop`/`sessionCompleteGround`. `mounted: false` — no
        // surface renders any of these yet (see the enum cases' doc comment).
        .problemBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "problemBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen2_Problem (Onboarding Redesign Task 4), via StatementScreen -> EditorialImageView.
        ),
        .taglineBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "taglineBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen4_Tagline (Onboarding Redesign Task 4), via StatementScreen -> EditorialImageView.
        ),
        .howItWorksBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "howItWorksBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen5B_HowItWorks (Onboarding Redesign Task 5), via StatementScreen -> EditorialImageView.
        ),
        // OB-3: fork is cells OVER photograph (woman-lamb-ledge) — the
        // comp's `fork` node carries no explicit crop position either, so
        // this slot follows the same dead-centre default as its siblings
        // rather than inheriting `commitPathPhilanthropy`'s 52%/34% (a
        // DIFFERENT node's position, not this one's).
        .forkBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "forkBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen6_Redirect (Onboarding Redesign Task 6), via EditorialImageView directly (OB-3).
        ),
        .pathConcreteBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "pathConcreteBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen6B_PathConcrete (Onboarding Redesign Task 5), via StatementScreen -> EditorialImageView.
        ),
        .theDealBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "theDealBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen6C_YourTithe (Onboarding Redesign Task 5), via StatementScreen -> EditorialImageView.
        ),
        .auditNotedBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "auditNotedBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // AuditFlowView's notedStep (Onboarding Redesign Task 7), via StatementScreen -> EditorialImageView.
        ),
        // Shares its default photograph (woman-lamb-ledge) with
        // `forkBackdrop`, under a DIFFERENT imageset name — two independently
        // rotatable slots, not one slot rendered twice (see the registry
        // test's explicit non-equality pin).
        .celebrationBackdrop: ImagerySlotContract(
            geometry: .fill, focalX: 0.50, focalY: 0.50,
            defaultAssetName: "celebrationBackdrop-default",
            scrim: .bottomUpFade,
            mounted: true    // Screen14_Celebration (Onboarding Redesign Task 11), via StatementScreen -> EditorialImageView.
        ),
    ]
}

// MARK: - The legibility guarantee

/// One stop on a scrim ramp: how opaque the espresso wash is at that fraction
/// of the slot's height.
struct ImageryScrimStop: Equatable {
    let location: CGFloat
    let alpha: Double
}

extension ImagerySlotContract.Scrim {

    /// The measured minimum scrim opacity at which Tithe's on-image cream
    /// (`FocusHomePalette.heroTextPrimary`, #FAF8F0) clears WCAG AA over the
    /// WORST POSSIBLE photograph — a pure white one.
    ///
    /// Derivation, so the number is auditable rather than taken on faith. The
    /// scrim is the espresso anchor #1E1515 = rgb(30,21,21) (founder ruling
    /// R8) composited at alpha over white:
    ///
    ///   alpha 0.60 -> rgb(120, 115, 115), relative luminance 0.174 -> 4.41:1  ✗
    ///   alpha 0.62 -> rgb(116, 110, 110), relative luminance 0.159 -> 4.72:1  ✓
    ///
    /// So 0.62 is the floor, and every band of every scrim that is allowed to
    /// carry text holds at or above it. This is the mechanism behind R9's
    /// "no rotated image can break text contrast": the guarantee is a property
    /// of the ramp, not of the photograph, so it survives any rotation the
    /// founder makes from the console without anyone re-checking contrast.
    ///
    /// Pinned twice: `ImageryScrimTests.testEveryTextBearingBandClearsTheAAFloor`
    /// holds the ramp to this floor, and `testTheAAFloorIsComputedFromThe
    /// LivePalette` RECOMPUTES the derivation above from the live palette
    /// constants — so a future palette ruling (R8-style) that shifts the
    /// espresso anchor or the cream breaks the suite instead of silently
    /// invalidating this number.
    static let legibilityFloor: Double = 0.62

    /// Which physical edge `ramp`'s `location: 0` refers to. Defaults to
    /// `.topToBottom` for every case declared before `.pathBand` — see
    /// `RampAxis`'s own doc comment for why this exists at all.
    var rampAxis: RampAxis {
        switch self {
        case .pathBand: return .leftToRight
        case .editorialFade, .backdrop, .manifestoWash, .signinThreshold,
             .reviewMaskFade, .bottomUpFade, .shieldPhoto:
            return .topToBottom
        }
    }

    /// The fraction of the slot's height that is deliberately allowed BELOW
    /// the floor, because no text is laid out there.
    ///
    /// `.editorialFade` reproduces the comp's Home treatment, which opens the
    /// scrim up in its upper-middle so the photograph is actually visible
    /// rather than being wallpaper under a wash (UI spec §8.20: photography
    /// "should not become wallpaper underneath dense utility content"). The
    /// comp's own content stack is bottom-aligned and its date row sits at the
    /// very top, so this band is empty by construction — and the component
    /// refuses to lay content into it.
    var photographicBand: ClosedRange<CGFloat>? {
        switch self {
        case .editorialFade:  return 0.14...0.46
        case .backdrop:       return nil   // text may sit anywhere; no dip.
        case .manifestoWash:  return nil   // beat copy is centered mid-screen,
                                           // chrome top, CTA/dots bottom —
                                           // no band is free of content.
        // The threshold lays TEXT only into its bottom action stack (the
        // outline pill + sign-in row begin ~154pt above the bottom of the
        // comp's 874pt frame, y ≈ 0.82; the panel and about sheets bring
        // their own espresso material and do not lean on this scrim). The
        // ramp crosses the 0.62 AA floor at y ≈ 0.732, so everything above
        // 0.74 is declared photographic. The wordmark sitting dead-centre of
        // the frame is a GRAPHIC, not text — WCAG 1.4.11 asks 3:1 of it, and
        // white over the 0.56 wash on a pure-white photograph measures
        // ~4.1:1 (composite ground rgb(129,124,124), luminance 0.205 →
        // 1.05/0.255). Documented rather than exempted silently.
        case .signinThreshold: return 0.0...0.74

        // The comp lays FUTURE/FITNESS/PHILANTHROPY bottom-LEFT — the opaque
        // (x=0) end of this left-to-right ramp — so the exempt zone is the
        // far side, where only the 9px selected dot (a graphic, not text)
        // sits. Ramp crosses 0.62 at x = (0.84-0.62)/(0.84-0.42) * 0.54 ≈
        // 0.283 (see `ramp`'s `.pathBand` case for the three stops).
        case .pathBand: return 0.283...1.0

        // No wash exists here at all (see `ramp`, below) — there is nothing
        // for a "photographic band" to exempt FROM, so the whole slot is
        // exempt. Legibility for anything the founder later lays over this
        // band is a component-level concern (its own translucent surface),
        // not a guarantee this scrim can make.
        case .reviewMaskFade: return 0.0...1.0

        // The comp's statement headline starts on the LOWER third line
        // (spec §4.8, y=583/874 ≈ 0.667), well inside the safe zone below.
        // Ramp crosses 0.62 at y = (0.62-0.34)/(0.66-0.34) * 0.56 = 0.49
        // (see `ramp`'s `.bottomUpFade` case) — everything from there down
        // holds the floor; the open top is where the photograph shows.
        case .bottomUpFade: return 0.0...0.49

        // Two crossings — the wash dips below the floor in the MIDDLE of the
        // frame (where the CountdownDial sits) and recovers before the
        // bottom button stack. See `ramp`'s `.shieldPhoto` case for the
        // derivation (≈0.028 and ≈0.7024) and — stated honestly, the same way
        // `.manifestoWash` states its AA-large-only guarantee — for why the
        // session-name/pathLabel header text ALSO falls inside this dip and
        // is NOT covered by an AA-normal guarantee here; that verification
        // is Task 8's (`ActiveSessionView`), against its own live type, the
        // way `ManifestoTests` verifies `.manifestoWash`'s large-text case.
        case .shieldPhoto: return 0.028...0.7024
        }
    }

    /// The ramp, top to bottom.
    ///
    /// `.editorialFade` is the comp's seven-stop Home scrim
    /// (`linear-gradient(180deg, rgba(24,17,14,0.72) 0%, 0.50 14%, 0.34 28%,
    /// 0.48 46%, 0.72 64%, 0.92 84%, ground 100%)`) with two deliberate
    /// changes:
    ///
    ///   1. COLOR: recolored to the espresso anchor #1E1515 per R8. The comp
    ///      carried a third espresso family here (rgba(24,17,14,·) washing
    ///      into #241A16) alongside the #2B1F14 that R8 explicitly retired;
    ///      R8's letter names only #2B1F14, so this is R8's SPIRIT applied to
    ///      a value it did not enumerate — flagged as a judgment call, not a
    ///      ruling.
    ///   2. FLOOR: the 0.50 @ 14% and 0.48 @ 46% stops are raised to 0.62.
    ///      Both sit in bands the comp lays text into (the date row at the top,
    ///      the bottom-aligned headline/CTA stack), and at the comp's values a
    ///      light photograph would take that text to ~3.0–3.2:1 (cream over an
    ///      alpha-0.48 espresso wash on white measures 3.0:1; over 0.50, 3.2:1)
    ///      — well under the 4.5:1 AA line. The trough itself
    ///      (0.34) is untouched and merely moves 2% later, so the photograph
    ///      opens up exactly as designed.
    var ramp: [ImageryScrimStop] {
        switch self {
        case .editorialFade:
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.72),
                ImageryScrimStop(location: 0.14, alpha: 0.62),
                ImageryScrimStop(location: 0.30, alpha: 0.34),
                ImageryScrimStop(location: 0.46, alpha: 0.62),
                ImageryScrimStop(location: 0.64, alpha: 0.72),
                ImageryScrimStop(location: 0.84, alpha: 0.92),
                ImageryScrimStop(location: 1.00, alpha: 1.00),
            ]
        case .backdrop:
            // No photographic band: a backdrop may carry text anywhere, so
            // every stop is at or above the floor. Still shaped rather than
            // flat — weighted to the edges where copy and controls land — so
            // it reads as a designed ground, not a grey sheet over a photo.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.78),
                ImageryScrimStop(location: 0.35, alpha: 0.64),
                ImageryScrimStop(location: 0.55, alpha: 0.62),
                ImageryScrimStop(location: 0.80, alpha: 0.72),
                ImageryScrimStop(location: 1.00, alpha: 0.86),
            ]
        case .manifestoWash:
            // The manifesto comp paints TWO overlays on every beat image, and
            // this ramp is their exact composite. Three judgments, each
            // documented here because each diverges from a literal comp read:
            //
            //   1. OPACITY 0.56 — BOARD authority. The standalone comp's
            //      `scrimOpacity` prop defaults to 0.46, but the flow board's
            //      03 cell imports it as `<dc-import name="Tithe Manifesto"
            //      ... scrim-opacity="{{ 0.56 }}">`, and the board instance
            //      wins (same authority pattern as the splash's blue lockup).
            //      Reversal to the comp default is this one number.
            //   2. COLOR — R8-spirit recolor, alphas preserved. The comp's
            //      wash is rgba(20,14,14,·) and its bottom gradient is a COOL
            //      near-espresso family, rgba(36,41,43,·) fading from
            //      rgba(24,33,36,0). R8's letter names only #2B1F14; both of
            //      these are further unenumerated near-espresso values, so
            //      both are recolored to the canonical anchor #1E1515 =
            //      rgba(30,21,21,·) with every alpha preserved — the
            //      imagery-lane precedent (`editorialFade` did the same to
            //      rgba(24,17,14,·)). Judgment call, not a ruling. What the
            //      recolor DISCARDS: the comp's bottom edge deliberately
            //      cooled toward a blue-grey slate family, and folding it to
            //      warm espresso trades that cool cast for palette unity —
            //      reversing it means a second gradient layer in the comp's
            //      own colors, not just new numbers here.
            //   3. ONE RAMP, NOT TWO LAYERS — exact fold, not approximation.
            //      The comp's bottom gradient runs 0 → 0.55 linearly over the
            //      last 171px of its 874px canvas (703/874 = 0.804). Over-
            //      composite of a flat 0.56 wash and a linear 0→0.55 layer of
            //      the SAME color is itself linear in effective alpha:
            //      1 − (1−0.56)(1−0.55·t) = 0.56 + 0.242·t, reaching 0.802 at
            //      the bottom edge. Judgment 2 (one color for both layers) is
            //      what makes this fold exact rather than approximate.
            //
            // LEGIBILITY, stated honestly: 0.56 sits BELOW the 0.62 AA-normal
            // floor the other scrims hold, and this scrim declares no exempt
            // band. What the founder's value guarantees over the worst
            // possible photograph (pure white) is AA LARGE: the beat copy is
            // 28pt white uppercase — WCAG large text — and white over the
            // 0.56 wash on white measures 4.1:1, clearing the 3:1 large-text
            // line with room (pinned from the live palette in
            // ManifestoTests). The closer renders at the SAME 28pt per
            // founder ruling D17 (sentence case, weight 400), so it too is
            // WCAG large text: at 0.84 white it measures ~3.4:1 over that
            // worst case — at or above the 3:1 large-text line, below the
            // 4.5:1 normal-text line, and both sides of that band are pinned
            // so the classification cannot silently go stale. The wash stays
            // 0.56 (D17); raising it to 0.62 remains the one-number reversal,
            // same point as judgment 1.
            return [
                ImageryScrimStop(location: 0.000, alpha: 0.56),
                ImageryScrimStop(location: 0.804, alpha: 0.56),
                ImageryScrimStop(location: 1.000, alpha: 0.802),
            ]
        case .signinThreshold:
            // The comp's threshold treatment, two layers in the markup:
            //
            //   1. WASH: a flat full-height scrim, rgba(20,14,14,0.56).
            //   2. GRADIENT: the bottom 300pt of the 874pt frame,
            //      linear-gradient(0deg, rgba(24,18,18,0.62) 0%, transparent
            //      100%) — the ground the action stack sits on.
            //
            // R8-SPIRIT RECOLOR (judgment at site, per D11 and the
            // imagery-lane precedent): the comp carries TWO more near-espresso
            // families here — rgb(20,14,14) in the wash and rgb(24,18,18) in
            // the gradient. R8's letter names only #2B1F14, so this is R8's
            // spirit applied to values it did not enumerate: both recolored
            // to the canonical espresso anchor #1E1515 = rgb(30,21,21),
            // ALPHAS PRESERVED (0.56 wash, 0.62 gradient). The component
            // paints this ramp in `FocusHomePalette.espresso800`, so the
            // recolor is structural, not a transcription choice.
            //
            // ONE ramp reproduces both layers EXACTLY, not approximately:
            // two washes of the same colour composite to
            // 1 − (1−a₁)(1−a₂), and with a₁ fixed at 0.56 that is
            // 0.56 + 0.44·a₂(y) — linear in the gradient's own linear alpha.
            //   • knee: the gradient starts 300pt up → 1 − 300/874 = 0.6568.
            //   • foot: 1 − (1−0.56)(1−0.62) = 0.8328.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.56),
                ImageryScrimStop(location: 0.6568, alpha: 0.56),
                ImageryScrimStop(location: 1.00, alpha: 0.8328),
            ]
        case .pathBand:
            // `Tithe Commit Flow.dc.html`'s `isPaths` branch, verbatim:
            // `linear-gradient(90deg, rgba(16,11,10,0.84) 0%, rgba(16,11,10,
            // 0.42) 54%, rgba(16,11,10,0.16) 100%)`. `rampAxis` above is what
            // tells the component `location: 0` is the LEFT edge here, not
            // the top — the alphas themselves need no R8-spirit recolor,
            // rgb(16,11,10) already rounds to the canonical espresso anchor's
            // family within the file's existing tolerance.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.84),
                ImageryScrimStop(location: 0.54, alpha: 0.42),
                ImageryScrimStop(location: 1.00, alpha: 0.16),
            ]
        case .reviewMaskFade:
            // No color wash — see the case's own doc comment. A flat
            // zero-alpha "ramp" is the honest representation: this scrim
            // contributes nothing to legibility, so `alpha(at:)` should never
            // be read as a contrast guarantee for this case. All of this
            // slot's shaping lives in `dissolve`, below.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.0),
                ImageryScrimStop(location: 1.00, alpha: 0.0),
            ]
        case .bottomUpFade:
            // `Tithe Prototype.dc.html`'s sessionComplete overlay, verbatim:
            // `linear-gradient(to top, rgba(20,14,12,0.95) 0%, rgba(20,14,12,
            // 0.66) 44%, rgba(20,14,12,0.34) 100%)`. CSS `to top` places its
            // 0% stop at the BOTTOM of the box; converting to this file's
            // top-based `location` convention (0 = top, 1 = bottom, same as
            // every other case here): CSS 0%/bottom -> location 1.00 (alpha
            // 0.95), CSS 44%-up-from-bottom -> location 1 − 0.44 = 0.56
            // (alpha 0.66), CSS 100%/top -> location 0.00 (alpha 0.34).
            // rgb(20,14,12) already sits within the canonical espresso
            // anchor's family — no recolor needed.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.34),
                ImageryScrimStop(location: 0.56, alpha: 0.66),
                ImageryScrimStop(location: 1.00, alpha: 0.95),
            ]
        case .shieldPhoto:
            // TWO comps in the design bundle carry a shield photo-ground
            // scrim, and they disagree slightly:
            //
            //   • `Tithe Commit Flow.dc.html`'s embedded `isShield` branch
            //     (reached from `Tithe Prototype.dc.html` via `<dc-import
            //     name="Tithe Commit Flow">`, i.e. what the PROTOTYPE actually
            //     renders): rgba(20,14,12,0.64) 0%, 0.4 34%, 0.46 58%, 0.8
            //     84%, 0.93 100%.
            //   • the standalone `Tithe Shield.dc.html` file (NOT one of the
            //     bundle's named source-of-truth triad — P / CF / STD; see
            //     the design doc's founder ruling that "the prototype
            //     supersedes all older comps"): 0.62/0.38/0.44/0.78/0.92 —
            //     close, but not identical.
            //
            // This pins the PROTOTYPE's own numbers (Commit Flow's), per that
            // ruling, treating the standalone Shield file as the superseded
            // older comp. R8-SPIRIT RECOLOR: rgb(20,14,12) is a further
            // unenumerated near-espresso family (same judgment as
            // `.manifestoWash`/`.signinThreshold`) — recolored to the
            // canonical anchor #1E1515 = rgb(30,21,21), ALL FIVE ALPHAS
            // PRESERVED exactly.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.64),
                ImageryScrimStop(location: 0.34, alpha: 0.40),
                ImageryScrimStop(location: 0.58, alpha: 0.46),
                ImageryScrimStop(location: 0.84, alpha: 0.80),
                ImageryScrimStop(location: 1.00, alpha: 0.93),
            ]
        }
    }

    /// Linear interpolation of the ramp — the same maths the gradient
    /// renderer performs, exposed as a pure function so the guarantee can be
    /// sampled and pinned without a render pass.
    func alpha(at location: CGFloat) -> Double {
        let stops = ramp
        let y = min(max(location, 0), 1)
        guard let first = stops.first, let last = stops.last else { return 1 }
        if y <= first.location { return first.alpha }
        if y >= last.location { return last.alpha }
        for (lower, upper) in zip(stops, stops.dropFirst()) where y <= upper.location {
            let span = upper.location - lower.location
            guard span > 0 else { return upper.alpha }
            let t = Double((y - lower.location) / span)
            return lower.alpha + (upper.alpha - lower.alpha) * t
        }
        return last.alpha
    }

    /// The image's own dissolve into the surface ground, for slots that have
    /// one. The comp masks the Home photograph out between 50% and 78% of its
    /// height so it has no hard bottom edge — the photograph becomes the
    /// ground rather than sitting on it.
    ///
    /// Returned as a mask ramp (alpha = how much of the IMAGE survives).
    var dissolve: [ImageryScrimStop]? {
        switch self {
        case .editorialFade:
            return [
                ImageryScrimStop(location: 0.00, alpha: 1.0),
                ImageryScrimStop(location: 0.50, alpha: 1.0),
                ImageryScrimStop(location: 0.64, alpha: 0.5),
                ImageryScrimStop(location: 0.78, alpha: 0.0),
                ImageryScrimStop(location: 1.00, alpha: 0.0),
            ]
        case .backdrop:
            return nil   // a backdrop runs to its own frame edge.
        case .manifestoWash:
            return nil   // beat images run full-bleed to the screen edge;
                         // the comp masks nothing.
        case .signinThreshold:
            return nil   // full-bleed to every edge; the comp has no dissolve.
        case .pathBand:
            return nil   // full-bleed to every band edge; the comp masks
                         // nothing — only the horizontal wash shapes it.
        case .reviewMaskFade:
            // The comp's ONLY treatment on this photo, folded into one mask:
            //
            //   1. MASK: `mask-image: linear-gradient(0deg, #000 0%, #000
            //      44%, rgba(0,0,0,0) 100%)` — CSS 0deg points bottom-to-top,
            //      so 0%/solid is the box's BOTTOM and 100%/transparent is
            //      its TOP. Converted to this file's top-based `location`
            //      convention: bottom -> location 1.00 (mask alpha 1.0),
            //      44%-up-from-bottom -> location 1 − 0.44 = 0.56 (still
            //      solid, the gradient is flat 0%–44%), top -> location 0.00
            //      (mask alpha 0.0).
            //   2. OPACITY: a flat `opacity: 0.85` on the same masked layer —
            //      multiplicative with the mask, so folding it into ONE ramp
            //      (rather than a second property) is exact, not
            //      approximate: visible alpha = maskAlpha(y) × 0.85.
            return [
                ImageryScrimStop(location: 0.00, alpha: 0.0),
                ImageryScrimStop(location: 0.56, alpha: 0.85),
                ImageryScrimStop(location: 1.00, alpha: 0.85),
            ]
        case .bottomUpFade:
            return nil   // full-bleed to every edge; the comp masks nothing —
                         // only the bottom-up wash shapes it.
        case .shieldPhoto:
            return nil   // full-bleed to every edge; the comp masks nothing —
                         // only the 5-stop wash shapes it.
        }
    }
}
