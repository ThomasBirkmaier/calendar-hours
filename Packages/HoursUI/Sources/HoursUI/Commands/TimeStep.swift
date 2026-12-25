import HoursScreen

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

    /// What the screen is asked for.
    var step: Step {
        switch self {
        case .back: .move(-1)
        case .today: .today
        case .forward: .move(1)
        }
    }
}
