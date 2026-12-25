import Foundation
import HoursCore
import HoursScreen

extension Session {
    /// Returns the events of the other calendar that is open at a moment, or nil when none is.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says at this moment.
    ///   - moment: The moment that the frame shows.
    ///   - isNamed: Whether the name of the calendar stands above them, because its line is too
    ///     short.
    /// - Returns: The events with the places that they have at rest.
    func events(of figures: HomeFigures, at moment: Date, isNamed: Bool) -> OpenEvents? {
        guard case .calendar(let page) = figures.opened,
            let open = screen.place.open, let calendar = open.calendar
        else { return nil }
        return OpenEvents(
            calendar: calendar,
            period: screen.period(screen.place.unit, at: moment),
            week: screen.period(.week, at: moment),
            page: page,
            isNamed: isNamed,
            grid: eventGrid(of: screen.place.unit, at: self.moment(ofFrame: restsFrom)),
        )
    }

    /// Returns where the events in a period of a length stand at a moment.
    func eventGrid(of unit: Period.Unit, at moment: Date) -> EventGrid {
        screen.room.eventGrid(screen.pose(at: moment), in: unit)
    }
}
