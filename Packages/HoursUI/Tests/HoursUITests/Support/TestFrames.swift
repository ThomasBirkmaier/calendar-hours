import Foundation

@testable import HoursUI

/// A display whose pictures only a test asks for.
@MainActor
final class TestFrames: FrameTimer {
    private static let rate = 120.0

    private var frame: ((TimeInterval) -> Void)?

    /// Whether somebody waits for the next picture.
    var isRunning: Bool { frame != nil }

    func start(_ frame: @escaping (TimeInterval) -> Void) { self.frame = frame }

    func stop() { frame = nil }

    /// Shows the pictures of some seconds, or of fewer when nobody waits for them any more.
    ///
    /// - Returns: The seconds until nobody waited.
    @discardableResult
    func run(for seconds: TimeInterval) -> TimeInterval {
        var time = 0.0
        while let frame, time < seconds {
            time += 1 / Self.rate
            frame(time)
        }
        return time
    }

    deinit {
        // Nothing has to be given back.
    }
}
