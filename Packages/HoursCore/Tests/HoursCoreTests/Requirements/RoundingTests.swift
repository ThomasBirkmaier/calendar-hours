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

    @Test(arguments: [("de_DE", 81_000, "22,5"), ("en_US", 6_120_000, "1,700")])
    func `[SR-475354f2ee89/AK-ztkf] [SR-475354f2ee89/AK-x64k] the region decides on the signs`(
        region: String,
        seconds: Int,
        text: String,
    ) {
        let format = HoursFormat(locale: Locale(identifier: region))
        #expect(format.hours(.seconds(seconds)) == text)
    }
}
