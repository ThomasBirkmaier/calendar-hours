import HoursCore
import Testing

/// The order of the selected titles on Wednesday, 13 January 2027.
struct SelectedTitlesTests {
    private var scenario = Scenario()

    private func titles(_ list: TitleList) -> [String] {
        scenario.rules
            .selectedTitles(
                for: list,
                by: scenario.events,
                clock: scenario.clock,
                today: .wednesday,
            )
            .map(\.text)
    }

    @Test
    mutating func `titles follow the first event in this year, those without one at last`() {
        for title in ["Walk", "Train", "Bus", "Tram"] { scenario.select(title, in: .commute) }
        #expect(titles(.commute) == ["Bus", "Train", "Tram", "Walk"])
        scenario.add("Bus", on: .newYearsEve, at(5)..<at(6))
        scenario.add("train", on: .friday, at(6)..<at(7))
        scenario.add("Train", on: .monday, at(8)..<at(9))
        scenario.add("Walk", on: .monday, at(7)..<at(8))
        #expect(titles(.commute) == ["Walk", "Train", "Bus", "Tram"])
        scenario.addAllDay("Bus", on: .monday ... .monday, in: Scenario.work)
        #expect(titles(.commute) == ["Walk", "Train", "Bus", "Tram"])
    }

    @Test
    mutating func `only the first event of a title counts, however it is written`() {
        for title in ["Walk", "Bus", "Train", "Tram"] { scenario.select(title, in: .commute) }
        scenario.add("Walk", on: .wednesday, at(7)..<at(8))
        for (hour, title) in [(9, "Bus"), (8, "Train"), (7, "Tram")] {
            scenario.add(title.uppercased(), on: .friday, at(hour)..<at(hour + 1))
            scenario.add(title.lowercased(), on: .monday, at(hour)..<at(hour + 1))
            scenario.add(title.lowercased(), on: .thursday, at(hour)..<at(hour + 1))
            scenario.add(title, on: .friday, at(hour)..<at(hour + 1))
        }
        #expect(titles(.commute) == ["Tram", "Train", "Bus", "Walk"])
    }

    @Test
    mutating func `this year goes to the end of its last day`() {
        for title in ["Bus", "Train", "Walk"] { scenario.select(title, in: .commute) }
        let last = Day(31, in: Month(12, of: 2_027))
        scenario.add("Walk", on: last, at(23)..<at(24))
        scenario.add("Train", on: last.advanced(by: 1), 0..<at(1))
        #expect(titles(.commute) == ["Walk", "Bus", "Train"])
        scenario.add("Train", on: .newYear, 0..<at(1))
        #expect(titles(.commute) == ["Train", "Walk", "Bus"])
    }

    @Test
    mutating func `an absence that began in the last year counts from the first day of this one`() {
        for title in ["Ill", "Sick"] { scenario.select(title, in: .sickness) }
        scenario.addAllDay("Ill", on: .monday ... .monday, in: Scenario.work)
        scenario.addAllDay("Sick", on: .newYearsEve ... .newYearsEve, in: Scenario.work)
        #expect(titles(.sickness) == ["Ill", "Sick"])
        scenario.addAllDay("Sick", on: .newYearsEve ... .wednesday, in: Scenario.work)
        #expect(titles(.sickness) == ["Sick", "Ill"])
    }

    @Test
    mutating func `one title is on its own`() {
        #expect(titles(.commute).isEmpty)
        scenario.select("Train", in: .commute)
        #expect(titles(.commute) == ["Train"])
    }
}
