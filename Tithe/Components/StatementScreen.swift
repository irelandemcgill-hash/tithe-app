import SwiftUI

// MARK: - StatementScreen (Onboarding Redesign, Task 3 — plan/spec §4 item 1)
//
// "Statement layout skeleton is shared — build ONE `StatementScreen` scaffold
//  (photo slot + headline/sub/steps + bottom CTA per node metrics) and
//  express each screen through it rather than seven bespoke layouts."
//
// The seven statement nodes this scaffold serves (problem / tagline /
// howItWorks / pathConcrete / theDeal / auditNoted / celebration — Tasks 4-5
// and later) share ONE markup block in the comp (`Tithe Prototype.dc.html`'s
// `statement: true` nodes): a full-bleed photograph, a bottom-up scrim, and a
// content column low on the frame with a CTA beneath it. `sessionComplete`
// (core-loop rebuild, a separate spec) is the one live precedent for this
// exact shape — its own `SessionCompleteView`/`SessionCompleteBody` — and
// this scaffold generalizes that precedent rather than inventing a new one:
// the photo ground through `EditorialImageView`, the `ExitGateGrain` overlay
// (same instance, not a second grain pass — Manifesto's own 0.15/overlay
// treatment belongs to a DIFFERENT scrim family, `.manifestoWash`), the
// `Thirds.lower` top-edge anchor, and the accessibility-size / `ScrollView`
// AX5 fallback `ExitGateBody` and `SessionCompleteBody` both already carry
// (2026-07-06 QA finding: a fixed layout that neither scrolls nor shrinks
// silently clips content at accessibility sizes).
//
// Every one of the eight new statement slots (`problemBackdrop` ...
// `celebrationBackdrop`, `ImagerySlot.swift`) declares the SAME
// `.bottomUpFade` scrim, so this scaffold takes only the slot — never a
// scrim choice — as its own parameter; the legibility guarantee lives in the
// slot's contract per R9, not here.
//
// NODE METRICS are injectable (`StatementMetrics`) rather than fixed,
// because "per node metrics" is explicit brief language: a screen whose node
// diverges from the shared grammar (a taller steps list, say) overrides the
// anchor fraction or content gap without forking this scaffold. Both are
// SAFE-AREA FRACTIONS / point gaps, never pixel constants (spec §8's
// refusal) — `anchorFraction` multiplies the screen's own measured height,
// the same `Thirds`-style discipline `ExitGateLayout.topGap` already uses.
//
// §7 refusal, restated: never a second statement scaffold. A screen with a
// genuinely different grammar (the fork's cells-over-photograph, OB-3) does
// NOT force itself through this type — it gets its own layout and mounts its
// OWN slot (`forkBackdrop`) directly.

struct StatementScreen<Content: View, CTA: View>: View {

    /// The full-bleed photo ground, resolved through `EditorialImageView`.
    /// Never a scrim choice here — every statement slot's contract already
    /// declares `.bottomUpFade` (R9: the guarantee lives in the slot).
    let slot: ImagerySlot

    /// Per-node layout knobs, injectable per screen. Defaults to the shared
    /// statement-family values (`StatementMetrics.default`).
    var metrics: StatementMetrics = .default

    /// The content column: typically a `StatementHeadline`, an optional
    /// `StatementSub`, and an optional `StatementStepsList`, composed by the
    /// call site — this scaffold owns the ground, the anchor, and the AX5
    /// fallback, not the content's internal shape.
    @ViewBuilder let content: () -> Content

    /// The bottom CTA — a single control per node (a filled pill, typically
    /// `TitheSuedeCTA`/a screen-local button), composed by the call site.
    @ViewBuilder let cta: () -> CTA

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(
        slot: ImagerySlot,
        metrics: StatementMetrics = .default,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder cta: @escaping () -> CTA
    ) {
        self.slot = slot
        self.metrics = metrics
        self.content = content
        self.cta = cta
    }

    var body: some View {
        ZStack {
            EditorialImageView(slot: slot)
                .ignoresSafeArea()

            ExitGateGrain()

            if dynamicTypeSize.isAccessibilitySize {
                accessibilityLayout
            } else {
                standardLayout
            }
        }
        .showThirds()
    }

    // MARK: - Standard layout (content's TOP edge at metrics.anchorFraction)
    //
    // Same shape as `SessionCompleteBody.standardLayout`: a `GeometryReader`
    // measures the screen's own (safe-area-respecting) height, a `Spacer`
    // holds the content column's top edge at that FRACTION of it — never a
    // fixed pixel offset — and a second, unconstrained `Spacer` (the spring)
    // pushes the CTA to the bottom.

    private var standardLayout: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: geo.size.height * metrics.anchorFraction)

                content()

                Spacer() // the spring — pushes the CTA to the bottom

                cta()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, metrics.horizontalInset)
        .padding(.bottom, metrics.bottomInset)
    }

    // MARK: - Accessibility-size fallback (AX5 reachability)
    //
    // Identical posture to `ExitGateBody.accessibilityLayout` /
    // `SessionCompleteBody.accessibilityLayout`: at accessibility Dynamic
    // Type sizes the content column and CTA can together grow past the
    // viewport, and a fixed `Spacer`-based `VStack` neither scrolls nor
    // shrinks to compensate — it clips silently. This wraps the same content
    // in a `ScrollView` instead, `minHeight: geo.size.height` pinning it to
    // the viewport when it happens to fit and simply letting it scroll past
    // when it doesn't; `scrollBounceBehavior(.basedOnSize)` keeps a short AX
    // layout from bouncing like a much longer one would.

    private var accessibilityLayout: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    content()

                    Spacer().frame(height: metrics.contentGap)

                    cta()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: geo.size.height)
                .padding(.horizontal, metrics.horizontalInset)
                .padding(.vertical, metrics.bottomInset)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

// MARK: - StatementMetrics (node metrics, injectable)

/// Per-node layout knobs the scaffold reads instead of hardcoding — see the
/// file header's "NODE METRICS" note. Every value is a safe-area FRACTION or
/// a point GAP, never a raw reference-frame pixel (spec §8).
struct StatementMetrics: Equatable {

    /// Fraction of the screen's own measured height at which the content
    /// column's TOP edge anchors, at standard Dynamic Type sizes.
    var anchorFraction: CGFloat = Thirds.lower

    /// Gap between the content column and the CTA. Applied in the
    /// accessibility layout (the standard layout's gap is the unconstrained
    /// spring `Spacer` between them, same as `SessionCompleteBody`).
    var contentGap: CGFloat = 32

    /// Horizontal inset, both layouts.
    var horizontalInset: CGFloat = 32

    /// Bottom inset (standard layout) / vertical inset (accessibility
    /// layout) — mirrors `ExitGateBody`/`SessionCompleteBody`'s own 34pt.
    var bottomInset: CGFloat = 34

    /// The shared statement-family defaults — `Thirds.lower` (the same
    /// top-edge anchor `SessionCompleteView` already uses for this exact
    /// `.bottomUpFade` scrim family) and `SessionCompleteBody`'s own 32pt
    /// AX-branch gap, restated here rather than re-derived.
    static let `default` = StatementMetrics()
}

// MARK: - Content column pieces
//
// Reusable, but not mandatory — `content:` is fully generic, so a screen
// with a genuinely different content shape can still compose through this
// scaffold without using these.

/// The node's headline — `TitheType.statement38` (the dark scale's one
/// "single weighted consequence line" role, CL-2), `TitheDark.ink`,
/// left-aligned, wraps rather than truncates. The same font/color pairing
/// `SessionCompleteView.headlineBlock` already uses for this exact scrim
/// family.
///
/// `tracking` is an optional per-node override (fix round 1, code-review
/// MEDIUM-2): the live precedent for this exact `TitheType.statement38` role,
/// `SessionCompleteView.swift:83`, applies
/// `.tracking(TitheType.Tracking.sessionCompleteHeadline38)` on top of the
/// same font — Tasks 4-5's seven statement headlines are likely to need their
/// own comp-measured tracking values the same way. Defaults to `nil`, which
/// renders EXACTLY as before this fix (no `.tracking()` call at all, not
/// `.tracking(0)` — those are not always identical in `Text` layout).
struct StatementHeadline: View {
    let text: String
    let tracking: CGFloat?

    init(_ text: String, tracking: CGFloat? = nil) {
        self.text = text
        self.tracking = tracking
    }

    var body: some View {
        Group {
            if let tracking {
                Text(text)
                    .font(TitheType.statement38)
                    .tracking(tracking)
            } else {
                Text(text)
                    .font(TitheType.statement38)
            }
        }
        .foregroundColor(TitheDark.ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Optional supporting line under the headline — `TitheType.body17`,
/// `TitheDark.ink80` (the same secondary-ink rung `SessionCompleteView`'s
/// own sub line uses).
///
/// `tracking` — same optional per-node override as `StatementHeadline`, same
/// rationale and default (fix round 1, code-review MEDIUM-2).
struct StatementSub: View {
    let text: String
    let tracking: CGFloat?

    init(_ text: String, tracking: CGFloat? = nil) {
        self.text = text
        self.tracking = tracking
    }

    var body: some View {
        Group {
            if let tracking {
                Text(text)
                    .font(TitheType.body17)
                    .tracking(tracking)
            } else {
                Text(text)
                    .font(TitheType.body17)
            }
        }
        .foregroundColor(TitheDark.ink80)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// One line of the optional numbered-steps list (howItWorks' three steps,
/// spec §3) — pure data, order-preserving, pinned in XCTest without a render
/// pass (the `ManifestoBeat` precedent).
struct StatementStep: Equatable, Identifiable {
    /// 1-based, matching the node's own "01"/"02"/"03" numbering.
    let number: Int
    let text: String

    var id: Int { number }

    init(number: Int, text: String) {
        self.number = number
        self.text = text
    }
}

/// Renders `steps` in the ARRAY'S OWN ORDER — never resorted by `number`.
/// A caller that deliberately hands steps out of numeric order (the fork's
/// Future→Fitness→Philanthropy cell order, `ManifestoFlow.beats[4]`, is the
/// house precedent for that shape) gets them rendered in that same order;
/// reordering is the caller's decision, not this view's to make.
struct StatementStepsList: View {
    let steps: [StatementStep]

    init(_ steps: [StatementStep]) {
        self.steps = steps
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(steps) { step in
                HStack(alignment: .top, spacing: 8) {
                    Text(String(format: "%02d", step.number))
                        .font(TitheType.small15)
                        .foregroundColor(TitheDark.ink62)

                    Text(step.text)
                        .font(TitheType.body17)
                        .foregroundColor(TitheDark.ink80)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
