import XCTest
import UIKit
@testable import Tithe

// Founder ruling R9 (2026-08-12) — dynamic imagery slots.
//
// What these pin, and what they deliberately do not:
//
//   PINNED  the truth order (fresh remote -> last cached -> bundled), every
//           rung and every failure that descends to the next one; the mount
//           gate (an unmounted slot costs zero fetches); the slot registry,
//           its mount inventory, and its bundled defaults actually resolving
//           out of the asset catalog; manifest parsing against malformed
//           input; the download ceiling biting before the bytes buffer;
//           content identity surviving a byte-identical refresh; corrupt
//           cache eviction; the scrim's AA floor, sampled as pure maths AND
//           recomputed from the live palette.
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

    /// The truth order is exercised through `welcomeBackdrop` — the first
    /// mounted slot, and the fixture predates `homeHero`'s mount (Slice B
    /// Task B3). The manifest carries no `homeHero` entry, so its resolution
    /// falls through to the bundled default without a download and never
    /// perturbs the chain under test.
    private let slot = ImagerySlot.welcomeBackdrop
    private let manifest: [String: Any] = [
        "welcomeBackdrop": "https://images.takeyourtithe.com/welcome-tennis-court.jpg"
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
        var removals: [ImagerySlot] = []
        var cleared = false

        func asCache() -> ImageryService.Cache {
            ImageryService.Cache(
                read: { [unowned self] slot in self.storage[slot] },
                write: { [unowned self] slot, data in
                    self.storage[slot] = data
                    self.writes.append(slot)
                },
                remove: { [unowned self] slot in
                    self.storage[slot] = nil
                    self.removals.append(slot)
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
            service.resolutions[.welcomeBackdrop]?.source, .remote,
            "a manifest URL that downloads and decodes must win outright"
        )
        XCTAssertNotNil(service.resolutions[.welcomeBackdrop]?.image)
        XCTAssertEqual(
            cache.writes, [.welcomeBackdrop],
            "a fresh remote must be cached, or the next cold start has nothing to fall back to"
        )
    }

    // MARK: Rung 2 — remote fails, cache serves

    func testRemoteFailureFallsBackToTheCachedImageAndNeverBlanks() async {
        let cache = FakeCache()
        cache.storage[.welcomeBackdrop] = pngData(.green)
        let service = service(
            download: { _ in throw URLError(.notConnectedToInternet) },
            cache: cache
        )

        await service.refresh()

        let resolved = service.resolutions[.welcomeBackdrop]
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
        cache.storage[.welcomeBackdrop] = pngData(.green)
        let service = service(
            download: { _ in Data("<html>not an image</html>".utf8) },
            cache: cache
        )

        await service.refresh()

        XCTAssertEqual(service.resolutions[.welcomeBackdrop]?.source, .cached)
        XCTAssertNotNil(service.resolutions[.welcomeBackdrop]?.image)
        XCTAssertTrue(cache.writes.isEmpty, "undecodable bytes must never poison the cache")
    }

    func testAManifestThatCannotBeFetchedAtAllStillResolvesEveryMountedSlot() async {
        let cache = FakeCache()
        cache.storage[.welcomeBackdrop] = pngData(.green)
        let service = ImageryService(
            manifestFetch: { throw URLError(.networkConnectionLost) },
            download: { _ in XCTFail("no download should be attempted"); return Data() },
            cache: cache.asCache(),
            bundle: .main,
            now: Date.init
        )

        await service.refresh()

        XCTAssertEqual(service.resolutions[.welcomeBackdrop]?.source, .cached)
        for slot in ImagerySlot.allCases where slot.isMounted {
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

        let resolved = service.resolutions[.welcomeBackdrop]
        XCTAssertEqual(
            resolved?.source, .bundled,
            "with no remote and no cache the bundled default is the floor — not nothing"
        )
        XCTAssertNotNil(resolved?.image)
    }

    func testPrimeResolvesEveryMountedSlotWithNoNetworkAtAll() async {
        let cache = FakeCache()
        let service = ImageryService(
            manifestFetch: { XCTFail("prime must not touch the network"); return [:] },
            download: { _ in XCTFail("prime must not download"); return Data() },
            cache: cache.asCache(),
            bundle: .main,
            now: Date.init
        )

        await service.prime()

        for slot in ImagerySlot.allCases where slot.isMounted {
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
            if testCase.cached { cache.storage[.welcomeBackdrop] = pngData(.green) }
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
                service.resolutions[.welcomeBackdrop]?.source, testCase.expected,
                "\(testCase.name): expected \(testCase.expected.rawValue)"
            )
            XCTAssertNotNil(
                service.resolutions[.welcomeBackdrop]?.image,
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

    func testTheDebounceWindowIsThirtyMinutes() {
        // The behavioural test above freezes time, so it cannot see the WIDTH
        // of the window — a mutant stretching `refreshInterval` to a year
        // keeps every other test green while turning "a rotation lands within
        // one sitting" into "next month".
        XCTAssertEqual(ImageryService.refreshInterval, 30 * 60)
    }

    func testAFailedManifestFetchDoesNotStartTheDebounceWindow() async {
        // Offline members retry on every foreground — deliberately. Only a
        // fetch that actually SUCCEEDED counts against the window; a mutant
        // that stamps `lastManifestFetch` unconditionally would let one
        // offline foreground suppress the retry for a full window.
        let cache = FakeCache()
        var fetches = 0
        var failing = true
        let service = ImageryService(
            manifestFetch: {
                fetches += 1
                if failing { throw URLError(.notConnectedToInternet) }
                return self.manifest
            },
            download: { _ in self.pngData(.red) },
            cache: cache.asCache(),
            bundle: .main,
            now: { Date(timeIntervalSince1970: 1_754_000_000) }   // time never moves
        )

        await service.refresh()
        XCTAssertEqual(fetches, 1)

        await service.refresh()
        XCTAssertEqual(
            fetches, 2,
            "a failed fetch must not start the debounce window — the next foreground retries"
        )

        failing = false
        await service.refresh()
        XCTAssertEqual(fetches, 3)

        await service.refresh()
        XCTAssertEqual(
            fetches, 3,
            "a successful fetch DOES start the window — the next foreground inside it is debounced"
        )
    }

    // MARK: Mount gating

    /// HISTORY (Slice B Task B3): this test used `homeHero` as its unmounted
    /// specimen — "a manifest URL for an unmounted slot must never be
    /// downloaded" — and the mutant that resolves `allCases` regardless died
    /// on it. `homeHero` is now MOUNTED (HomeView renders it), and the
    /// registry has no unmounted slot left to observe, so the zero-fetch gate
    /// (`for slot in ImagerySlot.allCases where slot.isMounted`) is
    /// temporarily unpinnable — grep-verified at review instead. What remains
    /// assertable is the inventory's cost: refresh downloads exactly the
    /// mounted slots' URLs and publishes exactly their resolutions. RE-ARM
    /// the zero-fetch form when the next unmounted slot registers.
    func testRefreshFetchesExactlyTheMountedSlots() async {
        XCTAssertTrue(ImagerySlot.homeHero.isMounted,
                      "precondition: Slice B mounted homeHero — if this fails, restore the zero-fetch form of this test")

        let cache = FakeCache()
        var downloaded: [URL] = []
        let bytes = pngData(.red)
        let manifest: [String: Any] = [
            "homeHero": "https://images.takeyourtithe.com/home-hero-august.jpg",
            "welcomeBackdrop": "https://images.takeyourtithe.com/welcome-tennis-court.jpg",
        ]
        let service = ImageryService(
            manifestFetch: { manifest },
            download: { url in downloaded.append(url); return bytes },
            cache: cache.asCache(),
            bundle: .main,
            now: { Date(timeIntervalSince1970: 1_754_000_000) }
        )

        await service.refresh()

        XCTAssertEqual(
            Set(downloaded.map(\.absoluteString)),
            ["https://images.takeyourtithe.com/home-hero-august.jpg",
             "https://images.takeyourtithe.com/welcome-tennis-court.jpg"],
            "refresh resolves every mounted slot's manifest URL — and nothing else"
        )
        XCTAssertEqual(downloaded.count, 2, "one download per mounted slot, no repeats")
        XCTAssertNotNil(
            service.resolutions[.homeHero],
            "a mounted slot publishes a resolution — HomeView consumes this one"
        )
        XCTAssertEqual(service.resolutions[.welcomeBackdrop]?.source, .remote)
    }

    // MARK: Content identity (the cross-fade key)

    func testByteIdenticalRefreshKeepsTheImageIdentityStable() async {
        let cache = FakeCache()
        let august = pngData(.red)
        let september = pngData(.blue)
        var serving = august
        let service = ImageryService(
            manifestFetch: { self.manifest },
            download: { _ in serving },
            cache: cache.asCache(),
            bundle: .main,
            now: { Date(timeIntervalSince1970: 1_754_000_000) }
        )

        await service.refresh()
        let first = service.resolutions[.welcomeBackdrop]?.imageIdentity
        XCTAssertNotNil(first)

        await service.refresh(force: true)
        XCTAssertEqual(
            service.resolutions[.welcomeBackdrop]?.imageIdentity, first,
            "re-downloading byte-identical bytes decodes to a NEW UIImage instance — keying identity on the instance made that non-event cross-fade, a visible alpha dip for no change"
        )

        serving = september
        await service.refresh(force: true)
        XCTAssertNotEqual(
            service.resolutions[.welcomeBackdrop]?.imageIdentity, first,
            "a genuine rotation must change the identity, or the cross-fade never fires"
        )
    }

    // MARK: Corrupt cache eviction

    func testCorruptCacheBytesAreEvictedOnDecodeFailure() async {
        let cache = FakeCache()
        cache.storage[.welcomeBackdrop] = Data("not an image — a torn write".utf8)
        let service = service(
            download: { _ in throw URLError(.notConnectedToInternet) },
            cache: cache
        )

        await service.refresh()

        XCTAssertEqual(
            service.resolutions[.welcomeBackdrop]?.source, .bundled,
            "corrupt cached bytes must descend to the bundled default"
        )
        XCTAssertEqual(
            cache.removals, [.welcomeBackdrop],
            "the corrupt entry must be evicted, or every launch re-reads and re-fails the same bytes until a fresh remote happens to overwrite them"
        )
        XCTAssertNil(cache.storage[.welcomeBackdrop])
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

    /// The declaration-order pin (Core Loop Rebuild Task 5). `CaseIterable`'s
    /// synthesized `allCases` follows declaration order, so this is the one
    /// test that fails at COMPILE TIME — not runtime — the moment the six new
    /// cases don't exist: referencing `.commitPathFuture` etc. before they
    /// are declared is a build error, which is the RED this pin exists to
    /// produce (task brief: "update the order pin FIRST"). Once they exist,
    /// this also pins the ORDER itself — reorder the enum and this fails for
    /// a reason that looks unrelated to a reorder and is not, the same
    /// posture `testTheMountInventoryIsExactlyTheLiveSlots` holds for the
    /// mounted subset.
    func testTheSlotDeclarationOrderIsExactlyThisSequence() {
        XCTAssertEqual(
            ImagerySlot.allCases,
            [.homeHero, .welcomeBackdrop,
             .manifestoBeat1, .manifestoBeat2, .manifestoBeat3,
             .manifestoBeat4, .manifestoBeat5,
             .signinBackdrop,
             .commitPathFuture, .commitPathFitness, .commitPathPhilanthropy,
             .commitReviewGround, .sessionCompleteGround, .shieldPhotoGround,
             // Onboarding Redesign (Task 2, spec §5) — declaration order per
             // the spec's own list, appended after the Core Loop Rebuild
             // slots (merge-union order, same discipline signinBackdrop and
             // the commitPaths trio followed).
             .problemBackdrop, .taglineBackdrop, .howItWorksBackdrop,
             .forkBackdrop, .pathConcreteBackdrop, .theDealBackdrop,
             .auditNotedBackdrop, .celebrationBackdrop]
        )
    }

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
        XCTAssertTrue(home.mounted, "HomeView (Slice B Task B3) renders this slot through HomeHero → EditorialImageView — unmounting it strips the Home ground to plain espresso; the flag is a hand-maintained claim about that call site")

        let welcome = ImagerySlot.welcomeBackdrop.contract
        XCTAssertEqual(welcome.geometry, .fill)
        XCTAssertEqual(welcome.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(welcome.focalY, 0.40, accuracy: 0.0001)
        XCTAssertEqual(welcome.scrim, .backdrop)
        XCTAssertEqual(welcome.defaultAssetName, "welcomeBackdrop-default")
        XCTAssertTrue(welcome.mounted, "Screen1_Thesis renders this slot — unmounting it blanks the welcome ground to plain espresso")

        let signin = ImagerySlot.signinBackdrop.contract
        XCTAssertEqual(signin.geometry, .fill)
        XCTAssertEqual(signin.focalX, 0.50, accuracy: 0.0001,
                       "the comp's image-slot declares no background-position — centre is the slot default")
        XCTAssertEqual(signin.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(signin.scrim, .signinThreshold)
        XCTAssertEqual(signin.defaultAssetName, "signinBackdrop-default")
        XCTAssertTrue(signin.mounted, "Screen3_SignIn renders this slot — unmounting it blanks the threshold ground to plain espresso")

        // The six Core Loop Rebuild slots (Task 5). All six are now LIVE:
        // commitPaths/commitReview (Task 7), shieldPhotoGround (Task 8), and
        // sessionCompleteGround (Task 11, this change).
        let pathFuture = ImagerySlot.commitPathFuture.contract
        XCTAssertEqual(pathFuture.geometry, .fill)
        XCTAssertEqual(pathFuture.focalX, 0.50, accuracy: 0.0001, "comp pathData.Future.pos: 50% 46%")
        XCTAssertEqual(pathFuture.focalY, 0.46, accuracy: 0.0001, "comp pathData.Future.pos: 50% 46%")
        XCTAssertEqual(pathFuture.scrim, .pathBand)
        XCTAssertEqual(pathFuture.defaultAssetName, "commitPathFuture-default")
        XCTAssertTrue(pathFuture.mounted, "Task 7 mounted this on CommitPathsView")

        let pathFitness = ImagerySlot.commitPathFitness.contract
        XCTAssertEqual(pathFitness.geometry, .fill)
        XCTAssertEqual(pathFitness.focalX, 0.50, accuracy: 0.0001, "comp pathData.Fitness.pos: 50% 52%")
        XCTAssertEqual(pathFitness.focalY, 0.52, accuracy: 0.0001, "comp pathData.Fitness.pos: 50% 52%")
        XCTAssertEqual(pathFitness.scrim, .pathBand)
        XCTAssertEqual(pathFitness.defaultAssetName, "commitPathFitness-default")
        XCTAssertTrue(pathFitness.mounted)

        let pathPhilanthropy = ImagerySlot.commitPathPhilanthropy.contract
        XCTAssertEqual(pathPhilanthropy.geometry, .fill)
        XCTAssertEqual(pathPhilanthropy.focalX, 0.52, accuracy: 0.0001, "comp pathData.Philanthropy.pos: 52% 34%")
        XCTAssertEqual(pathPhilanthropy.focalY, 0.34, accuracy: 0.0001, "comp pathData.Philanthropy.pos: 52% 34%")
        XCTAssertEqual(pathPhilanthropy.scrim, .pathBand)
        XCTAssertEqual(pathPhilanthropy.defaultAssetName, "commitPathPhilanthropy-default")
        XCTAssertTrue(pathPhilanthropy.mounted)

        let review = ImagerySlot.commitReviewGround.contract
        XCTAssertEqual(review.geometry, .fill)
        XCTAssertEqual(review.focalX, 0.50, accuracy: 0.0001, "comp isReview bottom photo: 50% 72%")
        XCTAssertEqual(review.focalY, 0.72, accuracy: 0.0001, "comp isReview bottom photo: 50% 72%")
        XCTAssertEqual(review.scrim, .reviewMaskFade)
        XCTAssertEqual(review.defaultAssetName, "commitReviewGround-default")
        XCTAssertTrue(review.mounted, "Task 7 mounted this on CommitReviewView")

        let complete = ImagerySlot.sessionCompleteGround.contract
        XCTAssertEqual(complete.geometry, .fill)
        XCTAssertEqual(complete.focalX, 0.50, accuracy: 0.0001,
                       "the comp's sessionComplete node passes no crop position — centre is the slot default")
        XCTAssertEqual(complete.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(complete.scrim, .bottomUpFade)
        XCTAssertEqual(complete.defaultAssetName, "sessionCompleteGround-default")
        XCTAssertTrue(complete.mounted, "Task 11 mounted this on SessionCompleteView")

        let shield = ImagerySlot.shieldPhotoGround.contract
        XCTAssertEqual(shield.geometry, .fill)
        XCTAssertEqual(shield.focalX, 0.50, accuracy: 0.0001, "comp: background-position 50% 40%")
        XCTAssertEqual(shield.focalY, 0.40, accuracy: 0.0001, "comp: background-position 50% 40%")
        XCTAssertEqual(shield.scrim, .shieldPhoto)
        XCTAssertEqual(shield.defaultAssetName, "shieldPhotoGround-default")
        XCTAssertTrue(shield.mounted, "Task 8 mounted this on ActiveSessionView")

        // The eight Onboarding Redesign slots (Task 2, spec §5). Every one
        // is a `statement: true` node in `Tithe Prototype.dc.html` — the
        // markup's ONE `hasPhoto` block (no per-node background-position,
        // no per-node scrim) is shared by all of them, and that block's
        // gradient — `linear-gradient(to top, rgba(20,14,12,0.95) 0%,
        // rgba(20,14,12,0.66) 44%, rgba(20,14,12,0.34) 100%)` — is the exact
        // CSS `.bottomUpFade` already pins (derived from this same file's
        // sessionComplete node, itself just another `statement: true` node).
        // So all eight REUSE `.bottomUpFade` rather than adding eight
        // near-duplicate cases — the same discipline `.manifestoWash` (five
        // slots) and `.pathBand` (three slots) already established. None of
        // the eight nodes passes a crop position to its `<image-slot>`
        // either, so focal stays the slot default (dead centre), matching
        // `signinBackdrop`/`sessionCompleteGround`. `mounted: false` for all
        // eight — this task is the registry only; the StatementScreen
        // scaffold and the screens that consume it (plan Tasks 3-7) are what
        // flip each flag, in the same change that mounts the surface.
        let problem = ImagerySlot.problemBackdrop.contract
        XCTAssertEqual(problem.geometry, .fill)
        XCTAssertEqual(problem.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(problem.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(problem.scrim, .bottomUpFade)
        XCTAssertEqual(problem.defaultAssetName, "problemBackdrop-default")
        XCTAssertTrue(problem.mounted, "Screen2_Problem (Task 4) renders this slot through StatementScreen")

        let tagline = ImagerySlot.taglineBackdrop.contract
        XCTAssertEqual(tagline.geometry, .fill)
        XCTAssertEqual(tagline.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(tagline.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(tagline.scrim, .bottomUpFade)
        XCTAssertEqual(tagline.defaultAssetName, "taglineBackdrop-default")
        XCTAssertTrue(tagline.mounted, "Screen4_Tagline (Task 4) renders this slot through StatementScreen")

        let howItWorks = ImagerySlot.howItWorksBackdrop.contract
        XCTAssertEqual(howItWorks.geometry, .fill)
        XCTAssertEqual(howItWorks.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(howItWorks.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(howItWorks.scrim, .bottomUpFade)
        XCTAssertEqual(howItWorks.defaultAssetName, "howItWorksBackdrop-default")
        XCTAssertTrue(howItWorks.mounted, "Screen5B_HowItWorks (Task 5) renders this slot through StatementScreen")

        let fork = ImagerySlot.forkBackdrop.contract
        XCTAssertEqual(fork.geometry, .fill)
        XCTAssertEqual(fork.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(fork.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(fork.scrim, .bottomUpFade)
        XCTAssertEqual(fork.defaultAssetName, "forkBackdrop-default")
        XCTAssertTrue(fork.mounted, "Screen6_Redirect (Task 6) renders this slot through EditorialImageView directly (OB-3: cells over photograph, not the StatementScreen scaffold)")

        let pathConcrete = ImagerySlot.pathConcreteBackdrop.contract
        XCTAssertEqual(pathConcrete.geometry, .fill)
        XCTAssertEqual(pathConcrete.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(pathConcrete.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(pathConcrete.scrim, .bottomUpFade)
        XCTAssertEqual(pathConcrete.defaultAssetName, "pathConcreteBackdrop-default")
        XCTAssertTrue(pathConcrete.mounted, "Screen6B_PathConcrete (Task 5) renders this slot through StatementScreen")

        let theDeal = ImagerySlot.theDealBackdrop.contract
        XCTAssertEqual(theDeal.geometry, .fill)
        XCTAssertEqual(theDeal.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(theDeal.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(theDeal.scrim, .bottomUpFade)
        XCTAssertEqual(theDeal.defaultAssetName, "theDealBackdrop-default")
        XCTAssertTrue(theDeal.mounted, "Screen6C_YourTithe (Task 5) renders this slot through StatementScreen")

        let auditNoted = ImagerySlot.auditNotedBackdrop.contract
        XCTAssertEqual(auditNoted.geometry, .fill)
        XCTAssertEqual(auditNoted.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(auditNoted.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(auditNoted.scrim, .bottomUpFade)
        XCTAssertEqual(auditNoted.defaultAssetName, "auditNotedBackdrop-default")
        XCTAssertTrue(auditNoted.mounted, "AuditFlowView's notedStep (Task 7) renders this slot through StatementScreen")

        let celebration = ImagerySlot.celebrationBackdrop.contract
        XCTAssertEqual(celebration.geometry, .fill)
        XCTAssertEqual(celebration.focalX, 0.50, accuracy: 0.0001)
        XCTAssertEqual(celebration.focalY, 0.50, accuracy: 0.0001)
        XCTAssertEqual(celebration.scrim, .bottomUpFade)
        XCTAssertEqual(celebration.defaultAssetName, "celebrationBackdrop-default")
        XCTAssertTrue(celebration.mounted, "Screen14_Celebration (Task 11) renders this slot through StatementScreen")

        // forkBackdrop and celebrationBackdrop share the same source
        // photograph (woman-lamb-ledge) under two DIFFERENT contracts — two
        // distinct imagesets (`forkBackdrop-default` / `celebrationBackdrop-
        // default`), each independently rotatable from the console, the same
        // discipline every other slot in this registry holds. Same image,
        // different asset name — asserted explicitly so a future "just point
        // them at the same imageset" shortcut fails here first.
        XCTAssertNotEqual(fork.defaultAssetName, celebration.defaultAssetName,
                          "fork and celebration must stay independently rotatable, even though today's default photo is the same")

        // howItWorksBackdrop and theDealBackdrop likewise share whiskey-cash
        // under two distinct imagesets.
        XCTAssertNotEqual(howItWorks.defaultAssetName, theDeal.defaultAssetName)
    }

    /// The mount inventory, as a single literal. A `mounted` flag is
/// load-bearing in both directions — a flag flipped on with no surface
    /// spends Firestore reads and downloads on an image no one sees; a flag
    /// flipped off strips a live surface back to a plain ground — so changing
    /// any of them must be a deliberate act with a surface attached, not a
    /// drive-by.
    ///
    /// (Merge-union 2026-08-13, final: homeHero via Slice B (HomeView through
    /// HomeHero → EditorialImageView's content closure), welcomeBackdrop via
    /// imagery-slots (Screen1_Thesis), the five beats via flow-manifesto
    /// (ManifestoView), signinBackdrop via flow-signin (Screen3_SignIn) —
    /// each mounted in the same change that put a surface behind it. UPDATED
    /// Core Loop Rebuild Task 7: the three commitPaths bands and
    /// commitReviewGround join the list (CommitPathsView/CommitReviewView).
    /// UPDATED Task 8: shieldPhotoGround joins the list (ActiveSessionView).
    /// UPDATED Task 11: sessionCompleteGround joins the list
    /// (SessionCompleteView) — every slot in the registry was mounted at
    /// that point. UPDATED Onboarding Redesign Task 2: eight new
    /// registry-only slots landed `mounted: false` (no surface yet), so the
    /// "every slot" statement above no longer holds. UPDATED Task 4:
    /// problemBackdrop/taglineBackdrop join the list
    /// (Screen2_Problem/Screen4_Tagline). UPDATED Onboarding Redesign Task
    /// 5: howItWorksBackdrop/pathConcreteBackdrop/theDealBackdrop join the
    /// list (Screen5B_HowItWorks/Screen6B_PathConcrete/Screen6C_YourTithe);
    /// the remaining three of the eight (forkBackdrop/auditNotedBackdrop/
    /// celebrationBackdrop) stay unmounted until their own tasks land.
    /// UPDATED Onboarding Redesign Task 6: forkBackdrop joins the list
    /// (Screen6_Redirect, mounted directly through EditorialImageView —
    /// OB-3, not the StatementScreen scaffold); auditNotedBackdrop/
    /// celebrationBackdrop remain unmounted until their own tasks.
    /// UPDATED Onboarding Redesign Task 7: auditNotedBackdrop joins the
    /// list (AuditFlowView's notedStep, through StatementScreen);
    /// celebrationBackdrop remains unmounted until its own task.
    /// UPDATED Onboarding Redesign Task 11: celebrationBackdrop joins the
    /// list (Screen14_Celebration, through StatementScreen) — every slot
    /// in the registry is mounted again, the same state the registry held
    /// right after Core Loop Rebuild Task 11, before the eight Onboarding
    /// Redesign slots landed unmounted.
    /// The literal's ORDER mirrors the enum's declaration order, which
    /// `allCases` follows; reorder the enum and this pin fails for a reason
    /// that looks like a mount bug and is not.)
    func testTheMountInventoryIsExactlyTheLiveSlots() {
        XCTAssertEqual(
            ImagerySlot.allCases.filter(\.isMounted),
            [.homeHero, .welcomeBackdrop,
             .manifestoBeat1, .manifestoBeat2, .manifestoBeat3,
             .manifestoBeat4, .manifestoBeat5,
             .signinBackdrop,
             .commitPathFuture, .commitPathFitness, .commitPathPhilanthropy,
             .commitReviewGround, .sessionCompleteGround, .shieldPhotoGround,
             // Onboarding Redesign Task 4: Screen2_Problem/Screen4_Tagline
             // mount these two through StatementScreen.
             .problemBackdrop, .taglineBackdrop,
             // Onboarding Redesign Task 5: Screen5B_HowItWorks mounts this
             // one through StatementScreen.
             .howItWorksBackdrop,
             // Onboarding Redesign Task 6: Screen6_Redirect mounts this one
             // directly through EditorialImageView (OB-3), in its own
             // enum-declaration-order slot ahead of pathConcreteBackdrop.
             .forkBackdrop,
             // Onboarding Redesign Task 5: Screen6B_PathConcrete/
             // Screen6C_YourTithe mount these two through StatementScreen.
             .pathConcreteBackdrop, .theDealBackdrop,
             // Onboarding Redesign Task 7: AuditFlowView's notedStep mounts
             // this one through StatementScreen.
             .auditNotedBackdrop,
             // Onboarding Redesign Task 11: Screen14_Celebration mounts
             // this one through StatementScreen — every one of the eight
             // Onboarding Redesign slots is now mounted.
             .celebrationBackdrop]
        )
    }

    func testAnAspectContractCarriesItsRatioAsLoadBearingData() {
        // `.aspect` has no slot today, but it is the shape the next one is as
        // likely to take as `.fill` (the community art is 3:2), so the case is
        // pinned rather than left to rot untested. The reservation maths
        // itself (a clear spacer holding width x width/ratio open) is SwiftUI
        // layout and review-only per the house convention; what IS assertable
        // is that the ratio the component reads is carried exactly and is
        // load-bearing in the contract's identity.
        let contract = ImagerySlotContract(
            geometry: .aspect(3.0 / 2.0),
            focalX: 0.5, focalY: 0.5,
            defaultAssetName: "homeHero-default",
            scrim: .backdrop,
            mounted: false
        )
        guard case .aspect(let ratio) = contract.geometry else {
            return XCTFail("the aspect case must carry its ratio — the component reads it to reserve the box")
        }
        XCTAssertEqual(ratio, 1.5, accuracy: 1e-12,
                       "3:2 — two units of height reserved for every three of width")
        XCTAssertNotEqual(
            ImagerySlotContract.Geometry.aspect(3.0 / 2.0), .aspect(4.0 / 3.0),
            "two different ratios must be two different contracts — a ratio-blind equality would wave a 4:3 reservation through a 3:2 pin"
        )
        XCTAssertNotEqual(ImagerySlotContract.Geometry.aspect(3.0 / 2.0), .fill)
    }
}

// MARK: - The legibility guarantee

final class ImageryScrimTests: XCTestCase {

    private let scrims: [ImagerySlotContract.Scrim] = [
        .editorialFade, .backdrop, .manifestoWash, .signinThreshold,
        .pathBand, .reviewMaskFade, .bottomUpFade, .shieldPhoto,
    ]

    /// R9's central promise: "no rotated image can break text contrast."
    ///
    /// The scrim is what keeps that promise, and it keeps it by holding at or
    /// above the measured AA floor everywhere content is allowed to sit — over
    /// the worst possible photograph, not over the ones we happen to have.
    /// Sampled densely so a future stop edit that dips below the floor cannot
    /// slip between assertions. Note this samples along whichever axis
    /// `rampAxis` declares — for `.pathBand` that is left-to-right, not
    /// top-to-bottom, but the sweep itself is axis-agnostic (it only ever
    /// calls `alpha(at:)`, a pure `0...1 -> Double` function).
    ///
    /// `.manifestoWash` is EXCLUDED deliberately, not overlooked: its
    /// founder-set 0.56 sits below this floor by design, and its guarantee is
    /// AA LARGE for the manifesto's copy — the 28pt beat lines AND the
    /// closer, which renders at the same 28pt per founder ruling D17 —
    /// measured from the live palette in `ManifestoTests.testTheBeatCopy
    /// ClearsAALargeOverTheWorstPhotograph`, with the judgment recorded at
    /// the ramp's declaration.
    ///
    /// `.shieldPhoto` is EXCLUDED for the same reason, stated at its
    /// `photographicBand` declaration: the shield's session-name/pathLabel
    /// header text falls INSIDE the dip this scrim declares exempt, and
    /// whether that clears AA-large (rather than AA-normal) is not
    /// established here — it is Task 8's (`ActiveSessionView`) to verify
    /// against its own live type, the same posture `ManifestoTests` holds
    /// for `.manifestoWash`. Excluding it here is honest; including it would
    /// only prove the EXEMPT-BAND MATH is self-consistent, which is a much
    /// weaker claim than "the text on it clears AA."
    func testEveryTextBearingBandClearsTheAAFloor() {
        let floor = ImagerySlotContract.Scrim.legibilityFloor
        for scrim in scrims where scrim != .manifestoWash && scrim != .shieldPhoto {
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

    /// The floor's DERIVATION, recomputed from the LIVE palette constants
    /// rather than trusted from the comment in `ImagerySlot.swift`. The
    /// comment's arithmetic was hand-done once and already drifted once
    /// (4.45/4.76 where the true figures are 4.41/4.72); more importantly,
    /// the floor is only meaningful for the palette it was measured against.
    /// This computes WCAG relative luminance from `FocusHomePalette` itself,
    /// so the next palette ruling (R8-style — a new espresso anchor, a new
    /// cream) breaks the suite instead of silently invalidating 0.62.
    func testTheAAFloorIsComputedFromTheLivePalette() {
        func rgb(_ color: UIColor) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            XCTAssertTrue(color.getRed(&r, green: &g, blue: &b, alpha: &a),
                          "palette constant did not resolve to RGBA")
            return (r, g, b)
        }
        func luminance(_ c: (r: CGFloat, g: CGFloat, b: CGFloat)) -> Double {
            func lin(_ v: CGFloat) -> Double {
                let v = Double(v)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
        }
        func contrast(_ a: Double, _ b: Double) -> Double {
            (max(a, b) + 0.05) / (min(a, b) + 0.05)
        }
        /// The espresso scrim composited over the worst possible photograph —
        /// pure white — at the given opacity, in gamma space, which is how
        /// the renderer actually blends.
        func scrimOverWhite(alpha: Double) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
            let espresso = rgb(UIColor(FocusHomePalette.espresso800))
            let a = CGFloat(alpha)
            return (espresso.r * a + (1 - a),
                    espresso.g * a + (1 - a),
                    espresso.b * a + (1 - a))
        }

        let floor = ImagerySlotContract.Scrim.legibilityFloor
        let groundAtFloor = luminance(scrimOverWhite(alpha: floor))

        // The on-image text the contract names (#FAF8F0, `heroTextPrimary`)
        // clears AA over the floor-alpha wash on a white photograph.
        let cream = luminance(rgb(UIColor(FocusHomePalette.heroTextPrimary)))
        XCTAssertGreaterThanOrEqual(
            contrast(cream, groundAtFloor), 4.5,
            "the legibility floor no longer clears WCAG AA for the live palette — recompute the floor before touching anything else"
        )

        // And the live welcome surface's own on-image copy (`AppColor.cream`,
        // #FFF6D0) clears it too — that is the text actually sitting on the
        // mounted `welcomeBackdrop` slot today.
        let welcomeCopy = luminance(rgb(UIColor(AppColor.cream)))
        XCTAssertGreaterThanOrEqual(
            contrast(welcomeCopy, groundAtFloor), 4.5,
            "the welcome surface's copy fails AA over the floor-alpha scrim"
        )

        // Tightness: 0.62 is a measured floor, not slack. Two points lower
        // fails, which is what makes the number meaningful — if a palette
        // change makes this pass, the floor is due a re-derivation (it could
        // come DOWN), and the comment in ImagerySlot.swift is stale either way.
        XCTAssertLessThan(
            contrast(cream, luminance(scrimOverWhite(alpha: floor - 0.02))), 4.5,
            "alpha \(floor - 0.02) now clears AA for the live palette — the 0.62 floor was derived against a darker palette and needs re-deriving"
        )
    }

    /// The threshold scrim, held to the comp it transcribes
    /// (`Tithe Sign In.dc.html`): a flat 0.56 wash plus the 300pt bottom
    /// gradient (0.62 at the foot), R8-spirit recolored to the espresso
    /// anchor with ALPHAS PRESERVED, and composited into one exact ramp —
    /// see the derivation at the `.signinThreshold` case in ImagerySlot.swift.
    func testTheSigninThresholdScrimEncodesTheCompsWashAndBottomGradient() {
        let scrim = ImagerySlotContract.Scrim.signinThreshold

        // The comp's flat wash: rgba(20,14,14,0.56) → alpha 0.56, everywhere
        // above the gradient's knee.
        XCTAssertEqual(scrim.alpha(at: 0.0), 0.56, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 0.30), 0.56, accuracy: 1e-9,
                       "the wash is FLAT above the knee — a shaped mid-band here is a different design")

        // The knee: the comp's bottom gradient spans 300pt of the 874pt
        // frame → starts at 1 − 300/874 = 0.6568.
        XCTAssertEqual(scrim.ramp[1].location, 0.6568, accuracy: 1e-4)
        XCTAssertEqual(scrim.alpha(at: 0.6568), 0.56, accuracy: 1e-9)

        // The foot: wash ⊕ gradient = 1 − (1−0.56)(1−0.62) = 0.8328. Alphas
        // preserved from the comp (0.56 / 0.62) — only the COLOUR was
        // recolored per R8's spirit.
        XCTAssertEqual(scrim.alpha(at: 1.0), 1.0 - (1.0 - 0.56) * (1.0 - 0.62), accuracy: 1e-9)

        // Text is confined to the action band: the ramp crosses the AA floor
        // at y ≈ 0.732, and the declared photographic band ends at 0.74 —
        // everything below it holds the floor (the dense sweep in
        // testEveryTextBearingBandClearsTheAAFloor walks this too; here the
        // BOUNDARY is pinned so the band cannot quietly widen downward).
        XCTAssertEqual(scrim.photographicBand, 0.0...0.74)
        XCTAssertGreaterThanOrEqual(
            scrim.alpha(at: 0.74), ImagerySlotContract.Scrim.legibilityFloor,
            "the first text-bearing point must already hold the AA floor"
        )
    }

    /// `commitPaths`'s horizontal scrim (spec §4.2), held to the comp it
    /// transcribes (`Tithe Commit Flow.dc.html`'s `isPaths` branch):
    /// `linear-gradient(90deg, rgba(16,11,10,0.84) 0%, rgba(16,11,10,0.42)
    /// 54%, rgba(16,11,10,0.16) 100%)` — see the `.pathBand` case in
    /// ImagerySlot.swift for the derivation.
    func testThePathBandScrimIsHorizontalAndEncodesTheCompsThreeStops() {
        let scrim = ImagerySlotContract.Scrim.pathBand
        XCTAssertEqual(scrim.rampAxis, .leftToRight,
                       "the comp's gradient is literally 90deg — left-to-right, not top-to-bottom")
        XCTAssertEqual(scrim.alpha(at: 0.0), 0.84, accuracy: 1e-9, "opaque at the left — where FUTURE/FITNESS/PHILANTHROPY sit bottom-left")
        XCTAssertEqual(scrim.alpha(at: 0.54), 0.42, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 1.0), 0.16, accuracy: 1e-9, "most transparent at the right — only the selected dot, a graphic, sits there")

        // The exempt zone is the far (transparent) side, never the text side.
        XCTAssertEqual(scrim.photographicBand, 0.283...1.0)
        XCTAssertGreaterThanOrEqual(
            scrim.alpha(at: 0.0), ImagerySlotContract.Scrim.legibilityFloor,
            "the bottom-left text corner must already hold the AA floor"
        )
    }

    /// `commitReviewGround`'s treatment (spec §4.3, CL-7): NO color wash —
    /// see the `.reviewMaskFade` case in ImagerySlot.swift for why the comp's
    /// bare mask-image + flat opacity fold into `dissolve` alone.
    func testTheReviewMaskFadeCarriesNoColorWashAndFullyExemptsItsBand() {
        let scrim = ImagerySlotContract.Scrim.reviewMaskFade
        XCTAssertEqual(scrim.alpha(at: 0.0), 0.0, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 0.5), 0.0, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 1.0), 0.0, accuracy: 1e-9)
        XCTAssertEqual(
            scrim.photographicBand, 0.0...1.0,
            "no wash exists to guarantee legibility with, so nothing here can be a text-bearing band"
        )
    }

    /// `sessionCompleteGround`'s treatment (spec §4.8): a bottom-up wash held
    /// to `Tithe Prototype.dc.html`'s `linear-gradient(to top, rgba(20,14,12,
    /// 0.95) 0%, rgba(20,14,12,0.66) 44%, rgba(20,14,12,0.34) 100%)` — see the
    /// `.bottomUpFade` case in ImagerySlot.swift for the CSS "to top" ->
    /// top-based-`location` conversion.
    func testTheBottomUpFadeScrimEncodesTheCompsCompletionOverlay() {
        let scrim = ImagerySlotContract.Scrim.bottomUpFade
        XCTAssertEqual(scrim.alpha(at: 0.0), 0.34, accuracy: 1e-9, "the top is the OPEN end — the photograph shows through here")
        XCTAssertEqual(scrim.alpha(at: 0.56), 0.66, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 1.0), 0.95, accuracy: 1e-9, "the bottom is heaviest — where the statement headline sits (spec §4.8, y=583/874)")

        // The statement headline starts on the lower third line (y ≈ 0.667)
        // — inside the safe zone, not the open top.
        XCTAssertEqual(scrim.photographicBand, 0.0...0.49)
        XCTAssertGreaterThanOrEqual(
            scrim.alpha(at: 583.0 / 874.0), ImagerySlotContract.Scrim.legibilityFloor,
            "the headline's own starting line must already hold the AA floor"
        )
    }

    /// The active session's photo-ground treatment (spec §4.4, CL-5/CL-8),
    /// held to `Tithe Commit Flow.dc.html`'s embedded `isShield` branch (what
    /// the prototype actually renders — see the `.shieldPhoto` case in
    /// ImagerySlot.swift for why this, and not the standalone `Tithe
    /// Shield.dc.html` file's slightly different alphas, is what gets pinned).
    func testTheShieldPhotoScrimEncodesThePrototypesFiveStopWash() {
        let scrim = ImagerySlotContract.Scrim.shieldPhoto
        XCTAssertEqual(scrim.alpha(at: 0.00), 0.64, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 0.34), 0.40, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 0.58), 0.46, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 0.84), 0.80, accuracy: 1e-9)
        XCTAssertEqual(scrim.alpha(at: 1.00), 0.93, accuracy: 1e-9)

        // Two crossings of the 0.62 floor — the mid-frame dip (where the
        // dial sits) and the recovery before the bottom button stack.
        XCTAssertEqual(scrim.photographicBand, 0.028...0.7024)
        XCTAssertGreaterThanOrEqual(
            scrim.alpha(at: 0.7024), ImagerySlotContract.Scrim.legibilityFloor,
            "the recovery point must already hold the AA floor, or the button stack sits in the dip"
        )
        XCTAssertGreaterThanOrEqual(
            scrim.alpha(at: 1.0), ImagerySlotContract.Scrim.legibilityFloor,
            "Stay Focused / Unlock options must clear the floor at the very bottom"
        )
    }

    func testOnlyTheDissolvingScrimsCarryADissolve() {
        XCTAssertNotNil(ImagerySlotContract.Scrim.editorialFade.dissolve)
        XCTAssertNil(
            ImagerySlotContract.Scrim.backdrop.dissolve,
            "a backdrop runs to its own frame edge — masking it would fade it into nothing"
        )
        XCTAssertNil(
            ImagerySlotContract.Scrim.manifestoWash.dissolve,
            "the manifesto's beat images run full-bleed to the screen edge — the comp masks nothing"
        )
        XCTAssertNil(
            ImagerySlotContract.Scrim.signinThreshold.dissolve,
            "the threshold photograph is full-bleed to every edge — the comp has no dissolve"
        )
        XCTAssertNil(
            ImagerySlotContract.Scrim.pathBand.dissolve,
            "the three path bands are full-bleed to their own edges — the comp masks nothing"
        )
        XCTAssertNil(
            ImagerySlotContract.Scrim.bottomUpFade.dissolve,
            "sessionComplete's photograph is full-bleed to every edge — the comp masks nothing"
        )
        XCTAssertNil(
            ImagerySlotContract.Scrim.shieldPhoto.dissolve,
            "the shield's photo-ground is full-bleed to every edge — the comp masks nothing"
        )
        // comp: mask-image linear-gradient(180deg, #000 0%, #000 50%,
        //       rgba(0,0,0,0.5) 64%, rgba(0,0,0,0) 78%)
        let dissolve = ImagerySlotContract.Scrim.editorialFade.dissolve ?? []
        XCTAssertEqual(dissolve.first?.alpha, 1.0)
        XCTAssertEqual(dissolve.last?.alpha, 0.0)

        // `.reviewMaskFade` is the ONE other dissolving case — its comp's
        // bare mask-image + flat opacity 0.85, folded into one ramp (see the
        // case's derivation in ImagerySlot.swift).
        XCTAssertNotNil(
            ImagerySlotContract.Scrim.reviewMaskFade.dissolve,
            "reviewMaskFade's ENTIRE treatment is its dissolve — there is no color wash"
        )
        let reviewDissolve = ImagerySlotContract.Scrim.reviewMaskFade.dissolve ?? []
        XCTAssertEqual(reviewDissolve.first?.alpha, 0.0, "the top of the band is fully masked out")
        XCTAssertEqual(reviewDissolve.last?.alpha, 0.85, "the bottom holds at the flat 0.85 render opacity, never full 1.0")
    }
}

// MARK: - Download ceiling (streaming, not after-the-fact)

/// The per-image ceiling has to bite BEFORE the bytes are buffered — the
/// production `Download` seam is replaced wholesale in the truth-order tests,
/// so `collectWithinCeiling` is generic over its byte sequence precisely so
/// this guard is reachable from XCTest with an in-memory stream. What matters
/// here is not just that oversize input throws, but WHEN: the declared-size
/// refusal must read zero bytes, and the mid-stream abort must stop
/// consuming, because "download it all, then check" is an OOM on a phone,
/// not a rejection.
final class ImageryDownloadCeilingTests: XCTestCase {

    /// An in-memory byte stream that COUNTS how many bytes the consumer
    /// actually pulled — the ceiling's whole value is what never gets read.
    private final class CountingByteStream: AsyncSequence {
        typealias Element = UInt8
        let bytes: [UInt8]
        private(set) var consumed = 0

        init(count: Int) { bytes = [UInt8](repeating: 0xAB, count: count) }

        func makeAsyncIterator() -> AsyncIterator { AsyncIterator(stream: self) }

        final class AsyncIterator: AsyncIteratorProtocol {
            private let stream: CountingByteStream
            private var index = 0
            init(stream: CountingByteStream) { self.stream = stream }
            func next() async -> UInt8? {
                guard index < stream.bytes.count else { return nil }
                defer { index += 1 }
                stream.consumed += 1
                return stream.bytes[index]
            }
        }
    }

    func testADeclaredOversizeResponseIsRefusedWithoutReadingAByte() async {
        let stream = CountingByteStream(count: 100)
        do {
            _ = try await ImageryService.collectWithinCeiling(
                stream, declaredLength: 9, ceiling: 8
            )
            XCTFail("a Content-Length above the ceiling must be refused")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .dataLengthExceedsMaximum)
        }
        XCTAssertEqual(
            stream.consumed, 0,
            "the declared-size refusal must happen BEFORE any byte is read — reading first is the buffering this guard exists to prevent"
        )
    }

    func testAnUndeclaredOversizeStreamIsAbortedAtTheCeilingNotBuffered() async {
        let ceiling = 64
        let stream = CountingByteStream(count: 10_000)
        do {
            _ = try await ImageryService.collectWithinCeiling(
                stream, declaredLength: -1, ceiling: ceiling   // -1: no Content-Length
            )
            XCTFail("a stream that crosses the ceiling must abort")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .dataLengthExceedsMaximum)
        }
        XCTAssertLessThanOrEqual(
            stream.consumed, ceiling + 1,
            "the abort must stop CONSUMING at the ceiling — the mutant that buffers the whole body and checks afterwards dies here, having read all 10,000 bytes"
        )
    }

    func testAStreamWithinTheCeilingIsDeliveredIntact() async throws {
        let stream = CountingByteStream(count: 64)
        let data = try await ImageryService.collectWithinCeiling(
            stream, declaredLength: 64, ceiling: 64
        )
        XCTAssertEqual(
            [UInt8](data), stream.bytes,
            "a body of exactly the ceiling still passes intact — the bound is inclusive, as the old post-hoc `count <= max` was"
        )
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
