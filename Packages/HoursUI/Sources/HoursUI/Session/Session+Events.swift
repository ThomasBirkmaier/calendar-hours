import Foundation
import HoursCore
import HoursScreen

extension Session {
    /// Returns the titles of the calendar or of the work that are open at a moment, or nil when
    /// none are.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says at this moment.
    ///   - moment: The moment that the frame shows.
    ///   - isNamed: Whether the name of the calendar stands above them, because its line is too
    ///     short.
    /// - Returns: The titles with the places that they have at rest.
    func events(of figures: HomeFigures, at moment: Date, isNamed: Bool) -> OpenEvents? {
        guard case .calendar(let page) = figures.opened else { return nil }
        return OpenEvents(
            source: EventsSource(
                calendar: screen.place.open?.calendar,
                period: screen.period(screen.place.unit, at: moment),
            ),
            page: page,
            isNamed: isNamed,
            grid: eventGrid(of: screen.place.unit, at: self.moment(ofFrame: restsFrom)),
        )
    }

    /// Returns where the titles in a period of a length stand at a moment.
    func eventGrid(of unit: Period.Unit, at moment: Date) -> EventGrid {
        screen.room.eventGrid(screen.pose(at: moment), in: unit)
    }
}
