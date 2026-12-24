import SwiftUI

extension Animation {
    /// Returns a spring that takes some seconds and does not swing.
    static func calm(_ seconds: Double) -> Self {
        .spring(duration: seconds, bounce: 0)
    }
}
