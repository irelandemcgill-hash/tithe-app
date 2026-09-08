import XCTest
@testable import Tithe

final class RedesignPathMappingTests: XCTestCase {
    func test_methodToPathIsTotalAndOrdered() {
        XCTAssertEqual(RedesignPathMapping.path(for: .future), .future)
        XCTAssertEqual(RedesignPathMapping.path(for: .wellbeing), .fitness)
        XCTAssertEqual(RedesignPathMapping.path(for: .cause), .philanthropy)
    }
    func test_roundTripsEveryCase() {
        for m in TitheMethod.allCases { XCTAssertEqual(RedesignPathMapping.method(for: RedesignPathMapping.path(for: m)), m) }
        for p in RedesignOnboardingPath.allCases { XCTAssertEqual(RedesignPathMapping.path(for: RedesignPathMapping.method(for: p)), p) }
    }
}
