import Foundation
import OSLog

@testable import HoursDevice

/// What the package reports about the settings.
enum SettingsLog {
    /// Returns what this process reports while an operation runs.
    static func reports(during operation: () async throws -> Void) async throws -> [String] {
        // The clock of the log differs from that of the system, so marks say what lies between.
        let mark = UUID().uuidString
        Logger.settings.error("\(mark, privacy: .public)")
        try await operation()
        Logger.settings.error("\(mark, privacy: .public)")
        var messages: [String] = []
        // For a moment, the system can give each entry twice or not yet.
        while messages.count(where: { $0 == mark }) != 2 {
            try Task.checkCancellation()
            messages = try allMessages()
        }
        return Array(messages.split(separator: mark, omittingEmptySubsequences: false)[1])
    }

    private static func allMessages() throws -> [String] {
        // Without the predicate, the system would read its whole log, which takes many seconds.
        try OSLogStore(scope: .currentProcessIdentifier)
            .getEntries(matching: NSPredicate(format: "subsystem == 'HoursDevice'"))
            .compactMap { ($0 as? OSLogEntryLog)?.composedMessage }
    }
}
