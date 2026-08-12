import XCTest
import UIKit
@testable import Tithe

// Founder ruling R9 (2026-08-12) — dynamic imagery slots.
//
// What these pin, and what they deliberately do not:
//
//   PINNED  the truth order (fresh remote -> last cached -> bundled), every
//           rung and every failure that descends to the next one; the slot
//           registry and its bundled defaults actually resolving out of the
//           asset catalog; manifest parsing against malformed input; the
//           scrim's AA floor, sampled as pure maths.
//
//   REVIEW-ONLY (house convention, stated honestly) — `EditorialImageView`
//           itself. SwiftUI geometry, gradient rendering, masks and
//           transitions are not meaningfully assertable in XCTest, so the
//           component is reviewed, not tested. What makes that acceptable is
//           that everything the component DECIDES lives in the contract these
//           tests do pin: it reads values, it does not invent them.

// MARK: - Truth order

@MainActor
final class ImageryTruthOrderTests: XCTestCase {

    private let manifest: [String: Any] = [
        "homeHero": "https://images.takeyourtithe.com/home-hero-august.jpg"
    ]

    // MARK: Fixtures

    /// A real, decodable PNG — the truth order turns on `UIImage(data:)`
    /// succeeding, so a fake `Data("x")` would pass the wrong test.
    private func pngData(_ color: UIColor) -> Data {
        let size = CGSize(width: 4, height: 4)
        return UIGraphicsImageRenderer(size: size).pngData { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// An in-memory stand-in for the disk cache.
    private final class FakeCache {
        var storage: [ImagerySlot: Data] = [:]
        var writes: [ImagerySlot] = []
        var cleared = false

        func asCache() -> ImageryService.Cache {
            ImageryService.Cache(
                read: { [unowned self] slot in self.storage[slot] },
                write: { [unowned self] slot, data in
                    self.storage[slot] = data
                    self.writes.append(slot)
                },
                clearAll: { [unowned self] in
                    self.storage.removeAll()
                    self.cleared = true
                }
            )
        }
    }

    private func service(
        manifest: [String: Any]? = nil,
        download: @escaping ImageryService.Download,
        cache: FakeCache
    ) -> ImageryService {
        ImageryService(
            manifestFetch: { manifest ?? self.manifest },
            download: download,
            cache: cache.asCache(),
            bundle: .main,
            now: { Date(timeIntervalSince1970: 1_754_000_000) }
        )
    }

    // MARK: Rung 1 — fresh remote

    func testFreshRemoteWinsAndIsWrittenToTheCacheForNextLaunch() async {
        let cache = FakeCache()
        let bytes = pngData(.red)
        let service = service(download: { _ in bytes }, cache: cache)

        await service.refresh()

        XCTAssertEqual(
            service.resolutions[.homeHero]?.source, .remote,
            "a manifest URL that downloads and decodes must win outright"
        )
        XCTAssertNotNil(service.resolutions[.homeHero]?.image)
        XCTAssertEqual(
            cache.writes, [.homeHero],
            "a fresh remote must be cached, or the next cold start has nothing to fall back to"
        )
    }

    // MARK: Rung 2 — remote fails, cache serves

    func testRemoteFailureFallsBackToTheCachedImageAndNeverBlanks() async {
        let cache = FakeCache()
        cache.storage[.homeHero] = pngData(.green)
        let service = service(
            download: { _ in throw URLError(.notConnectedToInternet) },
            cache: cache
        )

        await service.refresh()

        let resolved = service.resolutions[.homeHero]
        XCTAssertEqual(
            resolved?.source, .cached,
            "a failed download must descend to the cache — a blank hero is the failure R9 exists to prevent"
        )
        XCTAssertNotNil(resolved?.image, "there is ALWAYS an image")
    }

    func testUndecodableRemoteBytesFallBackRatherThanPublishingNothing() async {
        // The realistic version of this: a console URL that 200s with an HTML
        // error page. The bytes arrive; they are not an image.
        let cache = FakeCache()
        cache.storage[.homeHero] = pngData(.green)
        let service = service(
            download: { _ in Data("<html>not an image</html>".utf8) },
            cache: cache
        )

        await service.refresh()

        XCTAssertEqual(service.resolutions[.homeHero]?.source, .cached)
        XCTAssertNotNil(service.resolutions[.homeHero]?.image)
        XCTAssertTrue(cache.writes.isEmpty, "undecodable bytes must never poison the cache")
    }

    func testAManifestThatCannotBeFetchedAtAllStillResolvesEverySlot() async {
        let cache = FakeCache()
        cache.storage[.homeHero] = pngData(.green)
        let service = ImageryService(
            manifestFetch: { throw URLError(.networkConnectionLost) },
            download: { _ in XCTFail("no download should be attempted"); return Data() },
            cache: cache.asCache(),
            bundle: .main,
            now: Date.init
        )

        await service.refresh()

        XCTAssertEqual(service.resolutions[.homeHero]?.source, .cached)
        for slot in ImagerySlot.allCases {
            XCTAssertNotNil(
                service.resolutions[slot]?.image,
                "\(slot.rawValue) blanked when the manifest was unreachable"
            )
        }
    }

    // MARK: Rung 3 — cache empty, bundled serves

    func testEmptyCacheAndFailedRemoteFallAllTheWayToTheBundledDefault() async {
        let cache = FakeCache()   // empty
        let service = service(
            download: { _ in throw URLError(.timedOut) },
            cache: cache
        )

        await service.refresh()

        let resolved = service.resolutions[.homeHero]
        XCTAssertEqual(
            resolved?.source, .bundled,
            "with no remote and no cache the bundled default is the floor — not nothing"
        )
        XCTAssertNotNil(resolved?.image)
    }

    func testPrimeResolvesEverySlotWithNoNetworkAtAll() async {
        let cache = FakeCache()
        let service = ImageryService(
            manifestFetch: { XCTFail("prime must not touch the network"); return [:] },
            download: { _ in XCTFail("prime must not download"); return Data() },
            cache: cache.asCache(),
            bundle: .main,
            now: Date.init
        )

        await service.prime()

        for slot in ImagerySlot.allCases {
            XCTAssertEqual(service.resolutions[slot]?.source, .bundled)
            XCTAssertNotNil(service.resolutions[slot]?.image)
        }
    }

    // MARK: The whole order, in one table

    /// The three rungs asserted side by side, so the ORDER — not just each
    /// branch — is what fails if someone reorders them.
    func testTruthOrderPrefersRemoteThenCacheThenBundled() async {
        let cases: [(name: String, cached: Bool, downloads: Bool, expected: ImageryService.Resolution.Source)] = [
            ("remote ok, cache warm",   true,  true,  .remote),
            ("remote ok, cache cold",   false, true,  .remote),
            ("remote down, cache warm", true,  false, .cached),
            ("remote down, cache cold", false, false, .bundled),
        ]

        for testCase in cases {
            let cache = FakeCache()
            if testCase.cached { cache.storage[.homeHero] = pngData(.green) }
            let bytes = pngData(.red)
            let service = service(
                download: { _ in
                    guard testCase.downloads else { throw URLError(.cannotConnectToHost) }
                    return bytes
                },
                cache: cache
            )

            await service.refresh()

            XCTAssertEqual(
                service.resolutions[.homeHero]?.source, testCase.expected,
                "\(testCase.name): expected \(testCase.expected.rawValue)"
            )
            XCTAssertNotNil(
                service.resolutions[.homeHero]?.image,
                "\(testCase.name): resolved to no image at all"
            )
        }
    }

    // MARK: Debounce

    func testRefreshIsDebouncedSoEveryForegroundIsNotAManifestRead() async {
        let cache = FakeCache()
        var fetches = 0
        let bytes = pngData(.red)
        let service = ImageryService(
            manifestFetch: { fetches += 1; return self.manifest },
            download: { _ in bytes },
            cache: cache.asCache(),
            bundle: .main,
            now: { Date(timeIntervalSince1970: 1_754_000_000) }   // time never moves
        )

        await service.refresh()
        await service.refresh()
        await service.refresh()

        XCTAssertEqual(fetches, 1, "three foregrounds inside the window must read the manifest once")

        await service.refresh(force: true)
        XCTAssertEqual(fetches, 2, "an explicit force must still be honoured")
    }
}

// MARK: - Manifest parsing

final class ImageryManifestTests: XCTestCase {

    func testAWellFormedFieldResolvesToItsURL() {
        let url = ImageryService.imageURL(
            for: .homeHero,
            in: ["homeHero": "  https://images.takeyourtithe.com/a.jpg  "]
        )
        XCTAssertEqual(url?.absoluteString, "https://images.takeyourtithe.com/a.jpg",
                       "surrounding whitespace is what a console paste actually looks like")
    }

    func testEveryShapeOfMalformedManifestYieldsNilRatherThanCrashing() {
        let malformed: [(name: String, manifest: [String: Any])] = [
            ("empty document",        [:]),
            ("slot absent",           ["someOtherSlot": "https://example.com/a.jpg"]),
            ("wrong type — number",   ["homeHero": 42]),
            ("wrong type — bool",     ["homeHero": true]),
            ("wrong type — map",      ["homeHero": ["url": "https://example.com/a.jpg"]]),
            ("null",                  ["homeHero": NSNull()]),
            ("empty string",          ["homeHero": ""]),
            ("whitespace only",       ["homeHero": "   "]),
            ("not a URL",             ["homeHero": "this is not a url"]),
            ("http, not https",       ["homeHero": "http://example.com/a.jpg"]),
            ("scheme only",           ["homeHero": "https://"]),
            ("relative path",         ["homeHero": "/images/a.jpg"]),
        ]

        for testCase in malformed {
            XCTAssertNil(
                ImageryService.imageURL(for: .homeHero, in: testCase.manifest),
                "\(testCase.name) must resolve to nil so the truth order descends to cache/bundled"
            )
        }
    }

    func testTheManifestFieldNameIsTheSlotNameTheFounderSeesInTheConsole() {
        // If this drifts, the founder edits a field the app never reads and
        // the rotation silently does nothing.
        XCTAssertEqual(ImagerySlot.homeHero.manifestField, "homeHero")
        XCTAssertEqual(ImagerySlot.welcomeBackdrop.manifestField, "welcomeBackdrop")
        for slot in ImagerySlot.allCases {
            XCTAssertEqual(slot.manifestField, slot.rawValue)
        }
    }
}

// MARK: - Slot registry + contract

final class ImagerySlotRegistryTests: XCTestCase {

    func testEverySlotHasAContract() {
        for slot in ImagerySlot.allCases {
            XCTAssertNotNil(
                ImagerySlotContract.registry[slot],
                "\(slot.rawValue) has no contract — `slot.contract` would trap at runtime"
            )
        }
    }

    /// The catalog tripwire. Same posture as
    /// `testBundledSeedDecodesAllEightPieces`: the bundled default is the
    /// floor of the truth order, so an imageset that gets renamed, dropped
    /// from the target, or typo'd must fail here rather than on a member's
    /// home screen.
    func testEverySlotsBundledDefaultResolvesOutOfTheAssetCatalog() {
        for slot in ImagerySlot.allCases {
            let name = slot.contract.defaultAssetName
            XCTAssertNotNil(
                UIImage(named: name, in: .main, with: nil),
                "bundled default '\(name)' for slot \(slot.rawValue) is missing from Assets.xcassets — the truth order has no floor"
            )
        }
    }

    /// The contract is pure data the component reads rather than invents, so
    /// these values are the real interface. Pinned literally.
    func testSlotContractValuesArePinned() {
        let home = ImagerySlot.homeHero.contract
        XCTAssertEqual(home.geometry, .fill)
        XCTAssertEqual(home.focalX, 0.52, accuracy: 0.0001, "comp: background-position 52% 30%")
        XCTAssertEqual(home.focalY, 0.30, accuracy: 0.0001, "comp: background-position 52% 30%")
        XCTAssertEqual(home.scrim, .editorialFade)
        XCTAssertEqual(home.defaultAssetName, "homeHero-default")

        let welcome = ImagerySlot.welcomeBackdrop.contract
        XCTAssertEqual(welcome.geometry, .fill)
        XCTAssertEqual(welcome.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(welcome.focalY, 0.40, accuracy: 0.0001)
        XCTAssertEqual(welcome.scrim, .backdrop)
        XCTAssertEqual(welcome.defaultAssetName, "welcomeBackdrop-default")
    }

    func testAnAspectContractReservesItsBoxByRatio() {
        // `.aspect` has no slot today, but it is the shape the next one is as
        // likely to take as `.fill` (the community art is 3:2), so the case is
        // pinned rather than left to rot untested.
        let contract = ImagerySlotContract(
            geometry: .aspect(3.0 / 2.0),
            focalX: 0.5, focalY: 0.5,
            defaultAssetName: "homeHero-default",
            scrim: .backdrop
        )
        XCTAssertEqual(contract.geometry, .aspect(1.5))
    }
}

// MARK: - The legibility guarantee

final class ImageryScrimTests: XCTestCase {

    private let scrims: [ImagerySlotContract.Scrim] = [.editorialFade, .backdrop]

    /// R9's central promise: "no rotated image can break text contrast."
    ///
    /// The scrim is what keeps that promise, and it keeps it by holding at or
    /// above the measured AA floor everywhere content is allowed to sit — over
    /// the worst possible photograph, not over the ones we happen to have.
    /// Sampled densely so a future stop edit that dips below the floor cannot
    /// slip between assertions.
    func testEveryTextBearingBandClearsTheAAFloor() {
        let floor = ImagerySlotContract.Scrim.legibilityFloor
        for scrim in scrims {
            let band = scrim.photographicBand
            for step in 0...1000 {
                let y = CGFloat(step) / 1000.0
                if let band, band.contains(y) { continue }
                XCTAssertGreaterThanOrEqual(
                    scrim.alpha(at: y), floor - 1e-9,
                    "\(scrim.rawValue) dips to \(scrim.alpha(at: y)) at y=\(y), below the \(floor) AA floor, in a band that carries text"
                )
            }
        }
    }

    func testABackdropGuaranteesContrastEverywhereBecauseTextMaySitAnywhere() {
        XCTAssertNil(
            ImagerySlotContract.Scrim.backdrop.photographicBand,
            "a backdrop declares no exempt band, so the floor must hold across its whole height"
        )
    }

    func testTheEditorialFadeOpensUpForThePhotographInItsExemptBandOnly() {
        // The dip is the point — UI spec §8.20 forbids photography becoming
        // wallpaper under a wash. If this ever stops dipping, the scrim has
        // been flattened and the design is gone.
        let scrim = ImagerySlotContract.Scrim.editorialFade
        XCTAssertEqual(scrim.photographicBand, 0.14...0.46)
        XCTAssertLessThan(
            scrim.alpha(at: 0.30), 0.40,
            "the photograph's open band must actually open"
        )
    }

    func testTheRampIsMonotonicInLocationAndTerminatesOpaqueWhereItDissolves() {
        for scrim in scrims {
            let ramp = scrim.ramp
            XCTAssertFalse(ramp.isEmpty)
            for (lower, upper) in zip(ramp, ramp.dropFirst()) {
                XCTAssertLessThan(
                    lower.location, upper.location,
                    "\(scrim.rawValue) ramp stops must ascend, or interpolation is undefined"
                )
            }
            XCTAssertEqual(ramp.first?.location, 0.0)
            XCTAssertEqual(ramp.last?.location, 1.0)
        }

        XCTAssertEqual(
            ImagerySlotContract.Scrim.editorialFade.ramp.last?.alpha, 1.0,
            "the editorial fade must reach the ground opaque, or the photograph has a hard bottom edge"
        )
    }

    func testAlphaSamplingIsClampedOutsideTheUnitRange() {
        for scrim in scrims {
            XCTAssertEqual(scrim.alpha(at: -5), scrim.ramp.first?.alpha ?? 0, accuracy: 1e-9)
            XCTAssertEqual(scrim.alpha(at: 5), scrim.ramp.last?.alpha ?? 0, accuracy: 1e-9)
        }
    }

    func testOnlyTheDissolvingScrimCarriesADissolve() {
        XCTAssertNotNil(ImagerySlotContract.Scrim.editorialFade.dissolve)
        XCTAssertNil(
            ImagerySlotContract.Scrim.backdrop.dissolve,
            "a backdrop runs to its own frame edge — masking it would fade it into nothing"
        )
        // comp: mask-image linear-gradient(180deg, #000 0%, #000 50%,
        //       rgba(0,0,0,0.5) 64%, rgba(0,0,0,0) 78%)
        let dissolve = ImagerySlotContract.Scrim.editorialFade.dissolve ?? []
        XCTAssertEqual(dissolve.first?.alpha, 1.0)
        XCTAssertEqual(dissolve.last?.alpha, 0.0)
    }
}

// MARK: - Cache purge (deletion inventory, task #42 convention)

final class ImageryCachePurgeTests: XCTestCase {

    func testClearingTheCacheDirectoryRemovesItAndIsSafeWhenItNeverExisted() throws {
        let dir = ImageryService.cacheDirectory
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("homeHero")
        try Data("cached bytes".utf8).write(to: file)
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))

        ImageryService.clearCacheDirectory()
        XCTAssertFalse(
            FileManager.default.fileExists(atPath: dir.path),
            "account deletion must leave no imagery directory behind"
        )

        // Idempotent: deleting an account twice, or on a device that never
        // cached anything, must not throw.
        ImageryService.clearCacheDirectory()
    }
}
