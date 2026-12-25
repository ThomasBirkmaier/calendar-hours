import HoursCore
import Testing

@testable import HoursScreen

/// The names in the events of a week whose hours are 20 wide each, with letters of 7.8.
struct EventNamesTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    private var names: [[String?]] {
        let scale = TimeScale(hours: 7...19, places: 100...340)
        let days = scenario.times()?.days ?? []
        return EventNames(days, on: scale, .even).names.map { $0.map { $0?.text.text } }
    }

    @Test
    mutating func `an event is named where its name has room`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("Review", on: monday, at(13)..<at(14))
        #expect(names.first == ["Focus", nil])
        #expect(names.count { !$0.isEmpty } == 1)
    }

    @Test
    mutating func `one name that is too long makes all names of the week short`() {
        scenario.add("Project meeting", on: monday, at(8)..<at(16))
        #expect(names.first == ["Project meeting"])
        scenario.add("Project meeting", on: monday.advanced(by: 3), at(8)..<at(12))
        #expect(names[0] == ["Project"] && names[3] == ["Project"])
    }

    @Test
    mutating func `where the number of the others has no room, the name stands alone`() {
        scenario.add("Focus", on: monday, at(8)..<at(9))
        scenario.add("Review", on: monday, at(9)..<at(10, 30))
        #expect(names[0] == ["Focus"])
        scenario.add("Project meeting", on: monday.advanced(by: 1), at(8)..<at(14, 30))
        scenario.add("Review", on: monday.advanced(by: 1), at(9)..<at(10))
        // It has its whole form there, so the names of the week stay long.
        #expect(names[0] == ["Focus"] && names[1] == ["Project meeting"])
        scenario.add("Review", on: monday, at(10, 30)..<at(13))
        #expect(names[0] == ["Focus +2"])
    }

    @Test
    mutating func `a name that is too long in every form changes nothing for the others`() {
        scenario.add("Project meeting", on: monday, at(8)..<at(16))
        scenario.add("Project meeting", on: monday.advanced(by: 3), at(8)..<at(9))
        #expect(names[0] == ["Project meeting"] && names[3] == [nil])
    }

    @Test
    mutating func `a day keeps its names when they stand for a third of its hours`() {
        scenario.add("An unspeakably long title", on: monday, at(8)..<at(13))
        scenario.add("Review", on: monday, at(14)..<at(17))
        scenario.add("Focus", on: monday.advanced(by: 1), at(8)..<at(13))
        #expect(names[0] == [nil, "Review"] && names[1] == ["Focus"])
        scenario.add("Unspeakable", on: monday, at(17, 1)..<at(19))
        #expect(names[0] == [nil, nil, nil] && names[1] == ["Focus"])
    }

    @Test
    mutating func `a week has no names when they stand for less than half of its hours`() {
        scenario.add("Focus", on: monday, at(8)..<at(12))
        scenario.add("An unspeakably long title", on: monday.advanced(by: 1), at(8)..<at(12))
        #expect(names[0] == ["Focus"] && names[1] == [nil])
        scenario.add("An unspeakably long title", on: monday.advanced(by: 2), at(8)..<at(9))
        #expect(names[0] == [nil] && names[1] == [nil])
    }

    @Test
    mutating func `a day of small events has no name at all`() {
        for hour in 8..<16 { scenario.add("Call", on: monday, at(hour)..<at(hour, 50)) }
        scenario.add("Focus", on: monday, at(16)..<at(19))
        #expect(names[0] == Array(repeating: nil, count: 9))
    }
}
