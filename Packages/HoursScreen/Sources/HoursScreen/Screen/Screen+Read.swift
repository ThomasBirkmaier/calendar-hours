import Foundation
import HoursCore

extension Screen {
    /// Goes to the week, the day or the event that a step names, which none of the others does.
    mutating func read(_ step: Step, at moment: Date) {
        switch step {
        case .visit(let week):
            place.hideDay()
            read(day(in: week, at: moment))
        case .day(let day): toggle(day, at: moment)
        case .event(let event) where room.arrangement.isWide:
            readWeek(of: event.day, at: moment)
            place.toggle(event)
        case .event(let event): toggle(event.day, at: moment)
        case .nextEvent(let last) where room.arrangement.isWide:
            readWeek(of: last.day, at: moment)
            place.readNextEvent(upTo: last)
        case .nextEvent, .title, .tap, .rules, .hours, .frame, .move, .today, .back, .close:
            break
        }
    }

    /// Closes a title once the figures have turned to another period, so that it is not open again
    /// when the strip comes back or passes its period.
    ///
    /// Until then it stays open, because its rows leave with the figures and not before. It has to
    /// be asked before anything leads the strip on.
    mutating func closePassedTitle(at moment: Date) {
        guard place.title != nil, place.title(at: day(at: moment)) == nil else { return }
        place.title = nil
    }

    /// Shows the events of a day in its week, or hides them when they are on show.
    private mutating func toggle(_ day: Day, at moment: Date) {
        guard !room.arrangement.isWide else { return }
        let closes = place.shownDay == day
        readWeek(of: day, at: moment)
        if closes { place.hideDay() } else { place.show(day) }
    }

    /// Reads the week that holds a day.
    private mutating func readWeek(of day: Day, at moment: Date) {
        read(self.day(in: Weeks.number(of: day), at: moment))
    }
}
