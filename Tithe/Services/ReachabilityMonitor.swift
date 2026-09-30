import Foundation
import Network

// MARK: - ReachabilityMonitor
//
// Step 3, Task 10 (U7, her ruling 2 in register section T addendum 45: "no queue, one line on the
// screen after ending early, and "I've made the transfer" hidden while offline"). The app had no
// reachability reader at all; this is the one, kept small on purpose so the setup branch can reuse
// it for U3 after the merge: `shared`, `isOnline`, and the pure `isOnline(status:)`.
//
// Reads only. Nothing is queued, retried or sent from here (Ruling H: nothing of Tithe's moves).
// `NWPathMonitor` calls back on its own queue when the path changes; the value is published on the
// main actor. Starts optimistic (`true`) so a member is never told they are offline before the
// first path arrives.
@MainActor
final class ReachabilityMonitor: ObservableObject {

    static let shared = ReachabilityMonitor()

    @Published private(set) var isOnline: Bool = true

    private let monitor: NWPathMonitor?
    private let queue = DispatchQueue(label: "com.takeyourtithe.tithe.reachability")

    /// The one rule: a satisfied path is online; anything else is not.
    nonisolated static func isOnline(status: NWPath.Status) -> Bool {
        status == .satisfied
    }

    init(startsMonitoring: Bool = true) {
        #if DEBUG
        // Capture aid: `-titheSeedReachability offline|online` pins the value and starts no monitor.
        if let seeded = Self.debugOverride(arguments: ProcessInfo.processInfo.arguments) {
            isOnline = seeded
            monitor = nil
            return
        }
        #endif
        guard startsMonitoring else {
            monitor = nil
            return
        }
        let pathMonitor = NWPathMonitor()
        monitor = pathMonitor
        pathMonitor.pathUpdateHandler = { [weak self] path in
            let online = Self.isOnline(status: path.status)
            Task { @MainActor in self?.isOnline = online }
        }
        pathMonitor.start(queue: queue)
    }

    deinit {
        monitor?.cancel()
    }

    #if DEBUG
    nonisolated static func debugOverride(arguments: [String]) -> Bool? {
        guard let index = arguments.firstIndex(of: "-titheSeedReachability"), index + 1 < arguments.count else { return nil }
        switch arguments[index + 1] {
        case "offline": return false
        case "online": return true
        default: return nil
        }
    }
    #endif
}
