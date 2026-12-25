import Foundation
import HoursCore
import Testing

@testable import HoursScreen

/// What the strip says below its months while a changed setting leads it away, and otherwise.
struct LastTextsTests {
    private var scenario = Scenario()
    private var screen = Screen.on()
    private var picture: StripPicture

    init() throws {
        try scenario.setTarget(36)
        scenario.add("Focus", on: Day(1, 10, 2_026), at(9)..<at(17))
        picture = scenario.picture
        screen.fit(picture, at: start - 20)
        screen.take(.tap(.settings(nil)), at: start - 9)
    }

    /// Changes the weekly target from a month on.
    ///
    /// The reading that follows knows of eight more hours in October.
    private mutating func change(from month: Int, at moment: Date) {
        let target = Journeys.target(30, from: Month(month, of: 2_026))
        screen.show(target, in: scenario.settings, scenario.facts, at: moment)
        read(at: moment)
    }

    private mutating func read(at moment: Date) {
        scenario.add("Focus", on: Day(scenario.events.count + 1, 10, 2_026), at(9)..<at(17))
        picture = scenario.picture.replacing(picture, on: screen.scale(at: moment))
        screen.fit(picture, at: moment)
    }

    /// Returns the hours that the strip writes for October, whether they are seen or not.
    private func october(at moment: Date) -> String? {
        let day = Day(1, 10, 2_026)
        let (month, year) = (Period(.month, containing: day), Period(.year, containing: day))
        return picture.texts(in: screen.pose(at: moment)).hours(of: nil, in: month, of: year)
    }

    /// Returns the hours of October, if its name is on the strip.
    private func hours(at moment: Date) -> String? {
        let months = picture.runner(on: screen.scale(at: moment)).months
        let october = Months.number(of: Month(10, of: 2_026))
        return months.first { $0.id == october }?.figure?.label?.texts.first
    }

    @Test
    mutating func `the figures of the months turn when the strip arrives, as those of the page do`()
        throws
    {
        #expect(hours(at: start) == "8")
        change(from: 3, at: start)
        let arrival = try #require(screen.arrival(after: start))
        let waits = stride(from: start, to: arrival, by: frame)
        #expect(waits.allSatisfy { screen.tellsOfLastFacts(at: $0) })
        #expect(waits.allSatisfy { october(at: $0) == "8" })
        #expect(october(at: arrival) == "16")
        #expect(hours(at: start + 0.05) == "8" && hours(at: arrival + 3) == "16")
    }

    @Test
    mutating func `a second change does not replace what is on show`() throws {
        change(from: 3, at: start)
        change(from: 5, at: start + 0.2)
        let arrival = try #require(screen.arrival(after: start + 0.2))
        #expect(october(at: arrival - 0.001) == "8")
        #expect(october(at: arrival) == "24")
        // Once the first one has been seen, it is what the next one waits for.
        change(from: 7, at: arrival + 0.3)
        #expect(october(at: arrival + 0.3) == "24")
        let next = try #require(screen.arrival(after: arrival + 0.3))
        #expect(october(at: next - 0.001) == "24")
        #expect(october(at: next) == "32")
    }

    @Test
    mutating func `without the work calendar the strip keeps all until it arrives`() throws {
        change(from: 3, at: start)
        scenario.removeCalendar(Scenario.work)
        read(at: start + 0.1)
        let arrival = try #require(screen.arrival(after: start + 0.1))
        let week = Weeks.number(of: Day(1, 10, 2_026))
        let hours = { [picture, screen] (moment: Date) in
            picture.columns(in: screen.pose(at: moment))[week]?.hours ?? 0
        }
        #expect(october(at: arrival - 0.001) == "8" && hours(arrival - 0.001) == 8)
        #expect(october(at: arrival) == nil && hours(arrival + 0.2) < 8)
        #expect(hours(arrival + 0.2) > 0 && hours(screen.restsFrom(at: arrival)) == 0)
    }

    @Test
    mutating func `a journey that has only just begun keeps what the last reading has brought`() {
        read(at: start - 3)
        let target = Journeys.target(30, from: Month(3, of: 2_026))
        screen.show(target, in: scenario.settings, scenario.facts, at: start)
        #expect(screen.tellsOfLastFacts(at: start))
        #expect(october(at: start) == "16")
    }

    @Test
    mutating func `without a journey, and after a hand on the strip, they turn at once`() {
        read(at: start)
        #expect(hours(at: start) == "16")
        change(from: 3, at: start + 3)
        #expect(october(at: start + 3.1) == "16")
        screen.scroll(.touched(0), at: start + 3.1)
        #expect(october(at: start + 3.1) == "24")
    }
}
