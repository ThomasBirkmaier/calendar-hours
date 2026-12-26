import HoursCore
import Testing

@testable import HoursScreen

struct EventTextTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Returns the texts of all events of a day.
    private func events(on day: Day, _ formats: Formats = .british) -> [EventText] {
        scenario.page(of: day, formats).events.content ?? []
    }

    @Test
    mutating func `an event names each day that is not on show`() {
        scenario.add("Release", on: monday, at(22)..<at(50))
        let texts = (0...2).map { events(on: monday.advanced(by: $0)) }
        #expect(
            texts.flatMap { $0.map(\.times) } == [
                "22:00 – Wed 02:00", "Mon 22:00 – Wed 02:00", "Mon 22:00 – 02:00",
            ]
        )
        #expect(texts[1].map(\.spoken) == ["Release from Monday 22:00 to Wednesday 02:00"])
    }

    @Test
    mutating func `the same event in two calendars stands there twice`() {
        for _ in 1...2 { scenario.add("Release", on: monday, at(9)..<at(10)) }
        let texts = events(on: monday)
        #expect(texts.map(\.title) == ["Release", "Release"] && Set(texts).count == 2)
        #expect(texts.map(\.id) == [0, 1])
    }

    @Test
    mutating func `the midnight at the end of a day belongs to it`() {
        scenario.add("Release", on: monday, at(22)..<at(24))
        scenario.add("Watch", on: monday, at(23)..<at(48))
        #expect(events(on: monday).map(\.times) == ["22:00 – 00:00", "23:00 – Wed 00:00"])
        #expect(events(on: monday.advanced(by: 1)).map(\.times) == ["Mon 23:00 – 00:00"])
    }

    @Test
    mutating func `an event of more than a week names its days by their dates`() {
        scenario.add("Watch", on: monday, at(8)..<at(8 + 7 * 24))
        #expect(events(on: monday).map(\.times) == ["08:00 – 19 Oct 08:00"])
        #expect(
            events(on: monday.advanced(by: 1)).map(\.times) == ["12 Oct 08:00 – 19 Oct 08:00"]
        )
        #expect(
            events(on: monday.advanced(by: 7)).map(\.spoken)
                == ["Watch from 12 October 08:00 to 08:00"]
        )
    }

    @Test
    func `times name their half of the day once, before or behind both of them`() {
        #expect(TimeFormat.range("08:00", "12:00") == "08:00 – 12:00")
        #expect(TimeFormat.range("6:00 PM", "8:15 PM") == "6:00 – 8:15 PM")
        #expect(TimeFormat.range("11:00 AM", "1:15 PM") == "11:00 AM – 1:15 PM")
        #expect(TimeFormat.range("오후 6:00", "오후 8:15") == "오후 6:00 – 8:15")
        #expect(TimeFormat.range("오전 11:00", "오후 1:15") == "오전 11:00 – 오후 1:15")
    }

    @Test(arguments: [("Commute", nil), ("commute", nil), ("Train", "Commute")])
    mutating func `a commute is marked unless its title says it`(title: String, kind: String?) {
        scenario.add(title, on: monday, at(7)..<at(8), in: Scenario.commute)
        #expect(events(on: monday).map(\.kind) == [kind])
    }

    @Test(arguments: ["", " \n"])
    mutating func `an event without a title says so`(title: String) {
        scenario.add(title, on: monday, at(8)..<at(12))
        #expect(events(on: monday).map(\.title) == ["No title"])
        #expect(events(on: monday).map(\.spoken) == ["No title from 08:00 to 12:00"])
    }

    @Test(arguments: ["Review\nTeam", "Review\r\n\r\nTeam", "\nReview \n Team\n"])
    mutating func `a title in several lines stands in one, wherever it is shown`(title: String) {
        scenario.add(title, on: monday, at(8)..<at(12))
        scenario.addAllDay(title, on: monday...monday)
        scenario.addAllDay(title, on: monday...monday, in: Scenario.work)
        #expect(events(on: monday).map(\.title).allSatisfy { $0 == "Review Team" })
        #expect(events(on: monday).last?.spoken == "Review Team from 08:00 to 12:00")
        #expect(scenario.page(of: monday).dayOff?.title == "Review Team")
        let choices = scenario.titles(for: .sickness).choices.content
        #expect(choices?.contains { $0.title == "Review Team" } == true)
    }
}
