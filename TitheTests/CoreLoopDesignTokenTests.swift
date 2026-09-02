import XCTest
@testable import Tithe
import SwiftUI
import UIKit

// MARK: - CoreLoopDesignTokenTests
//
// Task 2 of the core-loop rebuild (spec §5): extends the existing design
// system in place with the dark-first tokens, Helvetica Neue type scale,
// thirds layout constants, and haptic events every later screen in this
// slice consumes. These are CHARACTERIZATION pins on values locked by the
// plan's Global Constraints — a value drifting here is a real regression,
// not a stale expectation to update casually.
//
// Font-family pin (CL-2): every `TitheType` role MUST resolve to the
// "Helvetica Neue" family. `Font.custom` falls back to the system face
// SILENTLY on a bad PostScript name — the same failure mode `BrandFontTests`
// guards for the Neue Haas / Futura ramp. This is the tripwire for a Futura
// (or any other) regression sneaking back into the core-loop screens.
final class CoreLoopDesignTokenTests: XCTestCase {

    // MARK: - Test-side hex helper
    //
    // Not part of the shipped design system — deliberately test-only, per the
    // task brief. Resolves a Color's RGB via UIColor and formats "#RRGGBB".
    // Alpha is ignored here; the opacity-ladder tests pin alpha separately via
    // `alphaComponent`.

    // MARK: - TitheDark — hex pins

    func testGroundHex() {
        XCTAssertEqual(TitheDark.ground.hexString, "#1A1211")
    }

    func testTileHex() {
        XCTAssertEqual(TitheDark.tile.hexString, "#241A18")
    }

    func testInkHex() {
        XCTAssertEqual(TitheDark.ink.hexString, "#F5F1EA")
    }

    func testBlueHex() {
        XCTAssertEqual(TitheDark.blue.hexString, "#A8C8E6")
    }

    func testInkOnBlueHex() {
        XCTAssertEqual(TitheDark.inkOnBlue.hexString, "#1E1515")
    }

    func testGoldHex() {
        XCTAssertEqual(TitheDark.gold.hexString, "#E3C87E")
    }

    func testSlateHex() {
        XCTAssertEqual(TitheDark.slate.hexString, "#1F2A31")
    }

    func testGateGroundHex() {
        XCTAssertEqual(TitheDark.gateGround.hexString, "#1E1515")
    }

    func testPhotoGroundHex() {
        XCTAssertEqual(TitheDark.photoGround.hexString, "#100B0A")
    }

    // MARK: - TitheDark — shared radial ground stops (T-fixwave 2026-08-30)
    //
    // `CommitReviewView`, `ActiveSessionView`, and `CommitUnlockView` route
    // through `TitheDark.radial(top:)` — pin the stop constants themselves,
    // hex-identical to the values each screen painted inline before this
    // fix wave.

    func testRadialMidHex() {
        XCTAssertEqual(TitheDark.radialMid.hexString, "#1A1211")
    }

    func testRadialMidIsGround() {
        // Locked as the SAME value as `ground`, not merely the same hex —
        // a future edit to `ground` must move this stop too.
        XCTAssertEqual(TitheDark.radialMid.hexString, TitheDark.ground.hexString)
    }

    func testRadialBaseHex() {
        XCTAssertEqual(TitheDark.radialBase.hexString, "#0E0908")
    }

    func testRadialTopEspressoHex() {
        XCTAssertEqual(TitheDark.radialTopEspresso.hexString, "#342624")
    }

    func testRadialTopUnlockHex() {
        XCTAssertEqual(TitheDark.radialTopUnlock.hexString, "#2E2220")
    }

    // MARK: - TitheDark — ink opacity ladder
    //
    // The ladder is one base color (`ink`, #F5F1EA) at four alphas —
    // 1.0 / 0.80 / 0.70 / 0.62. Each rung must keep the SAME RGB and carry
    // the pinned alpha; drifting either half of that pair is a regression.

    func testInkOpacityLadder() {
        XCTAssertEqual(TitheDark.ink.hexString, "#F5F1EA")
        XCTAssertEqual(TitheDark.ink.alphaComponent, 1.0, accuracy: 0.001)

        XCTAssertEqual(TitheDark.ink80.hexString, "#F5F1EA")
        XCTAssertEqual(TitheDark.ink80.alphaComponent, 0.80, accuracy: 0.001)

        XCTAssertEqual(TitheDark.ink70.hexString, "#F5F1EA")
        XCTAssertEqual(TitheDark.ink70.alphaComponent, 0.70, accuracy: 0.001)

        XCTAssertEqual(TitheDark.ink62.hexString, "#F5F1EA")
        XCTAssertEqual(TitheDark.ink62.alphaComponent, 0.62, accuracy: 0.001)
    }

    /// Hairline = ink @ 0.15 — its own named rung, not part of the 4-step
    /// ladder above, but built the same way (same base color, own alpha).
    func testHairlineIsInkAtFifteenPercent() {
        XCTAssertEqual(TitheDark.hairline.hexString, "#F5F1EA")
        XCTAssertEqual(TitheDark.hairline.alphaComponent, 0.15, accuracy: 0.001)
    }

    // MARK: - Thirds — exact fraction pins
    //
    // NEVER pixels (§8 refusal) — these are fractions of the safe-area
    // height, computed once against the design reference frame (874pt) and
    // never recomputed at a call site.

    func testThirdsUpperFraction() {
        XCTAssertEqual(Thirds.upper, 291.0 / 874.0)
    }

    func testThirdsLowerFraction() {
        XCTAssertEqual(Thirds.lower, 583.0 / 874.0)
    }

    // MARK: - TitheType — eyebrow tracking pin

    func testEyebrowKerning() {
        XCTAssertEqual(TitheType.Tracking.eyebrow11, 11 * 0.18)
    }

    // MARK: - TitheType — font-family resolution pins (CL-2)
    //
    // The tripwire: assert the resolved UIFont family name for every role is
    // "Helvetica Neue" so a Futura (or any other) regression dies here rather
    // than silently falling back to the system face.

    func testEveryTypeRoleResolvesToHelveticaNeueFamily() {
        let roles: [(name: String, postScriptName: String)] = [
            ("display68", TitheType.Face.regular),
            ("title32", TitheType.Face.regular),
            ("title34", TitheType.Face.regular),
            ("statement38", TitheType.Face.regular),
            ("body17", TitheType.Face.regular),
            ("caption", TitheType.Face.regular),
            ("eyebrow11", TitheType.Face.medium),
        ]
        for (name, postScriptName) in roles {
            let font = UIFont(name: postScriptName, size: 16)
            XCTAssertNotNil(font, "\(name)'s face \"\(postScriptName)\" failed to resolve at all")
            XCTAssertEqual(
                font?.familyName, "Helvetica Neue",
                "\(name) resolved to family \"\(font?.familyName ?? "nil")\", not \"Helvetica Neue\" — a Futura (or other) regression"
            )
        }
    }

    /// Pins the PostScript names themselves, so a rename can't silently drift
    /// which weight each role is built on.
    func testFaceConstantsAreTheExpectedPostScriptNames() {
        XCTAssertEqual(TitheType.Face.regular, "HelveticaNeue")
        XCTAssertEqual(TitheType.Face.medium, "HelveticaNeue-Medium")
    }

    /// Characterization pin: every role resolves to the exact face/size/style
    /// it shipped with, mirroring `BrandFontTests`' pattern for the other
    /// type ramp.
    func testTypeRoleCharacterization() {
        let table: [(name: String, font: Font, face: String, size: CGFloat, style: Font.TextStyle)] = [
            ("display68", TitheType.display68, TitheType.Face.regular, 68, .largeTitle),
            ("title32", TitheType.title32, TitheType.Face.regular, 32, .title),
            ("title34", TitheType.title34, TitheType.Face.regular, 34, .title),
            ("statement38", TitheType.statement38, TitheType.Face.regular, 38, .largeTitle),
            ("body17", TitheType.body17, TitheType.Face.regular, 17, .body),
            ("caption", TitheType.caption, TitheType.Face.regular, 12, .caption),
            ("eyebrow11", TitheType.eyebrow11, TitheType.Face.medium, 11, .caption),
        ]
        for (name, font, face, size, style) in table {
            XCTAssertEqual(
                font, Font.custom(face, size: size, relativeTo: style),
                "\(name) no longer resolves to \(face) @\(size) relativeTo \(style)"
            )
        }
    }

    // MARK: - Task 18(b): ctaLabel17 (primary pills) split from ctaLabel15 (secondary), §L.1/§L.2

    /// `ctaLabel15`'s regression pin — "proves the split, not a merge"
    /// (task brief). Its face/size/tracking are UNCHANGED by Task 18: the
    /// three quiet-secondary call sites (`CommitUnlockView.endNowCTA`,
    /// `ActiveSessionView.unlockOptions`, `ExitConfirmView.goBackCTA`)
    /// still resolve through this exact token.
    func testCtaLabel15FaceSizeTrackingAreUnchangedByTheSplit() {
        XCTAssertEqual(
            TitheType.ctaLabel15,
            Font.custom(TitheType.Face.medium, size: 15, relativeTo: .subheadline)
        )
        XCTAssertEqual(TitheType.Tracking.ctaLabel15, 0.1 * 15)
    }

    /// `ctaLabel17`'s characterization pin — 17pt, `HelveticaNeue-Bold`
    /// (literal string; this scale's `Face` carries no bold alias),
    /// `.subheadline` relative style, 0.02em tracking. Mutant (task
    /// brief): flip the weight back to `Face.medium` (i.e. redefine as
    /// `Font.custom(Face.medium, size: 17, ...)`) — this pin dies on the
    /// face-string mismatch.
    func testCtaLabel17FaceSizeTrackingCharacterization() {
        XCTAssertEqual(
            TitheType.ctaLabel17,
            Font.custom("HelveticaNeue-Bold", size: 17, relativeTo: .subheadline)
        )
        XCTAssertEqual(TitheType.Tracking.ctaLabel17, 0.02 * 17)
        XCTAssertNotNil(
            UIFont(name: "HelveticaNeue-Bold", size: 16),
            "ctaLabel17's face \"HelveticaNeue-Bold\" failed to resolve — Font.custom would fall back to the system face silently"
        )
    }

    // MARK: - Task 18(c): title34Bold (dated scope addition, 2026-09-01)

    /// `title34Bold`'s characterization pin — 34pt BOLD
    /// (`HelveticaNeue-Bold`), `.title` relative style, matching `title34`
    /// on everything but weight. Mutant: flip the weight back to
    /// `Face.regular` — this pin dies on the face-string mismatch.
    func testTitle34BoldFaceSizeCharacterization() {
        XCTAssertEqual(
            TitheType.title34Bold,
            Font.custom("HelveticaNeue-Bold", size: 34, relativeTo: .title)
        )
        XCTAssertNotEqual(
            TitheType.title34Bold, TitheType.title34,
            "title34Bold must render DIFFERENTLY from title34 — the whole point of the split"
        )
    }

    // MARK: - Task 18(a): sessionCompleteHeadline38 (verification pass, 2026-09-01)

    /// `sessionCompleteHeadline38`'s characterization pin — 38pt BOLD
    /// (`HelveticaNeue-Bold`), `.largeTitle` relative style. Distinct from
    /// the shared `statement38` (`Face.regular`) — that token's real
    /// remaining consumer, `StatementHeadline`'s 11+-screen fan-out, is
    /// unverified by this task (CORRECTED 2026-09-01, Task 18 review
    /// Finding 1: the doc comment here previously named
    /// `commitUnlock`/`exitPending` as `statement38`'s "two other
    /// consumers" — `commitUnlock` never was one, and `exitPending` is no
    /// longer one as of this same review's fix round — see `statement38`'s
    /// own corrected doc comment in `TitheDesignSystem.swift` for the true
    /// topology). Tracking corrected from -0.036em to -0.038em against the
    /// node's own `letter-spacing:-0.038em`. Mutant: flip the weight back
    /// to `Face.regular` — this pin dies on the face-string mismatch.
    func testSessionCompleteHeadline38FaceSizeTrackingCharacterization() {
        XCTAssertEqual(
            TitheType.sessionCompleteHeadline38,
            Font.custom("HelveticaNeue-Bold", size: 38, relativeTo: .largeTitle)
        )
        XCTAssertEqual(TitheType.Tracking.sessionCompleteHeadline38, -0.038 * 38, accuracy: 0.0001)
        XCTAssertNotEqual(
            TitheType.sessionCompleteHeadline38, TitheType.statement38,
            "sessionCompleteHeadline38 must render DIFFERENTLY from the shared statement38 — its remaining StatementHeadline-fan-out consumers are unverified by this task and must not silently inherit bold"
        )
    }

    // MARK: - Task 18 review fix round, Finding 1 (2026-09-01): exitPending/exitConfirm headline tracking

    /// `Tracking.exitPendingHeadline34` / `Tracking.exitConfirmHeadline34`
    /// characterization — both -0.03em × 34pt, verified against
    /// `node-exitPending.html`/`node-exitConfirm.html` (both
    /// `data-dc-tpl="79"`, `letter-spacing:-0.03em`). Same numeric value as
    /// `Tracking.paywallHeadline34` by coincidence of the node's own
    /// grammar, but each screen keeps its own named constant per this dark
    /// scale's "own tracking constant per reused-token call site"
    /// convention.
    func testExitPendingAndExitConfirmHeadlineTrackingCharacterization() {
        XCTAssertEqual(TitheType.Tracking.exitPendingHeadline34, -0.03 * 34, accuracy: 0.0001)
        XCTAssertEqual(TitheType.Tracking.exitConfirmHeadline34, -0.03 * 34, accuracy: 0.0001)
    }
}

// MARK: - Test-only hex/alpha resolution

private extension Color {
    /// Test-only. Resolves the color's RGB via `UIColor` and formats it as
    /// "#RRGGBB". Not part of the shipped design system — production code
    /// never needs to go from `Color` back to a hex string.
    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        func component(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02X%02X%02X", component(r), component(g), component(b))
    }

    /// Test-only. The resolved alpha component.
    var alphaComponent: CGFloat {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return a
    }
}
