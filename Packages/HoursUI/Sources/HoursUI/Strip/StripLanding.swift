import Foundation
import HoursScreen
import SwiftUI
import Synchronization

/// Lets the scroll view of the strip rest on whole weeks and on whole years.
///
/// SwiftUI asks for the landing outside of the main actor. After a change it can still ask the
/// behaviour that it got before. So there is one for the whole session, and it holds the newest
/// screen.
final class StripLanding: ScrollTargetBehavior {
    private let screen: Mutex<Screen>
    private let now: @Sendable () -> Date

    /// Creates the behaviour with the screen at the start and the clock of its movements.
    init(screen: Screen, now: @escaping @Sendable () -> Date) {
        self.screen = Mutex(screen)
        self.now = now
    }

    /// Takes over the newest screen.
    func follow(_ next: Screen) {
        screen.withLock { $0 = next }
    }

    /// Returns the offset of a whole week or year near the one that the momentum leads to.
    func landing(near proposed: Double) -> Double {
        screen.withLock { $0.landing(near: proposed, at: now()) }
    }

    func updateTarget(_ target: inout ScrollTarget, context _: TargetContext) {
        target.rect.origin.x = landing(near: target.rect.origin.x)
    }

    deinit {
        // Nothing has to be given back.
    }
}
