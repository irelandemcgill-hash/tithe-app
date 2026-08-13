import CryptoKit
import FirebaseFirestore
import Foundation
import UIKit

// MARK: - ImageryService (founder ruling R9, 2026-08-12)
//
// Resolves every `ImagerySlot` to an image, and guarantees there is ALWAYS
// one. The truth order is the whole point of the ruling:
//
//     fresh remote  ->  last cached  ->  bundled default
//
// A blank hero is the failure R9 exists to prevent, so the fallback chain is
// ONE code path (`resolve(_:manifest:)`) that both the cold-start prime and
// the foreground refresh run through. There is no branch in this file that
// can publish "no image".
//
// ── The manifest the founder edits ─────────────────────────────────────────
//
// ONE document: `imagery/current`, with one string field per slot. Chosen
// over a collection-of-slot-documents and over a nested map because the
// founder rotates photography by hand in the Firebase console, and this is
// the shape with the fewest clicks and the least to corrupt: open one
// document, see every slot side by side, edit a string. A collection makes
// them navigate N documents to see the set; a nested map makes them use the
// console's map editor, which is where hand edits go wrong.
//
//     imagery/current
//       homeHero         (string)  https://.../home-hero-august.jpg
//       welcomeBackdrop  (string)  https://.../welcome-tennis-court.jpg
//
// Unknown fields are ignored. A missing, empty, or unparseable field means
// "this slot is not currently rotated" and resolves to cache-then-bundled —
// which is a normal state, not an error. Deleting a field is how the founder
// reverts a slot to its bundled default.
//
// Rules (backend/firestore.rules): PUBLIC read, no client write, ever. Public
// because the welcome surface renders before anyone has signed in — an
// authenticated-only manifest would mean the pre-auth surface could never
// show a rotated image. The document holds nothing but URLs to editorial
// photographs; it carries no member data of any kind.

@MainActor
final class ImageryService: ObservableObject {

    static let shared = ImageryService()

    // MARK: - State

    struct Resolution: Equatable {

        /// Which rung of the truth order produced this image. Published so the
        /// state is inspectable in tests and in a debug surface — never shown
        /// to a member, who should not be able to tell the difference.
        enum Source: String, Equatable {
            case remote
            case cached
            case bundled
            /// The bundled default was missing from the asset catalog. This is
            /// a BUILD error, not a runtime condition — `testEverySlotHasA
            /// BundledDefaultInTheCatalog` exists to make it impossible to
            /// ship. The component still reserves its frame and paints the
            /// ground, so even this degrades to "a plain surface", not a hole.
            case missing
        }

        let image: UIImage?
        let source: Source

        /// Content identity: a digest of the image BYTES (or the bundled
        /// asset's name), not the decoded object. The component keys its
        /// cross-fade on this, so a refresh that re-downloads byte-identical
        /// bytes — which decodes to a brand-new `UIImage` instance — reads as
        /// "same picture, no transition" instead of a visible alpha dip.
        /// Pinned by `testByteIdenticalRefreshKeepsTheImageIdentityStable`.
        let imageIdentity: String
    }

    @Published private(set) var resolutions: [ImagerySlot: Resolution] = [:]

    // MARK: - Injectable seams

    /// Returns the raw `imagery/current` field map. Throwing (offline, denied)
    /// is a normal condition handled by the truth order, not an error surface.
    typealias ManifestFetch = () async throws -> [String: Any]
    typealias Download = (URL) async throws -> Data

    /// Disk cache, as a struct of closures so tests can drive the truth order
    /// without touching the filesystem.
    struct Cache {
        var read: (ImagerySlot) -> Data?
        var write: (ImagerySlot, Data) -> Void
        /// Evicts ONE slot's entry — used when cached bytes no longer decode
        /// (a torn write, disk corruption), so the same corrupt file is not
        /// re-read and re-failed on every subsequent launch.
        var remove: (ImagerySlot) -> Void
        var clearAll: () -> Void
    }

    private let manifestFetch: ManifestFetch
    private let download: Download
    private let cache: Cache
    private let bundle: Bundle
    private let now: () -> Date

    /// Minimum spacing between manifest fetches. Imagery rotates on an
    /// editorial cadence — the founder swapping a photograph — not live, so
    /// every foreground hitting Firestore would be churn for no member-visible
    /// gain. Thirty minutes means a rotation lands within one sitting without
    /// the app polling the console. Internal (not private) solely so
    /// `testTheDebounceWindowIsThirtyMinutes` can pin the value — a mutant
    /// that widens this to a year turns "within one sitting" into "next month"
    /// with every behavioural test still green.
    static let refreshInterval: TimeInterval = 30 * 60

    /// Set ONLY on a successful manifest fetch — deliberately. A failed fetch
    /// (offline, rules denial, absent document) leaves it untouched, so the
    /// NEXT foreground retries immediately instead of serving a stale rotation
    /// for a full window because a fetch that never happened "counted".
    /// Offline members therefore retry on every foreground; that is the
    /// intended trade. Pinned by
    /// `testAFailedManifestFetchDoesNotStartTheDebounceWindow`.
    private var lastManifestFetch: Date?

    /// Guards against a second refresh starting while one is in flight (two
    /// foregrounds in quick succession, or launch racing the first foreground).
    private var refreshInFlight = false

    /// Every seam defaulted; production call sites take all defaults.
    init(
        manifestFetch: ManifestFetch? = nil,
        download: Download? = nil,
        cache: Cache? = nil,
        bundle: Bundle = .main,
        now: @escaping () -> Date = Date.init
    ) {
        self.manifestFetch = manifestFetch ?? Self.firestoreManifestFetch
        self.download = download ?? Self.urlSessionDownload
        self.cache = cache ?? Self.fileCache()
        self.bundle = bundle
        self.now = now
    }

    // MARK: - Lifecycle

    /// Cold-start warm: resolves every MOUNTED slot from cache-then-bundled,
    /// with no network. Call once at launch.
    ///
    /// Why this is async rather than done synchronously in `init`: reading the
    /// cache directory is disk I/O, and R9's "no blocking of first paint ever"
    /// forbids that on the main actor at launch. The cost is that a cold start
    /// paints the bundled default and cross-fades to the cached rotation a
    /// frame or two later — which the component is built to do, and which is
    /// strictly better than a stalled first frame.
    func prime() async {
        await resolveAll(manifest: [:])
    }

    /// Foreground refresh, debounced. Safe to call on every `scenePhase`
    /// `.active`; it no-ops until `refreshInterval` has elapsed.
    ///
    /// Never throws and never blanks: a manifest that fails to load resolves
    /// every mounted slot through the same cache-then-bundled path `prime()`
    /// uses.
    func refresh(force: Bool = false) async {
        guard !refreshInFlight else { return }
        if !force, let last = lastManifestFetch,
           now().timeIntervalSince(last) < Self.refreshInterval {
            return
        }
        refreshInFlight = true
        defer { refreshInFlight = false }

        var manifest: [String: Any] = [:]
        do {
            manifest = try await manifestFetch()
            lastManifestFetch = now()
        } catch {
            // Offline, rules denial, absent document — all the same posture.
            // The member sees the cached rotation, or the bundled default.
            TitheLog.general.error(
                "[Imagery] manifest fetch failed, falling back: \(error.localizedDescription)"
            )
        }
        await resolveAll(manifest: manifest)
    }

    private func resolveAll(manifest: [String: Any]) async {
        // MOUNTED slots only. A slot that no surface renders must cost
        // nothing: no download of its manifest URL, no cache read, no
        // published resolution. Both registered slots are mounted as of
        // Slice B Task B3 (`homeHero` on Home, `welcomeBackdrop` on the
        // welcome surface), so this filter currently passes everything —
        // it stays because the NEXT registered slot arrives unmounted, and
        // the gate is what makes that free. (The zero-fetch pin in
        // `ImagerySlotTests` is inventory-shaped while no unmounted slot
        // exists to observe; re-arm it when one registers.)
        for slot in ImagerySlot.allCases where slot.isMounted {
            let resolution = await resolve(slot, manifest: manifest)
            resolutions[slot] = resolution
        }
    }

    // MARK: - The truth order

    /// fresh remote -> last cached -> bundled default.
    ///
    /// The ONLY place the fallback chain is expressed. Every rung is reachable
    /// and each is pinned by a test whose mutant (returning nil instead of
    /// descending) must die.
    func resolve(_ slot: ImagerySlot, manifest: [String: Any]) async -> Resolution {

        // 1. Fresh remote.
        if let url = Self.imageURL(for: slot, in: manifest) {
            do {
                let data = try await download(url)
                if let image = UIImage(data: data) {
                    let cache = self.cache
                    await Task.detached(priority: .utility) {
                        cache.write(slot, data)
                    }.value
                    return Resolution(
                        image: image,
                        source: .remote,
                        imageIdentity: Self.contentIdentity(of: data)
                    )
                }
                // Reached the bytes but they are not an image — a truncated
                // download or a console URL pointing at an HTML error page.
                // Named, then fall through; a decode failure must not be
                // indistinguishable from success.
                TitheLog.general.error(
                    "[Imagery] \(slot.rawValue): remote bytes did not decode as an image"
                )
            } catch {
                TitheLog.general.error(
                    "[Imagery] \(slot.rawValue): download failed: \(error.localizedDescription)"
                )
            }
        }

        // 2. Last cached.
        let cache = self.cache
        let cachedData = await Task.detached(priority: .utility) {
            cache.read(slot)
        }.value
        if let cachedData {
            if let image = UIImage(data: cachedData) {
                return Resolution(
                    image: image,
                    source: .cached,
                    imageIdentity: Self.contentIdentity(of: cachedData)
                )
            }
            // Bytes on disk that no longer decode — a torn write or bit rot.
            // Left in place, the same corrupt file is re-read and re-failed
            // on every launch until a fresh remote happens to overwrite it.
            // Evict, so the next resolve descends cleanly to the bundle.
            TitheLog.general.error(
                "[Imagery] \(slot.rawValue): cached bytes did not decode — evicting the corrupt entry"
            )
            await Task.detached(priority: .utility) {
                cache.remove(slot)
            }.value
        }

        // 3. Bundled default. The floor — this is why there is always an image.
        if let image = UIImage(named: slot.contract.defaultAssetName, in: bundle, with: nil) {
            return Resolution(
                image: image,
                source: .bundled,
                imageIdentity: "bundled:\(slot.contract.defaultAssetName)"
            )
        }

        TitheLog.general.error(
            "[Imagery] \(slot.rawValue): bundled default '\(slot.contract.defaultAssetName)' is MISSING from the asset catalog"
        )
        return Resolution(image: nil, source: .missing, imageIdentity: "missing:\(slot.rawValue)")
    }

    /// SHA-256 of the image bytes, as the resolution's content identity.
    /// A digest rather than `Data.hashValue` because Foundation's `Data` hash
    /// reads only a prefix of the bytes — and editorial JPEGs share headers,
    /// which is exactly the collision that would make two different
    /// photographs read as "the same picture".
    nonisolated static func contentIdentity(of data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Manifest parsing (pure seam)

    /// Firestore field map -> URL for one slot. Malformed input of every shape
    /// — absent field, wrong type, empty string, whitespace, a value that is
    /// not a URL, a non-https scheme — yields nil, which the truth order reads
    /// as "not rotated" and resolves from cache or bundle.
    ///
    /// https-only is deliberate: the manifest is a public document, and a
    /// plaintext http URL in it would be a downgrade anyone could exploit.
    nonisolated static func imageURL(for slot: ImagerySlot, in manifest: [String: Any]) -> URL? {
        guard let raw = manifest[slot.manifestField] as? String else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              url.scheme?.lowercased() == "https",
              url.host?.isEmpty == false
        else { return nil }
        return url
    }

    // MARK: - Default remote seams

    nonisolated private static func firestoreManifestFetch() async throws -> [String: Any] {
        let snapshot = try await Firestore.firestore().document("imagery/current").getDocument()
        return snapshot.data() ?? [:]
    }

    nonisolated private static func urlSessionDownload(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        // A hero image is never worth stalling a foreground on.
        request.timeoutInterval = 15
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try await collectWithinCeiling(
            bytes,
            declaredLength: http.expectedContentLength,
            ceiling: maxImageBytes
        )
    }

    /// Enforces the per-image ceiling BEFORE the bytes are buffered, twice
    /// over: a response that DECLARES more than the ceiling
    /// (`Content-Length`) is refused without reading a byte, and one that
    /// under-declares — or declares nothing — is aborted the moment the
    /// stream crosses it. The naive alternative, buffering the whole response
    /// and then checking `data.count`, leaves the process holding however
    /// many bytes a mis-pasted video/master URL cares to send before the
    /// guard ever runs; on a phone that is an OOM kill, not a rejection.
    ///
    /// Generic over the byte sequence so the abort path is testable without a
    /// network (the production `Download` seam is replaced wholesale in the
    /// truth-order tests, so this guard would otherwise be unreachable from
    /// XCTest): `ImageryDownloadCeilingTests` drives it with an in-memory
    /// stream and asserts both refusals, including that the mid-stream abort
    /// stops CONSUMING — the mutant that buffers first dies there.
    nonisolated static func collectWithinCeiling<S: AsyncSequence>(
        _ bytes: S,
        declaredLength: Int64,
        ceiling: Int
    ) async throws -> Data where S.Element == UInt8 {
        // Rejection one: the server told us it is too big. Refuse outright.
        // (-1 means "no Content-Length"; a zero-or-positive declaration is
        // trusted only in the rejecting direction — the stream guard below
        // still backstops a lying header.)
        if declaredLength > Int64(ceiling) {
            throw URLError(.dataLengthExceedsMaximum)
        }
        var data = Data()
        data.reserveCapacity(declaredLength > 0 ? Int(declaredLength) : 256 * 1024)
        for try await byte in bytes {
            // Rejection two: abort AT the ceiling — never holding more than
            // `ceiling` bytes — no matter what the header claimed. A body of
            // exactly `ceiling` bytes still passes, matching the old
            // `count <= max` rule.
            guard data.count < ceiling else {
                throw URLError(.dataLengthExceedsMaximum)
            }
            data.append(byte)
        }
        return data
    }

    // MARK: - Disk cache

    /// Per-image ceiling. An order of magnitude above the largest image in the
    /// bundle today (684K), so no plausible editorial photograph trips it.
    /// Enforced BEFORE buffering (`collectWithinCeiling`): a mis-pasted
    /// console URL pointing at a video or a print master is refused from its
    /// declared length, or aborted mid-stream — never held in memory whole
    /// and never written to the cache.
    nonisolated private static let maxImageBytes = 8 * 1024 * 1024

    /// Directory ceiling. The cache is keyed by SLOT, not by URL, so it holds
    /// at most `ImagerySlot.allCases.count` files and is already bounded by
    /// construction — a rotation overwrites its slot rather than accumulating.
    /// This cap is the belt for that brace: 32MB leaves ~4MB per slot at eight
    /// slots, comfortably above the 8MB single-image ceiling for the two that
    /// exist, and it lives in `Caches`, which iOS may purge under pressure
    /// anyway (the bundled default is what a purge falls back to).
    nonisolated private static let maxCacheBytes = 32 * 1024 * 1024

    nonisolated static var cacheDirectory: URL {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return caches.appendingPathComponent("EditorialImagery", isDirectory: true)
    }

    nonisolated private static func fileCache() -> Cache {
        Cache(
            read: { slot in
                try? Data(contentsOf: cacheDirectory.appendingPathComponent(slot.rawValue))
            },
            write: { slot, data in
                let dir = cacheDirectory
                do {
                    try FileManager.default.createDirectory(
                        at: dir, withIntermediateDirectories: true
                    )
                    try data.write(to: dir.appendingPathComponent(slot.rawValue), options: .atomic)
                    enforceCacheCap()
                } catch {
                    // A cache write failure costs a re-download next launch and
                    // nothing else — but a silent one would hide a full disk.
                    TitheLog.general.error(
                        "[Imagery] cache write failed for \(slot.rawValue): \(error.localizedDescription)"
                    )
                }
            },
            remove: { slot in
                do {
                    try FileManager.default.removeItem(
                        at: cacheDirectory.appendingPathComponent(slot.rawValue)
                    )
                } catch CocoaError.fileNoSuchFile {
                    // Already gone — eviction is idempotent.
                } catch {
                    TitheLog.general.error(
                        "[Imagery] cache eviction failed for \(slot.rawValue): \(error.localizedDescription)"
                    )
                }
            },
            clearAll: { clearCacheDirectory() }
        )
    }

    /// Oldest-first eviction until the directory is under the cap.
    nonisolated private static func enforceCacheCap() {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey]
        ) else { return }

        var sized: [(url: URL, size: Int, modified: Date)] = entries.compactMap { url in
            guard let values = try? url.resourceValues(
                forKeys: [.fileSizeKey, .contentModificationDateKey]
            ), let size = values.fileSize else { return nil }
            return (url, size, values.contentModificationDate ?? .distantPast)
        }

        var total = sized.reduce(0) { $0 + $1.size }
        guard total > maxCacheBytes else { return }

        sized.sort { $0.modified < $1.modified }
        for entry in sized where total > maxCacheBytes {
            try? fm.removeItem(at: entry.url)
            total -= entry.size
        }
    }

    /// Deletes the whole cache directory.
    ///
    /// DELETION INVENTORY (task #42 convention): cached remote imagery is
    /// CONTENT, not member data — every member with the same rotation holds
    /// byte-identical files, and the manifest that produced them is a public
    /// document. It is nonetheless purged on account deletion, because leaving
    /// a directory of the member's app behind after they asked for the account
    /// to be gone is the kind of residue App Store Guideline 5.1.1(v) is
    /// about, and because the cost of purging it is one directory removal.
    /// Called from `AuthService.deleteAccount()`.
    nonisolated static func clearCacheDirectory() {
        do {
            try FileManager.default.removeItem(at: cacheDirectory)
        } catch CocoaError.fileNoSuchFile {
            // Nothing cached yet — the expected state, not a failure.
        } catch {
            TitheLog.general.error(
                "[Imagery] cache purge failed: \(error.localizedDescription)"
            )
        }
    }
}
