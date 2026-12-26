import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// The titles of an other calendar on its page, their events and its hours on the strip.
struct CalendarAgreementTests {
    private static let training = CalendarID("Training")
    /// A week with nothing but a whole day, which has no hours.
    private static let empty = Day(7, 9, 2_026)...Day(13, 9, 2_026)

    private var scenario: Scenario
    private let facts: Facts

    /// Creates a quarter with events that overlap and go on over the end of a week or a month.
    ///
    /// The clocks change on 25 October.
    init() throws {
        var dice = Dice(1)
        scenario = Scenario()
        scenario.clock = DayClock(timeZone: try #require(TimeZone(identifier: "Europe/Berlin")))
        scenario.calendars.append("Training")
        for day in Day(1, 9, 2_026)...Day(30, 11, 2_026) {
            // The night before the empty week is too short for an event that begins on Sunday.
            let isFree = Self.empty.contains(day) || day == Day(6, 9, 2_026)
            guard !isFree, Bool.random(using: &dice) else { continue }
            for (title, longest) in [("Run", 8), ("Ride", 90)] {
                let begin = Int.random(in: 0..<96, using: &dice)
                let end = begin + Int.random(in: 1...longest, using: &dice)
                scenario.add(title, on: day, (begin * 15)..<(end * 15), in: "Training")
            }
        }
        scenario.addAllDay("Rest", on: Self.empty, in: "Training")
        facts = scenario.facts
    }

    /// Returns the hours of the events that the page of a period has, each moment once and only in
    /// this period.
    private func hoursOfPage(_ unit: Period.Unit, at day: Day) throws -> Double {
        let period = Period(unit, containing: day)
        let events = try #require(facts.evaluation.content)
            .titles(of: Self.training, in: period)
            .flatMap(\.events)
        let page = try #require(scenario.other("Training", in: unit, at: day))
        let titles = page.titles.content ?? []
        #expect(titles.flatMap(\.events).count == events.count)
        #expect((page.noEvents == nil) == !events.isEmpty && titles.isEmpty == events.isEmpty)
        let whole = facts.moment.clock.interval(of: period.days)
        var (sum, end) = (0.0, whole.start)
        for event in events.sorted() {
            let last = min(event.time.end, whole.end)
            sum += max(last.timeIntervalSince(max(event.time.start, end)), 0)
            end = max(end, last)
        }
        return sum / 3_600
    }

    @Test
    func `the block of a week is as high as the events on its page are long`() throws {
        let weeks = scenario.picture.calendars.weeks
        for day in stride(from: Day(2, 9, 2_026), through: Day(25, 11, 2_026), by: 7) {
            let hours = weeks[Weeks.number(of: day)]?.hours[Self.training]
            #expect(try abs(hoursOfPage(.week, at: day) - (hours ?? 0)) < 1e-9)
            #expect((hours == nil) == Self.empty.contains(day))
        }
    }

    @Test
    func `the hours below the weeks of an open month are those of the events on its page`() throws {
        for month in 9...11 {
            let period = Period(.month, containing: Day(15, month, 2_026))
            let sum = Weeks.touching(period)
                .compactMap { week in
                    facts.hours(of: Self.training, in: Weeks.week(week), of: period).content
                }
                .reduce(.zero, +)
            let page = try hoursOfPage(.month, at: Day(15, month, 2_026))
            #expect(page > 0 && abs(page - sum / .hours(1)) < 1e-9)
        }
    }
}
