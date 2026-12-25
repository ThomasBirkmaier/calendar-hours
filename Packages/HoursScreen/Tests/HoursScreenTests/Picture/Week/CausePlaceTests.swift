import HoursCore
import Testing

@testable import HoursScreen

/// The places of a cause below the line of the week and of the word beside it, with letters of 9.
struct CausePlaceTests {
    private var scenario = Scenario()
    private let monday = Day(12, 10, 2_026)

    /// Returns the place of the note, which is that of a cause.
    private func place(
        opening: Double = 0,
        after part: Double = 0,
        in room: Room = .usual,
    ) -> NotePlace? {
        let start = Pose.resting(on: monday)
        return scenario.weekPicture(monday, monday.advanced(by: 7))
            .drawing(
                start.with(.opening, opening).with(.week, start.week + part),
                in: room,
                scenario.week().note,
                width: Ruler.width(of:_:),
            )
            .note
    }

    @Test
    mutating func `a cause stands below the line of every week, and not while one is open`() {
        scenario.removeCalendar(Scenario.vacation)
        #expect([0, 0.5, 0.9].map { place(after: $0)?.texts.first?.place.opacity } == [1, 1, 1])
        for hasEvents in [false, true] {
            if hasEvents { scenario.addOrdinaryDays(monday...monday.advanced(by: 4)) }
            let ways = [0, 0.08, 0.16].map { place(opening: $0) }
            #expect(ways.map { $0?.texts.first?.place.opacity } == [1, 0.5, nil])
            #expect(ways.map { $0?.word?.place.opacity } == [1, 0.5, nil])
        }
    }

    @Test(arguments: [Place.Open.attendance(.week), .attendance(.month), .attendance(.year)])
    mutating func `a cause stands there also while days on site are open`(
        open: Place.Open
    ) throws {
        scenario.removeCalendar(Scenario.vacation)
        let atRest = try #require(place())
        for share in [0.3, 1] {
            let pose = Pose.resting(open, on: monday).with(.share, share)
            let drawing = scenario.weekPicture(monday)
                .drawing(pose, in: .usual, scenario.week().note, width: Ruler.width(of:_:))
            #expect(drawing.note == atRest)
        }
    }

    @Test
    mutating func `the framed word ends at the right edge and has more room for a finger`() throws {
        scenario.removeCalendar(Scenario.vacation)
        let place = try #require(place())
        let (text, word) = (try #require(place.texts.first), try #require(place.word))
        #expect(text.place.spot == Spot(left: 20, top: Room.usual.rest.line + 34))
        // “Choose” has six letters.
        #expect(word.place.spot == Spot(left: 411, top: text.place.spot.top))
        #expect(word.place.side == .trailing && word.place.tone == .ink)
        #expect(word.frame.left == 348 && word.frame.right == 420)
        #expect(abs(word.frame.height - 25) < 1e-9)
        #expect(word.box == word.frame.grown(by: 4, atEnds: 10))
        #expect(word.box.bottom <= Room.usual.rest.month.top)
        #expect(text.width == 348 - 14 - 20)
    }

    @Test
    mutating func `where the whole title has no room, its short form stands there`() {
        scenario.removeCalendar(Scenario.vacation)
        #expect(place()?.line == 0)
        scenario.removeCalendar(Scenario.holidays)
        #expect(place()?.line == 1)
        // With larger text the short form has no room either, and its names are cut.
        let large = Room(size: Room.usual.size, text: 1.15)
        #expect(place(in: large)?.line == 1)
    }

    @Test
    func `a note that is no cause has no word`() {
        #expect(place()?.texts.count == 1 && place()?.word == nil)
    }
}
