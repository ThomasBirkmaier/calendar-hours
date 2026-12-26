import Foundation
import HoursCore
import Testing

@Suite("Round the hours and write them as the region does")
struct RoundingTests {
    private var scenario = Scenario()

    @Test
    mutating func `[SR-9cdeeff5da11/AK-d643] two minutes round to nothing`() throws {
        scenario.add("Project", on: .monday, at(9)..<at(9, 2))
        #expect(try scenario.shows(.week, of: .monday).actual == "0")
    }

    @Test(arguments: [(14, "22.2"), (15, "22.3")])
    mutating func `[SR-9cdeeff5da11/AK-j0ny] [SR-9cdeeff5da11/AK-hf57] half a tenth goes up`(
        minutes: Int,
        text: String,
    ) throws {
        scenario.add("Project", on: .monday, 0..<at(22, minutes))
        #expect(try scenario.shows(.week, of: .monday).actual == text)
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-sp09] a whole number has no decimal place`() throws {
        scenario.add("Project", on: .monday, 0..<at(23))
        scenario.add("Project", on: .tuesday, 0..<at(12, 58))
        #expect(try scenario.shows(.week, of: .monday).actual == "36")
    }

    @Test(arguments: [Period.Unit.month, .year])
    mutating func `[SR-9cdeeff5da11/AK-ft6c] month and year have one decimal place`(
        unit: Period.Unit
    ) throws {
        scenario.add("Project", on: Month.february2027.first, 0..<at(22, 15))
        #expect(try scenario.shows(unit, of: Month.february2027.first).actual == "22.3")
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-sygc] an other calendar has one decimal place`() throws {
        scenario.add("Running", on: .monday, at(9)..<at(13, 15), in: Scenario.training)
        let week = try scenario.shows(.week, of: .monday)
        #expect(week.otherCalendars == [Scenario.training: "4.3"])
    }

    @Test
    mutating func `[SR-9cdeeff5da11/AK-vxyv] the target up to today has one decimal place`() throws
    {
        try scenario.settings.setTarget(.seconds(138_240), from: .january2027, at: .now)
        let today = Month.february2027.first
        let month = Period(.month, containing: today)
        let mark = scenario.evaluation(of: month.days).target(of: month, upTo: today)
        #expect(HoursFormat.english.hours(try #require(mark)) == "7.7")
        #expect(try scenario.shows(.month, of: today).target == "153.6")
    }

    @Test(arguments: [(179, "0"), (180, "0.1")])
    func `half a tenth goes up to the second`(seconds: Int, text: String) {
        #expect(HoursFormat.english.hours(.seconds(seconds)) == text)
    }

    @Test(arguments: [(1_799, "0"), (1_800, "1"), (4_212_000, "1,170")])
    func `half an hour goes up where hours are whole`(
        seconds: Int,
        text: String,
    ) {
        #expect(HoursFormat.english.wholeHours(.seconds(seconds)) == text)
    }

    @Test(arguments: [("de_DE", 81_000, "22,5"), ("en_US", 6_120_000, "1,700")])
    func `[SR-475354f2ee89/AK-ztkf] [SR-475354f2ee89/AK-x64k] the region decides on the signs`(
        region: String,
        seconds: Int,
        text: String,
    ) {
        let format = HoursFormat(locale: Locale(identifier: region))
        #expect(format.hours(.seconds(seconds)) == text)
    }

    @Test(arguments: [(136_800, 143_460, "−1,9"), (5_400, 0, "+1,5")])
    func `the region decides on the decimal sign of the difference`(
        actual: Int,
        target: Int,
        text: String,
    ) {
        let format = HoursFormat(locale: Locale(identifier: "de_DE"))
        #expect(format.difference(.seconds(actual), .seconds(target)) == text)
    }

    @Test
    mutating func `the region decides on the digits of the difference and the rate`() throws {
        scenario.assign(.commute, to: Scenario.commute)
        scenario.addWork(on: .monday ... .friday)
        scenario.addAllDay("Away", on: .monday ... .tuesday)
        let period = Period(.week, containing: .monday)
        let summary = try #require(scenario.evaluation(of: period.days).summary(of: period))
        let format = HoursFormat(locale: Locale(identifier: "ar_EG"))
        #expect(format.percent(try #require(summary.attendance)) == "٤٠")
        #expect(format.difference(.zero, .seconds(5_400)) == "\u{61C}−١٫٥")
    }
}
