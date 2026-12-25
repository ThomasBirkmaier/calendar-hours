import HoursScreen

/// The steps through time that buttons and keys offer.
enum TimeStep: CaseIterable {
    case back
    case today
    case forward

    /// What the screen is asked for.
    var step: Step {
        switch self {
        case .back: .move(-1)
        case .today: .today
        case .forward: .move(1)
        }
    }

    /// Returns the name, which tells how far the step goes on the strip.
    func name(on strip: StripValue) -> String {
        switch self {
        case .back: strip.previousName
        case .today: WayToToday.name
        case .forward: strip.nextName
        }
    }
}
