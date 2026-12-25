import HoursCore
import Testing

@testable import HoursScreen

/// The reason of a day off beside the events and their names, where the days always stand.
///
/// The times go from 100 to 380. An hour is 20 wide, a letter of a name 7.8 and one of a reason 9.
struct StandingDayOffTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var row: WeekRow? {
        let space = RowSpace(left: 0, times: 100...380, right: 438, isWide: true)
        return scenario.times()
            .map { WeekRows($0, in: space, Formats.british.wholeHours, .even).days[0] }
    }
    /// The names that are left on Monday.
    private var names: [String] { row?.names.flatMap(\.self).map(\.value.text.text) ?? [] }

    init() {
        scenario.addAllDay("Hiking", on: monday...monday)
    }

    @Test
    func `without an event the dot stands at the start of the times and the reason behind it`() {
        #expect(row?.dot == 105 && row?.notes.map(\.value.left) == [117])
    }

    @Test
    mutating func `behind the last event the reason waits for its name`() {
        scenario.add("Review", on: monday, at(8)..<at(11))
        #expect(names == ["Review"] && row?.dot == 190 && row?.notes.map(\.value.left) == [202])
        scenario.events.removeLast()
        scenario.add("Review", on: monday, at(8)..<at(9))
        // The name goes from 146 to 192.8 now.
        #expect(names == ["Review"] && row.map { abs($0.dot - 202.8) < 1e-9 } == true)
    }

    @Test
    mutating func `without room behind the last name it stands before the first event`() {
        scenario.add("Review", on: monday, at(17)..<at(18))
        #expect(names == ["Review"] && row?.dot == 224 && row?.notes.map(\.value.left) == [236])
    }

    @Test
    mutating func `where neither has room, the names beside the blocks of this day go`() {
        scenario.add("Focus", on: monday, at(8)..<at(11))
        scenario.add("Review", on: monday, at(14)..<at(15))
        #expect(names == ["Focus"] && row?.dot == 270 && row?.notes.map(\.value.left) == [282])
        scenario.events.removeAll { $0.title.text == "Hiking" }
        #expect(names == ["Focus", "Review"])
    }

    @Test
    mutating func `without any room the dot stands alone beside the date, and the names stay`() {
        scenario.add("Focus", on: monday, at(7)..<at(10))
        scenario.add("Review", on: monday, at(16)..<at(17))
        scenario.add("Commute", on: monday, at(18)..<at(20))
        #expect(names == ["Focus", "Review"] && row?.dot == 94 && row?.notes.isEmpty == true)
    }
}
