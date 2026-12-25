import Foundation
import HoursCore

/// The sums over a period, made straight from the events of a scenario and never from single days.
///
/// It knows nothing of the rules of the package: “Sick” is a sick title, “Epiphany” a non-working
/// holiday, and each calendar of a scenario has the role with which its name begins.
struct DirectSums {
    private static let secondsInMinute = 60

    private let period: Period
    private let scenario: Scenario
    /// The time from the start of the first day to the end of the last one.
    private let whole: DateInterval
    private let daysOff: Set<Day>

    private var weekdays: [Day] {
        period.days.filter { ![.saturday, .sunday].contains($0.weekday) }
    }

    /// The time that the work events cover.
    var actual: Duration {
        covered(by: timed(in: Scenario.work))
    }

    /// The time that work events and commute events cover, or nil without a commute event.
    ///
    /// It is the number of minutes of the period that lie in one of them.
    var withCommute: Duration? {
        let commutes = events(of: Scenario.commute)
        guard !commutes.isEmpty else { return nil }
        var minutes = IndexSet()
        for event in (events(of: Scenario.work) + commutes)
            .compactMap({ $0.intersection(with: whole) })
        {
            minutes.insert(integersIn: minute(of: event.start)..<minute(of: event.end))
        }
        return .seconds(minutes.count * Self.secondsInMinute)
    }

    /// The attendance days and the recorded days.
    var attendance: [Int] {
        let starts = [Scenario.commute, Scenario.work]
            .map { calendar in
                Set(timed(in: calendar).map { scenario.clock.day(of: $0.start) })
            }
        let attended = weekdays.filter { starts[0].contains($0) || daysOff.contains($0) }
        let atHome = weekdays.filter { starts[1].contains($0) && !attended.contains($0) }
        return [attended.count, attended.count + atHome.count]
    }

    init(over period: Period, of scenario: Scenario) {
        self.period = period
        self.scenario = scenario
        whole = DateInterval(
            start: scenario.clock.start(of: period.days.lowerBound),
            end: scenario.clock.start(of: period.days.upperBound.advanced(by: 1)),
        )
        daysOff = scenario.events.reduce(into: []) { daysOff, event in
            guard case .allDay(let days) = event.time else { return }
            let isSick = event.calendar == Scenario.work && event.title.text == "Sick"
            let isHoliday = event.calendar == Scenario.holidays && event.title.text == "Epiphany"
            if event.calendar == Scenario.vacation || isSick || isHoliday {
                daysOff.formUnion(days)
            }
        }
    }

    /// The target hours by weekly targets of whole hours, the earliest of which has always applied.
    func target(_ weekly: [Month: Int]) -> Duration? {
        let targets = weekdays.compactMap { day in
            let begun = weekly.filter { $0.key.first <= day }.max { $0.key < $1.key }
            return (begun ?? weekly.min { $0.key < $1.key })
                .map { daysOff.contains(day) ? 0 : $0.value * 3_600 / 5 }
        }
        return targets.isEmpty ? nil : .seconds(targets.reduce(0, +))
    }

    /// The time that the events of a calendar without a role cover, or nil without an event.
    func hours(of calendar: CalendarID) -> Duration? {
        events(of: calendar).isEmpty ? nil : covered(by: events(of: calendar))
    }

    /// The times of the events of a calendar that touch the period, the earliest one first.
    func events(of calendar: CalendarID) -> [DateInterval] {
        timed(in: calendar)
            .filter { $0.start < whole.end && ($0.end > whole.start || $0.start == whole.start) }
            .sorted()
    }

    private func timed(in calendar: CalendarID) -> [DateInterval] {
        scenario.events.compactMap { event in
            guard event.calendar.rawValue.hasPrefix(calendar.rawValue),
                case .timed(let time) = event.time
            else { return nil }
            return time
        }
    }

    /// Returns how many minutes of the period have passed at a moment.
    private func minute(of moment: Date) -> Int {
        Int(moment.timeIntervalSince(whole.start)) / Self.secondsInMinute
    }

    /// Adds up the time during which at least one of the events runs.
    private func covered(by events: [DateInterval]) -> Duration {
        let parts = events.compactMap { $0.intersection(with: whole) }
        let edges = parts.flatMap { [($0.start, 1), ($0.end, -1)] }.sorted { $0.0 < $1.0 }
        var (running, seconds, last) = (0, 0.0, Date.distantPast)
        for (time, step) in edges {
            if running > 0 { seconds += time.timeIntervalSince(last) }
            running += step
            last = time
        }
        return .seconds(Int(seconds))
    }
}
