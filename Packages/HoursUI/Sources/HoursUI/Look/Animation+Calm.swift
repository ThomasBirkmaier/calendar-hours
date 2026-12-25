import SwiftUI

extension Animation {
    /// The way from an old picture to a new one for who wants less motion.
    static let crossing = Self.linear(duration: Springs.crossing)

    /// Returns a spring that takes some seconds and does not swing.
    static func calm(_ seconds: Double) -> Self {
        .spring(duration: seconds, bounce: 0)
    }
}
