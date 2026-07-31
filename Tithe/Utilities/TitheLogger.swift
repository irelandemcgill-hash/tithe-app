import os

/// Structured logging for Tithe. Each service gets a categorized Logger
/// for filtering in Console.app and Xcode's debug console.
///
/// Usage: `TitheLog.auth.info("User signed in")`
///        `TitheLog.bank.error("Token exchange failed: \(error)")`
enum TitheLog {
    private static let subsystem = "com.takeyourtithe.tithe"

    static let auth      = Logger(subsystem: subsystem, category: "auth")
    static let bank      = Logger(subsystem: subsystem, category: "bank")
    static let savings   = Logger(subsystem: subsystem, category: "savings")
    static let session   = Logger(subsystem: subsystem, category: "session")
    static let community = Logger(subsystem: subsystem, category: "community")
    static let schedule  = Logger(subsystem: subsystem, category: "schedule")
    static let calendar  = Logger(subsystem: subsystem, category: "calendar")
    static let migration = Logger(subsystem: subsystem, category: "migration")
    /// SwiftData store lifecycle: load failures, quarantine, recovery
    /// (`ModelContainerLoader`). Separate from `migration`, which covers the
    /// UserDefaults/App-Group key migrations.
    static let storage   = Logger(subsystem: subsystem, category: "storage")
    static let plaid     = Logger(subsystem: subsystem, category: "plaid")
    static let audit     = Logger(subsystem: subsystem, category: "audit")
    static let general   = Logger(subsystem: subsystem, category: "general")
}
