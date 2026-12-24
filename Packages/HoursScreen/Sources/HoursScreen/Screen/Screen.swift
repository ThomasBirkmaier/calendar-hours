public import HoursCore

/// The whole state of the screen: where the person is.
///
/// It changes only through steps.
public struct Screen: Hashable, Sendable {
    /// Where the person is.
    public internal(set) var place: Place
    /// The day of today, which changes at midnight.
    public var today: Day

    /// The weeks that the strip shows while it frames a year.
    var weeksOfYear: ClosedRange<Int> { Weeks.touching(place.period(.year)) }

    /// Creates the screen at rest in the week of today.
    public init(today: Day) {
        place = Place(today: today)
        self.today = today
    }

    /// Does what the person asks for.
    public mutating func take(_ step: Step) {
        switch step {
        case .tap(let target): place.tap(target)
        case .visit(let week): read(day(in: week))
        case .day(let day):
            let isShown = place.showsDay && place.day == day
            read(day)
            place.showsDay = !isShown
        case .move(let count): place.move(by: count, today: today)
        case .today: read(today)
        case .back: place.goBack()
        }
    }

    /// Comes back to the front on a day.
    ///
    /// On another day than that of the last use, everything starts anew in the current week.
    public mutating func comeBack(on today: Day) {
        guard today != self.today else { return }
        self.today = today
        place = Place(today: today)
    }
}

extension Screen {
    /// Makes a day the one that the person reads.
    ///
    /// The events of another day do not stay on show.
    mutating func read(_ day: Day) {
        guard day != place.day else { return }
        place.day = day
        place.showsDay = false
    }

    /// Returns the day that stands for a week.
    ///
    /// A day that was chosen in this week stays.
    func day(in week: Int) -> Day {
        guard week != Weeks.number(of: place.day) else { return place.day }
        let anchor = Weeks.anchor(of: Weeks.week(week), today: today)
        guard place.unit == .year, weeksOfYear.contains(week) else { return anchor }
        // The first and the last week of a year reach into its neighbours, but the year stays.
        let days = place.period(.year).days
        return min(max(anchor, days.lowerBound), days.upperBound)
    }
}
