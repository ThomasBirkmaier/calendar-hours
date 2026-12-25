import HoursCore
import Testing

@testable import HoursScreen

/// The events of a day that the person has chosen in the opened week.
struct DayPageTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Returns the title and the times of each event of a day.
    private func events(on day: Day, _ formats: Formats = .british) -> [[String]] {
        (scenario.page(of: day, formats).events.content ?? []).map { [$0.title, $0.times] }
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-k4bw] a day shows its events from morning to evening`() {
        scenario.add("Review", on: monday, at(13)..<at(14))
        scenario.add("Project work", on: monday, at(8)..<at(12))
        #expect(scenario.days().first?.step == .day(monday))
        #expect(
            events(on: monday) == [
                ["Project work", "08:00 – 12:00"], ["Review", "13:00 – 14:00"],
            ]
        )
        #expect(scenario.page(of: monday).name == "Monday, 12 October")
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-hd2j] a commute is marked`() {
        scenario.select("Office commute", in: .commute)
        scenario.add("Office commute", on: monday, at(7, 15)..<at(8))
        scenario.add("Project work", on: monday, at(8)..<at(12))
        #expect(events(on: monday).first == ["Office commute", "07:15 – 08:00"])
        #expect(scenario.page(of: monday).events.content?.map(\.kind) == ["Commute", nil])
    }

    @Test
    mutating func `[SR-2c058470ca47/AK-czc7] a start on another day names it`() {
        scenario.add("Release", on: monday, at(22)..<at(26))
        #expect(events(on: monday.advanced(by: 1)) == [["Release", "Mon 22:00 – 02:00"]])
        #expect(events(on: monday) == [["Release", "22:00 – Tue 02:00"]])
    }

    @Test
    mutating func `[SR-475354f2ee89/AK-njpk] times stand in the format of the device`() {
        scenario.add("Review", on: monday, at(13)..<at(14))
        #expect(events(on: monday, .american) == [["Review", "1:00 – 2:00\u{202F}PM"]])
        #expect(
            scenario.page(of: monday, .american).events.content?.first?.spoken
                == "Review from 1:00\u{202F}PM to 2:00\u{202F}PM"
        )
    }

    @Test
    mutating func `a half of the day is named twice when the event does not stay in it`() {
        for time in [at(9)..<at(12), at(2)..<at(24), at(14)..<at(24)] {
            scenario.add("Review", on: monday, time)
        }
        #expect(
            events(on: monday, .american).map { $0[1] } == [
                "2:00\u{202F}AM – 12:00\u{202F}AM", "9:00\u{202F}AM – 12:00\u{202F}PM",
                "2:00\u{202F}PM – 12:00\u{202F}AM",
            ]
        )
    }

    @Test
    mutating func `[SR-9fb78da611a2/AK-y1q3] a title stays as the calendar holds it`() {
        scenario.add("Projektarbeit", on: monday, at(8)..<at(12))
        #expect(events(on: monday, .german).first?.first == "Projektarbeit")
    }
}
