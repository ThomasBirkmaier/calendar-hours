import HoursScreen
import SwiftUI

/// The steps through time that buttons and keys offer.
enum TimeStep: CaseIterable {
    case back
    case today
    case forward

    /// The name.
    var title: String {
        switch self {
        case .back: "Back"
        case .today: "Today"
        case .forward: "Forward"
        }
    }

    /// The name of the symbol on the button, or nil when the button shows its name.
    var symbol: String? {
        switch self {
        case .back: "chevron.left"
        case .today: nil
        case .forward: "chevron.right"
        }
    }

    /// The key that does the same together with the Command key, as in the calendar of the system.
    var key: KeyEquivalent {
        switch self {
        case .back: .leftArrow
        case .today: "t"
        case .forward: .rightArrow
        }
    }

    /// What the screen is asked for.
    var step: Step {
        switch self {
        case .back: .move(-1)
        case .today: .today
        case .forward: .move(1)
        }
    }
}
