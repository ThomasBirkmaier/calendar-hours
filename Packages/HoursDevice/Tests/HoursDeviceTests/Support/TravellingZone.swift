import Foundation
import Synchronization

/// The time zone of a device that travels.
final class TravellingZone: Sendable {
    private let zone: Mutex<TimeZone>

    /// Where the device is.
    var current: TimeZone {
        zone.withLock(\.self)
    }

    init(_ start: TimeZone) {
        zone = Mutex(start)
    }

    func move(to next: TimeZone) {
        zone.withLock { $0 = next }
    }

    deinit {
        // Nothing has to be given back.
    }
}
