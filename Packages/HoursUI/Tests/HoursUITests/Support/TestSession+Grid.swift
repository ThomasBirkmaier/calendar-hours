import HoursCore

@testable import HoursScreen
@testable import HoursUI

extension TestSession {
    /// Returns where the grid of days shows a day, from the upper left corner of the strip.
    func spot(of day: Day) -> Spot {
        let scale = session.screen.scale(at: clock.now)
        let left = scale.middle(of: Weeks.number(of: day))
        return Spot(left: left, top: scale.level(of: day.weekday) - session.stripTop)
    }
}
