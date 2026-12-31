public import HoursCore

/// What a person can ask the screen for, whatever they do it with.
public enum Step: Hashable, Sendable {
    /// Opens something, or closes it when it is open.
    case tap(Place.Open)
    /// Shows the rules by which the app counts, or hides them when they are on show.
    ///
    /// Every other step hides them as well.
    case rules
    /// Goes to the week with a number.
    case visit(week: Int)
    /// Shows the events of a day, or hides them when they are on show.
    ///
    /// Where the days of the week always stand, their rows say all of it, and nothing comes.
    case day(Day)
    /// Reads an event in the days of its week, or lets go of the one that is read.
    ///
    /// In the column it shows the events of its day.
    case event(DayEvent)
    /// Reads the next event of the day that ends with this one, and after it the first again.
    case nextEvent(last: DayEvent)
    /// Shows the events of a title of the calendar or of the work that is open, or hides them when
    /// they are on show.
    case title(EventTitle)
    /// Opens the hours of the week that holds a day.
    case hours(Day)
    /// Lets the strip frame weeks, months or years, with what is open kept for this length.
    case frame(Period.Unit)
    /// Goes a number of the weeks, months or years on that the strip frames, or back for a
    /// negative number.
    case move(Int)
    /// Goes to today.
    case today
    /// Goes back one step.
    case back
    /// Closes all that is open and leads back to the week that is read.
    case close
}

extension Step {
    /// Whether it leads to a week, a month or a year, and not only to something that opens.
    var goesThroughTime: Bool {
        switch self {
        case .visit, .day, .event, .nextEvent, .hours, .move, .today: true
        case .tap, .frame, .title, .rules, .back, .close: false
        }
    }

    /// Creates the step of a tap on a day behind the attendance rate of a period.
    ///
    /// It leads to the hours of the week of this day. In a year, where a day is too narrow to be
    /// meant alone, it only goes to the week and the rate stays open.
    init(to day: Day, behindRateOf unit: Period.Unit) {
        self = unit == .year ? .visit(week: Weeks.number(of: day)) : .hours(day)
    }
}
