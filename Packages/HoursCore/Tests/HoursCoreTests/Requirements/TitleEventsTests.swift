import Foundation
import HoursCore
import Testing

@Suite("Show the events of a title")
struct TitleEventsTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-jcr4] a title has its events with their times`() {
        train("Run", on: .tuesday, at(18)..<at(19, 30))
        train("Ride", on: .saturday, at(9)..<at(12))
        #expect(
            times(of: "Run")
                == [time(on: .tuesday, at(18)..<at(19, 30))]
        )
    }

    @Test
    mutating func `[SR-eb5ae3eec25f/AK-n42d] several events stand from early to late`() {
        train("Run", on: .thursday, at(18)..<at(19))
        train("Run", on: .tuesday, at(18)..<at(19))
        train("Run", on: .tuesday, at(6)..<at(7))
        train("Run", on: .monday.advanced(by: -1), at(23)..<at(49))
        #expect(
            times(of: "Run")
                == [
                    time(on: .monday.advanced(by: -1), at(23)..<at(49)),
                    time(on: .tuesday, at(6)..<at(7)),
                    time(on: .tuesday, at(18)..<at(19)),
                    time(on: .thursday, at(18)..<at(19)),
                ]
        )
    }

    @Test(arguments: [("Run", "run ", true), ("", " \n", true), ("Elan", "Élan", false)])
    func `two texts can be the same title`(first: String, second: String, areSame: Bool) {
        #expect(EventTitle(first).isSame(as: EventTitle(second)) == areSame)
    }

    @Test
    mutating func `a title is found among others however it is written`() {
        for title in ["Swim", " run", "Ride"] { train(title, on: .tuesday, at(18)..<at(19)) }
        for text in ["Run", " run", "RUN "] { #expect(times(of: text).count == 1) }
        for text in ["Runs", ""] { #expect(times(of: text).isEmpty) }
    }

    @Test
    mutating func `a night on which the clocks change has the time that passes`() throws {
        let zone = try #require(TimeZone(identifier: "Europe/Berlin"))
        scenario.clock = DayClock(timeZone: zone)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let times = [(1, 30), (3, 30)]
            .map { hour, minute in
                DateComponents(year: 2_027, month: 3, day: 28, hour: hour, minute: minute)
            }
            .compactMap(calendar.date(from:))
        scenario.events = [
            .init(
                calendar: Scenario.training,
                title: EventTitle("Night hike"),
                time: .timed(DateInterval(start: times[0], end: times[1])),
            )
        ]
        #expect(scenario.titles(with: Day(28, in: .march2027)) == ["Night hike 1: 28"])
    }

    /// Returns the times of the events that a title of the week has.
    private func times(of title: String) -> [DateInterval] {
        let week = Period(.week, containing: .monday)
        let titles = scenario.evaluation(of: week.days).titles(of: Scenario.training, in: week)
        return titles.first(with: EventTitle(title))?.events.map(\.time) ?? []
    }

    /// Returns a time in minutes since the start of a day.
    private func time(on day: Day, _ time: Range<Int>) -> DateInterval {
        let start = scenario.clock.start(of: day)
        return DateInterval(
            start: start + Double(time.lowerBound) * 60,
            end: start + Double(time.upperBound) * 60,
        )
    }

    private mutating func train(_ title: String, on day: Day, _ time: Range<Int>) {
        scenario.add(title, on: day, time, in: Scenario.training)
    }
}
