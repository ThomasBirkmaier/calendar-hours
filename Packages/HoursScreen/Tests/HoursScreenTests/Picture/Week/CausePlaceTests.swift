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

    @Test(arguments: [375.0, 402, 440])
    mutating func `every cause has room beside its word, so none is cut`(width: Double) throws {
        let room = Room(size: Size(width: width, height: 778))
        let shifts = CalendarDescription(title: "Shifts", account: "Cloud")
        let causes: [Cause] =
            [.noWorkCalendar] + CalendarRole.allCases.map { .missingCalendars([shifts: $0]) }
        scenario.removeCalendar(Scenario.vacation)
        let text = try #require(place(in: room)?.texts.first)
        for cause in causes {
            #expect(Ruler.width(of: CauseText(cause).title, text.place.style) <= text.width)
        }
    }

    @Test(arguments: RoomNotesTests.sizes, [0.9, 1])
    mutating func `a cause and its word stand between the line of the week and the month`(
        size: Size,
        text: Double,
    ) throws {
        scenario.removeCalendar(Scenario.vacation)
        let room = Room(size: size, text: text)
        let place = try #require(place(in: room))
        let (words, word) = (try #require(place.texts.first), try #require(place.word))
        // The cause stands on the foot that the reasons for days off have.
        #expect(abs(words.place.spot.top - room.rest.line - 34 * text) < 1e-9)
        #expect(word.place.spot.top == words.place.spot.top)
        #expect(word.box.top > room.rest.line && word.frame.bottom <= room.rest.month.top)
    }

    @Test
    func `a note that is no cause has no word`() {
        #expect(place()?.texts.count == 1 && place()?.word == nil)
    }
}
