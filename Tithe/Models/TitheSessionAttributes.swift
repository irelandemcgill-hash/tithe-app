import ActivityKit
import Foundation

// MARK: - TitheSessionAttributes

/// Live Activity attributes for an active focus session — the vision's
/// "flagship platform build": the countdown and the stake visible without
/// ever unlocking into the feed (§5, North Star Vision).
///
/// Target membership: Tithe app AND TitheWidgets extension (the app starts
/// the activity; the widget extension renders it).
///
/// Copy contract: `consequenceLine` is composed app-side from the SAME
/// wording the Dashboard consequence preview already ships ("$5 to savings
/// if you break early") — clear register, no new strings invented here.
struct TitheSessionAttributes: ActivityAttributes {

    public struct ContentState: Codable, Hashable {
        /// Wall-clock end of the committed session. The system renders the
        /// countdown from this — no periodic updates needed.
        var scheduledEnd: Date
    }

    /// When the session began (anchors the countdown interval + progress).
    var startedAt: Date

    /// The stake, stated plainly — e.g. "$5 to savings if you break early".
    /// Clear register: this is a money/consequence surface.
    var consequenceLine: String
}
