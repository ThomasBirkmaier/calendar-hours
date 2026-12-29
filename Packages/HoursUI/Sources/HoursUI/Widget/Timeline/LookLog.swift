import Foundation
import os

/// Scratch: writes into the log of the system when the widget does something.
enum LookLog {
    private static let logger = Logger(subsystem: "look", category: "widget")
    private static let milliseconds = 1_000.0

    /// Writes down what happens now, with the milliseconds since 1970 and the process.
    static func note(_ event: String) {
        let time = Int((Date.now.timeIntervalSince1970 * milliseconds).rounded())
        let process = ProcessInfo.processInfo
        let line = "\(time) \(process.processIdentifier) \(process.processName): \(event)"
        logger.notice("LOOK \(line, privacy: .public)")
    }
}
