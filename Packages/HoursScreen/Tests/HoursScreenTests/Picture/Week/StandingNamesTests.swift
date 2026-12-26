import HoursCore
import Testing

@testable import HoursScreen

/// The names of the events where the days always stand.
///
/// An hour is 20 wide and a letter 7.8, so “Focus” is 39 and “Review” 46.8.
struct StandingNamesTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// The names of Monday: “Focus” in its block, “>Focus” on the right and “<Focus” on the left of
    /// it, or nothing.
    private var names: [String] {
        let scale = TimeScale(hours: 7...21, places: 100...380)
        let all = EventNames(standing: scenario.times()?.days ?? [], on: scale, .even).names
        return all[0]
            .map { name in
                guard let name else { return "" }
                return switch name.place {
                case .inside: name.text.text
                case .left: "<" + name.text.text
                case .right: ">" + name.text.text
                }
            }
    }

    @Test
    mutating func `a name stands in its block with 4 at both sides, or on the right of it`() {
        // 47 for 39 and twice 4.
        scenario.add("Focus", on: monday, at(8)..<at(10, 21))
        #expect(names == ["Focus"])
        scenario.events = []
        scenario.add("Focus", on: monday, at(8)..<at(10, 20))
        #expect(names == [">Focus"])
    }

    @Test
    mutating func `without room on the right it stands on the left`() {
        // It needs 58.8 beside the block with 6 on both sides, and up to the end only 40 are left.
        scenario.add("Review", on: monday, at(18)..<at(19))
        #expect(names == ["<Review"])
        scenario.add("Focus", on: monday, at(12, 30)..<at(15))
        #expect(names == ["Focus", "<Review"])
        scenario.add("Train", on: monday, at(17)..<at(17, 30), in: Scenario.commute)
        #expect(names == ["Focus", ""])
    }

    @Test
    mutating func `a gap holds one name, and the next finds what is left of it`() {
        // 60 lie between both, and up to the way home there are 40.
        scenario.add("Focus", on: monday, at(9)..<at(10))
        scenario.add("Talk", on: monday, at(13)..<at(14))
        scenario.add("Train", on: monday, at(16)..<at(17), in: Scenario.commute)
        #expect(names == [">Focus", ""])
        // “Talk” takes 43.2 with 6 on both sides.
        scenario.events.removeLast()
        scenario.add("Train", on: monday, at(16, 10)..<at(17), in: Scenario.commute)
        #expect(names == [">Focus", ">Talk"])
        // Of 91 the first name takes 45 with the space before it.
        scenario.events = []
        scenario.add("Focus", on: monday, at(8)..<at(9))
        scenario.add("Talk", on: monday, at(13, 33)..<at(14))
        scenario.add("Train", on: monday, at(14, 30)..<at(15), in: Scenario.commute)
        #expect(names == [">Focus", "<Talk"])
    }

    @Test
    mutating func `between two others a name is cut, in a block that is wide enough for that`() {
        scenario.add("Train", on: monday, at(7)..<at(8), in: Scenario.commute)
        scenario.add("Project meeting", on: monday, at(8)..<at(11))
        scenario.add("Train", on: monday, at(11)..<at(21), in: Scenario.commute)
        // Of 60 are 52 left, which is room for six signs.
        #expect(names == ["Proje…"])
        scenario.events.removeLast()
        scenario.add("Train", on: monday, at(10, 6)..<at(21), in: Scenario.commute)
        #expect(names == ["Proje…"])
    }

    @Test(arguments: [(at(10, 7), "Pro…"), (at(10, 5), "")])
    mutating func `a narrow block has no name`(end: Int, name: String) {
        scenario.add("Train", on: monday, at(7)..<at(8), in: Scenario.commute)
        scenario.add("Project meeting", on: monday, at(8)..<end)
        scenario.add("Train", on: monday, end..<at(21), in: Scenario.commute)
        #expect(names == [name])
    }

    @Test
    mutating func `a block of several events says how many others there are, also when it is cut`()
    {
        scenario.add("Focus", on: monday, at(9)..<at(10))
        scenario.add("Review", on: monday, at(10)..<at(13, 30))
        #expect(names == ["Focus +1"])
        scenario.events = []
        scenario.add("Train", on: monday, at(7)..<at(8), in: Scenario.commute)
        scenario.add("Project meeting", on: monday, at(8)..<at(10))
        scenario.add("Review", on: monday, at(10)..<at(13))
        scenario.add("Train", on: monday, at(13)..<at(21), in: Scenario.commute)
        // The space before the dots goes too.
        #expect(names == ["Project… +1"])
    }

    @Test
    mutating func `the same event can have its name in full and cut on two days`() {
        let days = [monday, monday.advanced(by: 1)]
        for day in days { scenario.add("Project meeting", on: day, at(8)..<at(11)) }
        scenario.add("Train", on: monday, at(11)..<at(21), in: Scenario.commute)
        #expect(names == ["Proje…"])
        let scale = TimeScale(hours: 7...21, places: 100...380)
        let all = EventNames(standing: scenario.times()?.days ?? [], on: scale, .even).names
        #expect(all[1].map { $0?.text.text } == ["Project meeting"])
    }
}
