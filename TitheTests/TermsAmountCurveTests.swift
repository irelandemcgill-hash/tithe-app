import XCTest
@testable import Tithe

/// SEAM: the number the member sees IS the number that gets stored. A curve
/// that rounds at write time but not at display time shows one stake and
/// charges another — the dishonesty class this codebase keeps killing.
final class TermsAmountCurveTests: XCTestCase {

    func testTheCurveIsClampedToThePolicyBandAtBothEnds() {
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: -1), TitheAmountPolicy.floor)
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 2), TitheAmountPolicy.cap)
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 0), TitheAmountPolicy.floor,
                       "the low end of the track is the policy floor, not zero")
        XCTAssertEqual(TermsAmountCurve.dollars(atFraction: 1), TitheAmountPolicy.cap,
                       "the high end is the policy cap — the server refuses more")
    }

    func testEveryValueTheCurveYieldsIsASnappedWholeDollar() {
        for i in 0...100 {
            let v = TermsAmountCurve.dollars(atFraction: Double(i) / 100)
            XCTAssertEqual(v, v.rounded(), "no fractional dollars: \(v)")
            XCTAssertEqual(v.truncatingRemainder(dividingBy: 5), 0,
                           "under $100 the band is $5; \(v) is not on it")
        }
    }

    func testTheCurveAndItsInverseAgree() {
        for v in stride(from: TitheAmountPolicy.floor, through: TitheAmountPolicy.cap, by: 5) {
            let back = TermsAmountCurve.dollars(atFraction: TermsAmountCurve.fraction(forDollars: v))
            XCTAssertEqual(back, v, accuracy: 0.001,
                           "a value placed on the track must read back as itself: \(v) -> \(back)")
        }
    }

    func testTheCurveGivesMoreTrackToSmallStakes() {
        let lowHalf = TermsAmountCurve.dollars(atFraction: 0.5) - TitheAmountPolicy.floor
        let highHalf = TitheAmountPolicy.cap - TermsAmountCurve.dollars(atFraction: 0.5)
        XCTAssertLessThan(lowHalf, highHalf,
                          "the comp's exp 2.2 curve is deliberate: fine control where most members set their stake")
    }

    func testTheStepBandsMatchTheCompAboveTheCurrentCap() {
        XCTAssertEqual(TermsAmountCurve.snap(137), 140, "the $10 band runs 100..<250")
        XCTAssertEqual(TermsAmountCurve.snap(312), 300, "the $25 band runs 250 and up")
    }
}
