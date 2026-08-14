import Foundation

/// The money slider's value mapping (founder ruling F2 — the slider replaces
/// typed entry). The curve is the comp's: value rises as pct^2.2, so the low
/// end of the track — where most stakes live — gets the most travel.
///
/// RANGE, read from the policy, never a literal: the comp draws $10–$500.
/// `TitheAmountPolicy` is the authority, and the track ends at
/// `TitheAmountPolicy.cap`, so a member cannot set a stake this app will not
/// honor. Both `floor` and `cap` are read from the policy on every call —
/// nothing here hardcodes 10, 100, 200, or 500 — so this file is correct
/// whichever side of a policy change (e.g. the F2a cap ruling) it is built
/// against. The step bands above today's cap are implemented and pinned
/// (`testTheStepBandsMatchTheCompAboveTheCurrentCap`) so a later widening of
/// the policy needs no new code here.
///
/// NOT a server guarantee: no backend surface enforces an amount ceiling
/// today. `MAX_TRANSFER_AMOUNT` does not exist in this codebase — it was
/// deleted with Dwolla — so this cap binds the honest client only, not a
/// mirrored backend rule.
enum TermsAmountCurve {

    static let exponent: Double = 2.2

    /// Dollars for a track fraction in 0...1, clamped to the policy band and
    /// snapped to a step.
    static func dollars(atFraction fraction: Double) -> Double {
        let f = min(1, max(0, fraction))
        let span = TitheAmountPolicy.cap - TitheAmountPolicy.floor
        let raw = TitheAmountPolicy.floor + span * pow(f, exponent)
        let snapped = snap(raw)
        // The clamp lives HERE, after snapping, not inside `snap` itself.
        // `snap` is a pure step function used standalone (by the test above
        // the cap, and by any future caller reasoning about a raw dollar
        // figure); folding the policy clamp into it would silently rewrite
        // values above today's cap down to the cap, which is exactly what
        // `testTheStepBandsMatchTheCompAboveTheCurrentCap` exists to catch —
        // that test asserts `snap(312) == 300`, a value clamping would erase.
        //
        // MUTATION NOTE: widening this clamp's UPPER bound alone (e.g. to
        // 500) does not fail any test and is not a useful verification
        // mutant on its own. `fraction` is already clamped to `0...1` above,
        // so `raw` can never exceed `TitheAmountPolicy.cap` before `snap`
        // runs; and for a cap that is itself a multiple of its own snap band
        // (10 divides both 100 and 200), `snap`'s rounding cannot push a
        // boundary value back above the cap either. Don't "restore" that
        // mutant as a regression check — it proves nothing here. What DOES
        // matter about this line: the LOWER bound (`TitheAmountPolicy.floor`)
        // is reachable and load-bearing at `atFraction: 0`.
        return min(TitheAmountPolicy.cap, max(TitheAmountPolicy.floor, snapped))
    }

    /// The inverse: where a value sits on the track.
    static func fraction(forDollars dollars: Double) -> Double {
        let span = TitheAmountPolicy.cap - TitheAmountPolicy.floor
        guard span > 0 else { return 0 }
        let normalized = (dollars - TitheAmountPolicy.floor) / span
        return pow(min(1, max(0, normalized)), 1 / exponent)
    }

    /// The comp's step bands: $5 under 100, $10 under 250, $25 above.
    /// Deliberately NOT clamped to the policy — see the comment in
    /// `dollars(atFraction:)` for why the clamp is the caller's job.
    static func snap(_ raw: Double) -> Double {
        let band: Double = raw < 100 ? 5 : (raw < 250 ? 10 : 25)
        return (raw / band).rounded() * band
    }
}
