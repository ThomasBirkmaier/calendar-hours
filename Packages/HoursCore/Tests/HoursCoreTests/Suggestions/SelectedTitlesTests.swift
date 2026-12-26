import HoursCore
import Testing

/// The order of the selected titles on Wednesday, 13 January 2027.
struct SelectedTitlesTests {
    private var scenario = Scenario()

    private var titles: [String] {
        scenario.rules
            .selectedTitles(for: .sickness, by: scenario.events, today: .wednesday)
            .map(\.text)
    }

    @Test
    mutating func `titles follow the first event in this year, those without one at last`() {
        select("Ill", "Flu", "Cold", "Sick")
        #expect(titles == ["Cold", "Flu", "Ill", "Sick"])
        add("Cold", on: .newYearsEve)
        add("flu", on: .friday)
        add("Flu", on: .tuesday)
        add("Sick", on: .monday)
        #expect(titles == ["Sick", "Flu", "Cold", "Ill"])
        scenario.add("Cold", on: .monday, at(8)..<at(9))
        #expect(titles == ["Sick", "Flu", "Cold", "Ill"])
    }

    @Test
    mutating func `only the first event of a title counts, however it is written`() {
        select("Ill", "Flu", "Cold", "Sick")
        add("Ill", on: .friday)
        for (day, title) in [(Day.thursday, "Flu"), (.wednesday, "Cold"), (.tuesday, "Sick")] {
            add(title.uppercased(), on: .saturday)
            add(title.lowercased(), on: day)
            add(title.lowercased(), on: .sunday)
            add(title, on: .saturday)
        }
        #expect(titles == ["Sick", "Cold", "Flu", "Ill"])
    }

    @Test
    mutating func `this year goes from its first to its last day`() {
        select("Cold", "Flu", "Ill")
        let last = Day(31, in: Month(12, of: 2_027))
        add("Ill", on: last)
        add("Flu", on: last.advanced(by: 1))
        #expect(titles == ["Ill", "Cold", "Flu"])
        add("Flu", on: .newYear)
        #expect(titles == ["Flu", "Ill", "Cold"])
    }

    @Test
    mutating func `an absence that began in the last year counts from the first day of this one`() {
        select("Ill", "Sick")
        add("Ill", on: .monday)
        add("Sick", on: .newYearsEve)
        #expect(titles == ["Ill", "Sick"])
        scenario.addAllDay("Sick", on: .newYearsEve ... .wednesday, in: Scenario.work)
        #expect(titles == ["Sick", "Ill"])
    }

    @Test
    mutating func `one title is on its own`() {
        #expect(titles.isEmpty)
        select("Sick")
        #expect(titles == ["Sick"])
    }

    private mutating func select(_ titles: String...) {
        for title in titles { scenario.select(title, in: .sickness) }
    }

    private mutating func add(_ title: String, on day: Day) {
        scenario.addAllDay(title, on: day...day, in: Scenario.work)
    }
}
