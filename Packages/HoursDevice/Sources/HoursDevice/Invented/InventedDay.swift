import Foundation
import HoursCore

/// The invented events of one day, which depend only on the day and on today.
///
/// This week tells the story of the design, whatever day today is: 37.5 hours and three of five
/// days on site. Hardly any two weeks around it are alike. The holidays alone lie on their true
/// dates, so a week with one is shorter.
struct InventedDay {
    /// An event at a time of day.
    private struct Slot {
        let title: String
        let calendar: InventedCalendar
        /// The hours since midnight.
        let hours: ClosedRange<Double>
    }

    /// The times of day of the events, in hours since midnight.
    private enum Hours {
        static let late = 8.5...12.5
        static let long = 8.25...12.5
        static let usual = 8.25...12.25
        /// The afternoon of the shortest day.
        static let afternoon = 13.0...15.0
        static let evening = 20.0...20.75

        static let run = 18.0...19.0
        static let course = 19.0...20.0
        static let rehearsal = 18.5...20.0
        static let strength = 18.5...19.75
        static let ride = 9.5...12.0
        static let market = 14.0...16.0
        static let swim = 10.0...11.5
        static let reading = 14.0...16.0
        static let dinner = 17.0...18.5
    }

    /// The events outside work on the days of a week.
    private static let others: [Weekday: [Slot]] = [
        .monday: [Slot(title: "Running", calendar: .training, hours: Hours.run)],
        .tuesday: [Slot(title: "Course", calendar: .study, hours: Hours.course)],
        .wednesday: [Slot(title: "Rehearsal", calendar: .choir, hours: Hours.rehearsal)],
        .thursday: [Slot(title: "Strength", calendar: .training, hours: Hours.strength)],
        .saturday: [
            Slot(title: "Cycling", calendar: .training, hours: Hours.ride),
            Slot(title: "Market", calendar: .errands, hours: Hours.market),
        ],
        .sunday: [
            Slot(title: "Swimming", calendar: .training, hours: Hours.swim),
            Slot(title: "Reading", calendar: .study, hours: Hours.reading),
            Slot(title: "Dinner", calendar: .family, hours: Hours.dinner),
        ],
    ]
    /// How many quarters of an hour each day is longer than the shortest one, from this Monday on.
    ///
    /// The number of days is a prime, so that it takes a year until a week finds the same ones.
    private static let quarters = "75631645344222314831113581372878822186341232318695411"
        .compactMap(\.wholeNumberValue)
    /// On shorter days than this there is no time for anything but work.
    private static let quartersWithOthers = 3

    private static let (way, wayFromWork) = (0.75, 0.25)
    /// How much earlier work began while there was more of it to do.
    private static let earlier = 0.75
    private static let (hoursInDay, hoursInQuarter, secondsInHour) = (24.0, 0.25, 3_600.0)

    /// The day of the events.
    let day: Day
    /// The day that the invented calendars belong to.
    let today: Day
    /// The clock of the time zone in which the times of day are meant.
    let clock: DayClock

    /// The events that start on the day.
    var events: [CalendarEvent] {
        let holiday = InventedHoliday(on: day)
        let name = holiday.map { [allDay($0.rawValue, in: .holidays)] } ?? []
        let slots = (holiday?.isOff == true ? [] : work) + others
        return name + daysOff + slots.map(event)
    }

    /// How many days it lies after the Monday of this week.
    private var number: Int {
        Period(.week, containing: today).days.lowerBound.distance(to: day)
    }

    private var week: InventedWeek {
        let days = Weekday.allCases.count
        return InventedWeek(number: (number - day.weekday.rawValue) / days)
    }

    /// How many quarters of an hour the day is longer than the shortest one.
    private var quarters: Int {
        let count = Self.quarters.count
        return Self.quarters[(number % count + count) % count]
    }

    private var daysOff: [CalendarEvent] {
        switch week.kind(of: day.weekday) {
        case .vacation: [allDay("Vacation", in: .vacation)]
        case .sick: [allDay(InventedSource.sickness, in: .office)]
        case .home, .site, nil: []
        }
    }

    private var work: [Slot] {
        switch week.kind(of: day.weekday) {
        case .home: hours
        case .site: hours + ways
        case .vacation, .sick, nil: []
        }
    }

    private var others: [Slot] {
        let hasTime = week.isPlanned && quarters >= Self.quartersWithOthers
        return hasTime ? Self.others[day.weekday] ?? [] : []
    }

    /// The time at work before and after noon.
    private var times: (morning: ClosedRange<Double>, afternoon: ClosedRange<Double>) {
        let morning =
            switch day.weekday {
            case .monday: Hours.late
            case .tuesday, .wednesday: Hours.long
            default: Hours.usual
            }
        let hadMore = day.month < InventedSource.monthOfChange(today: today)
        let start = morning.lowerBound - (hadMore ? Self.earlier : 0)
        let end = Hours.afternoon.upperBound + Double(quarters) * Self.hoursInQuarter
        return (start...morning.upperBound, Hours.afternoon.lowerBound...end)
    }

    private var hours: [Slot] {
        let title = day.weekday == .tuesday ? "Workshop" : "Focus"
        let isSouth = [.wednesday, .friday].contains(day.weekday)
        let project = isSouth ? "Project South" : "Project North"
        let evening = Slot(title: "Review", calendar: .office, hours: Hours.evening)
        let hasEvening = week.hasEvenings && [.monday, .wednesday].contains(day.weekday)
        return [
            Slot(title: title, calendar: .office, hours: times.morning),
            Slot(title: project, calendar: .office, hours: times.afternoon),
        ] + (hasEvening ? [evening] : [])
    }

    private var ways: [Slot] {
        let (start, end) = (times.morning.lowerBound, times.afternoon.upperBound)
        let home = end + Self.wayFromWork
        return [(start - Self.way)...start, home...(home + Self.way)]
            .map { Slot(title: InventedSource.commute, calendar: .office, hours: $0) }
    }

    private func allDay(_ title: String, in calendar: InventedCalendar) -> CalendarEvent {
        CalendarEvent(
            calendar: calendar.onDevice.id,
            title: EventTitle(title),
            time: .allDay(day...day),
        )
    }

    private func event(at slot: Slot) -> CalendarEvent {
        // The clocks change in the night, so the time of day is counted back from the next one.
        let end = clock.start(of: day.advanced(by: 1))
        return CalendarEvent(
            calendar: slot.calendar.onDevice.id,
            title: EventTitle(slot.title),
            time: CalendarEvent.Time(
                from: end - (Self.hoursInDay - slot.hours.lowerBound) * Self.secondsInHour,
                to: end - (Self.hoursInDay - slot.hours.upperBound) * Self.secondsInHour,
            ),
        )
    }
}
